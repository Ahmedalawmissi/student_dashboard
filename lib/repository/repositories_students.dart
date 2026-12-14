import 'package:path/path.dart';
import 'package:http/http.dart';
import 'package:sqflite/sqflite.dart';
import 'package:student_dashboard/database_local/database_local.dart';
import 'package:student_dashboard/api_server/curd.dart';
import 'package:student_dashboard/database_local/locals/Get_And_Set_LocalData_To_Students.dart';
class RepositoriesForStudent {
  final curd api;
  final GetAndSetDataFromLocalDB local;

  RepositoriesForStudent(this.api, this.local);

// Get Assignments
  Future<List<Map<String, dynamic>>> getAssignments(int studentId) async {
    try {
      // حاول من السيرفر
      var res = await api.postRequest(
        "http://10.223.49.163/university_service_center/student/assignments.php",
        {"student_id": studentId.toString()},
      ).timeout(Duration(seconds: 5));
      if (res['status'] == true) {
        // خزّن محلياً
        await local.insertOrUpdateAssignment(res['data']);
      }
    } catch (_) {
      // لا شيء، بنرجع للـ local

    }
    // دائماً نرجع من SQLite
    return await local.getAssignments(studentId);
  }

  Future<void> updateAssignmentStatusLocal(int assignmentId) async {
    final db = await local.database.database; // الوصول لقاعدة بيانات SQLite
    await db.update(
      'assignments',
      {'submitted': 1}, // تحويل الحالة إلى "تم التسليم"
      where: 'assignment_id = ?',
      whereArgs: [assignmentId],
    );
  }


  // Get Courses
  Future<List<Map<String, dynamic>>> getCourses(int studentId) async {
    try {
      var res = await api.postRequest(
        "http://10.223.49.163/university_service_center/student/courses.php",
        {"student_id": studentId.toString()},
      ).timeout(Duration(seconds: 5));

      if (res['status'] == true) {
        await local.insertOrReplaceCourses(res['data'], studentId);
      }
    } catch (_) {
      // Offline → تجاهل
    }

    return await local.getCourses(studentId);
  }


  //#################################################################
  // Get And Set Schedule
  Future<List<Map<String,dynamic>>> getSchedule(int studentId) async {
    try {
      var res = await api.postRequest(
        "http://10.223.49.163/university_service_center/student/schedule.php",
        {"student_id": studentId.toString()},
      ).timeout(Duration(seconds: 5));
      if(res['status'] == true){
        await local.insertOrReplaceSchedule(res['data'], studentId);
      }
    }catch(_){

    }
    return await local.getSchedule(studentId);
  }

  Future<List<Map<String,dynamic>>> getGrades(int studentId) async {
    try{
      var res = await api.postRequest(
      "http://10.223.49.163/university_service_center/student/grades.php",
      {"student_id":studentId.toString()},
      ).timeout(Duration(seconds: 5));
      if(res['status'] == true){
        await local.insertOrReplaceGrades(res['data'], studentId);
      }
    }catch (_){

    }
    return await local.getGrades(studentId);
  }


  Future<List<Map<String, dynamic>>> getProfile(int studentId) async {
    try {
      var res = await api.postRequest(
        "http://10.223.49.163/university_service_center/student/profile.php",
        {"student_id": studentId.toString()},
      ).timeout(Duration(seconds: 5));

      if (res['status'] == true) {
        await local.insertOrReplaceProfile(res['data'], studentId);
      }
    } catch (_) {
      // Offline → تجاهل
    }

    return await local.getProfile(studentId);
  }
}
