import 'package:flutter/material.dart';
import 'package:student_dashboard/api_server/curd.dart';
import 'package:intl/intl.dart';

class AddAssignmentScreen extends StatefulWidget {
  final int teacherId;
  const AddAssignmentScreen({
    super.key,
    required this.teacherId,
  });

  @override
  State<AddAssignmentScreen> createState() => _AddAssignmentScreenState();
}

class _AddAssignmentScreenState extends State<AddAssignmentScreen> {
  final curd _curd = curd();

  int? selectedSubjectId;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController  = TextEditingController();

  DateTime? dueDate;

  // ================= جلب مواد المعلم =================
  Future<List<dynamic>> getMySubjects() async {
    var res = await _curd.postRequest(
      "http://10.223.49.163/university_service_center/teacher/get_mysubjects.php",
      {
        "teacher_id": widget.teacherId.toString(),
      },
    );

    if (res['status'] == true) {
     return res['data'];
    } else {
      throw Exception("فشل تحميل المواد");
    }
  }

  // ================= اختيار التاريخ =================
  Future<void> pickDueDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      initialDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        dueDate = picked;
      });
    }
  }

  // ================= إضافة الواجب =================
  Future<void> addAssignment() async {
    if (selectedSubjectId == null ||
        titleController.text.isEmpty ||
        dueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("يرجى تعبئة جميع الحقول")),
      );
      return;
    }

    var res = await _curd.postRequest(
      "http://10.223.49.163/university_service_center/teacher/add_assignment.php",
      {
        "teacher_id": widget.teacherId.toString(),
        "course_id": selectedSubjectId.toString(),
        "title": titleController.text,
        "description": descController.text,
        "due_date": DateFormat('yyyy-MM-dd').format(dueDate!),
      },
    );

    if (res['status'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ تم إضافة الواجب بنجاح")),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message'] ?? "حدث خطأ")),
      );
    }
  }

  // ================= الواجهة =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("إضافة واجب"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [

            // ======= اختيار المادة =======
        FutureBuilder<List<dynamic>>(
        future: getMySubjects(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Text('لا توجد مواد');
          }

          // استخدم DropdownButtonFormField بدلاً من ListView
          return DropdownButtonFormField<int>(
            decoration: const InputDecoration(
              labelText: "اختر المادة",
              border: OutlineInputBorder(),
            ),
            value: selectedSubjectId,
            items: snapshot.data!.map((item) {
              final int id = int.parse(item['id'].toString());
              final String name = item['course_name'].toString();
              return DropdownMenuItem<int>(
                value: id,
                child: Text(name),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                selectedSubjectId = val;
              });
            },
          );
        },
      ),



            const SizedBox(height: 16),

            // ======= عنوان الواجب =======
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "عنوان الواجب",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // ======= وصف الواجب =======
            TextField(
              controller: descController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "وصف الواجب",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // ======= تاريخ التسليم =======
            InkWell(
              onTap: pickDueDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: "تاريخ التسليم",
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  dueDate == null
                      ? "اختر التاريخ"
                      : DateFormat('yyyy-MM-dd').format(dueDate!),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ======= زر الإضافة =======
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: addAssignment,
                child: const Text("إضافة الواجب"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}