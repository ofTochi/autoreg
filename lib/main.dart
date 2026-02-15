import 'package:autoreg/constants/routes.dart';
import 'package:autoreg/constants/theme/app_theme.dart';
import 'package:autoreg/data/notifiers.dart';
import 'package:autoreg/models/student.dart';
import 'package:autoreg/models/student_attendance.dart';
import 'package:autoreg/models/week.dart';
import 'package:autoreg/pages/onboarding/get_started_page.dart';
import 'package:autoreg/pages/onboarding/onboarding_page.dart';
import 'package:autoreg/pages/onboarding/setup_form_page.dart';
import 'package:autoreg/pages/screen/add_student_screen.dart';
import 'package:autoreg/pages/widget_tree.dart';
import 'package:autoreg/pages/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/attendance_register.dart';

void main() async {
  await Hive.initFlutter();

  // Order: Register children before parents
  Hive.registerAdapter(WeekAdapter()); // typeId: 2
  Hive.registerAdapter(StudentAdapter()); // typeId: 34
  Hive.registerAdapter(StudentAttendanceAdapter()); // typeId: 1

  await Hive.openBox<Student>("students");
  await Hive.openBox<StudentAttendance>("attendance");

  runApp(const SplashApp());
}

class SplashApp extends StatefulWidget {
  const SplashApp({super.key});

  @override
  State<SplashApp> createState() => _SplashAppState();
}

class _SplashAppState extends State<SplashApp> {
  bool _initialized = false;
  bool _isOnboardingComplete = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final prefs = await SharedPreferences.getInstance();
    final isOnboardingComplete = prefs.getBool('onboarding_complete') ?? false;

    await Hive.initFlutter();

    Hive.registerAdapter(StudentAdapter());
    await Hive.openBox<AttendanceRegister>('attendance_registers');
    await Hive.openBox<Student>('students');

    await Future.delayed(const Duration(seconds: 3)); // splash duration

    if (mounted) {
      setState(() {
        _initialized = true;
        _isOnboardingComplete = isOnboardingComplete;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: isDarkModeNotifier,
      builder: (context, isDarkMode, child) {
        return MaterialApp(
          title: 'AutoReg',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
          debugShowCheckedModeBanner: false,
          home: !_initialized
              ? const SplashScreen()
              : _isOnboardingComplete
              ? const WidgetTree()
              : const OnboardingPage(),
          routes: {
            getStartedRoute: (context) => const GetStartedPage(),
            setupFormRoute: (context) => const SetupFormPage(),
            widgetTreeRoute: (context) => const WidgetTree(),
            addStudentRoute: (context) => const AddStudentScreen(),
          },
        );
      },
    );
  }
}
