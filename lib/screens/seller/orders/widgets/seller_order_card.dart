import 'package:flutter/material.dart';
import 'package:second_story/controllers/seller/orders/seller_order_controller.dart';
import 'package:second_story/services/buyer/order/model/order_model.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';
import 'seller_order_action_buttons.dart';

class SellerOrderCard extends StatelessWidget {
  final OrderModel order;
  final SellerOrderController controller;

  const SellerOrderCard({
    super.key,
    required this.order,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          _buildBookInfo(),
          _buildOrderDetails(),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.m,
        AppSpacing.m,
        AppSpacing.s,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.colorPrimary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(
                  Icons.person,
                  size: 14,
                  color: AppColors.colorPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Text(
                order.shippingAddress?.recipientName ?? 'Pembeli',
                style: TextStyles.dark14Semibold,
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.m,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: (_getStatusColor(order.status) ?? AppColors.colorGrey).withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            child: Text(
              order.status.label,
              style: TextStyles.dark12SemiBold.copyWith(
                color: _getStatusColor(order.status) ?? AppColors.colorGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookInfo() {
    return InkWell(
      onTap: () => controller.checkDetails(order.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 60,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.colorBackground,
                borderRadius: BorderRadius.circular(AppRadius.medium),
                image: order.item.book.coverImageUrl != null
                    ? DecorationImage(
                        image: NetworkImage(order.item.book.coverImageUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: order.item.book.coverImageUrl == null
                  ? const Icon(
                      Icons.book,
                      color: AppColors.colorGrey,
                      size: 24,
                    )
                  : null,
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.item.book.title,
                    style: TextStyles.dark14Semibold,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    FormatterUtil.formatPrice(order.item.price),
                    style: TextStyles.dark14Semibold,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderDetails() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'No. Pesanan',
                style: TextStyles.grey12Regular,
              ),
              Text(
                order.id,
                style: TextStyles.dark12SemiBold,
              ),
            ],
          ),
          if (order.messageForSeller != null && order.messageForSeller!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pesan',
                  style: TextStyles.grey12Regular,
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Text(
                    order.messageForSeller!,
                    style: TextStyles.dark12Regular,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.s,
        AppSpacing.m,
        AppSpacing.m,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Pesanan',
                style: TextStyles.grey12Regular,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                FormatterUtil.formatPrice(order.total),
                style: TextStyles.primary16Semibold,
              ),
            ],
          ),
          SellerOrderActionButtons(order: order, controller: controller),
        ],
      ),
    );
  }

  Color? _getStatusColor(OrderStatus? status) {
    if (status == null) return null;
    switch (status) {
      case OrderStatus.ordered:
        return AppColors.colorOrange;
      case OrderStatus.packing:
        return AppColors.colorBlue;
      case OrderStatus.shipped:
        return AppColors.colorPurple;
      case OrderStatus.completed:
        return AppColors.colorGreen;
      case OrderStatus.cancelled:
        return AppColors.colorGrey;
    }
  }
}
