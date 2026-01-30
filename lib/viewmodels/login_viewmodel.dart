import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../dummyjson/auth_dummy.dart';

class LoginViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<UserModel?> login(String email, String password, String role) async {
    _isLoading = true;
    notifyListeners();

    final response = await AuthDummy.login(email, password);

    _isLoading = false;
    notifyListeners();

    if (response != null && response['role'] == role) {
      return UserModel(
        name: response['username'],
        email: response['email'],
        role: response['role'],
      );
    }
    return null;
  }
}
