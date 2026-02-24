import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/order/order_controller.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/services/buyer/order/model/order_model.dart';
import 'package:second_story/services/buyer/review/model/review_model.dart';
import 'package:second_story/services/buyer/review/review_repository.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';
import 'order_dialogs.dart';

class OrderCard extends StatefulWidget {
  final OrderModel order;
  final OrderController controller;

  const OrderCard({super.key, required this.order, required this.controller});

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  bool _hasReview = false;

  OrderModel get order => widget.order;
  OrderController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    if (order.status == OrderStatus.completed) {
      _checkReviewStatus();
    }
  }

  Future<void> _checkReviewStatus() async {
    try {
      final reviewRepo = locator<ReviewRepository>();
      final result = await reviewRepo.getReviewByOrderId(order.id);
      result.fold(
        (_) {},
        (review) {
          if (mounted) {
            setState(() {
              _hasReview = review != null;
            });
          }
        },
      );
    } catch (_) {}
  }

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

          Padding(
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
                        Icons.store,
                        size: 14,
                        color: AppColors.colorPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s),
                    Text(
                      order.sellerName ?? 'Toko',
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
          ),


          InkWell(
            onTap: () {
              Get.toNamed(AppRoutes.sellerOrderDetail, arguments: {
                'orderId': order.id,
                'isSeller': false,
              });
            },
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
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          order.item.book.author,
                          style: TextStyles.grey12Regular,
                          maxLines: 1,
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
          ),

          if (order.status == OrderStatus.shipped && order.trackingNumber != null && order.trackingNumber!.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              padding: const EdgeInsets.all(AppSpacing.m),
              decoration: BoxDecoration(
                color: AppColors.colorPurple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_shipping_outlined, size: 16, color: AppColors.colorPurple),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'No. Resi: ',
                    style: TextStyles.dark12SemiBold.copyWith(color: AppColors.colorPurple),
                  ),
                  Expanded(
                    child: Text(
                      order.trackingNumber!,
                      style: TextStyles.dark12SemiBold,
                    ),
                  ),
                ],
              ),
            ),

          if (order.status == OrderStatus.cancelled && order.cancellationReason != null && order.cancellationReason!.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              padding: const EdgeInsets.all(AppSpacing.m),
              decoration: BoxDecoration(
                color: AppColors.colorRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline, size: 16, color: AppColors.colorRed),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'Alasan Pembatalan',
                        style: TextStyles.dark12SemiBold.copyWith(color: AppColors.colorRed),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s),
                  Text(
                    order.cancellationReason!,
                    style: TextStyles.dark12Regular,
                  ),
                ],
              ),
            ),

          Padding(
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

                Row(
                  children: _buildActionButtons(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActionButtons() {
    List<Widget> buttons = [];

    switch (order.status) {
      case OrderStatus.ordered:
      case OrderStatus.packing:
        buttons.add(
          OutlinedButton(
            onPressed: () {

              showCancelOrderDialog(order.id, controller);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorGrey,
              side: const BorderSide(color: AppColors.colorLightGrey),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.l,
                vertical: AppSpacing.s,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Batalkan Pesanan', style: TextStyles.grey14Regular),
          ),
        );
        break;

      case OrderStatus.shipped:
        buttons.add(
          ElevatedButton(
            onPressed: () {
              showConfirmReceivedDialog(order.id, controller);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorPrimary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.l,
                vertical: AppSpacing.s,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Pesanan Diterima', style: TextStyles.white14SemiBold),
          ),
        );
        break;

      case OrderStatus.completed:
        final bookInfo = ReviewBookInfo(
          bookId: order.item.book.id,
          title: order.item.book.title,
          price: order.item.price,
          coverImageUrl: order.item.book.coverImageUrl,
          sellerName: order.sellerName ?? 'Toko',
          sellerId: order.sellerId,
          storeId: order.item.book.sellerId,
        );

        if (_hasReview) {
          buttons.add(
            OutlinedButton(
              onPressed: () {
                Get.toNamed(AppRoutes.viewReview, arguments: {
                  'orderId': order.id,
                  'bookInfo': bookInfo,
                  'viewOnly': true,
                });
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.colorPrimary,
                side: const BorderSide(color: AppColors.colorPrimary),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.l,
                  vertical: AppSpacing.s,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
              ),
              child: Text('Lihat Penilaian', style: TextStyles.primary14Semibold),
            ),
          );
        } else {
          buttons.add(
            OutlinedButton(
              onPressed: () async {
                final result = await Get.toNamed(AppRoutes.createReview, arguments: {
                  'orderId': order.id,
                  'bookInfo': bookInfo,
                });
                if (result == true) {
                  setState(() {
                    _hasReview = true;
                  });
                  controller.refreshOrders();
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.colorPrimary,
                side: const BorderSide(color: AppColors.colorPrimary),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.l,
                  vertical: AppSpacing.s,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
              ),
              child: Text('Beri Penilaian', style: TextStyles.primary14Semibold),
            ),
          );
        }
        break;

      case OrderStatus.cancelled:
        buttons.add(
          OutlinedButton(
            onPressed: () {

            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorPrimary,
              side: const BorderSide(color: AppColors.colorPrimary),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.l,
                vertical: AppSpacing.s,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Beli Lagi', style: TextStyles.primary14Semibold),
          ),
        );
        break;
    }

    return buttons;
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
