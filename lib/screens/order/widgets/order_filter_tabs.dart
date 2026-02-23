import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/order/order_controller.dart';
import '../../../services/order/model/order_model.dart';
import '../../../styles/app_colors.dart';
import '../../../styles/app_sizes.dart';
import '../../../styles/text_styles.dart';

class OrderFilterTabs extends StatelessWidget {
  final OrderController controller;

  const OrderFilterTabs({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final filters = [
      {'status': null, 'label': 'Semua'},
      {'status': OrderStatus.ordered, 'label': 'Dipesan'},
      {'status': OrderStatus.packing, 'label': 'Dikemas'},
      {'status': OrderStatus.shipped, 'label': 'Dikirim'},
      {'status': OrderStatus.completed, 'label': 'Selesai'},
      {'status': OrderStatus.cancelled, 'label': 'Dibatalkan'},
    ];

    return Container(
      height: 44,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.colorLightGrey,
            width: 1,
          ),
        ),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final status = filter['status'] as OrderStatus?;
          final label = filter['label'] as String;

          return Obx(() {
            final isSelected = controller.selectedStatus.value == status;

            return InkWell(
              onTap: () => controller.filterByStatus(status),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected
                          ? AppColors.colorPrimary
                          : AppColors.colorTransparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  label,
                  style: isSelected
                      ? TextStyles.primary14Semibold
                      : TextStyles.grey14Regular,
                ),
              ),
            );
          });
        },
      ),
    );
  }
}
