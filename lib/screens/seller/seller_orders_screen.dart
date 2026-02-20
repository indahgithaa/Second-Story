import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/seller/seller_order_controller.dart';
import '../../services/order/model/order_model.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/formatter_util.dart';

class SellerOrdersScreen extends StatelessWidget {
  const SellerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SellerOrderController());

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
          title: Obx(() {
            if (controller.isSearchVisible.value) {
              return Padding(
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
                          autofocus: true,
                          onChanged: (value) => controller.searchOrders(value),
                          textAlignVertical: TextAlignVertical.center,
                          decoration: InputDecoration(
                            hintText: 'Cari pesanan...',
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
                        _showOptionsMenu(context, controller);
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              );
            } else {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pesanan Saya',
                    style: TextStyles.dark18Semibold,
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.search,
                          color: AppColors.colorPrimary,
                        ),
                        onPressed: () => controller.toggleSearchVisibility(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: AppSpacing.s),
                      IconButton(
                        icon: const Icon(
                          Icons.more_vert,
                          color: AppColors.colorPrimary,
                        ),
                        onPressed: () {
                          _showOptionsMenu(context, controller);
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ],
              );
            }
          }),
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
                    const SizedBox(height: AppSpacing.m),
                    ElevatedButton(
                      onPressed: () => controller.loadOrders(),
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
                      'Pesanan dari pembeli akan muncul di sini',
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

  Widget _buildFilterTabs(SellerOrderController controller) {
    final filters = [
      {'status': OrderStatus.ordered, 'label': 'Perlu Dikonfirmasi'},
      {'status': OrderStatus.packing, 'label': 'Dikemas'},
      {'status': OrderStatus.shipped, 'label': 'Dikirim'},
      {'status': OrderStatus.completed, 'label': 'Selesai'},
      {'status': OrderStatus.cancelled, 'label': 'Pembatalan'},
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

  Widget _buildOrderCard(OrderModel order, SellerOrderController controller) {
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
          ),


          InkWell(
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
          ),


          Padding(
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

                _buildActionButtons(order, controller),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(OrderModel order, SellerOrderController controller) {
    if (order.status == OrderStatus.ordered) {
      return Row(
        children: [
          OutlinedButton(
            onPressed: () => controller.rejectOrder(order.id),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorRed,
              side: const BorderSide(color: AppColors.colorRed),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.m,
                vertical: AppSpacing.s,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Tolak', style: TextStyles.dark14Semibold.copyWith(color: AppColors.colorRed)),
          ),
          const SizedBox(width: AppSpacing.s),
          ElevatedButton(
            onPressed: () => controller.confirmOrder(order.id),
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
            child: Text('Konfirmasi', style: TextStyles.white14SemiBold),
          ),
        ],
      );
    }

    String buttonText;
    VoidCallback onPressed;
    bool isPrimary = false;

    switch (order.status) {
      case OrderStatus.packing:
        buttonText = 'Atur Pengiriman';
        onPressed = () => controller.arrangeShipping(order.id);
        isPrimary = true;
        break;

      case OrderStatus.shipped:
        buttonText = 'Hubungi Pembeli';
        onPressed = () => controller.contactBuyer(order.id);
        break;

      case OrderStatus.completed:
      case OrderStatus.cancelled:
        buttonText = 'Periksa Rincian';
        onPressed = () => controller.checkDetails(order.id);
        break;

      default:
        buttonText = 'Periksa Rincian';
        onPressed = () => controller.checkDetails(order.id);
        break;
    }

    if (isPrimary) {
      return ElevatedButton(
        onPressed: onPressed,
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
        child: Text(buttonText, style: TextStyles.white14SemiBold),
      );
    } else {
      return OutlinedButton(
        onPressed: onPressed,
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
        child: Text(buttonText, style: TextStyles.primary14Semibold),
      );
    }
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

  void _showOptionsMenu(BuildContext context, SellerOrderController controller) {
    showModalBottomSheet(
      context: context,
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
}
