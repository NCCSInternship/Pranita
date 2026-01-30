import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginViewModel extends ChangeNotifier {
  // ✅ Add your Web Client ID here
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: "816860924706-c8elvg5sn63b93ohcc9rlutji6pfb0v4.apps.googleusercontent.com", // << REPLACE THIS
    scopes: ['email', 'profile'],
  );

  GoogleSignInAccount? user;

  bool get isLoggedIn => user != null;

  /// Login triggered by user click
  Future<void> login() async {
    try {
      user = await _googleSignIn.signIn();
      notifyListeners();
    } catch (e) {
      print("Google Sign-In failed: $e");
    }
  }

  /// Logout
  Future<void> logout() async {
    await _googleSignIn.signOut();
    user = null;
    notifyListeners();
  }
}
