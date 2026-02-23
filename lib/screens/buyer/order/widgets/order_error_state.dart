import 'package:flutter/material.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class OrderErrorState extends StatelessWidget {
  final String message;

  const OrderErrorState({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.colorGrey,
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              message,
              style: TextStyles.dark16Regular,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
