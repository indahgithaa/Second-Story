import 'package:flutter/material.dart';
import '../styles/app_colors.dart';

class BookUtil {
  static Color getConditionColor(String conditionLevel) {
    switch (conditionLevel) {
      case 'A':
        return AppColors.colorConditionA;
      case 'B':
        return AppColors.colorConditionB;
      case 'C':
        return AppColors.colorConditionC;
      case 'D':
        return AppColors.colorConditionD;
      default:
        return AppColors.colorGrey;
    }
  }
}
