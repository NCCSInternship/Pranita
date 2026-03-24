import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService {
  Future<UserModel> login(String email, String password, String role) async {
    await Future.delayed(const Duration(milliseconds: 800));

    bool isValid = false;
    Map<String, dynamic> dummyUserData = {};

    if (email == 'student@test.com' &&
        password == 'student123' &&
        role == 'student') {
      isValid = true;
      dummyUserData = {
        'id': 101,
        'username': 'student_rivu',
        'full_name': 'Rivu',
        'email': 'student@test.com',
      };
    } else if (email == 'teacher@test.com' &&
        password == 'teacher123' &&
        role == 'teacher') {
      isValid = true;
      dummyUserData = {
        'id': 201,
        'username': 'teacher',
        'full_name': 'Teacher ',
        'email': 'teacher@test.com',
      };
    } else if (email == 'admin@test.com' &&
        password == 'admin123' &&
        role == 'admin') {
      isValid = true;
      dummyUserData = {
        'id': 1,
        'username': 'admin_user',
        'full_name': 'System Administrator',
        'email': 'admin@test.com',
      };
    }

    if (!isValid) {
      throw Exception('Invalid email, password, or role selection.');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'auth_token',
      'mock_token_${role}_${DateTime.now().millisecondsSinceEpoch}',
    );
    await prefs.setString('user_role', role);
    await prefs.setInt('user_id', dummyUserData['id']);
    await prefs.setString('user_name', dummyUserData['username']);
    await prefs.setString('user_email', dummyUserData['email']);
    await prefs.setString('user_full_name', dummyUserData['full_name'] ?? '');

    return UserModel.fromJson(dummyUserData, role: role);
  }

  Future<UserModel?> getProfile() async {
    final prefs = await SharedPreferences.getInstance();

    final userId = prefs.getInt('user_id');
    final userName = prefs.getString('user_name');
    final userEmail = prefs.getString('user_email');
    final fullName = prefs.getString('user_full_name');
    final role = prefs.getString('user_role');

    if (userId == null || userName == null || userEmail == null || role == null) {
      return null;
    }

    return UserModel(
      id: userId,
      username: userName,
      fullName: fullName,
      email: userEmail,
      role: role,
    );
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}