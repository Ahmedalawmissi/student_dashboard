import 'package:flutter/material.dart';
import 'package:student_dashboard/api_server/curd.dart';

enum AnnouncementTarget { all, students, teachers }

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final curd _curd = curd();

  Future<List<dynamic>> getAnnouncements() async {
    var res = await _curd.postRequest(
      "http://10.223.49.163/university_service_center/student/announcements.php",
      {},
    );
    return res['data'];
  }

  AnnouncementTarget _mapTarget(String t) {
    if (t == 'students') return AnnouncementTarget.students;
    if (t == 'teachers') return AnnouncementTarget.teachers;
    return AnnouncementTarget.all;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعلانات'),
        centerTitle: true,
      ),
      body: FutureBuilder(
        future: getAnnouncements(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('لا توجد إعلانات'));
          }
          var data = snapshot.data as List;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: data.map((a) {
              return AnnouncementCard(
                title: a['title'],
                content: a['content'],
                date: a['created_at'],
                target: _mapTarget(a['target']),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class AnnouncementCard extends StatelessWidget {
  final String title;
  final String content;
  final String date;
  final AnnouncementTarget target;

  const AnnouncementCard({
    super.key,
    required this.title,
    required this.content,
    required this.date,
    required this.target,
  });

  Color _targetColor() {
    switch (target) {
      case AnnouncementTarget.students:
        return Colors.blue;
      case AnnouncementTarget.teachers:
        return Colors.deepPurple;
      default:
        return Colors.blueGrey;
    }
  }

  String _targetText() {
    switch (target) {
      case AnnouncementTarget.students:
        return 'طلاب';
      case AnnouncementTarget.teachers:
        return 'أساتذة';
      default:
        return 'عام';
    }
  }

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
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Chip(
                  backgroundColor: _targetColor(),
                  label: Text(
                    _targetText(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(content),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16),
                const SizedBox(width: 6),
                Text(date),
              ],
            ),
          ],
        ),
      ),
    );
  }
}