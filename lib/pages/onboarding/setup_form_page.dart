import 'package:autoreg/constants/routes.dart';
import 'package:autoreg/constants/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SetupFormPage extends StatefulWidget {
  const SetupFormPage({super.key});

  @override
  State<SetupFormPage> createState() => _SetupFormPageState();
}

class _SetupFormPageState extends State<SetupFormPage> {
  late final TextEditingController _classNameController;
  String? _selectedTerm;
  String? _totalWeeks;
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    _classNameController = TextEditingController();
  }

  @override
  void dispose() {
    _classNameController.dispose();
    super.dispose();
  }

  /// Save week when selected (optional helper)

  /// When user presses "Use AutoReg"
  Future<void> _onUseAutoReg() async {
    final className = _classNameController.text.trim().toUpperCase();

    if (className.isEmpty ||
        _selectedTerm == null ||
        _totalWeeks == null ||
        selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields before proceeding."),
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('class_name', className);
    await prefs.setString('selected_term', _selectedTerm!);
    await prefs.setString('total_weeks', _totalWeeks!);
    await prefs.setString('resumption_date', selectedDate!.toIso8601String());
    await prefs.setBool('onboarding_complete', true);

    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(widgetTreeRoute, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Text(
                  "AUTOREG",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 35,
                    letterSpacing: 5,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 50),

              // --- Class name ---
              Text(
                "Class:",
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _classNameController,
                keyboardType: TextInputType.name,
                decoration: const InputDecoration(
                  hintText: "E.g. Pry 3 Red",
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.blue, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // --- Terms ---
              Text(
                "Term:",
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedTerm,
                decoration: const InputDecoration(
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.blue, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white, width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.red, width: 1.5),
                  ),
                  hintText: "Select term",
                ),
                items: const [
                  DropdownMenuItem(value: '1', child: Text("1st Term")),
                  DropdownMenuItem(value: '2', child: Text("2nd Term")),
                  DropdownMenuItem(value: '3', child: Text("3rd Term")),
                ],
                onChanged: (value) {
                  setState(() => _selectedTerm = value);
                },
              ),
              const SizedBox(height: 30),

              // --- Weeks ---
              Text(
                "Weeks:",
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _totalWeeks,
                decoration: const InputDecoration(
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.blue, width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.red, width: 1.5),
                  ),

                  hintText: "Select number of weeks",
                ),
                items: List.generate(
                  25,
                  (index) => DropdownMenuItem(
                    value: '${index + 1}',
                    child: Text('${index + 1} Week${index == 0 ? '' : 's'}'),
                  ),
                ),
                onChanged: (value) {
                  setState(() => _totalWeeks = value);
                  // Optional immediate save
                },
              ),
              const SizedBox(height: 30),
              Text(
                "Date school resumed:",
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 16),

              // 🗓️ Date Picker Button
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  side: BorderSide(
                    width: 2,
                    color: Colors.blue, // same color as other widgets
                  ),
                ),
                onPressed: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );

                  if (picked != null) {
                    setState(() {
                      selectedDate =
                          picked; // make sure you define this in your State class
                    });
                  }
                },
                child: Text(
                  selectedDate == null
                      ? "Select date"
                      : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                  style: TextStyle(
                    fontSize: 15,
                    letterSpacing: 3,
                    color: Colors.blue,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // --- Button ---
              FilledButton(
                onPressed: () {
                  _onUseAutoReg();
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 60),
                  backgroundColor: Colors.blue,
                ),
                child: Text(
                  "Use AutoReg",
                  style: TextStyle(
                    color: AppColors.textOnPrimary,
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
