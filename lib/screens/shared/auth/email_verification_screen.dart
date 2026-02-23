import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final authController = Get.find<AuthController>();
  Timer? _checkTimer;
  Timer? _countdownTimer;
  int _resendCountdown = 0;
  bool _emailSent = false;
  bool _isVerified = false;

  String get _maskedEmail {
    final email = authController.currentUser.value?.email ?? '';
    if (email.isEmpty) return '';
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final name = parts[0];
    final domain = parts[1];
    if (name.length <= 2) {
      return '${name[0]}***@$domain';
    }
    return '${name[0]}${'*' * (name.length - 1)}@$domain';
  }

  @override
  void initState() {
    super.initState();
    _checkIfAlreadyVerified();
  }

  Future<void> _checkIfAlreadyVerified() async {
    final alreadyVerified = await authController.checkEmailVerified();
    if (alreadyVerified) {
      setState(() {
        _isVerified = true;
      });
    } else {
      _sendVerificationEmail();
    }
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  Future<void> _sendVerificationEmail() async {
    final success = await authController.sendEmailVerification();
    if (success) {
      setState(() {
        _emailSent = true;
        _resendCountdown = 60;
      });
      _startCountdown();
      _startCheckingVerification();
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() {
          _resendCountdown--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _startCheckingVerification() {
    _checkTimer?.cancel();
    _checkTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      final isVerified = await authController.checkEmailVerified();
      if (isVerified) {
        timer.cancel();
        setState(() {
          _isVerified = true;
        });
        await Future.delayed(const Duration(seconds: 1));
        Get.back(result: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorWhite,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorWhite,
        appBar: AppBar(
          backgroundColor: AppColors.colorWhite,
          surfaceTintColor: AppColors.colorWhite,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon:
                const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
            onPressed: () => Get.back(),
          ),
          title: Text('Verifikasi Email', style: TextStyles.dark18Semibold),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.xl),
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.colorOrangeShade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mark_email_read_outlined,
                  size: 50,
                  color: AppColors.colorOrangeShade700,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Kode verifikasi sudah dikirim',
                style: TextStyles.dark18Semibold,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                'Link verifikasi sudah dikirim ke email $_maskedEmail. Silakan cek inbox atau folder spam Anda.',
                style: TextStyles.grey14Regular,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              if (_isVerified)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  decoration: BoxDecoration(
                    color: AppColors.colorGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    border: Border.all(color: AppColors.colorGreen),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle,
                          color: AppColors.colorGreen, size: 24),
                      const SizedBox(width: AppSpacing.m),
                      Expanded(
                        child: Text(
                          'Email berhasil diverifikasi!',
                          style: TextStyles.dark14Semibold.copyWith(
                            color: AppColors.colorGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else if (_emailSent)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  decoration: BoxDecoration(
                    color: AppColors.colorOrangeShade50,
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    border:
                        Border.all(color: AppColors.colorOrangeShade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline,
                          color: AppColors.colorOrangeShade700, size: 24),
                      const SizedBox(width: AppSpacing.m),
                      Expanded(
                        child: Text(
                          'Menunggu verifikasi email...\nKlik link di email Anda untuk verifikasi.',
                          style: TextStyles.dark12Regular.copyWith(
                            color: AppColors.colorOrangeShade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              if (!_isVerified)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        _resendCountdown > 0 ? null : _sendVerificationEmail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.colorPrimary,
                      disabledBackgroundColor:
                          AppColors.colorPrimary.withOpacity(0.5),
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.m),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppRadius.medium),
                      ),
                    ),
                    child: Text(
                      _resendCountdown > 0
                          ? 'Kirim Ulang ($_resendCountdown detik)'
                          : 'Kirim Ulang Email Verifikasi',
                      style: TextStyles.white14SemiBold,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.m),
            ],
          ),
        ),
      ),
    );
  }
}
