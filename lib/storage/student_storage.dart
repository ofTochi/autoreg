import 'package:hive/hive.dart';
import '../models/student.dart';

class StudentStorage {
  static const String _boxName = 'students';

  // Ensure the box is open and typed as Box<Student>
  static Future<Box<Student>> _getBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox<Student>(_boxName);
    }
    return Hive.box<Student>(_boxName) as Box<Student>;
  }

  // Add a student (store the Student object directly)
  static Future<void> addStudent(Student student) async {
    final box = await _getBox();
    await box.put(student.id, student);
  }

  // Get all students as a list
  static Future<List<Student>> getAllStudents() async {
    final box = await _getBox();
    return box.values.toList();
  }

  // Get all students (synchronous helper if you really need it)
  // NOTE: this will throw if box isn't open. Prefer the async version above.
  static List<Student> getAllStudentsSync() {
    final box = Hive.box<Student>(_boxName);
    return box.values.toList();
  }

  // Update a student (save the Hive object)
  static Future<void> updateStudent(Student student) async {
    final box = await _getBox();
    await box.put(student.id, student);
  }

  // Delete a student by id
  static Future<void> deleteStudent(String id) async {
    final box = await _getBox();
    await box.delete(id);
  }

  // Get a single student by id
  static Future<Student?> getStudent(String id) async {
    final box = await _getBox();
    return box.get(id);
  }
}
