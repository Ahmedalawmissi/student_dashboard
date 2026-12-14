import 'package:flutter/material.dart';
import 'package:student_dashboard/api_server/curd.dart';
import 'package:student_dashboard/repository/repositories_students.dart';
import 'package:student_dashboard/database_local/locals/Get_And_Set_LocalData_To_Students.dart';
import 'package:student_dashboard/database_local/database_local.dart';
class ScheduleScreen extends StatefulWidget {
  final int studentId;

  const ScheduleScreen({super.key, required this.studentId});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late RepositoriesForStudent repo;

  @override
  void initState() {
    super.initState();
    repo = RepositoriesForStudent(
      curd(),
      GetAndSetDataFromLocalDB(AppDatabaseStudents.instance),
    );
  }
  Future<List<dynamic>> getSchedule() async {
    return await repo.getSchedule(widget.studentId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('جدول الدراسة'),
        centerTitle: true,
      ),
      body: FutureBuilder(
        future: getSchedule(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('لا يوجد جدول'));
            }

            final List data = snapshot.data!;
            final Map<String, List<Map<String, dynamic>>> grouped = {};

            for (var item in data) {
              final day = item['day'];
              grouped.putIfAbsent(day, () => []);
              grouped[day]!.add(item);
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: grouped.entries.map((entry) {
                return DaySchedule(
                  day: entry.key,
                  courses: entry.value,
                );
              }).toList(),
            );
          }
      ),
    );
  }
}

class DaySchedule extends StatelessWidget {
  final String day;
  final List<dynamic> courses;

  const DaySchedule({
    super.key,
    required this.day,
    required this.courses,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          day,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...courses.map((c) {
          return CourseItem(
            courseName: c['course_name'],
            time:
            '${c['time_from'].substring(0, 5)} - ${c['time_to'].substring(0, 5)}',
            room: '—',
          );
        }).toList(),
        const SizedBox(height: 24),
      ],
    );
  }
}

class CourseItem extends StatelessWidget {
  final String courseName;
  final String time;
  final String room;

  const CourseItem({
    super.key,
    required this.courseName,
    required this.time,
    required this.room,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: const Icon(Icons.schedule, size: 32),
        title: Text(
          courseName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الوقت: $time'),
            Text('القاعة: $room'),
          ],
        ),
      ),
    );
  }
}