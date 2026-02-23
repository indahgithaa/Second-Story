import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/seller/products/seller_product_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'seller_product_options_menu.dart';

class SellerProductAppBarTitle extends StatelessWidget {
  final SellerProductController controller;

  const SellerProductAppBarTitle({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isSearchVisible.value) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  child: TextField(
                    autofocus: true,
                    onChanged: (value) => controller.searchProducts(value),
                    textAlignVertical: TextAlignVertical.center,
                    decoration: InputDecoration(
                      hintText: 'Cari produk...',
                      hintStyle: TextStyles.coolGrey14Regular,
                      isDense: true,
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.colorPrimary,
                        size: 20,
                      ),
                      filled: true,
                      fillColor: AppColors.colorWhite,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.m,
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
                    style: TextStyles.dark14Regular,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              IconButton(
                icon: const Icon(
                  Icons.more_vert,
                  color: AppColors.colorPrimary,
                ),
                onPressed: () {
                  showSellerProductOptionsMenu(Get.context!, controller);
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        );
      } else {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Etalase Buku Saya',
              style: TextStyles.dark18Semibold,
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.search,
                    color: AppColors.colorPrimary,
                  ),
                  onPressed: () => controller.toggleSearchVisibility(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: AppSpacing.s),
                IconButton(
                  icon: const Icon(
                    Icons.more_vert,
                    color: AppColors.colorPrimary,
                  ),
                  onPressed: () {
                    showSellerProductOptionsMenu(Get.context!, controller);
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        );
      }
    });
  }
}
