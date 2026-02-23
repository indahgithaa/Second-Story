import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/admin/sellers/seller_verification_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/admin_seller_card.dart';
import 'widgets/admin_seller_tab_button.dart';

class AdminSellersScreen extends StatelessWidget {
  const AdminSellersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SellerVerificationController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorPrimary,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(controller),
              _buildFilterTabs(controller),
              Expanded(
                child: _buildSellersList(controller),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(SellerVerificationController controller) {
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kelola Seller',
                      style: TextStyles.white24Bold,
                    ),
                    const SizedBox(height: 4),
                    Obx(() => Text(
                          '${controller.verifications.length} Verifikasi',
                          style: TextStyles.white14Regular.copyWith(
                            color: AppColors.colorWhite.withOpacity(0.9),
                          ),
                        )),
                  ],
                ),
                IconButton(
                  onPressed: controller.refresh,
                  icon: const Icon(
                    Icons.refresh,
                    color: AppColors.colorWhite,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs(SellerVerificationController controller) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Obx(() => Row(
            children: [
              Expanded(
                child: AdminSellerTabButton(
                  label: 'Pending',
                  count: controller.pendingCount,
                  isSelected: controller.selectedTab.value == VerificationTab.pending,
                  onTap: () => controller.setTab(VerificationTab.pending),
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: AdminSellerTabButton(
                  label: 'Approved',
                  count: controller.approvedCount,
                  isSelected: controller.selectedTab.value == VerificationTab.approved,
                  onTap: () => controller.setTab(VerificationTab.approved),
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: AdminSellerTabButton(
                  label: 'Rejected',
                  count: controller.rejectedCount,
                  isSelected: controller.selectedTab.value == VerificationTab.rejected,
                  onTap: () => controller.setTab(VerificationTab.rejected),
                ),
              ),
            ],
          )),
    );
  }

  Widget _buildSellersList(SellerVerificationController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.filteredVerifications.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.store_outlined,
                size: 64,
                color: AppColors.colorGrey.withOpacity(0.5),
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                'Tidak ada seller',
                style: TextStyles.grey14Regular,
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.refresh,
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.m),
          itemCount: controller.filteredVerifications.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s),
          itemBuilder: (context, index) {
            final verification = controller.filteredVerifications[index];
            return AdminSellerCard(
              verification: verification,
              controller: controller,
            );
          },
        ),
      );
    });
  }
}

enum VerificationTab {
  pending,
  approved,
  rejected,
}
