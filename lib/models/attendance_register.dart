import 'package:hive/hive.dart';

part 'attendance_register.g.dart'; // required for Hive code generation

@HiveType(typeId: 0)
class AttendanceRegister extends HiveObject {
  @HiveField(0)
  String term; // e.g. "1", "2", "3"

  @HiveField(1)
  Map<String, StudentAttendance> studentRecords;
  // key = studentId, value = StudentAttendance

  @HiveField(2)
  Map<String, int> masterTotalsPerWeek;
  // e.g. { "Week 1": 10, "Week 2": 8 }

  AttendanceRegister({
    required this.term,
    required this.studentRecords,
    required this.masterTotalsPerWeek,
  });
}

@HiveType(typeId: 1)
class StudentAttendance extends HiveObject {
  @HiveField(0)
  String studentId;

  @HiveField(1)
  String gender; // "boy" or "girl"

  @HiveField(2)
  Map<String, Map<String, int>> dailyRecords;
  // e.g. { "Week 1": {"Mon": 2, "Tue": 0, "Wed": 2} }

  StudentAttendance({
    required this.studentId,
    required this.gender,
    required this.dailyRecords,
  });
}
