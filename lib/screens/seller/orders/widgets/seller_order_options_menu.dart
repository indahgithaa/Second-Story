import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/seller/orders/seller_order_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';

void showSellerOrderOptionsMenu(BuildContext context, SellerOrderController controller) {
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
            leading: const Icon(Icons.filter_list),
            title: const Text('Filter Pesanan'),
            onTap: () {
              Get.back();
            },
          ),
          ListTile(
            leading: const Icon(Icons.sort),
            title: const Text('Urutkan'),
            onTap: () {
              Get.back();
            },
          ),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Muat Ulang'),
            onTap: () {
              Get.back();
              controller.refreshOrders();
            },
          ),
          const SizedBox(height: AppSpacing.s),
        ],
      ),
    ),
  );
}
