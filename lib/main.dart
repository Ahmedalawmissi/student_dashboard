import 'package:flutter/material.dart';
import 'package:student_dashboard/screens/teacher/courses_of_teacher.dart';
import 'package:student_dashboard/screens/teacher/list_of_students.dart';
import 'package:student_dashboard/screens/teacher/teacher_grades_screen.dart';
import 'package:student_dashboard/screens/teacher/teacher_home_screen.dart';
import 'package:student_dashboard/screens/teacher/assignments_manage.dart';
import 'package:student_dashboard/screens/contact_screen.dart';
import 'package:student_dashboard/screens/login_screen.dart';
import 'screens/student/student_home_screen.dart';
import 'screens/announcements_screen.dart';
import 'screens/student/courses_screen.dart';
import 'screens/student/assignments_screen.dart';
import 'screens/student/schedule_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/student/grades_screen.dart';
import 'splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'University App',
      theme: ThemeData(primarySwatch: Colors.blue, fontFamily: 'Cairo'),
      home: SplashScreen(),

      routes: {
        'StudentHomeScreen': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as int;
          return StudentHomeScreen(studentId: id);
        },
        'TeacherHomeScreen': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as int;
          return TeacherHomeScreen(teacherId: id);
        },
        'AnnouncementsScreen': (context) => const AnnouncementsScreen(),
        'ContactScreen': (context) => const ContactScreen(),
        'CoursesScreen': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as int;
          return CoursesScreen(studentId: id);
        },
        'AssignmentsScreen': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as int;
          return AssignmentsScreen(studentId: id);
        },
        'ScheduleScreen': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as int;
          return ScheduleScreen(studentId: id);
        },
        'GradesScreen': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as int;
          return GradesScreen(studentId: id);
        },
        'TeacherAssignmentsScreen': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as int;
          return TeacherAssignmentsScreen(teacherId: id);
        },
        'TeacherCoursesScreen': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as int;
          return TeacherCoursesScreen(teacherId: id);
        },
        'TeacherGradesScreen': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as int;
          return TeacherGradesScreen(teacherId: id);
        },
        'ListStudentsScreen': (context) {
          final id = ModalRoute.of(context)!.settings.arguments as int;
          final course_id = ModalRoute.of(context)!.settings.arguments as int;
          return ListStudentsScreen(teacherId: id, course_id: course_id);
        },
      },
    );
  }
}
