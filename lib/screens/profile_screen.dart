

import 'package:flutter/material.dart';
import 'package:student_dashboard/api_server/curd.dart';
import 'package:student_dashboard/database_local/database_local.dart';

class ProfileScreen extends StatefulWidget {
  final int userId;
  final String role;
  var year;
   ProfileScreen({
    super.key,
    required this.userId,
    required this.role,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final curd _curd = curd();
  AppDatabaseStudents appDatabaseStudents = AppDatabaseStudents.instance;
  Future<Map<String, dynamic>> getProfile() async {
    String url;
    Map<String, dynamic> data;

    if (widget.role == 'student') {
      url = "http://10.223.49.163/university_service_center/student/profile.php";
      data = {"student_id": widget.userId.toString()};
    } else {
      url = "http://10.223.49.163/university_service_center/teacher/Profile.php";
      data = {"teacher_id": widget.userId.toString()};
    }

    var res = await _curd.postRequest(url, data);

    if (res['status'] != true || res['data'] == null) {
      throw Exception(res['message'] ?? "Failed to load profile");
    }

    return Map<String, dynamic>.from(res['data']);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('البيانات الشخصية'),
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: getProfile(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('تعذر تحميل البيانات: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('لا توجد بيانات'));
          }

          var data = snapshot.data!;

          // الاسم والبريد والقسم/التخصص
          String fullName = data['full_name']?.toString() ?? '';
          String email = data['email']?.toString() ?? '';
          String department = data['department']?.toString() ?? data['specialization']?.toString() ?? '';

          // الرقم الجامعي للطالب أو معرف المعلم
          var rawNumber = widget.role == 'student' ? data['student_number'] : data['teacher_id'];
          String number;
          widget.year = widget.role ==  'student' ? data['level']: '';
          if (rawNumber is int || rawNumber is String) {
            number = rawNumber.toString();
          } else if (rawNumber is List || rawNumber is Set) {
            number = rawNumber.isNotEmpty ? rawNumber.first.toString() : '';
          } else {
            number = '';
          }

          String level = widget.role == 'student'
              ? data['level']?.toString() ?? ''
              : 'معلم';

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 50,
                  child: Icon(Icons.person, size: 60),
                ),
                const SizedBox(height: 16),
                Text(
                  fullName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text('${widget.role == 'student' ? 'طالب' : 'معلم'} - $department'),
                const SizedBox(height: 24),
                ProfileItem(
                    label: widget.role == 'student' ? 'الرقم الجامعي' : 'معرف المعلم',
                    value: number),
                ProfileItem(label: 'البريد الإلكتروني', value: email),
                if (widget.role == 'student')
                  ProfileItem(label: 'المستوى', value: level),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      appDatabaseStudents.clearAll();
                      appDatabaseStudents.close();
                      Navigator.pop(context);
                    },
                    child: const Text('تسجيل الخروج'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ProfileItem extends StatelessWidget {
  final String label;
  final String value;

  const ProfileItem({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Text(value),
        ],
      ),
    );
  }
}