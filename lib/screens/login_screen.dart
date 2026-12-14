import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:student_dashboard/api_server/curd.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_dashboard/main.dart';
class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  String message = "";
  String email = "";
  String password = "";
  final GlobalKey<FormState> formKey = GlobalKey();
  final curd _cur = curd();
  bool isLoading = false;
  Future<void> saveLoginData({
    required String userId,
    required String role,

  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userId', userId);
    await prefs.setString('role', role);
  }
  Future<void> logIn() async {
    if (!formKey.currentState!.validate()) return;
    setState(() {
      isLoading = true;
      message = "";
    });
    try {
      var res = await _cur.postRequest(
        "http://localhost/university_service_center/auth/login.php",
        {
          "email": email,
          "password": password,
        },
      );
      if (res['status']) {
        if (res['data']['role'] == 'student') {
          int studentId = int.parse(res['data']['student_id']);
          saveLoginData(userId: studentId.toString(),role: 'student');
          Navigator.pushReplacementNamed(
            context,
            'StudentHomeScreen',
            arguments: studentId,
          );
        } else if (res['data']['role'] == 'teacher') {
          int teacherId = int.parse(res['data']['teacher_id']);
          saveLoginData(userId: teacherId.toString(),role: 'teacher');
          Navigator.pushReplacementNamed(
            context,
            'TeacherHomeScreen',
            arguments: teacherId,
          );
        }
      } else {
        setState(() {
          message = res['message'] ?? "خطأ في تسجيل الدخول";
        });
      }
    } on SocketException {
      setState(() {
        message = "لا يوجد اتصال بالإنترنت";
      });
    } on TimeoutException {
      setState(() {
        message = "انتهت مهلة الاتصال بالسيرفر";
      });
    } catch (e) {
      setState(() {
        message = "خطأ غير متوقع: $e";
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        children: [
          Column(
            children: [
              CircleAvatar(
                maxRadius: 60,
                backgroundColor: Colors.deepPurple,
                child: const Text(
                  "Student \nDashboard",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                    color: Colors.cyanAccent,
                    shadows: [
                      Shadow(
                          blurRadius: 25,
                          color: Colors.white,
                          offset: Offset(5, 5))
                    ],
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12.withOpacity(0.5),
                        spreadRadius: 5,
                        blurRadius: 7,
                        offset: const Offset(0, 3))
                  ],
                  color: Colors.white,
                  borderRadius:
                  const BorderRadius.all(Radius.circular(23)),
                ),
                margin: const EdgeInsets.symmetric(
                    horizontal: 40, vertical: 20),
                padding: const EdgeInsets.symmetric(
                    horizontal: 30, vertical: 15),
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      const Text(
                        "Login",
                        style:
                        TextStyle(fontSize: 40, color: Colors.blue),
                      ),
                      const Text(
                        "To your Account",
                        style: TextStyle(
                            fontSize: 20, color: Colors.blueGrey),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.all(Radius.circular(23))),
                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                            BorderRadius.all(Radius.circular(23)),
                            borderSide: BorderSide(color: Colors.red),
                          ),
                          label: Text("Username"),
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "يرجى ملء الحقل";
                          }
                          return null;
                        },
                        onSaved: (value) {
                          email = value!.trim();
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        obscureText: true,
                        keyboardType: TextInputType.visiblePassword,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.all(Radius.circular(23))),
                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                            BorderRadius.all(Radius.circular(23)),
                            borderSide: BorderSide(color: Colors.red),
                          ),
                          label: Text("Password"),
                          prefixIcon: Icon(Icons.password),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "يرجى ملء الحقل";
                          }
                          return null;
                        },
                        onSaved: (value) {
                          password = value!.trim();
                        },
                      ),
                      const SizedBox(height: 20),
                      if (message.isNotEmpty)
                        Text(
                          message,
                          style: const TextStyle(color: Colors.red),
                        ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                SystemNavigator.pop();
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red),
                              child: const Text(
                                "Cancel",
                                style: TextStyle(fontSize: 20),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                if (formKey.currentState!.validate()) {
                                  formKey.currentState!.save();
                                  logIn();
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green),
                              child: const Text(
                                "OK",
                                style: TextStyle(fontSize: 20),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () {},
                        child: const Text(
                          "Forget password",
                          style: TextStyle(
                              color: Colors.blue,
                              decoration: TextDecoration.underline),
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text(
                          "Privacy & Security",
                          style: TextStyle(
                              color: Colors.blue,
                              decoration: TextDecoration.underline),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}