import 'package:flutter/material.dart';

import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

class CustomSearchBar extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final VoidCallback? onTap;
  final Function(String)? onChanged;
  final Function(String)? onSubmitted;
  final bool enabled;

  const CustomSearchBar({
    super.key,
    this.hintText = 'Cari judul atau penulis...',
    this.controller,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget textField = Container(
      height: 40,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(
          color: AppColors.colorPrimary,
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        enabled: enabled,
        onTap: enabled ? onTap : null,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: TextStyles.grey16Medium,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyles.lightGrey16Medium,
          prefixIcon: const Icon(
            Icons.search,
            color: AppColors.colorPrimary,
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
        textAlignVertical: TextAlignVertical.center,
      ),
    );

    // If disabled but has onTap, wrap with GestureDetector
    if (!enabled && onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: textField,
      );
    }

    return textField;
  }
}
