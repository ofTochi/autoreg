import 'package:shared_preferences/shared_preferences.dart';

class HiveKeys {
  static const studentBox = "students";
  static const attendanceBox = "attendance";
}

class SharedPrefsKeys {
  static const className = "  class_name";
  static const selectedTerm = "selected_term";
  static const totalWeeks = "total_weeks";
  static const resumptionDate = "resumption_date";
  static const isOnboardingComplete = "onboarding_complete";
}

class SharedPrefsMethods {
  static Future<void> storeInitialData({
    required String className,
    required int selectedTerm,
    required int totalWeeks,
    required DateTime selectedDate,
    required bool isOnboardingComplete,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(SharedPrefsKeys.className, className);
    await prefs.setString(
      SharedPrefsKeys.selectedTerm,
      selectedTerm.toString(),
    );
    await prefs.setString(SharedPrefsKeys.totalWeeks, totalWeeks.toString());
    await prefs.setString(
      SharedPrefsKeys.resumptionDate,
      selectedDate.toIso8601String(),
    );
    await prefs.setBool(
      SharedPrefsKeys.isOnboardingComplete,
      isOnboardingComplete,
    );
  }
}
