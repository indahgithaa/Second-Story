import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/routes/app_routes.dart';

import '../../controllers/profile/profile_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
// import '../../utils/formatter_util.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final profileController = Get.put(ProfileController());

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorPrimary,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        body: SafeArea(
          child: Obx(() => _buildBody()),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (profileController.isLoadingUser.value) {
      return const Center(child: CircularProgressIndicator());
    }

    final user = profileController.currentUser.value;
    if (user == null) {
      return const Center(child: Text('User not found'));
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(user),
          const SizedBox(height: AppSpacing.s),
          _buildBalanceSection(),
          const SizedBox(height: AppSpacing.s),
          _buildActivitySection(),
          const SizedBox(height: AppSpacing.s),
          _buildHelpSection(),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _buildHeader(user) {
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
                          onTap: () => profileController.navigateToSellBooks(),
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
                                Text(
                                  'Jual Buku',
                                  style: TextStyles.primary14Regular,
                                ),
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
                      onPressed: () {},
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
                          child: user.profileImageUrl != null
                              ? ClipOval(
                                  child: Image.network(
                                    user.profileImageUrl!,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : const Icon(
                                  Icons.person,
                                  size: 40,
                                  color: AppColors.colorGrey,
                                ),
                        ),
                        // Positioned(
                        //   bottom: 0,
                        //   right: 0,
                        //   child: GestureDetector(
                        //     onTap: () => profileController.navigateToEditProfile(),
                        //     child: Container(
                        //       padding: const EdgeInsets.all(6),
                        //       decoration: const BoxDecoration(
                        //         color: AppColors.colorSecondary,
                        //         shape: BoxShape.circle,
                        //       ),
                        //       child: const Icon(
                        //         Icons.edit,
                        //         size: 16,
                        //         color: AppColors.colorWhite,
                        //       ),
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            onPressed: () => Get.toNamed(AppRoutes.login),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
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

  Widget _buildBalanceSection() {
    return Container(
      color: AppColors.colorWhite,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Keuangan',
              style: TextStyles.dark14Medium,
            ),
            const SizedBox(height: AppSpacing.s),
            InkWell(
              onTap: () => profileController.navigateToBalanceDetail(),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/wallet.png',
                      width: 40,
                      height: 40,
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Saldo Saya',
                            style: TextStyles.dark14Regular,
                          ),
                          const SizedBox(height: 4),
                          Text(
                              'Masuk untuk melihat saldo',
                              style: TextStyles.coolGrey12Regular,
                          ),
                          // Obx(() {
                          // final balance = profileController.userBalance.value;
                          //   return Text(
                          //     'Masuk untuk melihat saldo',
                          // FormatterUtil.formatPrice(balance),
                          //     style: TextStyles.coolGrey12Regular,
                          //   );
                          // }),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: AppColors.colorGrey,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivitySection() {
    return Container(
      color: AppColors.colorWhite,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aktivitas Saya',
              style: TextStyles.dark14Medium,
            ),
            const SizedBox(height: AppSpacing.s),
            Row(
              children: [
                Expanded(
                  child: _buildActivityCard(
                    icon: Icons.favorite_border,
                    title: 'Favorit Saya',
                    onTap: () => profileController.navigateToFavorites(),
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: _buildActivityCard(
                    icon: Icons.rate_review_outlined,
                    title: 'Ulasan Saya',
                    onTap: () => profileController.navigateToReviews(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.colorBackground,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: AppColors.colorPrimary,
              size: 24,
            ),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Text(
                title,
                style: TextStyles.dark14Regular,
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.colorGrey,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpSection() {
    return Container(
      color: AppColors.colorWhite,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bantuan',
              style: TextStyles.dark14Medium,
            ),
            const SizedBox(height: AppSpacing.s),
            _buildHelpItem(
              icon: Icons.help_outline,
              title: 'Panduan Aplikasi',
              onTap: () => profileController.navigateToGuide(),
              showDivider: true,
            ),
            _buildHelpItem(
              icon: Icons.headset_mic_outlined,
              title: 'Hubungi Kami',
              onTap: () => profileController.navigateToContactUs(),
              showDivider: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required bool showDivider,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: AppColors.colorDark,
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyles.dark14Regular,
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.colorGrey,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Container(
            height: 1,
            color: AppColors.colorBackground,
          ),
      ],
    );
  }

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));
    super.dispose();
  }
}
