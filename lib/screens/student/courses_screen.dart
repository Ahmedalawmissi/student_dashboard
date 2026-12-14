import 'package:flutter/material.dart';
import 'package:student_dashboard/api_server/curd.dart';
import 'package:student_dashboard/database_local/locals/Get_And_Set_LocalData_To_Students.dart';
import 'package:student_dashboard/database_local/database_local.dart';
import 'package:student_dashboard/repository/repositories_students.dart';

class CoursesScreen extends StatefulWidget {
  final int studentId;
  const CoursesScreen({super.key, required this.studentId});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  late RepositoriesForStudent repo;

  @override
  void initState() {
    super.initState();
    repo = RepositoriesForStudent(
      curd(),
      GetAndSetDataFromLocalDB(AppDatabaseStudents.instance),
    );
  }
  Future<List<dynamic>> getCourses() async {
    return await repo.getCourses(widget.studentId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المواد الدراسية'),
        centerTitle: true,
      ),
      body: FutureBuilder(
        future: getCourses(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('لا توجد مواد مسجلة'));
          }
          var data = snapshot.data as List;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: data.map((c) {
              return CourseCard(
                courseName: c['course_name'],
                courseCode: c['course_code'],
                creditHours: int.parse(c['credit_hours'].toString()),
                teacherName: c['teacher_name'] ?? '—',
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class CourseCard extends StatelessWidget {
  final String courseName;
  final String courseCode;
  final int creditHours;
  final String teacherName;

  const CourseCard({
    super.key,
    required this.courseName,
    required this.courseCode,
    required this.creditHours,
    required this.teacherName,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    courseName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          color: Colors.black12,
                          blurRadius: 1,
                          offset: Offset(2, 6),
                        )
                      ],
                    ),
                  ),
                ),
                const Icon(Icons.note),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.code, size: 18),
                const SizedBox(width: 6),
                Text('كود المادة: $courseCode'),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.timer, size: 18),
                const SizedBox(width: 6),
                Text('عدد الساعات: $creditHours'),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.person, size: 18),
                const SizedBox(width: 6),
                Text('الأستاذ: $teacherName'),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () {},
                child: const Text('عرض التفاصيل'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}