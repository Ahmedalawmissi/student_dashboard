
import 'package:flutter/material.dart';
import 'package:student_dashboard/api_server/curd.dart';
import 'package:student_dashboard/screens/teacher/add_assignments.dart';
import 'package:student_dashboard/screens/teacher/teacher_assignment_students.dart';

class TeacherAssignmentsScreen extends StatefulWidget {
  final int teacherId;

  const TeacherAssignmentsScreen({
    super.key,
    required this.teacherId,
  });

  @override
  State<TeacherAssignmentsScreen> createState() =>
      _TeacherAssignmentsScreenState();
}

class _TeacherAssignmentsScreenState extends State<TeacherAssignmentsScreen> {
  final curd _curd = curd();

  // ================= جلب الواجبات =================
  Future<List<dynamic>> getAssignments() async {
    var res = await _curd.postRequest(
      "http://10.223.49.163/university_service_center/teacher/get_assignments.php",
      {
        "teacher_id": widget.teacherId.toString(),
      },
    ).timeout(Duration(seconds: 5));

    if (res['status'] == true) {
      return res['data'];
    } else {
      throw Exception("فشل تحميل الواجبات");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("الواجبات"),
        centerTitle: true,
      ),

      // ===== زر إضافة واجب =====
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddAssignmentScreen(
                teacherId: widget.teacherId,
              ),
            ),
          );
          setState(() {}); // تحديث القائمة بعد الرجوع
        },
      ),

      body: FutureBuilder<List<dynamic>>(
        future: getAssignments(),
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
                        builder: (_) => TeacherAssignmentStudentsScreen(
                          assignmentId: int.parse(item['id']),
                          courseId: int.parse(item['course_id']),
                        ),
                      ),
                    );
                  },
                  leading: const Icon(Icons.assignment),
                  title: Text(item['title']),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("المادة: ${item['course_name']}"),
                      Text("تاريخ التسليم: ${item['due_date']}"),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
