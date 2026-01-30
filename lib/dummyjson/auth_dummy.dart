class AuthDummy {
  static Future<Map<String, dynamic>?> login(
      String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));

    if (email == 'student@gmail.com' && password == 'student123') {
      return {
        "id": "1",
        "username": "Student",
        "email": "student@gmail.com",
        "role": "student",
        "token": "basicAuthToken_abc123",
      };
    } else if (email == 'teacher@gmail.com' && password == 'teacher123') {
      return {
        "id": "2",
        "username": "pranita",
        "email": "teacher@gmail.com",
        "role": "teacher",
        "token": "basicAuthToken_def456",
      };
    } else if (email == 'admin@gmail.com' && password == 'admin123') {
      return {
        "id": "3",
        "username": "Admin",
        "email": "admin@gmail.com",
        "role": "admin",
        "token": "adminAuthToken_ghi789",
      };
    }
    return null;
  }
}
