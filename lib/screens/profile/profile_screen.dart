import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/routes/app_routes.dart';

import '../../controllers/profile/profile_controller.dart';
import '../../controllers/auth/auth_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final profileController = Get.put(ProfileController());
  final authController = Get.find<AuthController>();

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
    final isAuthenticated = authController.isAuthenticated.value;
    final authUser = authController.currentUser.value;

    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(isAuthenticated, authUser),
          const SizedBox(height: AppSpacing.s),
          _buildBalanceSection(isAuthenticated),
          const SizedBox(height: AppSpacing.s),
          if (isAuthenticated) _buildVerificationSection(),
          if (isAuthenticated) const SizedBox(height: AppSpacing.s),
          if (isAuthenticated) _buildActivitySection(),
          if (isAuthenticated) const SizedBox(height: AppSpacing.s),
          _buildHelpSection(),
          if (isAuthenticated) const SizedBox(height: AppSpacing.s),
          if (isAuthenticated) _buildLogoutButton(),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isAuthenticated, authUser) {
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
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: isAuthenticated && authUser != null
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  authUser.fullName,
                                  style: TextStyles.white16Bold,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '@${authUser.username}',
                                  style: TextStyles.white14Regular,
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

  Widget _buildBalanceSection(bool isAuthenticated) {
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
              onTap: () {
                if (isAuthenticated) {
                  profileController.navigateToBalanceDetail();
                } else {
                  authController.requireAuth();
                }
              },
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
                            isAuthenticated 
                                ? 'Rp ${profileController.userBalance.value.toStringAsFixed(0)}'
                                : 'Masuk untuk melihat saldo',
                            style: isAuthenticated 
                                ? TextStyles.primary16Medium
                                : TextStyles.coolGrey12Regular,
                          ),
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

  Widget _buildVerificationSection() {
    final authUser = authController.currentUser.value;
    if (authUser == null) return const SizedBox.shrink();
    
    final isEmailVerified = authUser.emailVerified;
    final isPhoneVerified = authUser.phoneVerified;
    final isFullyVerified = isEmailVerified && isPhoneVerified;
    
    // Don't show if already fully verified
    if (isFullyVerified) return const SizedBox.shrink();
    
    return Container(
      color: AppColors.colorWhite,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.verified_user,
                  color: AppColors.colorPrimary,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Text(
                    'Verifikasi Akun',
                    style: TextStyles.dark14Medium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Container(
              padding: const EdgeInsets.all(AppSpacing.m),
              decoration: BoxDecoration(
                color: AppColors.colorBackground,
                borderRadius: BorderRadius.circular(AppRadius.medium),
                border: Border.all(
                  color: AppColors.colorPrimary.withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isEmailVerified ? Icons.check_circle : Icons.cancel,
                        color: isEmailVerified ? Colors.green : AppColors.colorGrey,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.s),
                      Expanded(
                        child: Text(
                          'Email ${isEmailVerified ? 'Terverifikasi' : 'Belum Terverifikasi'}',
                          style: TextStyles.dark12Regular,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s),
                  Row(
                    children: [
                      Icon(
                        isPhoneVerified ? Icons.check_circle : Icons.cancel,
                        color: isPhoneVerified ? Colors.green : AppColors.colorGrey,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.s),
                      Expanded(
                        child: Text(
                          'No. HP ${isPhoneVerified ? 'Terverifikasi' : 'Belum Terverifikasi'}',
                          style: TextStyles.dark12Regular,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    'Verifikasi Email dan No. HP untuk meningkatkan keamanan akun dan mendapat akses fitur lengkap',
                    style: TextStyles.grey12Regular,
                  ),
                  const SizedBox(height: AppSpacing.m),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // TODO: Navigate to verification screen
                        Get.snackbar(
                          'Info',
                          'Fitur verifikasi akan segera hadir',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.colorPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                      ),
                      child: Text(
                        'Verifikasi Sekarang',
                        style: TextStyles.white14Regular,
                      ),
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
      onTap: () {
        if (authController.isAuthenticated.value) {
          onTap();
        } else {
          authController.requireAuth();
        }
      },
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

  Widget _buildLogoutButton() {
    return Container(
      color: AppColors.colorWhite,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Get.dialog(
                AlertDialog(
                  title: const Text('Konfirmasi Keluar'),
                  content: const Text('Apakah Anda yakin ingin keluar?'),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () {
                        Get.back();
                        authController.signOut();
                      },
                      child: const Text('Keluar', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade50,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.m,
              ),
            ),
            child: const Text(
              'Keluar',
              style: TextStyle(
                color: Colors.red,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: AppColors.colorTransparent,
      statusBarIconBrightness: Brightness.dark,
    ));
    super.dispose();
  }
}
