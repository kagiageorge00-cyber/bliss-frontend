import 'package:flutter/material.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';

class StaffAssignmentsScreen extends StatefulWidget {
  const StaffAssignmentsScreen({super.key});

  @override
  State<StaffAssignmentsScreen> createState() => _StaffAssignmentsScreenState();
}

class _StaffAssignmentsScreenState extends State<StaffAssignmentsScreen> {
  late Future<List<Map<String, dynamic>>> _assignmentsFuture;

  @override
  void initState() {
    super.initState();
    _assignmentsFuture = StaffApiService.fetchAssignments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assignments')), 
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _assignmentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final assignments = snapshot.data ?? [];
          if (assignments.isEmpty) {
            return const Center(child: Text('No assignments found'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: assignments.length,
            itemBuilder: (context, index) {
              final assignment = assignments[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                      child: Icon(Icons.assignment_ind_outlined)),
                  title: Text(assignment['title']?.toString() ?? 'Assignment'),
                  subtitle:
                      Text(assignment['detail']?.toString() ?? 'No details'),
                  trailing:
                      Text(assignment['owner']?.toString() ?? 'Unassigned'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
