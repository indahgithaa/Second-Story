import 'package:flutter/material.dart';

import 'package:second_story/styles/app_colors.dart';

class ConditionBadge extends StatelessWidget {
  final String conditionLevel;
  final String? label;
  final double fontSize;
  final EdgeInsets padding;
  final double borderRadius;
  final bool showBorder;

  const ConditionBadge({
    super.key,
    required this.conditionLevel,
    this.label,
    this.fontSize = 10,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    this.borderRadius = 6,
    this.showBorder = false,
  });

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

  String _getLabel() {
    if (label != null) return label!;

    switch (conditionLevel) {
      case 'A':
        return 'Like New';
      case 'B':
        return 'Very Good';
      case 'C':
        return 'Good';
      case 'D':
        return 'Needs Attention';
      default:
        return conditionLevel;
    }
  }

  @override
  Widget build(BuildContext context) {
    final conditionColor = getConditionColor(conditionLevel);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: showBorder ? conditionColor.withOpacity(0.1) : conditionColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: showBorder ? Border.all(color: conditionColor) : null,
      ),
      child: Text(
        _getLabel(),
        style: TextStyle(
          fontSize: fontSize,
          color: showBorder ? conditionColor : AppColors.colorWhite,
          fontWeight: FontWeight.w600,
          fontFamily: 'Plus Jakarta Sans',
        ),
      ),
    );
  }
}
