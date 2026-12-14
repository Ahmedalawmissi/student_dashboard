import 'package:flutter/material.dart';
import 'package:student_dashboard/api_server/curd.dart';

class SetGradeScreen extends StatefulWidget {
  final int teacherId;
  final int? studentId;
  final int? courseId;
  const SetGradeScreen({
    super.key,
    required this.teacherId,
    required this.studentId,
    required this.courseId,
  });

  @override
  State<SetGradeScreen> createState() => _SetGradeScreenState();
}

class _SetGradeScreenState extends State<SetGradeScreen> {
  final _formKey = GlobalKey<FormState>();
  final curd _curd = curd();


  TextEditingController gradeController = TextEditingController();

  bool isLoading = false;

  Future<void> submitGrade() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    final response = await _curd.postRequest(
      "http://10.223.49.163/university_service_center/teacher/set_student_grade.php",
      {
        "teacher_id": widget.teacherId.toString(),
        "student_id": widget.studentId.toString(),
        "course_id": widget.courseId.toString(),
        "grade": gradeController.text,
      },
    );

    setState(() => isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response['message'])),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("إدخال درجة طالب"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: 16),
              TextFormField(
                controller: gradeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "الدرجة",
                  hintText: "مثال: 85.5",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "أدخل الدرجة";
                  }
                  final g = double.tryParse(value);
                  if (g == null || g < 0 || g > 100) {
                    return "الدرجة يجب أن تكون بين 0 و 100";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : submitGrade,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    "حفظ الدرجة",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}