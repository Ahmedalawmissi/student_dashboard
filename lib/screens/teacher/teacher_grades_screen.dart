import 'package:flutter/material.dart';
import 'package:student_dashboard/api_server/curd.dart';
import 'package:student_dashboard/screens/teacher/list_of_students.dart';
class TeacherGradesScreen extends StatefulWidget {
  final int teacherId ;
  const TeacherGradesScreen({super.key,required this.teacherId});
  @override
  State<TeacherGradesScreen> createState() => _TeacherGradesScreenState();
}

class _TeacherGradesScreenState extends State<TeacherGradesScreen> {
  @override
  curd _curd = curd() ;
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: FutureBuilder(
        future: getMySubjects(),
        builder:  (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Text('لا توجد مواد');
          }
          var data = snapshot.data as List;
          // استخدم DropdownButtonFormField بدلاً من ListView
          return ListView(
              padding: const EdgeInsets.all(32),

              children: data.map((c) {
                return Card(

                  color: Colors.white,
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    leading: Icon(Icons.book),
                    title: Text(c['course_name']),
                    subtitle: Text(c['year']),
                    trailing: Text(c['course_code']),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ListStudentsScreen(
                             teacherId:widget.teacherId,
                              course_id: int.parse(c['id']),
                            ),
                          ),
                        );                  },
                  ),
                ); },
              ).toList());
        },
      ),
    );

  }
}