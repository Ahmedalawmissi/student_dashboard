import 'package:flutter/material.dart';
import 'package:student_dashboard/api_server/curd.dart';
import 'package:student_dashboard/repository/repositories_students.dart';
import 'package:student_dashboard/database_local/locals/Get_And_Set_LocalData_To_Students.dart';
import 'package:student_dashboard/database_local/database_local.dart';

class GradesScreen extends StatefulWidget {
  final int studentId;
  const GradesScreen({super.key, required this.studentId});

  @override
  State<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends State<GradesScreen> {

  late RepositoriesForStudent repo;

  @override
  void initState() {
    super.initState();
    repo = RepositoriesForStudent(
      curd(),
      GetAndSetDataFromLocalDB(AppDatabaseStudents.instance),
    );
  }

  // ✅ التصحيح هنا
  Future<List<dynamic>> getGrades() async {
    return await repo.getGrades(widget.studentId);
  }

  String _letterGrade(double grade) {
    if (grade >= 90) return 'A';
    if (grade >= 85) return 'B+';
    if (grade >= 80) return 'B';
    if (grade >= 75) return 'C+';
    if (grade >= 70) return 'C';
    if (grade >= 50) return 'D';
    if(grade < 50)  return 'F';
    return '';

  }

  Color _gradeColor(double grade) {
    if (grade >= 90) return Colors.green;
    if (grade >= 80) return Colors.blue;
    if (grade >= 70) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الدرجات'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: getGrades(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('لا توجد درجات متاحة'));
          }

          final data = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: data.map((g) {



              return GradeCard(
                courseName: g['course_name'],
                grade:g['grade'] > 0 ? g['grade'].toString() : 'لم تقيم بعد',
                letter: g['grade'] > 0 ? _letterGrade(g['grade'].toDouble()) : 'x',
                color: g['grade'] > 0 ? _gradeColor(g['grade'].toDouble()) : Colors.yellow,
              );
            }).toList(),
          );
        },
      ),
    );
  }
}


class GradeCard extends StatelessWidget {
  final String courseName;
  final String grade;
  final String letter;
  final Color color;

  const GradeCard({
    super.key,
    required this.courseName,
    required this.grade,
    required this.letter,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: const Icon(Icons.school, size: 32),
        title: Text(
          courseName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle:Text('الدرجة: $grade') ,
        trailing: CircleAvatar(
          backgroundColor: color,
          child: Text(
            letter,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }
}

