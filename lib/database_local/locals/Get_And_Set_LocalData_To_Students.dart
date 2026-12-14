import 'package:student_dashboard/database_local/database_local.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class GetAndSetDataFromLocalDB {
  final AppDatabaseStudents database;
  GetAndSetDataFromLocalDB(this.database);

  //###########################################################################################
// Set And Get Assignments
  // داخل كود الـ Repository أو Local Data
  Future<void> insertOrUpdateAssignment(List data) async {
    final db = await database.database;
    final batch = db.batch();

    for (var a in data) {
      batch.insert(
        'assignments',
        {
          'assignment_id': int.parse(a['id'].toString()),
          'title': a['title'],
          'course_name': a['course_name'] ?? 'مادة غير معروفة', // تأكد من وجوده في PHP
          'due_date': a['due_date'] ?? 'لم يحدد',
          'updated_at': a['updated_at'],
          'submitted': int.parse(a['submitted'].toString()), // تخزين الحالة من السيرفر
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

// دالة جلب البيانات المحدثة
  Future<List<Map<String, dynamic>>> getAssignments(int studentId) async {
    final db = await database.database;
    return await db.query('assignments', orderBy: 'due_date ASC');
  }






  //########################################################################



  // Set And Get Courses
  Future<List<Map<String, dynamic>>> getCourses(int studentId) async {

    final db = await database.database;
    return await db.query(
      'courses',
      where: 'student_id = ?',
      whereArgs: [studentId],
    );
  }
  Future<void> insertOrReplaceCourses(List data, int studentId) async {
    final db = await database.database;
    final batch = db.batch();
    for (var c in data) {
      batch.insert(
        'courses',
        {
          'course_id':int.parse(c['id']), // مهم جداً
          'student_id': studentId,
          'course_name': c['course_name'],
          'course_code': c['course_code'],
          'credit_hours': c['credit_hours'],
          'teacher_name': c['teacher_name'],
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }


  Future<List<Map<String, dynamic>>> getSchedule(int studentId) async {

    final db = await database.database;
    return await db.query(
      'schedule',
      where: 'student_id = ?',
      whereArgs: [studentId],
    );
  }
  Future<void> insertOrReplaceSchedule(List data, int studentId) async {
    final db = await database.database;
    final batch = db.batch();
    int i =0;
    for (var c in data) {
      batch.insert(
        'schedule',
        {
          'id': ++i,
          'student_id': studentId,
          'day': c['day'],
          'time_from': c['time_from'],
          'time_to': c['time_to'],
          'course_name': c['course_name'],
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getGrades(int studentId) async {

    final db = await database.database;
    return await db.query(
      'grades',
      where: 'student_id = ?',
      whereArgs: [studentId],
    );
  }
  Future<void> insertOrReplaceGrades(List data, int studentId) async {
    final db = await database.database;
    final batch = db.batch();
    int i =0;
    for (var c in data) {

      batch.insert(
        'grades',
        {
          'id': ++i, // مهم جداً
          'course_name': c['course_name'],
          'student_id': studentId,
          'grade':c['grade'].toString(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }




  Future<List<Map<String, dynamic>>> getProfile(int studentId) async {

    final db = await database.database;
    return await db.query(
      'profile',
      where: 'student_id = ?',
      whereArgs: [studentId],
    );
  }
  Future<void> insertOrReplaceProfile(List data, int studentId) async {
    final db = await database.database;
    final batch = db.batch();
    int i =0;
    for (var c in data) {
      batch.insert(
        'profile',
        {
          'id': ++i, // مهم جداً
          'full_name': c['full_name'],
          'email': c['email'],
          'student_number': c['student_number'],
          'department': c['department'],
          'level': c['level'],
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }
}
