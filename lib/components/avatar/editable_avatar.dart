import 'dart:io';
import 'package:flutter/material.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class EditableAvatar extends StatelessWidget {
  final File? selectedImage;
  final String? imageUrl;
  final VoidCallback onPickImage;
  final IconData placeholderIcon;
  final String? helperText;

  const EditableAvatar({
    super.key,
    required this.selectedImage,
    this.imageUrl,
    required this.onPickImage,
    this.placeholderIcon = Icons.person,
    this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    Widget avatarWidget = Center(
      child: Stack(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: const BoxDecoration(
              color: AppColors.colorLightGrey,
              shape: BoxShape.circle,
            ),
            child: selectedImage != null
                ? ClipOval(
                    child: Image.file(selectedImage!,
                        fit: BoxFit.cover, width: 100, height: 100),
                  )
                : (imageUrl != null
                    ? ClipOval(
                        child: Image.network(imageUrl!,
                            fit: BoxFit.cover, width: 100, height: 100),
                      )
                    : Icon(placeholderIcon,
                        size: 50, color: AppColors.colorGrey)),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: onPickImage,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.colorPrimary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.colorWhite, width: 2),
                ),
                child: const Icon(Icons.camera_alt,
                    size: 16, color: AppColors.colorWhite),
              ),
            ),
          ),
        ],
      ),
    );

    if (helperText != null) {
      return Column(
        children: [
          avatarWidget,
          const SizedBox(height: AppSpacing.s),
          Center(
            child: Text(
              helperText!,
              style: TextStyles.grey12Regular,
            ),
          ),
        ],
      );
    }

    return avatarWidget;
  }
}
