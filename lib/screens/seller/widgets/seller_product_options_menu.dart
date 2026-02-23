import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/seller/seller_product_controller.dart';
import '../../../styles/app_colors.dart';
import '../../../styles/app_sizes.dart';

void showSellerProductOptionsMenu(BuildContext context, SellerProductController controller) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.colorWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.large)),
    ),
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Muat Ulang'),
            onTap: () {
              Get.back();
              controller.refreshProducts();
            },
          ),
          const SizedBox(height: AppSpacing.s),
        ],
      ),
    ),
  );
}
