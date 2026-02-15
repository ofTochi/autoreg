import 'package:autoreg/constants/storage_keys.dart';
import 'package:autoreg/models/student_attendance.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/student.dart';

class StudentManager {
  Box<Student> get _studentsBox => Hive.box<Student>(HiveKeys.studentBox);

  Box<StudentAttendance> get _attendanceBox =>
      Hive.box<StudentAttendance>(HiveKeys.attendanceBox);

  /// --- STUDENT OPERATIONS ---

  Future<bool> addStudent(Student student) async {
    try {
      await _studentsBox.put(student.id, student);
      return true;
    } catch (e) {
      debugPrint("Add Student Error: $e");
      return false;
    }
  }

  Future<bool> updateStudent(Student student) async {
    try {
      await _studentsBox.put(student.id, student);
      return true;
    } catch (e) {
      debugPrint("Add Student Error: $e");
      return false;
    }
  }

  Future<bool> deleteStudent(String id) async {
    try {
      await _studentsBox.delete(id);
      // Optional: Delete their attendance records too
      await _attendanceBox.delete(id);
      return true;
    } catch (e) {
      debugPrint("Delete Student Error: $e");
      return false;
    }
  }

  Future<List<Student>> getAllStudents() async => _studentsBox.values.toList();
  // Ensure the box is open and typed as Box<Student>

  // Get a single student by id
  Future<Student?> getStudent(String id) async {
    return _studentsBox.get(id);
  }
}
