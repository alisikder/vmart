import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../utils/app_constants.dart';

/// Demo-only authentication and customer profile service.
/// Not secure authentication — replace with Dio + secure token storage later.
class AuthService {
  static const String _demoUserAssetPath = 'assets/data/demo_user.json';

  Future<User> getDemoUser() async {
    final rawJson = await rootBundle.loadString(_demoUserAssetPath);
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic> ||
        decoded['user'] is! Map<String, dynamic>) {
      throw const FormatException('Invalid demo_user.json format');
    }
    return User.fromJson(decoded['user'] as Map<String, dynamic>);
  }

  Future<User> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.trim().isEmpty) {
      throw Exception('Email and password are required.');
    }

    if (normalizedEmail == AppConstants.demoCustomerEmail &&
        password == AppConstants.demoCustomerPassword) {
      final user = await getDemoUser();
      await _persistDemoSession(user);
      return user;
    }

    throw Exception(
      'Invalid demo credentials. Use ${AppConstants.demoCustomerEmail} / ${AppConstants.demoCustomerPassword} or tap "Use Demo Customer".',
    );
  }

  Future<User> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (name.trim().isEmpty ||
        email.trim().isEmpty ||
        password.trim().length < 6) {
      throw Exception(
        'Please enter your name, a valid email, and a password of at least 6 characters.',
      );
    }

    final newUser = User(
      id: 'cust_demo_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim().isEmpty ? '+880 1700-000000' : phone.trim(),
      addresses: const [],
    );

    await _persistDemoSession(newUser);
    return newUser;
  }

  Future<User?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(AppConstants.prefIsDemoLoggedIn) ?? false;
    if (!isLoggedIn) {
      return null;
    }

    final rawUser = prefs.getString(AppConstants.prefDemoUserJson);
    if (rawUser != null && rawUser.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawUser);
        if (decoded is Map<String, dynamic>) {
          return User.fromJson(decoded);
        }
      } catch (_) {
        // Fall back to bundled demo user if stored JSON is malformed.
      }
    }
    return getDemoUser();
  }

  Future<void> saveUpdatedUser(User user) async {
    await _persistDemoSession(user);
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 250));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefIsDemoLoggedIn, false);
    await prefs.remove(AppConstants.prefDemoUserJson);
  }

  Future<void> _persistDemoSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefIsDemoLoggedIn, true);
    await prefs.setString(
      AppConstants.prefDemoUserJson,
      jsonEncode(user.toJson()),
    );
  }
}
