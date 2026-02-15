import 'package:hive/hive.dart';

part 'student.g.dart';

@HiveType(typeId: 34)
class Student extends HiveObject {
  @HiveField(0)
  final String id; // unique identifier

  @HiveField(1)
  final String name;

  @HiveField(2)
  final bool isGirl; // "boy" or "girl"

  Student({
    required this.id,
    required this.name,
    required this.isGirl,
    Map<String, Map<String, int>>? dailyAttendance,
  });
}
