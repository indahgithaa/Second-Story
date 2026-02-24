import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/order/order_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/order_card.dart';
import 'package:second_story/components/state/state_message.dart';

import 'widgets/order_filter_tabs.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OrderController(), permanent: true);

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
          automaticallyImplyLeading: false,
          toolbarHeight: 56,
          title: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.colorWhite,
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      border: Border.all(
                        color: AppColors.colorPrimary,
                        width: 1,
                      ),
                    ),
                    child: TextField(
                      onChanged: (value) => controller.searchOrders(value),
                      textAlignVertical: TextAlignVertical.center,
                      decoration: InputDecoration(
                        hintText: 'Cari pesanan kamu...',
                        hintStyle: TextStyles.coolGrey14Regular,
                        isDense: true,
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.colorPrimary,
                          size: 20,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.m,
                        ),
                      ),
                      style: TextStyles.dark14Regular,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                IconButton(
                  icon: const Icon(
                    Icons.more_vert,
                    color: AppColors.colorPrimary,
                  ),
                  onPressed: () {

                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(44),
            child: OrderFilterTabs(controller: controller),
          ),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return StateMessage.error(title: controller.errorMessage.value);
          }

          if (controller.filteredOrders.isEmpty) {
            return const StateMessage.empty(
              title: 'Belum ada pesanan',
              subtitle: 'Pesanan kamu akan muncul di sini',
            );
          }

          return RefreshIndicator(
            onRefresh: () => controller.refreshOrders(),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              itemCount: controller.filteredOrders.length,
              itemBuilder: (context, index) {
                final order = controller.filteredOrders[index];
                return OrderCard(order: order, controller: controller);
              },
            ),
          );
        }),
      ),
    );
  }
}
