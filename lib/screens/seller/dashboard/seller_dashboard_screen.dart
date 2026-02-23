import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/components/verification/verification_banner.dart';
import 'package:second_story/controllers/seller/dashboard/seller_dashboard_controller.dart';
import 'package:second_story/screens/shared/success/success_screen.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'widgets/seller_dashboard_header.dart';
import 'widgets/seller_dashboard_menu.dart';
import 'widgets/seller_dashboard_order_status.dart';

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
          SellerDashboardHeader(controller: controller, store: store),
          const SizedBox(height: AppSpacing.m),
          if (controller.needsVerification)
            _buildVerificationBanner(controller),
          const SizedBox(height: AppSpacing.m),
          SellerDashboardOrderStatus(controller: controller),
          const SizedBox(height: AppSpacing.m),
          SellerDashboardMenu(controller: controller),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _buildVerificationBanner(SellerDashboardController controller) {
    return VerificationBanner(
      message: controller.verificationMessage,
      onTap: controller.navigateToVerification,
    );
  }
}
