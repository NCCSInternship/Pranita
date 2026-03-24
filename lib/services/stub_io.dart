/// A stub implementation of `dart:io` for web platforms.
///
/// This file provides dummy classes that allow code to compile for the web
/// when it uses `dart:io` features. The logic in the app should prevent
/// this code from actually being executed on the web (e.g., by using `kIsWeb`).
library;

class Platform {
  // These static getters will never be called on the web because of `kIsWeb`
  // checks in the ApiService, but they need to exist for the code to compile.
  static bool get isAndroid => false;
  static bool get isIOS => false;
  static bool get isWindows => false;
  static bool get isLinux => false;
  static bool get isMacOS => false;
  static bool get isFuchsia => false;
}

/// A stub for the SocketException class.
class SocketException implements Exception {
  final String message;
  SocketException(this.message);
}
