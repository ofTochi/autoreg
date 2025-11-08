import 'package:hive/hive.dart';

part 'student.g.dart'; // for Hive adapter

@HiveType(typeId: 34)
class Student extends HiveObject {
  @HiveField(0)
  final String id; // unique identifier

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String gender; // "boy" or "girl"

  // Daily attendance: { "week1": { "day1": 2, "day2": 0, ... }, ... }
  @HiveField(3)
  Map<String, Map<String, int>> dailyAttendance;

  Student({
    required this.id,
    required this.name,
    required this.gender,
    Map<String, Map<String, int>>? dailyAttendance,
  }) : dailyAttendance = dailyAttendance ?? {};

  bool get isGirl => gender.toLowerCase() == "girl";

  // Total attendance across all weeks and days
  int get totalAttendance {
    int total = 0;
    dailyAttendance.forEach((week, days) {
      total += days.values.fold(0, (a, b) => a + (b ?? 0));
    });
    return total;
  }

  // Weekly totals: { "week1": 10, "week2": 8 }
  Map<String, int> get weeklyTotals {
    Map<String, int> totals = {};
    dailyAttendance.forEach((week, days) {
      totals[week] = days.values.fold(0, (a, b) => a + (b ?? 0));
    });
    return totals;
  }

  // Update attendance for a specific day
  void updateDay(String week, String day, int value) {
    dailyAttendance[week] ??= {};
    dailyAttendance[week]![day] = value;
  }
}
