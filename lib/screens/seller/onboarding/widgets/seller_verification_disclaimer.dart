import 'package:flutter/material.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class SellerVerificationDisclaimer extends StatelessWidget {
  const SellerVerificationDisclaimer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.colorBackground,
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Text(
        'Dengan melengkapi formulir ini, Penjual telah menyatakan bahwa:\n\n'
        '• Semua info yang diberikan kepada SecondStory adalah akurat, valid, dan terbaru.\n\n'
        '• Penjual memiliki izin dan kekuasaan penuh sesuai hukum yang berlaku untuk menawarkan semua produk di SecondStory.\n\n'
        '• Semua tindakan yang dilakukan oleh Penjual telah sah, serta merupakan perjanjian yang berlaku bagi Penjual.',
        style: TextStyles.grey10Regular,
      ),
    );
  }
}
