import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'views/login_page.dart';
import 'views/student/student_dashboard.dart';
import 'views/teacher/teacher_dashboard.dart';
import 'views/admin/admin_dashboard.dart';

class StartupRouter extends StatefulWidget {
  const StartupRouter({super.key});

  @override
  State<StartupRouter> createState() => _StartupRouterState();
}

class _StartupRouterState extends State<StartupRouter> {
  final AuthService _authService = AuthService();
  Future<Widget>? _startPage;

  @override
  void initState() {
    super.initState();
    _startPage = _decideStartPage();
  }

  Future<Widget> _decideStartPage() async {
    final isLoggedIn = await _authService.isLoggedIn();

    if (!isLoggedIn) {
      return const LoginPage();
    }

    final user = await _authService.getProfile();
    if (user == null) {
      return const LoginPage();
    }

    switch (user.role) {
      case 'student':
        return StudentDashboard(user: user);
      case 'teacher':
        return TeacherDashboard(user: user);
      case 'admin':
        return const AdminDashboard();
      default:
        return const LoginPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _startPage,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return snapshot.data!;
      },
    );
  }
}
