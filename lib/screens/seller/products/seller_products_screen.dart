import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/seller/products/seller_product_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/seller_product_add_button.dart';
import 'widgets/seller_product_app_bar_title.dart';
import 'widgets/seller_product_card.dart';
import 'widgets/seller_product_filter_tabs.dart';

class SellerProductsScreen extends StatelessWidget {
  const SellerProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SellerProductController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorWhite,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        appBar: AppBar(
          backgroundColor: AppColors.colorWhite,
          surfaceTintColor: AppColors.colorWhite,
          scrolledUnderElevation: 0,
          shadowColor: AppColors.colorTransparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.colorPrimary,
            ),
            onPressed: () => Get.back(),
          ),
          toolbarHeight: 56,
          title: SellerProductAppBarTitle(controller: controller),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(44),
            child: SellerProductFilterTabs(controller: controller),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.errorMessage.value.isNotEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.l),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 64,
                            color: AppColors.colorGrey,
                          ),
                          const SizedBox(height: AppSpacing.m),
                          Text(
                            controller.errorMessage.value,
                            style: TextStyles.dark16Regular,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.m),
                          ElevatedButton(
                            onPressed: () => controller.loadProducts(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.colorPrimary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.l,
                                vertical: AppSpacing.m,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppRadius.medium),
                              ),
                            ),
                            child: Text('Coba Lagi', style: TextStyles.white14SemiBold),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (controller.filteredProducts.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.l),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.inventory_2_outlined,
                            size: 64,
                            color: AppColors.colorGrey,
                          ),
                          const SizedBox(height: AppSpacing.m),
                          Text(
                            'Belum ada buku',
                            style: TextStyles.dark18Semibold,
                          ),
                          const SizedBox(height: AppSpacing.s),
                          Text(
                            'Buku yang kamu tambahkan akan muncul di sini',
                            style: TextStyles.grey14Regular,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => controller.refreshProducts(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                    itemCount: controller.filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = controller.filteredProducts[index];
                      return SellerProductCard(product: product, controller: controller);
                    },
                  ),
                );
              }),
            ),
            SellerProductAddButton(controller: controller),
          ],
        ),
      ),
    );
  }
}
