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
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          scrolledUnderElevation: 0,
          shadowColor: Colors.transparent,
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
                    // Show options menu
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
      {'status': OrderStatus.unpaid, 'label': 'Belum Bayar'},
      {'status': OrderStatus.pending, 'label': 'Dibuat'},
      {'status': OrderStatus.packing, 'label': 'Dikemas'},
      {'status': OrderStatus.shipped, 'label': 'Dikirim'},
      {'status': OrderStatus.completed, 'label': 'Selesai'},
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
                          : Colors.transparent,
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with seller name and status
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
                    color: _getStatusColor(order.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppRadius.small),
                  ),
                  child: Text(
                    order.status.label,
                    style: TextStyles.dark12SemiBold.copyWith(
                      color: _getStatusColor(order.status),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Product info
          InkWell(
            onTap: () {
              // Navigate to order detail
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.m,
                vertical: AppSpacing.s,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Book image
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
                  
                  // Book info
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
          
          // Footer with total and action buttons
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
      case OrderStatus.unpaid:
        buttons.add(
          OutlinedButton(
            onPressed: () {
              // Navigate to payment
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
            child: Text('Bayar', style: TextStyles.primary14Semibold),
          ),
        );
        break;
        
      case OrderStatus.pending:
      case OrderStatus.packing:
        buttons.add(
          OutlinedButton(
            onPressed: () {
              // Show cancel confirmation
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
              controller.confirmReceived(order.id);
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
              // Navigate to review page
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
            child: Text('Beri Ulasan', style: TextStyles.primary14Semibold),
          ),
        );
        break;
        
      case OrderStatus.cancelled:
        buttons.add(
          OutlinedButton(
            onPressed: () {
              // Navigate to book detail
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

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.unpaid:
        return const Color(0xFFF44336); // Red
      case OrderStatus.pending:
        return const Color(0xFFFF9800); // Orange
      case OrderStatus.packing:
        return const Color(0xFF2196F3); // Blue
      case OrderStatus.shipped:
        return const Color(0xFF9C27B0); // Purple
      case OrderStatus.completed:
        return const Color(0xFF4CAF50); // Green
      case OrderStatus.cancelled:
        return AppColors.colorGrey; // Grey
    }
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
                color: Color(0xFFFF9800),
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
                        backgroundColor: const Color(0xFFF44336),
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
