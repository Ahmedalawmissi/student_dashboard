import 'package:flutter/material.dart';
import '../../widgets/menu_card.dart';
import 'package:student_dashboard/screens/profile_screen.dart';
class TeacherHomeScreen extends StatelessWidget {
  final int teacherId;
  final String role = 'teacher';
  const TeacherHomeScreen({super.key, required this.teacherId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("واجهة المعلم"),
        backgroundColor: Colors.orange,
        leading: const CircleAvatar(
          backgroundColor: Colors.green,
          child: Icon(Icons.person, color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            MenuCard(
              title: 'المواد التي أدرسها',
              icon: Icons.menu_book,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  'TeacherCoursesScreen',
                  arguments: teacherId,
                );
                },
            ),
            MenuCard(
              title: 'الواجبات',
              icon: Icons.assignment,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  'TeacherAssignmentsScreen',
                  arguments: teacherId,
                );
              },
            ),
            MenuCard(
              title: 'الإعلانات',
              icon: Icons.campaign,
              onTap: () {
                Navigator.pushNamed(context, 'AnnouncementsScreen');
              },
            ),
            MenuCard(
              title: 'الدرجات',
              icon: Icons.exposure_plus_1,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  'TeacherGradesScreen',
                  arguments: teacherId,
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
                      userId: teacherId,
                      role: role,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}