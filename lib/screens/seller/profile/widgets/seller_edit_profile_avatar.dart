import 'dart:io';
import 'package:flutter/material.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class SellerEditProfileAvatar extends StatelessWidget {
  final File? selectedImage;
  final String? storeImageUrl;
  final VoidCallback onPickImage;

  const SellerEditProfileAvatar({
    super.key,
    required this.selectedImage,
    required this.storeImageUrl,
    required this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(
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
                    : (storeImageUrl != null
                        ? ClipOval(
                            child: Image.network(
                                storeImageUrl!,
                                fit: BoxFit.cover,
                                width: 100,
                                height: 100),
                          )
                        : const Icon(Icons.store,
                            size: 50,
                            color: AppColors.colorGrey)),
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
                          color: AppColors.colorWhite,
                          width: 2),
                    ),
                    child: const Icon(Icons.camera_alt,
                        size: 16,
                        color: AppColors.colorWhite),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s),
        Center(
          child: Text(
            'Foto profil tidak mempengaruhi verifikasi',
            style: TextStyles.grey12Regular,
          ),
        ),
      ],
    );
  }
}
