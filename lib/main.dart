import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodel/login_viewmodel.dart';
import 'viewmodel/todo_viewmodel.dart';
import 'view/login_page.dart';
import 'view/todo_page.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginViewModel()),
        ChangeNotifierProvider(create: (_) => TodoViewModel()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
    );
  }
}

/// Decides which page to show
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final loginVM = context.watch<LoginViewModel>();
    if (loginVM.isLoggedIn) {
      return const TodoPage();
    } else {
      return const LoginPage();
    }
  }
}
