import 'dart:convert';
import 'package:http/http.dart' as http;

class curd {
  Future<dynamic> postRequest(String url, Map<dynamic,dynamic> data) async {
    var response = await http.post(
      Uri.parse(url),
      body: data,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Server Error");
    }
  }
}