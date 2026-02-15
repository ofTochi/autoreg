import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

// App-specific imports
import 'package:autoreg/constants/theme/app_colors.dart';
import 'package:autoreg/data/notifiers.dart';
import 'package:autoreg/models/student.dart';
import 'package:autoreg/pages/screen/mark_attendance_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  // ───── Class & Teacher Info ─────
  String? className;
  String? teacherName;
  int totalWeeks = 0;
  DateTime? resumptionDate;

  // ───── Attendance Data ─────
  Map<String, String> attendance =
      {}; // key = yyyy-MM-dd, value = "marked" / "holiday"
  bool todayMarked = false;

  // ───── Student Data ─────
  List<Student> students = [];
  int studentsCount = 0;

  // ───── Week Navigation ─────
  int selectedWeek = 1;
  List<GlobalKey> weekKeys = [];
  static const double weekBarWidth = 80;
  static const double weekBarMargin = 10;

  // ───── Controllers ─────
  final PageController _controller = PageController();
  late final ScrollController weekScrollController;
  late final Box attendanceBox;
  final data = <String, dynamic>{};

  @override
  void initState() {
    super.initState();
    weekScrollController = ScrollController();
    loadHomeData();
    checkTodayStatus();
  }

  @override
  void dispose() {
    weekScrollController.dispose();
    super.dispose();
  }

  int getCurrentWeek() {
    if (resumptionDate == null) return 1;

    final today = DateTime.now();

    // Difference in days
    final difference = today.difference(resumptionDate!).inDays;

    // Calculate the week (1-indexed)
    final week = (difference ~/ 7) + 1;

    // Make sure it’s within 1..totalWeeks
    if (week < 1) return 1;
    if (week > totalWeeks) return totalWeeks;
    return week;
  }

  final _settings = Hive.box('settings');
  final _students = Hive.box<Student>('students');
  final _attendance = Hive.box('attendance');

  Future<Map<String, dynamic>> loadHomeData() async {
    data['className'] =
        (_settings.get('class_name') as String?)?.toUpperCase() ??
        'NO CLASS SELECTED';
    data['totalWeeks'] = _settings.get('total_weeks') ?? 0;
    data['teacherName'] = _settings.get('teacher_name') ?? 'Teacher';

    final resumptionDateString = _settings.get('resumption_date') as String?;
    if (resumptionDateString != null) {
      data['resumptionDate'] = DateTime.tryParse(resumptionDateString);
    }

    data['studentsCount'] = _students.length;

    final saved = _attendance.get('attendance_records');
    if (saved != null && saved is Map) {
      data['attendance'] = saved.cast<String, String>();
    } else {
      data['attendance'] = <String, String>{};
    }

    return data;
  }

  /// ✅ Marks today's attendance date in Hive.
  Future<void> markTodayAttendance(
    BuildContext context,
    DateTime? resumptionDate,
    Box attendanceBox,
  ) async {
    if (resumptionDate == null) return;

    final today = DateTime.now();
    final dateKey = DateFormat('yyyy-MM-dd').format(today);

    // Save today's attendance directly
    await attendanceBox.put(dateKey, 'marked');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Attendance marked for today (${DateFormat('E, d MMM').format(today)})',
        ),
      ),
    );

    setState(() {
      className = data['className'];
      teacherName = data['teacherName'];
      totalWeeks = data['totalWeeks'];
      studentsCount = data['studentsCount'];
      attendance = data['attendance'];
      resumptionDate = data['resumptionDate'];
    });

    // You can keep scroll logic here since it’s purely UI
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 50), scrollToSelectedWeek);
    });
  }

  void scrollToSelectedWeek() {
    if (selectedWeek < 1) return;

    final offset = (weekBarWidth + weekBarMargin) * (selectedWeek - 1);

    weekScrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  List<DateTime> getWeekDays() {
    if (resumptionDate == null) return [];
    final monday = resumptionDate!.add(Duration(days: (selectedWeek - 1) * 7));
    return List.generate(5, (i) => monday.add(Duration(days: i)));
  }

  Future<void> markTodayAsHoliday() async {
    if (resumptionDate == null) return;
    final today = DateTime.now();
    final dateKey = DateFormat('yyyy-MM-dd').format(today);

    setState(() {
      attendance[dateKey] = "holiday";
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Today marked as Public Holiday')),
    );
  }

  Future<void> checkTodayStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    setState(() {
      todayMarked = prefs.getBool('marked_$today') ?? false;
    });
  }

  Future<void> markTodayAsDone() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    await prefs.setBool('marked_$today', true);
    setState(() => todayMarked = true);
  }

  Future<String?> showHolidayDialog(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Is today a public holiday?"),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context, 'holiday');
              await markTodayAsHoliday();
              //await markTodayAsDone();
            },
            child: const Text("Yes"),
          ),
          ElevatedButton(
            onPressed: () async {
              final date = DateTime.now();
              //Navigator.pop(context, 'marked');
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      MarkAttendanceScreen(selectedDate: date),
                ),
              );
              // await markTodayAttendance();
              //await markTodayAsDone();
            },
            child: const Text("No"),
          ),
        ],
      ),
    );
  }

  Widget _buildAdContainer(String text, Color color) {
    return Container(
      //margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget buildAdsCarousel() => Column(
    children: [
      SizedBox(
        height: 150,
        width: double.infinity,
        child: PageView(
          controller: _controller,
          children: [
            _buildAdContainer("Ad 1", Colors.blue.shade100),
            _buildAdContainer("Ad 2", Colors.green.shade100),
            _buildAdContainer("Ad 3", Colors.orange.shade100),
            _buildAdContainer("Ad 4", Colors.purple.shade100),
          ],
        ),
      ),
      const SizedBox(height: 8),
      SmoothPageIndicator(
        controller: _controller,
        count: 4,
        effect: WormEffect(
          dotHeight: 6,
          dotWidth: 6,
          activeDotColor: AppColors.primary,
        ),
      ),
    ],
  );

  Widget buildDashboard(String className, int totalStudents) {
    final now = DateTime.now();
    final formattedDate = DateFormat('EEEE, MMM d, yyyy').format(now);
    final name = teacherName ?? "Teacher";

    String greeting;
    final hour = now.hour;
    if (hour < 12) {
      greeting = "Good morning";
    } else if (hour < 17) {
      greeting = "Good afternoon";
    } else {
      greeting = "Good evening";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primary, width: 2),
        borderRadius: BorderRadius.circular(16),
        color: Colors.blue.shade100,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$className CLASS REGISTER",
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "$greeting $name",
            style: const TextStyle(fontSize: 18, color: Colors.black54),
          ),
          const SizedBox(height: 6),
          Text(
            formattedDate,
            style: const TextStyle(fontSize: 16, color: Colors.black45),
          ),
          const SizedBox(height: 8),
          Text(
            totalStudents == 0
                ? "No students added yet"
                : "Total Students: $totalStudents",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weekDays = getWeekDays();
    final dateFormat = DateFormat('E d MMM');

    return Scaffold(
      floatingActionButton: !todayMarked
          ? FloatingActionButton.extended(
              onPressed: () async {
                final result = await showHolidayDialog(context);
                if (result == 'marked') {
                  await markTodayAsDone();
                }
              },
              label: const Text("Mark Today’s Attendance"),
              icon: const Icon(Icons.edit_calendar),
            )
          : null,
      appBar: AppBar(
        title: const Text(
          "AUTOREG",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 22),
        ),
        centerTitle: true,
        elevation: 4, // subtle shadow
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(16), // slightly rounded bottom edge
          ),
        ),
        actions: [
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: isDarkModeNotifier,
              builder: (context, isDarkMode, child) =>
                  Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            ),
            onPressed: () {
              isDarkModeNotifier.value = !isDarkModeNotifier.value;
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildDashboard(className ?? "LOADING", studentsCount),

            const SizedBox(height: 16, width: double.infinity),

            // Week selector
            SizedBox(
              height: 50,
              child: ListView.builder(
                controller: weekScrollController,
                scrollDirection: Axis.horizontal,
                itemCount: totalWeeks,
                itemBuilder: (context, index) {
                  final weekNum = index + 1;
                  final isSelected = weekNum == selectedWeek;
                  return GestureDetector(
                    onTap: () {
                      setState(() => selectedWeek = weekNum);
                      scrollToSelectedWeek(); // scroll when user taps
                    },
                    child: Container(
                      key: weekKeys[index], // <-- add this

                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.blue : Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          "Week $weekNum",
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16, width: double.infinity),

            // Attendance grid
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: weekDays.length,
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 150,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 1.3,
                          ),
                      itemBuilder: (context, index) {
                        final date = weekDays[index];
                        final dateKey = DateFormat('yyyy-MM-dd').format(date);

                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    MarkAttendanceScreen(selectedDate: date),
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: attendance[dateKey] == "marked"
                                  ? Colors.blue[100]
                                  : attendance[dateKey] == "holiday"
                                  ? Colors.grey[100]
                                  : Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    dateFormat.format(date),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    attendance[dateKey] == "marked"
                                        ? "Marked"
                                        : attendance[dateKey] == "holiday"
                                        ? "Public Holiday"
                                        : "Not Marked",
                                    style: TextStyle(
                                      color: attendance[dateKey] == "marked"
                                          ? Colors.blue[700]
                                          : attendance[dateKey] == "holiday"
                                          ? Colors.blue[700]
                                          : Colors.red[400],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    buildAdsCarousel(), // <-- call the extracted ad widget
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
