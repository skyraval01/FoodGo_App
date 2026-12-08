import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_constants.dart';

class AuthService {
  static const Duration timeout = Duration(seconds: 40);

  // REGISTER API
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String mobile,
    required String gender,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConstants.registerUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'name': name.trim(),
              'email': email.trim(),
              'password': password,
              'mobile': mobile.trim(),
              'gender': gender.toLowerCase(),
            }),
          )
          .timeout(timeout);

      return _handleResponse(response);
    } on TimeoutException {
      throw Exception('Request timed out. Please try again.');
    } on http.ClientException {
      throw Exception('Network error. Check your internet connection.');
    }
  }

  // LOGIN API
  static Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConstants.loginUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'identifier': identifier.trim(),
              'password': password,
            }),
          )
          .timeout(timeout);

      final data = _handleResponse(response);

      // Save token if the backend returns one.
      final token = _findToken(data);

      if (token != null && token.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
      }

      return data;
    } on TimeoutException {
      throw Exception('Request timed out. Please try again.');
    } on http.ClientException {
      throw Exception('Network error. Check your internet connection.');
    }
  }

  // HANDLE API RESPONSE
  static Map<String, dynamic> _handleResponse(http.Response response) {
    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      decoded = null;
    }

    Map<String, dynamic> data = {};

    if (decoded is Map) {
      data = Map<String, dynamic>.from(decoded);
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] != false) {
      return data;
    }

    String message = _findMessage(data) ?? _statusMessage(response.statusCode);

    throw Exception(message);
  }

  // FIND ERROR MESSAGE
  static String? _findMessage(Map<String, dynamic> data) {
    final message = data['message'] ?? data['error'] ?? data['errors'];

    if (message is String && message.isNotEmpty) {
      return message;
    }

    if (message is Map) {
      return message.values.map((e) => e.toString()).join(', ');
    }

    if (message is List) {
      return message.join(', ');
    }

    return null;
  }

  // HTTP STATUS MESSAGES
  static String _statusMessage(int status) {
    switch (status) {
      case 400:
        return 'Invalid request. Check your information.';
      case 401:
        return 'Invalid email or password.';
      case 403:
        return 'Access denied.';
      case 404:
        return 'API endpoint not found.';
      case 409:
        return 'Email or mobile number already exists.';
      case 422:
        return 'Please check the entered information.';
      case 429:
        return 'Too many requests. Try again later.';
      case 500:
      case 502:
      case 503:
        return 'Server error. Please try again later.';
      default:
        return 'Something went wrong. Error: $status';
    }
  }

  // FIND TOKEN IN COMMON RESPONSE STRUCTURES
  static String? _findToken(Map<String, dynamic> data) {
    for (final key in ['token', 'accessToken', 'access_token']) {
      final value = data[key];
      if (value is String && value.isNotEmpty) {
        return value;
      }
    }

    final nested = data['data'];

    if (nested is Map) {
      return _findToken(Map<String, dynamic>.from(nested));
    }

    return null;
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }
}
