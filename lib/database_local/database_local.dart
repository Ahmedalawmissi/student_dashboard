import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabaseStudents {
  // Singleton
  AppDatabaseStudents._internal();
  static final AppDatabaseStudents instance = AppDatabaseStudents._internal();
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  // إنشاء قاعدة البيانات
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'student_center.db');

    return await openDatabase(
      path,
      version: 8,
      onCreate: (Database db, int version) async {

        await db.execute('''
      CREATE TABLE courses (
        course_id INTEGER,
        student_id INTEGER,
        course_name TEXT,
        course_code TEXT,
        credit_hours INTEGER,
        teacher_name TEXT,
        PRIMARY KEY (course_id, student_id)
      )
      ''');
        await db.execute('''
  CREATE TABLE assignments (
    assignment_id INTEGER PRIMARY KEY,
    course_name TEXT,
    title TEXT,
    description TEXT,
    due_date TEXT,
    updated_at TEXT,
    submitted INTEGER DEFAULT 0  -- تأكد من وجود هذا السطر هنا
  )
''');

        await db.execute('''
        CREATE TABLE assignment_submissions (
  assignment_id INTEGER,
  student_id INTEGER,
  file_path TEXT,
  submitted_at TEXT,
  PRIMARY KEY (assignment_id, student_id)
);
        ''');
        await db.execute('''
      CREATE TABLE grades (
  id INTEGER,
  student_id INTEGER,
  course_name TEXT,
  grade INTEGER,
  PRIMARY KEY (id, student_id)
)
        ''');
        await db.execute('''
      CREATE TABLE schedule (
  id INTEGER,
  student_id INTEGER,
  day TEXT,
  time_from TEXT,
  time_to TEXT,
  course_name TEXT,
  PRIMARY KEY (id, student_id)
)
        ''');
        await db.execute('''
      CREATE TABLE profile (
  id INTEGER,
  full_name TEXT,
  email TEXT,
  student_number TEXT,
  department TEXT,
  level TEXT,
  PRIMARY KEY (id)
)
        ''');
      },
    );
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.delete('assignments');
    await db.delete('courses');
    await db.delete('schedule');
    await db.delete('grades');
    await db.delete('profile');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
