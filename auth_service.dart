
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  // Refresh an expired access token
  static Future<String?> refreshAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString('refresh_token');

    if (refreshToken == null) {
      return null;
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/refresh'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'refresh_token': refreshToken,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
       final newToken = data['access_token'] as String;
       final newRefreshToken = data['refresh_token'] as String;

       await prefs.setString('access_token', newToken);
       await prefs.setString('refresh_token', newRefreshToken);
        await prefs.setInt(
          'token_expiry',
          DateTime.now()
              .add(const Duration(minutes: 30))
              .millisecondsSinceEpoch,
        );

        return newToken;
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // Logout user
  
static Future<void> logout(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();

  final refreshToken = prefs.getString('refresh_token');

  // Revoke refresh token on the backend
  if (refreshToken != null) {
    try {
      await http.post(
        Uri.parse('$baseUrl/api/auth/logout'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'refresh_token': refreshToken,
        }),
      );
    } catch (e) {
      // Continue local logout if the server is unavailable
    }
  }

  // Clear locally saved tokens
  await prefs.remove('access_token');
  await prefs.remove('refresh_token');
  await prefs.remove('token_expiry');
  await prefs.remove('user_role');

  if (!context.mounted) return;

  Navigator.pushNamedAndRemoveUntil(
    context,
    '/login',
    (route) => false,
  );
}
}