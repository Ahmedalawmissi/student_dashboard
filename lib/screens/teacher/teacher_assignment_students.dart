import 'package:flutter/material.dart';
import 'package:student_dashboard/api_server/curd.dart';
import 'package:url_launcher/url_launcher.dart';

class TeacherAssignmentStudentsScreen extends StatefulWidget {
  final int assignmentId;
  final int courseId;

  const TeacherAssignmentStudentsScreen({
    super.key,
    required this.assignmentId,
    required this.courseId,
  });

  @override
  State<TeacherAssignmentStudentsScreen> createState() =>
      _TeacherAssignmentStudentsScreenState();
}

class _TeacherAssignmentStudentsScreenState
    extends State<TeacherAssignmentStudentsScreen> {

  final curd _curd = curd();

  // ================= جلب الطلاب =================
  Future<List<dynamic>> getStudents() async {
    var res = await _curd.postRequest(
      "http://10.223.49.163/university_service_center/teacher/get_assignment_students.php",
      {
        "assignment_id": widget.assignmentId.toString(),
        "course_id": widget.courseId.toString(),
      },
    );

    if (res['status'] == true) {
      return res['data'];
    } else {
      return [];
    }
  }

  // ================= حفظ الدرجة =================
  Future<void> saveGrade({
    required String studentId,
    required String grade,
  }) async {
    await _curd.postRequest(
      "http://10.223.49.163/university_service_center/teacher/set_assignment_grade.php",
      {
        "assignment_id": widget.assignmentId.toString(),
        "student_id": studentId.toString(),
        "grade": grade.toString(),
      },
    );
  }

  // ================= فتح ملف الواجب =================
  Future<void> openFile(String filePath) async {
    final Uri url = Uri.parse(
      "http://10.223.49.163/university_service_center/uploads/assignments/$filePath",
    );

    if (!await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("لا يمكن فتح الملف")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("طلاب الواجب"),
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: getStudents(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("لا يوجد طلاب"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              var student = snapshot.data![index];

              bool submitted = student['submitted_at'] != null;

              TextEditingController gradeController =
              TextEditingController(
                text: student['grade']?.toString() ?? '',
              );

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ===== اسم الطالب =====
                      Text(
                        student['full_name'],
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // ===== حالة التسليم =====
                      Row(
                        children: [
                          Icon(
                            submitted
                                ? Icons.check_circle
                                : Icons.cancel,
                            color:
                            submitted ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            submitted
                                ? "تم التسليم"
                                : "لم يتم التسليم",
                            style: TextStyle(
                              color: submitted
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ],
                      ),

                      // ===== الدرجة + تحميل الملف =====
                      if (submitted) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [

                            // ===== إدخال الدرجة =====
                            SizedBox(
                              width: 80,
                              child: TextField(
                                controller: gradeController,
                                keyboardType:
                                TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: "الدرجة",
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),

                            const SizedBox(width: 8),

                            // ===== زر تحميل الملف =====
                            if (student['file_path'] != null)

                              IconButton(
                                icon: const Icon(Icons.download),
                                tooltip: "تحميل ملف الواجب",
                                onPressed: () {
                                  print(student['file_path']);
                                  openFile(
                                     student['file_path'],
                                  );
                                },
                              ),

                            const Spacer(),

                            // ===== زر حفظ =====
                            ElevatedButton(
                              onPressed: () async {
                                await saveGrade(
                                  studentId:
                                  student['student_id'],
                                  grade:
                                  gradeController.text,
                                );

                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content:
                                    Text("تم حفظ الدرجة"),
                                  ),
                                );
                              },
                              child: const Text("حفظ"),
                            ),
                          ],
                        ),
                      ],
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