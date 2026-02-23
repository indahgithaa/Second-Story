import 'package:flutter/material.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

Widget buildUploadProductLabel(String text, {bool required = false}) {
  return RichText(
    text: TextSpan(
      text: text,
      style: TextStyles.dark14Semibold,
      children: [
        if (required)
          TextSpan(
            text: ' *',
            style: TextStyles.dark14Semibold.copyWith(color: AppColors.colorRed),
          ),
      ],
    ),
  );
}

Widget buildUploadProductDropdown(String value, List<String> items, String hint, Function(String) onChanged) {
  return DropdownButtonFormField<String>(
    value: value.isEmpty ? null : value,
    style: TextStyles.dark14Regular,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: TextStyles.lightGrey14Regular,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        borderSide: const BorderSide(color: AppColors.colorLightGrey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        borderSide: const BorderSide(color: AppColors.colorLightGrey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        borderSide: const BorderSide(color: AppColors.colorPrimary),
      ),
    ),
    items: items.map((item) => DropdownMenuItem(
      value: item,
      child: Text(item, style: TextStyles.dark14Regular),
    )).toList(),
    onChanged: (v) => v != null ? onChanged(v) : null,
  );
}

InputDecoration uploadProductInputDecoration(String hint, [String? suffix]) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyles.lightGrey14Regular,
    suffixText: suffix,
    suffixStyle: TextStyles.grey12Regular,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.m,
      vertical: AppSpacing.s,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.medium),
      borderSide: const BorderSide(color: AppColors.colorLightGrey),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.medium),
      borderSide: const BorderSide(color: AppColors.colorLightGrey),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.medium),
      borderSide: const BorderSide(color: AppColors.colorPrimary),
    ),
  );
}
