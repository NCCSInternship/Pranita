import 'dart:convert';
import 'dart:io' if (dart.library.html) 'stub_io.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  ApiException(this.message, {this.statusCode, this.errors});

  @override
  String toString() {
    String output = message;

    if (statusCode != null) {
      output = 'Error $statusCode: $output';
    }

    if (errors != null && errors!.isNotEmpty) {
      final details = errors!.entries.map((entry) {
        final value = entry.value;
        if (value is List) {
          return '${entry.key}: ${value.join(', ')}';
        }
        return '${entry.key}: $value';
      }).join('\n');

      output = '$output\n\nValidation Errors:\n$details';
    }

    return output;
  }
}

class ApiService {
  String get _baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    } else if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000';
    } else {
      return 'http://127.0.0.1:8000';
    }
  }

  Future<Map<String, String>> _getHeaders({bool includeJson = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    final headers = <String, String>{
      'Accept': 'application/json',
    };

    if (includeJson) {
      headers['Content-Type'] = 'application/json';
    }

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  dynamic _handleResponse(http.Response response) {
    dynamic body;

    try {
      body = response.body.isNotEmpty ? json.decode(response.body) : {};
    } catch (_) {
      throw ApiException(
        'Invalid response from server.',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body is Map && body.containsKey('status')) {
        final status = body['status'];
        if (status == true || status == 1 || status == 'true') {
          return body;
        } else {
          throw ApiException(
            body['message'] ?? 'Request failed.',
            statusCode: response.statusCode,
            errors: body['errors'] is Map<String, dynamic>
                ? Map<String, dynamic>.from(body['errors'])
                : null,
          );
        }
      }
      return body;
    }

    switch (response.statusCode) {
      case 401:
        throw ApiException(
          body['message'] ?? 'Unauthorized. Please log in again.',
          statusCode: 401,
        );
      case 403:
        throw ApiException(
          body['message'] ?? 'Forbidden.',
          statusCode: 403,
        );
      case 404:
        throw ApiException(
          body['message'] ?? 'Resource not found.',
          statusCode: 404,
        );
      case 422:
        throw ApiException(
          body['message'] ?? 'Validation failed.',
          statusCode: 422,
          errors: body['errors'] is Map<String, dynamic>
              ? Map<String, dynamic>.from(body['errors'])
              : null,
        );
      case 500:
        throw ApiException(
          body['message'] ?? 'Internal Server Error.',
          statusCode: 500,
        );
      default:
        throw ApiException(
          body is Map && body['message'] != null
              ? body['message']
              : 'An unexpected error occurred.',
          statusCode: response.statusCode,
        );
    }
  }

  Future<dynamic> get(String endpoint) async {
    final url = Uri.parse('$_baseUrl$endpoint');

    try {
      final response = await http.get(
        url,
        headers: await _getHeaders(),
      );
      return _handleResponse(response);
    } on SocketException {
      throw ApiException('Could not connect to the server.');
    } catch (e) {
      if (kIsWeb && e.toString().contains('Failed to fetch')) {
        throw ApiException(
          'Connection failed. Ensure backend is running at $_baseUrl and CORS is enabled.',
        );
      }
      rethrow;
    }
  }

  Future<dynamic> post(String endpoint, {Map<String, dynamic>? data}) async {
    final url = Uri.parse('$_baseUrl$endpoint');

    try {
      final response = await http.post(
        url,
        headers: await _getHeaders(),
        body: json.encode(data ?? {}),
      );
      return _handleResponse(response);
    } on SocketException {
      throw ApiException('Could not connect to the server.');
    } catch (e) {
      if (kIsWeb && e.toString().contains('Failed to fetch')) {
        throw ApiException(
          'Connection failed. Ensure backend is running at $_baseUrl and CORS is enabled.',
        );
      }
      rethrow;
    }
  }

  Future<dynamic> put(String endpoint, {Map<String, dynamic>? data}) async {
    final url = Uri.parse('$_baseUrl$endpoint');

    try {
      final response = await http.put(
        url,
        headers: await _getHeaders(),
        body: json.encode(data ?? {}),
      );
      return _handleResponse(response);
    } on SocketException {
      throw ApiException('Could not connect to the server.');
    } catch (e) {
      if (kIsWeb && e.toString().contains('Failed to fetch')) {
        throw ApiException(
          'Connection failed. Ensure backend is running at $_baseUrl and CORS is enabled.',
        );
      }
      rethrow;
    }
  }

  Future<dynamic> delete(String endpoint) async {
    final url = Uri.parse('$_baseUrl$endpoint');

    try {
      final response = await http.delete(
        url,
        headers: await _getHeaders(),
      );
      return _handleResponse(response);
    } on SocketException {
      throw ApiException('Could not connect to the server.');
    } catch (e) {
      if (kIsWeb && e.toString().contains('Failed to fetch')) {
        throw ApiException(
          'Connection failed. Ensure backend is running at $_baseUrl and CORS is enabled.',
        );
      }
      rethrow;
    }
  }
}