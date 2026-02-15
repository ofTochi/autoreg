import 'package:autoreg/models/student_attendance.dart';
import 'package:hive/hive.dart';

// part 'attendance_register.g.dart'; // required for Hive code generation

@HiveType(typeId: 0)
class AttendanceRegister extends HiveObject {
  @HiveField(0)
  int term;

  @HiveField(1)
  Map<String, StudentAttendance> studentRecords;

  AttendanceRegister({required this.term, required this.studentRecords});
}
