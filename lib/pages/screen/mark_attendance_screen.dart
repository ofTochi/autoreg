import 'dart:convert';

import 'package:autoreg/models/attendance_register.dart';
import 'package:autoreg/services/attendance_service.dart';
import 'package:flutter/material.dart';
import 'package:autoreg/models/student.dart';
import 'package:autoreg/storage/student_storage.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MarkAttendanceScreen extends StatefulWidget {
  final DateTime selectedDate;

  const MarkAttendanceScreen({Key? key, required this.selectedDate})
    : super(key: key);

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  bool markAll = false;
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  List<Student> students = [];
  final Map<String, bool> attendanceStatus =
      {}; // true = present, false = absent
  Map<String, String> attendance =
      {}; // key = yyyy-MM-dd, value = "marked" / "holiday"
  bool todayMarked = false;

  Future<void> _markDailyAttendance({required List<String> presentIds}) async {
    final now = DateTime.now();
    final term = "1"; // later make dynamic if you store term info
    final week = "Week ${((now.day - 1) ~/ 7) + 1}";
    final day = "${now.year}-${now.month}-${now.day}";

    final register = await AttendanceService.getOrCreateRegister(term);

    for (final student in students) {
      final isPresent = presentIds.contains(student.id);
      final value = isPresent ? 2 : 0;

      if (!register.studentRecords.containsKey(student.id)) {
        register.studentRecords[student.id] = StudentAttendance(
          studentId: student.id,
          gender: student.gender,
          dailyRecords: {},
        );
      }

      final record = register.studentRecords[student.id]!;
      record.dailyRecords.putIfAbsent(week, () => {});
      record.dailyRecords[week]![day] = value;
    }

    await register.save();
  }

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('attendance_records');
    if (saved != null) {
      attendance = Map<String, String>.from(jsonDecode(saved));
    }
  }

  Future<void> _loadStudents() async {
    final allStudents = await StudentStorage.getAllStudents();

    // ✅ Sort alphabetically by name
    allStudents.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );

    setState(() {
      students = allStudents;
      for (var student in students) {
        attendanceStatus[student.id] = false;
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void toggleMarkAll(bool value) {
    setState(() {
      markAll = value;
      for (var student in students) {
        attendanceStatus[student.id] = value;
      }
    });
  }

  List<Student> get filteredStudents {
    if (_searchQuery.isEmpty) return students;
    final normalizedQuery = _searchQuery.toLowerCase().replaceAll(' ', '');
    return students.where((s) {
      final name = s.name.toLowerCase().replaceAll(' ', '');
      final id = s.id.toLowerCase().replaceAll(' ', '');
      return name.contains(normalizedQuery) || id.contains(normalizedQuery);
    }).toList();
  }

  Future<void> saveAttendance() async {}

  Future<void> _saveAttendance() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('attendance_records', jsonEncode(attendance));

    final presentIds = attendanceStatus.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    await _markDailyAttendance(presentIds: presentIds);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Attendance saved for ${presentIds.length} student(s)."),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat('EEEE, MMM d').format(widget.selectedDate)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchQuery = '';
                  _searchController.clear();
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (_isSearching)
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by name or ID...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                ),
              ),

            Text(
              'Mark attendance for ${DateFormat('EEEE').format(widget.selectedDate)}',
              style: const TextStyle(fontSize: 20),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Everyone’s Present?",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Switch(value: markAll, onChanged: toggleMarkAll),
              ],
            ),
            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: filteredStudents.length,
                itemBuilder: (context, index) {
                  final student = filteredStudents[index];
                  final isPresent = attendanceStatus[student.id] ?? false;

                  return Card(
                    color: student.isGirl
                        ? Colors.pink.shade200
                        : Colors.blue.shade300,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      title: Text(
                        student.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      subtitle: Text(student.gender),
                      trailing: Switch(
                        value: isPresent,
                        onChanged: (value) {
                          setState(() {
                            attendanceStatus[student.id] = value;
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _saveAttendance();
                  Navigator.pop(context, true);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.blue,
                ),
                child: const Text(
                  "Save",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
