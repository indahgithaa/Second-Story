import 'package:flutter/material.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class VerificationBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onTap;

  const VerificationBanner({
    super.key,
    required this.message,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: AppColors.colorOrangeShade200),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.large),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.s),
              decoration: BoxDecoration(
                color: AppColors.colorOrangeShade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.verified_user, color: AppColors.colorOrangeShade700, size: 24),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Verifikasi Akun',
                    style: TextStyles.dark14Semibold,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    message,
                    style: TextStyles.grey12Regular,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.colorOrangeShade700),
          ],
        ),
      ),
    );
  }
}
