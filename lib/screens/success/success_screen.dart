import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../components/button/custom_primary_button.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

class SuccessScreen extends StatelessWidget {
  final String title;
  final String description;
  final String buttonText;
  final VoidCallback onButtonPressed;

  const SuccessScreen({
    super.key,
    required this.title,
    required this.description,
    required this.buttonText,
    required this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorTransparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.colorPrimaryLight,
                AppColors.colorPrimary,
              ],
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
                ),
                child: Column(
                  children: [

                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.m),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.colorWhite,
                          ),
                          onPressed: () => Get.back(),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xxl),

                    Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.colorGreenLight,
                      ),
                      child: Center(
                        child: Container(
                          width: 160,
                          height: 160,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.colorGreen,
                          ),
                          child: const Icon(
                            Icons.check,
                            size: 100,
                            color: AppColors.colorWhite,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xxl),

                    Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.colorWhite,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(AppRadius.xl * 2),
                      topRight: Radius.circular(AppRadius.xl * 2),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.xxl,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: AppSpacing.l),


                        Text(
                          title,
                          style: TextStyles.dark24Bold,
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: AppSpacing.l),


                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
                          child: Text(
                            description,
                            style: TextStyles.grey16Regular,
                            textAlign: TextAlign.center,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xxl),


                        CustomButtonPrimary(
                          text: buttonText,
                          onPressed: onButtonPressed,
                        ),

                        const SizedBox(height: AppSpacing.l),
                      ],
                    ),
                  ),
                ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
