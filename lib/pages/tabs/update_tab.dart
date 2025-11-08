import 'package:autoreg/constants/routes.dart';
import 'package:autoreg/models/student.dart';
import 'package:autoreg/storage/student_storage.dart';
import 'package:flutter/material.dart';

class UpdateTab extends StatefulWidget {
  const UpdateTab({super.key});

  @override
  State<UpdateTab> createState() => _UpdateTabState();
}

class _UpdateTabState extends State<UpdateTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Student> students = [];
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    loadStudents();
  }

  Future<void> loadStudents() async {
    students = await StudentStorage.getAllStudents();
    setState(() {});
  }

  List<Student> filterStudents(String gender) {
    List<Student> filtered = students;

    // Step 1: Gender filter
    if (gender != "all") {
      filtered = filtered
          .where((s) => s.gender.toLowerCase() == gender)
          .toList();
    }

    // Step 2: Search filter (name + id, ignoring spaces)
    if (_searchQuery.isNotEmpty) {
      final normalizedQuery = _searchQuery.toLowerCase().replaceAll(' ', '');

      filtered = filtered.where((s) {
        final name = s.name.toLowerCase().replaceAll(' ', '');
        final id = s.id.toLowerCase().replaceAll(' ', '');
        return name.contains(normalizedQuery) || id.contains(normalizedQuery);
      }).toList();
    }

    return filtered;
  }

  void addNewStudent() async {
    final result = await Navigator.of(context).pushNamed(addStudentRoute);
    if (result == true) loadStudents();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 50,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search students...',
                  border: InputBorder.none,
                ),
                style: TextStyle(color: theme.colorScheme.onSurface),
                onChanged: (value) {
                  setState(() => _searchQuery = value.toLowerCase());
                },
              )
            : const Text("Update Class List"),
        bottom: TabBar(
          controller: _tabController,
          labelStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 18),
          labelColor: theme.colorScheme.onSurface,
          unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
          tabs: const [
            Tab(text: "Girls"),
            Tab(text: "Boys"),
            Tab(text: "All"),
          ],
        ),
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchQuery = '';
                  _searchController.clear();
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          studentListView(filterStudents("girl")),
          studentListView(filterStudents("boy")),
          studentListView(filterStudents("all")),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addNewStudent,
        label: const Text("Add New Student"),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget studentListView(List<Student> list) {
    if (list.isEmpty) {
      return const Center(child: Text("No students yet"));
    }

    final theme = Theme.of(context);

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final student = list[index];
        return Card(
          color: student.isGirl ? Colors.pink.shade200 : Colors.blue.shade300,
          margin: const EdgeInsets.symmetric(vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: student.isGirl
                  ? Colors.pink.shade200
                  : Colors.blue.shade300,
              child: Text(
                student.name[0],
                style: const TextStyle(color: Colors.black),
              ),
            ),
            title: Text(
              student.name,
              style: TextStyle(color: theme.colorScheme.onSurface),
            ),
            subtitle: Text(
              "Total Attendance: ${student.totalAttendance}",
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
            onTap: () {
              // Open detailed student page later
            },
          ),
        );
      },
    );
  }
}
