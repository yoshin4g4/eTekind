import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF714B67); // Odoo purple-ish
  static const Color secondary = Color(0xFF017E84); // Odoo teal-ish
  static const Color background = Color(0xFFF5F5F5);
}

class AppTextStyles {
  static const TextStyle heading = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
  );
  static const TextStyle body = TextStyle(
    fontSize: 16,
    color: Colors.black87,
  );
}
