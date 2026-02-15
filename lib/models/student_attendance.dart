// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:hive/hive.dart';

import 'package:autoreg/models/student.dart';
import 'package:autoreg/models/week.dart';

part 'student_attendance.g.dart';

@HiveType(typeId: 1)
class StudentAttendance extends HiveObject {
  @HiveField(0)
  final String studentId; // Reference to Student.id
  @HiveField(2)
  Map<int, Week> dailyRecords;

  StudentAttendance({required this.dailyRecords, required this.studentId});
}
