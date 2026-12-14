import 'package:flutter/material.dart';
import 'package:student_dashboard/api_server/curd.dart';
import 'package:student_dashboard/repository/repositories_students.dart';
import 'package:student_dashboard/database_local/database_local.dart';
import 'package:student_dashboard/database_local/locals/Get_And_Set_LocalData_To_Students.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

enum AssignmentStatus { upcoming, submitted, late }

class AssignmentsScreen extends StatefulWidget {
  final int studentId;
  const AssignmentsScreen({super.key, required this.studentId});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  late RepositoriesForStudent repo;
  late Future<List<dynamic>> _assignmentsFuture;

  @override
  void initState() {
    super.initState();
    repo = RepositoriesForStudent(
      curd(),
      GetAndSetDataFromLocalDB(AppDatabaseStudents.instance),
    );
    _assignmentsFuture = repo.getAssignments(widget.studentId);
  }

  // تحديد الحالة بناءً على البيانات المخزنة والتاريخ
  AssignmentStatus _statusFromAssignment(Map a) {
    // إذا كانت القيمة 1 (قادمة من SQLite سواء بعد المزامنة أو التحديث اليدوي)
    if (a['submitted'] == 1 || a['submitted'] == "1") {
      return AssignmentStatus.submitted;
    }

    final due = DateTime.parse(a['due_date']);
    return due.isAfter(DateTime.now())
        ? AssignmentStatus.upcoming
        : AssignmentStatus.late;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الواجبات الدراسية'), centerTitle: true),
      body: FutureBuilder<List<dynamic>>(
        future: _assignmentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('لا توجد واجبات حالياً'));
          }

          return RefreshIndicator(
            onRefresh: () async => setState(() {
              _assignmentsFuture = repo.getAssignments(widget.studentId);
            }),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final a = snapshot.data![index];
                return AssignmentCard(
                  assignmentId: a['assignment_id'],
                  title: a['title'],
                  courseName: a['course_name'] ?? "عام",
                  dueDate: a['due_date'],
                  status: _statusFromAssignment(a),
                  studentId: widget.studentId,
                  onUploaded: () => setState(() {
                    _assignmentsFuture = repo.getAssignments(widget.studentId);
                  }),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// =======================================================

class AssignmentCard extends StatefulWidget {
  final int assignmentId;
  final String title;
  final String courseName;
  final String dueDate;
  final AssignmentStatus status;
  final int studentId;
  final VoidCallback onUploaded;

  AssignmentCard({
    super.key,
    required this.assignmentId,
    required this.title,
    required this.courseName,
    required this.dueDate,
    required this.status,
    required this.studentId,
    required this.onUploaded,
  });

  @override
  State<AssignmentCard> createState() => _AssignmentCard();
}

class _AssignmentCard extends State<AssignmentCard> {
  Color _statusColor() {
    switch (widget.status) {
      case AssignmentStatus.upcoming:
        return Colors.blue;
      case AssignmentStatus.submitted:
        return Colors.green;
      case AssignmentStatus.late:
        return Colors.red;
    }
  }

  String _statusText() {
    switch (widget.status) {
      case AssignmentStatus.upcoming:
        return 'قادم';
      case AssignmentStatus.submitted:
        return 'تم التسليم';
      case AssignmentStatus.late:
        return 'متأخر';
    }
  }

  RepositoriesForStudent repo = RepositoriesForStudent(
    curd(),
    GetAndSetDataFromLocalDB(AppDatabaseStudents.instance),
  );

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.book, size: 18),
                const SizedBox(width: 6),
                Text(widget.courseName),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 18),
                const SizedBox(width: 6),
                Text('موعد التسليم: ' + widget.dueDate.toString()),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(
                    _statusText(),
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: _statusColor(),
                ),

                // زر الرفع فقط لو الحالة "قادم"
                if (widget.status == AssignmentStatus.upcoming)
                  ElevatedButton(
                    style: const ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(Colors.red),
                    ),
                    // داخل الـ ElevatedButton في AssignmentCard
                    // داخل زر الرفع في AssignmentCard
                    onPressed: () async {
                      try {
                        // 1. إظهار رسالة جاري الرفع
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('جاري بدء عملية الرفع...'),
                            duration: Duration(seconds: 1),
                          ),
                        );

                        final success = await _uploadAssignmentFile(
                          assignmentId: widget.assignmentId,
                          studentId: widget.studentId,
                        );

                        print("النتيجة القادمة من دالة الرفع: $success");

                        if (success) {
                          // تحديث قاعدة البيانات المحلية
                          await repo.updateAssignmentStatusLocal(
                            widget.assignmentId,
                          );

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('✅ تم تسليم الواجب بنجاح'),
                              ),
                            );
                            widget.onUploaded();
                          }
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  '❌ فشل الرفع: تأكد من السيرفر أو الملف',
                                ),
                              ),
                            );
                          }
                        }
                      } catch (e) {
                        print("خطأ غير متوقع: $e");
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('⚠️ حدث خطأ: $e')),
                          );
                        }
                      }
                    },
                    child: const Text(
                      "upload file",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                if (widget.status == AssignmentStatus.submitted) Text('grade'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= Upload =================

  Future<bool> _uploadAssignmentFile({
    required int assignmentId,
    required int studentId,
  }) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles();
      if (result == null) return false;

      File file = File(result.files.single.path!);

      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          "http://10.223.49.163/university_service_center/student/upload_assignment.php",
        ),
      );

      request.fields['assignment_id'] = assignmentId.toString();
      request.fields['student_id'] = studentId.toString();

      request.files.add(await http.MultipartFile.fromPath('file', file.path));

      print("جاري الرفع..."); // للتأكد من وصول الكود هنا
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print("كود الاستجابة: ${response.statusCode}");
      print(
        "رد السيرفر: ${response.body}",
      ); // هذا سيطبع لك الخطأ الحقيقي من PHP

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData['status'] == true;
      } else {
        return false;
      }
    } catch (e) {
      print("حدث خطأ أثناء الرفع: $e");
      return false;
    }
  }
}