// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:hive/hive.dart';

part 'week.g.dart';

@HiveType(typeId: 2) // Ensure you have a unique typeId
class Week extends HiveObject {
  @HiveField(0)
  int? monday;
  @HiveField(1)
  int? tuesday;
  @HiveField(2)
  int? wednesday;
  @HiveField(3)
  int? thursday;
  @HiveField(4)
  int? friday;

  @HiveField(6)
  int masterTotalForWeek; // = 10;

  Week({
    this.monday,
    this.tuesday,
    this.wednesday,
    this.thursday,
    this.friday,
    required this.masterTotalForWeek, //,
  });

  // Helper to update fields dynamically
  void setDayValue(String day, int value) {
    switch (day.toLowerCase()) {
      case 'monday':
        monday = value;
        break;
      case 'tuesday':
        tuesday = value;
        break;
      case 'wednesday':
        wednesday = value;
        break;
      case 'thursday':
        thursday = value;
        break;
      case 'friday':
        friday = value;
        break;
    }
  }
}
