import 'package:autoreg/constants/storage_keys.dart';
import 'package:autoreg/models/student.dart';
import 'package:autoreg/models/student_attendance.dart';
import 'package:autoreg/models/week.dart';
import 'package:autoreg/storage/student_manager.dart';
import 'package:hive/hive.dart';

class AttendanceOperationsProvider {
  // Getters ensure we access boxes after they are opened in main()
  Box<StudentAttendance> get _attendanceBox =>
      Hive.box<StudentAttendance>(HiveKeys.attendanceBox);
  final studentManager = StudentManager();

  /// --- ATTENDANCE OPERATIONS ---

  Future<void> addDailyTwo({
    required String studentId,
    required int weekNumber,
    required String day,
    required int value,
  }) async {
    // 1. Fetch existing attendance using the ID as the key
    final attendance =
        _attendanceBox.get(studentId) ??
        StudentAttendance(studentId: studentId, dailyRecords: {});

    // 2. Ensure the specific week exists in the map
    attendance.dailyRecords[weekNumber] ??= Week(masterTotalForWeek: 10);

    // 3. Update the specific day's value
    attendance.dailyRecords[weekNumber]!.setDayValue(day, value);

    // 4. Persist to disk
    await _attendanceBox.put(studentId, attendance);
  }

  Future<void> markDailyAttendance({
    required List<String> presentIds,
    required List<Student> allStudents,
  }) async {
    final now = DateTime.now();
    // Week logic: calculates week of the month (1-5)
    final week = ((now.day - 1) ~/ 7) + 1;
    final String dayName = _getDayName(now.weekday);

    for (final student in allStudents) {
      final isPresent = presentIds.contains(student.id);
      await addDailyTwo(
        studentId: student.id,
        weekNumber: week,
        day: dayName,
        value: isPresent ? 2 : 0,
      );
    }
  }

  /// 🅸️ Mark a public holiday — reduces that week’s master total.
  Future<void> markPublicHoliday({
    required String studentId,
    required int weekNumber,
    required int value,
    int reductionForWeek = 2, // subtract 2 points for each holiday
  }) async {
    final attendance = _attendanceBox.get(studentId);
    final current = attendance?.dailyRecords[weekNumber]?.masterTotalForWeek;
    attendance?.dailyRecords[weekNumber]?.masterTotalForWeek =
        (current! - reductionForWeek).clamp(0, 1000);
    await attendance?.save();
  }

  /// --- STATISTICS ---

  /// No need for async here; Hive reads from memory after box is open
  int getWeeklyTotal({required String studentId, required int weekNumber}) {
    final attendance = _attendanceBox.get(studentId);
    final weekData = attendance?.dailyRecords[weekNumber];

    if (weekData == null) return 0;

    return (weekData.monday ?? 0) +
        (weekData.tuesday ?? 0) +
        (weekData.wednesday ?? 0) +
        (weekData.thursday ?? 0) +
        (weekData.friday ?? 0);
  }

  /// Simplified gender total logic
  Future<int> getWeeklyTotalByGender({
    required int week,
    required bool forGirls,
  }) async {
    int grandTotal = 0;

    // 1. Get all students
    final students = await studentManager.getAllStudents();

    // 2. Filter students by gender and sum their weekly totals
    for (var student in students) {
      if (student.isGirl == forGirls) {
        grandTotal += getWeeklyTotal(studentId: student.id, weekNumber: week);
      }
    }

    return grandTotal;
  }

  ///--- HELPERS ---
  String _getDayName(int day) {
    const days = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];
    return days[day - 1];
  }
}
