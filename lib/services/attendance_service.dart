// import 'package:hive/hive.dart';
// import '../models/attendance_register.dart';
// import '../models/student.dart';

// class AttendanceService {
//   // static Box<AttendanceRegister> get _box =>
//   //     Hive.box<AttendanceRegister>('attendance_registers');

//   /// 🅰️ Calculate % attendance per term
//   static double getTermPercentage({
//     required String term,
//     required int numberOfPupils,
//   }) {
//     final register = _box.get('term_$term');
//     if (register == null || numberOfPupils == 0) return 0;

//     int totalAttendance = getTotalAttendanceForTerm(term: term);
//     int masterTotal = register.masterTotalsPerWeek.values.fold(
//       0,
//       (a, b) => a + b,
//     );

//     if (masterTotal == 0) return 0;
//     return (totalAttendance * 100) / (numberOfPupils * masterTotal);
//   }

//   /// 🅱️ Calculate % attendance per week
//   static double getWeeklyPercentage({
//     required String term,
//     required String week,
//     required int numberOfPupils,
//   }) {
//     final register = _box.get('term_$term');
//     if (register == null || numberOfPupils == 0) return 0;

//     final masterTotal = register.masterTotalsPerWeek[week] ?? 10;
//     int weeklyTotal = 0;

//     register.studentRecords.forEach((_, record) {
//       weeklyTotal +=
//           record.dailyRecords[week]?.values.fold<int>(
//             0,
//             (a, b) => a + (b ?? 0),
//           ) ??
//           0;
//     });

//     if (masterTotal == 0) return 0;
//     return (weeklyTotal * 100) / (numberOfPupils * masterTotal);
//   }

//   /// 🅲️ Get or create register for a specific term
//   static Future<AttendanceRegister> getOrCreateRegister(String term) async {
//     final key = 'term_$term';
//     AttendanceRegister? register = _box.get(key);

//     if (register == null) {
//       register = AttendanceRegister(
//         term: term,
//         studentRecords: {},
//         masterTotalsPerWeek: {},
//       );
//       await _box.put(key, register);
//       register = _box.get(key);
//     }

//     return register!;
//   }

//   /// 🅳️ Get total attendance for a student in a term
//   static int getTotalAttendancePerStudent(String term, String studentId) {
//     final register = _box.get('term_$term');
//     if (register == null) return 0;

//     final record = register.studentRecords[studentId];
//     if (record == null) return 0;

//     int total = 0;
//     record.dailyRecords.forEach((_, days) {
//       total += days.values.fold(0, (a, b) => a + b);
//     });
//     return total;
//   }

//   /// 🅴️ Get total attendance for a whole term (optionally filtered by gender)
//   static int getTotalAttendanceForTerm({required String term, String? gender}) {
//     final register = _box.get('term_$term');
//     if (register == null) return 0;

//     int total = 0;
//     register.studentRecords.forEach((_, record) {
//       if (gender == null ||
//           record.gender.toLowerCase() == gender.toLowerCase()) {
//         record.dailyRecords.forEach((_, days) {
//           total += days.values.fold(0, (a, b) => a + b);
//         });
//       }
//     });
//     return total;
//   }

// }
