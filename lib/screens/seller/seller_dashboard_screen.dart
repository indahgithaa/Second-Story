import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../components/badge/seller_badge.dart';
import '../../components/verification/verification_banner.dart';
import '../../controllers/seller/seller_dashboard_controller.dart';
import '../../controllers/auth/auth_controller.dart';
import '../../screens/main_screen.dart';
import '../../screens/success/success_screen.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

class SellerDashboardScreen extends StatelessWidget {
  const SellerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SellerDashboardController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorPrimary,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        body: SafeArea(
          child: Obx(() => _buildBody(controller)),
        ),
      ),
    );
  }

  Widget _buildBody(SellerDashboardController controller) {
    if (controller.isLoadingStore.value) {
      return const Center(child: CircularProgressIndicator());
    }

    final store = controller.store.value;
    if (store == null) {
      return const Center(child: Text('Toko tidak ditemukan'));
    }

    if (controller.showTrustedSellerCongrats.value) {
      controller.showTrustedSellerCongrats.value = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.to(() => SuccessScreen(
              title: 'Selamat, Kamu berhasil menjadi Trusted Seller!',
              description:
                  'Kamu berhasil meraih performa yang baik. Dapatkan pesanan lebih banyak dan keuntungan menarik lainnya untuk meningkatkan penjualan Anda!',
              buttonText: 'Lanjutkan',
              onButtonPressed: () => Get.back(),
            ));
      });
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(controller, store),
          const SizedBox(height: AppSpacing.m),
          if (controller.needsVerification)
            _buildVerificationBanner(controller),
          const SizedBox(height: AppSpacing.m),
          _buildStatusPesananSection(controller),
          const SizedBox(height: AppSpacing.m),
          _buildMenuSection(controller),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _buildHeader(SellerDashboardController controller, store) {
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

  Widget _buildVerificationBanner(SellerDashboardController controller) {
    return VerificationBanner(
      message: controller.verificationMessage,
      onTap: controller.navigateToVerification,
    );
  }

  Widget _buildStatusPesananSection(SellerDashboardController controller) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Column(
        children: [

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Status Pesanan',
                style: TextStyles.dark16SemiBold,
              ),
              InkWell(
                onTap: controller.navigateToOrderHistory,
                child: Row(
                  children: [
                    Text(
                      'Riwayat Penjualan',
                      style: TextStyles.grey14Regular,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    const Icon(Icons.chevron_right, color: AppColors.colorGrey, size: 20),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),

          Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatusCard(
                controller.needsConfirmationCount.value,
                'Perlu\nDikonfirmasi',
                controller.navigateToNeedsConfirmation,
              ),
              _buildStatusCard(
                controller.needsShipmentCount.value,
                'Perlu\nDikirim',
                controller.navigateToNeedsShipment,
              ),
              _buildStatusCard(
                controller.cancelledCount.value,
                'Dibatalkan',
                controller.navigateToCancelled,
              ),
              _buildStatusCard(
                controller.needsReviewReplyCount.value,
                'Penilaian Perlu\nDibalas',
                controller.navigateToNeedsReviewReply,
              ),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildStatusCard(int count, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s, horizontal: AppSpacing.xs),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyles.dark24Bold.copyWith(
                color: count == 0 ? AppColors.colorGrey : AppColors.colorPrimary,
                fontSize: 32,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              height: 32,
              child: Text(
                label,
                style: TextStyles.grey12Regular,
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(SellerDashboardController controller) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMenuItem(
                Icons.inventory,
                'Etalase Buku',
                AppColors.colorPrimary,
                controller.navigateToProducts,
              ),
              _buildMenuItem(
                Icons.account_balance_wallet,
                'Keuangan',
                AppColors.colorOrange,
                controller.navigateToFinance,
              ),
              _buildMenuItem(
                Icons.bar_chart,
                'Performa Toko',
                AppColors.colorRed,
                controller.navigateToPerformance,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            label,
            style: TextStyles.dark12Regular,
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    );
  }

}
