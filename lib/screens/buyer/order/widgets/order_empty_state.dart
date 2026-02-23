import 'package:flutter/material.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class OrderEmptyState extends StatelessWidget {
  const OrderEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 64,
              color: AppColors.colorGrey,
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              'Belum ada pesanan',
              style: TextStyles.dark18Semibold,
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              'Pesanan kamu akan muncul di sini',
              style: TextStyles.grey14Regular,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
