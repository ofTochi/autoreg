import 'package:autoreg/constants/routes.dart';
import 'package:autoreg/constants/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GetStartedPage extends StatefulWidget {
  const GetStartedPage({super.key});

  @override
  State<GetStartedPage> createState() => _GetStartedPageState();
}

class _GetStartedPageState extends State<GetStartedPage> {
  late final TextEditingController _teacherNameController;

  @override
  void initState() {
    _teacherNameController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _teacherNameController.dispose();
    super.dispose();
  }

  void _onContinue() async {
    final teacherName = _teacherNameController.text.trim();

    if (teacherName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter your name."),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }
    // ✅ Save the teacher name to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('teacher_name', teacherName);

    // ✅ Only navigate if name is entered
    Navigator.of(context).pushNamed(setupFormRoute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 100),
              Text(
                "Get started with AUTOREG",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 35,
                  letterSpacing: 5,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 100),
              Text(
                "What's your name?",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  letterSpacing: 3,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 50),
              TextField(
                controller: _teacherNameController,
                keyboardType: TextInputType.name,
                decoration: const InputDecoration(
                  hintText: "Mr./Mrs.",
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.blue, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 100),
              FilledButton(
                onPressed: _onContinue,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.blue,
                ),
                child: Text(
                  "Continue",
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    letterSpacing: 3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
