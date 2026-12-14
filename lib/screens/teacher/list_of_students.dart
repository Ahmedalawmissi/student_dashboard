
import 'package:flutter/material.dart';
import 'package:student_dashboard/api_server/curd.dart';
import 'package:student_dashboard/screens/teacher/add_assignments.dart';
import 'package:student_dashboard/screens/teacher/set_grade_screen.dart';
import 'package:student_dashboard/screens/teacher/teacher_assignment_students.dart';
class ListStudentsScreen extends StatefulWidget {
  final int teacherId;
  final int course_id;
  const ListStudentsScreen({
    super.key,
    required this.teacherId,
    required this.course_id,
  });

  @override
  State<ListStudentsScreen> createState() =>
      _ListStudentsScreenState();
}

class _ListStudentsScreenState extends State<ListStudentsScreen> {
  final curd _curd = curd();

  // ================= جلب الواجبات =================
  Future<List<dynamic>> getStudents() async {
    var res = await _curd.postRequest(
      "http://10.223.49.163/university_service_center/teacher/get_student.php",
      {
        "teacher_id": widget.teacherId.toString(),
        "course_id": widget.course_id.toString(),
      },
    ).timeout(Duration(seconds: 5));

    if (res['status'] == true) {
      print("=================================");
      return res['data'];
    } else {

      throw Exception("فشل تحميل الواجبات");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("students"),
        centerTitle: true,
      ),


      body: FutureBuilder<List<dynamic>>(
        future: getStudents(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text("حدث خطأ أثناء التحميل"));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("لا توجد واجبات"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              var item = snapshot.data![index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SetGradeScreen(
                          teacherId: widget.teacherId,
                          studentId: int.parse(item['student_id']),
                          courseId:  widget.course_id,
                        ),
                      ),
                    );                  },
                  leading: const Icon(Icons.person),
                  title: Text(item['student_name']),
                  subtitle: Text(item['student_number']),
                  trailing: Text(item['student_id']),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
