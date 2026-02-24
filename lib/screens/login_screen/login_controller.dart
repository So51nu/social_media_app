import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'package:untitled/common/controller/base_controller.dart';
import 'package:untitled/common/managers/session_manager.dart';
import 'package:untitled/screens/tabbar/tabbar_screen.dart';
import 'package:untitled/utilities/const.dart';

class LoginController extends BaseController {
  void emailLogin(String email, String password) async {
    startLoading();

    try {
      final res = await http.post(
        Uri.parse("${apiURL}login"),
        headers: {
          "Content-Type": "application/json",
          "x-api-key": "123",
        },
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      print("LOGIN STATUS: ${res.statusCode}");
      print("LOGIN BODY: ${res.body}");

      stopLoading();

      final data = jsonDecode(res.body);

      if (res.statusCode == 200 && data['status'] == true) {
        SessionManager.shared.setLogin(true);
        SessionManager.shared.setUserFromJson(data['data']['user']);
        SessionManager.shared.setToken(data['data']['access']);

        Get.offAll(() => TabBarScreen());
      } else {
        showSnackBar(data['message'] ?? "Invalid email or password", type: SnackBarType.error);
      }
    } catch (e) {
      stopLoading();
      showSnackBar("Network error", type: SnackBarType.error);
      print(e);
    }
  }
}
