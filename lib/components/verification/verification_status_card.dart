import 'package:flutter/material.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class VerificationStatusCard extends StatelessWidget {
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final VoidCallback? onVerifyPressed;
  final String? customMessage;
  final bool showButton;

  const VerificationStatusCard({
    super.key,
    required this.isEmailVerified,
    required this.isPhoneVerified,
    this.onVerifyPressed,
    this.customMessage,
    this.showButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final isFullyVerified = isEmailVerified && isPhoneVerified;
    
    if (isFullyVerified) return const SizedBox.shrink();

    return Container(
      color: AppColors.colorWhite,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.verified_user,
                  color: AppColors.colorPrimary,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Text(
                    'Verifikasi Akun',
                    style: TextStyles.dark14Medium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Container(
              padding: const EdgeInsets.all(AppSpacing.m),
              decoration: BoxDecoration(
                color: AppColors.colorBackground,
                borderRadius: BorderRadius.circular(AppRadius.medium),
                border: Border.all(
                  color: AppColors.colorPrimary.withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isEmailVerified ? Icons.check_circle : Icons.cancel,
                        color: isEmailVerified ? Colors.green : AppColors.colorGrey,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.s),
                      Expanded(
                        child: Text(
                          'Email ${isEmailVerified ? 'Terverifikasi' : 'Belum Terverifikasi'}',
                          style: TextStyles.dark12Regular,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s),
                  Row(
                    children: [
                      Icon(
                        isPhoneVerified ? Icons.check_circle : Icons.cancel,
                        color: isPhoneVerified ? Colors.green : AppColors.colorGrey,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.s),
                      Expanded(
                        child: Text(
                          'No. HP ${isPhoneVerified ? 'Terverifikasi' : 'Belum Terverifikasi'}',
                          style: TextStyles.dark12Regular,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    customMessage ?? 
                    'Verifikasi Email dan No. HP untuk meningkatkan keamanan akun dan mendapat akses fitur lengkap',
                    style: TextStyles.grey12Regular,
                  ),
                  if (showButton) ...[
                    const SizedBox(height: AppSpacing.m),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onVerifyPressed,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.colorPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.medium),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                        ),
                        child: Text(
                          'Verifikasi Sekarang',
                          style: TextStyles.white14Regular,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
