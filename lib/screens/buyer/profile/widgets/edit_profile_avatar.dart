import 'dart:io';
import 'package:flutter/material.dart';
import 'package:second_story/styles/app_colors.dart';

class EditProfileAvatar extends StatelessWidget {
  final File? selectedImage;
  final String? profileImageUrl;
  final VoidCallback onPickImage;

  const EditProfileAvatar({
    super.key,
    required this.selectedImage,
    required this.profileImageUrl,
    required this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.colorLightGrey,
              shape: BoxShape.circle,
            ),
            child: selectedImage != null
                ? ClipOval(
                    child: Image.file(selectedImage!,
                        fit: BoxFit.cover,
                        width: 100,
                        height: 100),
                  )
                : (profileImageUrl != null
                    ? ClipOval(
                        child: Image.network(profileImageUrl!,
                            fit: BoxFit.cover,
                            width: 100,
                            height: 100),
                      )
                    : const Icon(Icons.person,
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
                  border: Border.all(
                      color: AppColors.colorWhite, width: 2),
                ),
                child: const Icon(Icons.camera_alt,
                    size: 16, color: AppColors.colorWhite),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
