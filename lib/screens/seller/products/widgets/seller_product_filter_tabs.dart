import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/seller/products/seller_product_controller.dart';
import 'package:second_story/services/seller/products/model/seller_product_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';

class SellerProductFilterTabs extends StatelessWidget {
  final SellerProductController controller;

  const SellerProductFilterTabs({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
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
      child: GetBuilder<SellerProductController>(
        builder: (ctrl) {
          final filters = [
            {
              'status': null,
              'label': 'Semua',
              'count': ctrl.products.length,
            },
            {
              'status': ProductStatus.underReview,
              'label': 'Sedang Diperiksa',
              'count': ctrl.getStatusCount(ProductStatus.underReview),
            },
            {
              'status': ProductStatus.active,
              'label': 'Aktif',
              'count': ctrl.getStatusCount(ProductStatus.active),
            },
            {
              'status': ProductStatus.ordered,
              'label': 'Dipesan',
              'count': ctrl.getStatusCount(ProductStatus.ordered),
            },
            {
              'status': ProductStatus.sold,
              'label': 'Terjual',
              'count': ctrl.getStatusCount(ProductStatus.sold),
            },
            {
              'status': ProductStatus.rejected,
              'label': 'Ditolak',
              'count': ctrl.getStatusCount(ProductStatus.rejected),
            },
            {
              'status': ProductStatus.archived,
              'label': 'Diarsipkan',
              'count': ctrl.getStatusCount(ProductStatus.archived),
            },
          ];

          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
            itemCount: filters.length,
            separatorBuilder: (context, index) => const SizedBox(width: 0),
            itemBuilder: (context, index) {
              final filter = filters[index];
              final status = filter['status'] as ProductStatus?;
              final label = filter['label'] as String;
              final count = filter['count'] as int;
              final isSelected = ctrl.selectedStatus.value == status;

              return InkWell(
                onTap: () => ctrl.filterByStatus(status),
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
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: label,
                          style: isSelected
                              ? TextStyles.primary14Semibold
                              : TextStyles.grey14Regular,
                        ),
                        TextSpan(
                          text: ' ($count)',
                          style: isSelected
                              ? TextStyles.primary12Regular.copyWith(fontSize: 11)
                              : TextStyles.grey12Regular.copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
