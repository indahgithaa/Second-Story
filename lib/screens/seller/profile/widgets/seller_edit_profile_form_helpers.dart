import 'package:flutter/material.dart';
import 'package:second_story/components/button/custom_primary_button.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

Widget buildEditProfileLabel(String text, {bool required = false}) {
  return RichText(
    text: TextSpan(
      text: text,
      style: TextStyles.dark14Semibold,
      children: [
        if (required)
          TextSpan(
            text: ' *',
            style: TextStyles.dark14Semibold.copyWith(
              color: AppColors.colorRed,
            ),
          ),
      ],
    ),
  );
}

InputDecoration editProfileInputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyles.lightGrey14Regular,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.medium),
      borderSide: const BorderSide(color: AppColors.colorLightGrey),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.medium),
      borderSide: const BorderSide(color: AppColors.colorLightGrey),
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.medium),
      borderSide: const BorderSide(color: AppColors.colorLightGrey),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.medium),
      borderSide: const BorderSide(color: AppColors.colorPrimary),
    ),
  );
}

class SellerEditProfileBottomBar extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onSave;

  const SellerEditProfileBottomBar({
    super.key,
    required this.isLoading,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.colorBlack.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: CustomButtonPrimary(
            text: 'Simpan',
            isLoading: isLoading,
            onPressed: isLoading ? null : onSave,
          ),
        ),
      ),
    );
  }
}
