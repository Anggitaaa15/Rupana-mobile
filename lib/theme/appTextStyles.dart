import 'package:flutter/material.dart';
import 'appColors.dart';

class AppTextStyles {
  static const TextStyle heading = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
  );

  static const TextStyle subHeading = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    color: Colors.black87,
  );

  static const TextStyle hint = TextStyle(
    fontSize: 14,
    color: Colors.grey,
  );
}
