import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/order/order_controller.dart';
import '../../services/order/model/order_model.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/formatter_util.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OrderController());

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
            child: _buildFilterTabs(controller),
          ),
        ),
        body: Obx(() {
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
                  ],
                ),
              ),
            );
          }

          if (controller.filteredOrders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      size: 64,
                      color: AppColors.colorGrey,
                    ),
                    const SizedBox(height: AppSpacing.m),
                    Text(
                      'Belum ada pesanan',
                      style: TextStyles.dark18Semibold,
                    ),
                    const SizedBox(height: AppSpacing.s),
                    Text(
                      'Pesanan kamu akan muncul di sini',
                      style: TextStyles.grey14Regular,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => controller.refreshOrders(),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              itemCount: controller.filteredOrders.length,
              itemBuilder: (context, index) {
                final order = controller.filteredOrders[index];
                return _buildOrderCard(order, controller);
              },
            ),
          );
        }),
      ),
    );
  }

  Widget _buildFilterTabs(OrderController controller) {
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

  Widget _buildOrderCard(OrderModel order, OrderController controller) {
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
                  children: _buildActionButtons(order, controller),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActionButtons(OrderModel order, OrderController controller) {
    List<Widget> buttons = [];

    switch (order.status) {
      case OrderStatus.ordered:
      case OrderStatus.packing:
        buttons.add(
          OutlinedButton(
            onPressed: () {

              _showCancelOrderDialog(order.id, controller);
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
              _showConfirmReceivedDialog(order.id, controller);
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
            child: Text('Beri Penilaian', style: TextStyles.primary14Semibold),
          ),
        );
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

  void _showConfirmReceivedDialog(String orderId, OrderController controller) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: AppColors.colorGreen,
                size: 48,
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                'Terima Pesanan?',
                style: TextStyles.dark18Semibold,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.s),
              Text(
                'Pastikan pesanan sudah diterima dengan baik',
                style: TextStyles.grey14Regular,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.l),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.colorGrey,
                        side: const BorderSide(color: AppColors.colorLightGrey),
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                      ),
                      child: Text('Belum', style: TextStyles.grey14Regular),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        controller.confirmReceived(orderId);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.colorGreen,
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                      ),
                      child: Text('Ya, Terima', style: TextStyles.white14SemiBold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCancelOrderDialog(String orderId, OrderController controller) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.colorOrange,
                size: 48,
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                'Batalkan Pesanan?',
                style: TextStyles.dark18Semibold,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.s),
              Text(
                'Pesanan yang dibatalkan tidak dapat dikembalikan',
                style: TextStyles.grey14Regular,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.l),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.colorGrey,
                        side: const BorderSide(color: AppColors.colorLightGrey),
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                      ),
                      child: Text('Tidak', style: TextStyles.grey14Regular),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        controller.cancelOrder(orderId);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.colorRed,
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                      ),
                      child: Text('Ya, Batalkan', style: TextStyles.white14SemiBold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
