import 'package:flutter/material.dart';
import 'package:student_dashboard/screens/profile_screen.dart';
import '../../widgets/menu_card.dart';

class StudentHomeScreen extends StatelessWidget {
  final int studentId;
  final String role = 'student';
  const StudentHomeScreen({super.key, required this.studentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.yellow,
        title: const Text("student"),
        leading: const CircleAvatar(backgroundColor: Colors.green),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            MenuCard(
              title: 'الإعلانات',
              icon: Icons.campaign,
              onTap: () {
                Navigator.pushNamed(context, 'AnnouncementsScreen');
              },
            ),
            MenuCard(
              title: 'المواد',
              icon: Icons.menu_book,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  'CoursesScreen',
                  arguments: studentId,
                );
              },
            ),
            MenuCard(
              title: 'الواجبات',
              icon: Icons.assignment,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  'AssignmentsScreen',
                  arguments: studentId,
                );
              },
            ),
            MenuCard(
              title: 'الجدول',
              icon: Icons.schedule,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  'ScheduleScreen',
                  arguments: studentId,
                );
              },
            ),
            MenuCard(
              title: 'التواصل',
              icon: Icons.contact_phone,
              onTap: () {
                Navigator.pushNamed(context, 'ContactScreen');
              },
            ),
            MenuCard(
              title: 'البيانات الشخصية',
              icon: Icons.person,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfileScreen(
                      userId: studentId,
                      role: role,
                    ),
                  ),
                );
              },
            ),
            MenuCard(
              title: 'الدرجات',
              icon: Icons.exposure_plus_1,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  'GradesScreen',
                  arguments: studentId,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}