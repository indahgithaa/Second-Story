import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/profile/profile_controller.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class ProfileHeader extends StatelessWidget {
  final bool isAuthenticated;
  final dynamic authUser;
  final ProfileController profileController;
  final AuthController authController;

  const ProfileHeader({
    super.key,
    required this.isAuthenticated,
    required this.authUser,
    required this.profileController,
    required this.authController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.colorPrimary,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -40,
            right: -40,
            child: Image.asset(
              'assets/images/decorative_circle.png',
              width: 150,
              height: 150,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Transform.translate(
                      offset: const Offset(-20, 0),
                      child: Material(
                        color: AppColors.colorWhite,
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(AppRadius.large),
                          bottomRight: Radius.circular(AppRadius.large),
                        ),
                        child: InkWell(
                          onTap: () {
                            if (isAuthenticated) {
                              profileController.navigateToSellBooks();
                            } else {
                              authController.requireAuth();
                            }
                          },
                          borderRadius: BorderRadius.circular(AppRadius.large),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.m,
                              vertical: AppSpacing.s,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.store,
                                  size: 20,
                                  color: AppColors.colorPrimary,
                                ),
                                const SizedBox(width: AppSpacing.s),
                                Obx(() => Text(
                                  profileController.hasStore.value ? 'Toko Saya' : 'Jual Buku',
                                  style: TextStyles.primary14Regular,
                                )),
                                const SizedBox(width: AppSpacing.s),
                                const Icon(
                                  Icons.chevron_right,
                                  size: 16,
                                  color: AppColors.colorPrimary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.settings,
                        color: AppColors.colorWhite,
                      ),
                      onPressed: () {
                        if (!isAuthenticated) {
                          authController.requireAuth();
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.l),
                Row(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.colorLightGrey,
                            shape: BoxShape.circle,
                          ),
                          child: isAuthenticated && authUser?.profileImageUrl != null
                              ? ClipOval(
                                  child: Image.network(
                                    authUser!.profileImageUrl!,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : const Icon(
                                  Icons.person,
                                  size: 40,
                                  color: AppColors.colorGrey,
                                ),
                        ),
                        if (isAuthenticated)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () {
                                profileController.navigateToEditProfile();
                              },
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: AppColors.colorPrimary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.colorWhite,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  size: 14,
                                  color: AppColors.colorWhite,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: isAuthenticated && authUser != null
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${authUser.username}',
                                  style: TextStyles.white16Bold,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  authUser.email,
                                  style: TextStyles.white14Regular.copyWith(
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                ElevatedButton(
                                  onPressed: () => Get.toNamed(AppRoutes.login),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.colorTransparent,
                                    elevation: 0,
                                    side: BorderSide(color: AppColors.colorWhite),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(AppRadius.medium),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.m,
                                      vertical: AppSpacing.s,
                                    ),
                                  ),
                                  child: Text(
                                    'Masuk',
                                    style: TextStyles.white14Regular,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s),
                                ElevatedButton(
                                  onPressed: () => Get.toNamed(AppRoutes.signup),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.colorWhite,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(AppRadius.medium),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.m,
                                      vertical: AppSpacing.s,
                                    ),
                                  ),
                                  child: Text(
                                    'Daftar',
                                    style: TextStyles.primary14Regular,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.m),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
