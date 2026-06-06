import 'package:flutter/material.dart';

class Validators {
  static String? email(String? val) {
    if (val == null || val.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(val.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? val) {
    if (val == null || val.trim().isEmpty) {
      return 'Password is required';
    }
    if (val.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? username(String? val) {
    if (val == null || val.trim().isEmpty) {
      return 'Username is required';
    }
    if (val.trim().length < 3) {
      return 'Username must be at least 3 characters';
    }
    return null;
  }

  static String? required(String? val, String fieldName) {
    if (val == null || val.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }
}

void showAppSnackBar(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: const TextStyle(fontFamily: 'Outfit', color: Colors.white),
      ),
      backgroundColor: isError ? Colors.redAccent : Colors.teal.shade700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    ),
  );
}

extension ResponsiveLayout on BuildContext {
  bool get isTablet => MediaQuery.of(this).size.width >= 600;
  bool get isDesktop => MediaQuery.of(this).size.width >= 1200;

  double get responsiveWidth {
    final width = MediaQuery.of(this).size.width;
    if (width >= 1200) return 800.0;
    if (width >= 600) return 600.0;
    return width;
  }
}
