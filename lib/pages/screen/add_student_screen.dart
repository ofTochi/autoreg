import 'package:autoreg/models/student.dart';
import 'package:autoreg/storage/student_manager.dart';
import 'package:flutter/material.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _idController = TextEditingController();
  String _gender = "girl"; // default gender

  final studentManager = StudentManager();

  void saveStudent() async {
    if (_formKey.currentState!.validate()) {
      String id = _idController.text.trim();
      String name = _nameController.text.trim();

      Student student = Student(id: id, name: name, isGirl: _gender == "girl");

      final result = await studentManager.addStudent(student);

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add New Student"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Student ID
              TextFormField(
                controller: _idController,
                decoration: const InputDecoration(
                  labelText: "Student ID",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? "Enter Student ID" : null,
              ),
              const SizedBox(height: 16),

              // Student Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Student Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? "Enter Name" : null,
              ),
              const SizedBox(height: 16),

              // Gender selection
              Row(
                children: [
                  const Text("Gender: "),
                  const SizedBox(width: 16),
                  Row(
                    children: [
                      Radio<String>(
                        value: "girl",
                        groupValue: _gender,
                        onChanged: (value) {
                          setState(() {
                            _gender = value!;
                          });
                        },
                        activeColor: Colors.blue,
                      ),
                      const Text("Girl"),
                    ],
                  ),
                  Row(
                    children: [
                      Radio<String>(
                        value: "boy",
                        groupValue: _gender,
                        onChanged: (value) {
                          setState(() {
                            _gender = value!;
                          });
                        },
                        activeColor: Colors.blue,
                      ),
                      const Text("Boy"),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: saveStudent,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text(
                    "Save Student",
                    style: TextStyle(fontSize: 18),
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
