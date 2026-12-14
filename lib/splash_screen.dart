import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_dashboard/screens/login_screen.dart';
import 'package:student_dashboard/screens/student/student_home_screen.dart';
import 'package:student_dashboard/screens/teacher/teacher_home_screen.dart';
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  Future<Map<String, String>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    final userId = prefs.getString('userId');
    final role = prefs.getString('role');

    if (isLoggedIn  &&
        userId != null &&
        userId.isNotEmpty &&
        role != null &&
        role.isNotEmpty) {
      return {
        'userId': userId,
        'role': role,
      };
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, String>?>(
      future: getUserData(),
      builder: (context, snapshot) {

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData || snapshot.data == null) {
          return const Login();
        }

        final data = snapshot.data!;
        final role = data['role'];
        final userId = int.tryParse(data['userId'] ?? '');

        if (userId == null) {
          return const Login();
        }

        if (role == 'student') {
          return StudentHomeScreen(studentId: userId);
        } else if (role == 'teacher') {
          return TeacherHomeScreen(teacherId: userId);
        } else {
          return const Login();
        }
      },
    );
  }
}