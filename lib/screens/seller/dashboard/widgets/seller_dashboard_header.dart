import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/components/badge/seller_badge.dart';
import 'package:second_story/controllers/seller/dashboard/seller_dashboard_controller.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/screens/shared/main_screen.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class SellerDashboardHeader extends StatelessWidget {
  final SellerDashboardController controller;
  final dynamic store;

  const SellerDashboardHeader({
    super.key,
    required this.controller,
    required this.store,
  });

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;
    final effectiveBadgeLevel = user != null ? user.verificationLevel : store.badgeLevelAsInt;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.colorPrimary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppRadius.xl),
          bottomRight: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          children: [

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.colorWhite),
                  onPressed: () {

                    Get.offAll(() => const MainScreen(initialIndex: 3));
                  },
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.settings, color: AppColors.colorWhite),
                      onPressed: controller.navigateToSettings,
                    ),
                    IconButton(
                      icon: const Icon(Icons.notifications, color: AppColors.colorWhite),
                      onPressed: controller.navigateToNotifications,
                    ),
                    IconButton(
                      icon: const Icon(Icons.chat, color: AppColors.colorWhite),
                      onPressed: controller.navigateToChat,
                    ),
                  ],
                ),
              ],
            ),


            Container(
              padding: const EdgeInsets.all(AppSpacing.m),
              decoration: BoxDecoration(
                color: AppColors.colorWhite,
                borderRadius: BorderRadius.circular(AppRadius.large),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.colorBlack.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [

                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.colorLightGrey,
                          shape: BoxShape.circle,
                        ),
                        child: store.storeImageUrl != null
                            ? ClipOval(
                                child: Image.network(
                                  store.storeImageUrl!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Icon(
                                Icons.store,
                                size: 30,
                                color: AppColors.colorGrey,
                              ),
                      ),
                      const SizedBox(width: AppSpacing.m),


                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              store.storeName,
                              style: TextStyles.dark16SemiBold,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                SellerBadge(
                                  verificationLevel: effectiveBadgeLevel,
                                  fontSize: 10,
                                  iconSize: 12,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s,
                                    vertical: 2,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s),
                                if (store.rating > 0) ...[
                                  const Icon(Icons.star, size: 14, color: AppColors.colorStar),
                                  const SizedBox(width: 2),
                                  Text(
                                    store.rating.toStringAsFixed(1),
                                    style: TextStyles.dark12Medium,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),

                      IconButton(
                        icon: const Icon(Icons.edit, color: AppColors.colorPrimary, size: 20),
                        onPressed: controller.navigateToEditStoreProfile,
                        tooltip: 'Ubah Profil',
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xs),


                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          store.storeUrl,
                          style: TextStyles.primary12Regular,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy, size: 16, color: AppColors.colorPrimary),
                        onPressed: controller.copyStoreUrl,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.s),


                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: controller.visitStore,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.colorPrimary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                      ),
                      child: Text('Kunjungi Toko', style: TextStyles.primary14SemiBold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
