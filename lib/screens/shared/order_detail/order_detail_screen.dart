import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/services/buyer/order/model/order_model.dart';
import 'package:second_story/services/buyer/order/order_repository.dart';
import 'package:second_story/services/seller/orders/seller_order_repository.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/utils/formatter_util.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  OrderModel? order;
  bool isLoading = true;
  String errorMessage = '';
  bool isSeller = false;
  String? storeId;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    final args = Get.arguments;
    String? orderId;

    if (args is String) {
      orderId = args;
    } else if (args is Map) {
      orderId = args['orderId'] as String?;
      isSeller = args['isSeller'] as bool? ?? false;
      storeId = args['storeId'] as String?;
    }

    if (orderId == null) {
      setState(() {
        errorMessage = 'ID Pesanan tidak ditemukan';
        isLoading = false;
      });
      return;
    }

    setState(() => isLoading = true);

    if (isSeller && storeId != null) {
      final repo = locator<SellerOrderRepository>();
      final result = await repo.getSellerOrderById(storeId: storeId!, orderId: orderId);
      result.fold(
        (error) => setState(() {
          errorMessage = error.message;
          isLoading = false;
        }),
        (data) => setState(() {
          order = data;
          isLoading = false;
        }),
      );
    } else {
      final repo = locator<OrderRepository>();
      final result = await repo.getOrderById(orderId);
      result.fold(
        (error) => setState(() {
          errorMessage = error.message;
          isLoading = false;
        }),
        (data) => setState(() {
          order = data;
          isLoading = false;
        }),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
            onPressed: () => Get.back(),
          ),
          title: Text('Detail Pesanan', style: TextStyles.dark18Semibold),
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.colorGrey),
            const SizedBox(height: AppSpacing.m),
            Text(errorMessage, style: TextStyles.dark16Regular),
          ],
        ),
      );
    }
    if (order == null) {
      return const Center(child: Text('Pesanan tidak ditemukan'));
    }

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatusHeader(),
                _buildBookInfo(),
                _buildDivider(),
                _buildOrderInfo(),
                _buildDivider(),
                _buildShippingInfo(),
                _buildDivider(),
                _buildPaymentSummary(),
                _buildDivider(),
                _buildProgressTracking(),
                const SizedBox(height: AppSpacing.l),
              ],
            ),
          ),
        ),
        _buildBottomButton(),
      ],
    );
  }

  Widget _buildStatusHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      color: AppColors.colorWhite,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Status Pesanan', style: TextStyles.grey12Regular),
              const SizedBox(height: AppSpacing.xs),
              Text(order!.status.label, style: TextStyles.dark18Semibold),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.s),
            decoration: BoxDecoration(
              color: _getStatusColor(order!.status).withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            child: Text(
              order!.status.label,
              style: TextStyles.dark14Semibold.copyWith(color: _getStatusColor(order!.status)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookInfo() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      color: AppColors.colorWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.store, size: 16, color: AppColors.colorPrimary),
              const SizedBox(width: AppSpacing.s),
              Text(
                isSeller
                    ? (order!.shippingAddress?.recipientName ?? 'Pembeli')
                    : (order!.sellerName ?? 'Toko'),
                style: TextStyles.dark14Semibold,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 70,
                height: 90,
                decoration: BoxDecoration(
                  color: AppColors.colorBackground,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  image: order!.item.book.coverImageUrl != null
                      ? DecorationImage(
                          image: NetworkImage(order!.item.book.coverImageUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: order!.item.book.coverImageUrl == null
                    ? const Icon(Icons.book, color: AppColors.colorGrey, size: 28)
                    : null,
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order!.item.book.title, style: TextStyles.dark14Semibold, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: AppSpacing.xs),
                    Text(order!.item.book.author, style: TextStyles.grey12Regular),
                    const SizedBox(height: AppSpacing.s),
                    Text('${order!.item.quantity}x ${FormatterUtil.formatPrice(order!.item.price)}', style: TextStyles.dark14Semibold),
                  ],
                ),
              ),
            ],
          ),
          if (order!.messageForSeller != null && order!.messageForSeller!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.m),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.m),
              decoration: BoxDecoration(
                color: AppColors.colorBackground,
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pesan untuk Penjual', style: TextStyles.grey12Regular),
                  const SizedBox(height: AppSpacing.xs),
                  Text(order!.messageForSeller!, style: TextStyles.dark14Regular),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderInfo() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      color: AppColors.colorWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Informasi Pesanan', style: TextStyles.dark14Semibold),
          const SizedBox(height: AppSpacing.m),
          _buildInfoRow('No. Pesanan', order!.id),
          const SizedBox(height: AppSpacing.s),
          _buildInfoRow('Tanggal Pesanan', FormatterUtil.formatDateTime(order!.createdAt)),
          if (order!.shippingMethod != null) ...[
            const SizedBox(height: AppSpacing.s),
            _buildInfoRow('Metode Pengiriman', order!.shippingMethod!),
          ],
          if (order!.paymentMethod != null) ...[
            const SizedBox(height: AppSpacing.s),
            _buildInfoRow('Metode Pembayaran', order!.paymentMethod!),
          ],
          if (order!.trackingNumber != null && order!.trackingNumber!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s),
            _buildInfoRow('No. Resi', order!.trackingNumber!),
          ],
          if (order!.voucherCode != null) ...[
            const SizedBox(height: AppSpacing.s),
            _buildInfoRow('Kode Voucher', order!.voucherCode!),
          ],
        ],
      ),
    );
  }

  Widget _buildShippingInfo() {
    if (order!.shippingAddress == null) return const SizedBox.shrink();
    final addr = order!.shippingAddress!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      color: AppColors.colorWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Alamat Pengiriman', style: TextStyles.dark14Semibold),
          const SizedBox(height: AppSpacing.m),
          Text(addr.recipientName, style: TextStyles.dark14Medium),
          const SizedBox(height: AppSpacing.xs),
          Text(addr.phoneNumber, style: TextStyles.grey12Regular),
          const SizedBox(height: AppSpacing.xs),
          Text(addr.fullAddress, style: TextStyles.grey12Regular),
        ],
      ),
    );
  }

  Widget _buildPaymentSummary() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      color: AppColors.colorWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Rincian Pembayaran', style: TextStyles.dark14Semibold),
          const SizedBox(height: AppSpacing.m),
          _buildInfoRow('Subtotal', FormatterUtil.formatPrice(order!.subtotal)),
          const SizedBox(height: AppSpacing.s),
          _buildInfoRow('Ongkos Kirim', FormatterUtil.formatPrice(order!.shippingCost)),
          const SizedBox(height: AppSpacing.s),
          _buildInfoRow('Biaya Layanan', FormatterUtil.formatPrice(order!.serviceFee)),
          if (order!.discount > 0) ...[
            const SizedBox(height: AppSpacing.s),
            _buildInfoRow('Diskon', '-${FormatterUtil.formatPrice(order!.discount)}', valueColor: AppColors.colorGreen),
          ],
          const SizedBox(height: AppSpacing.m),
          const Divider(height: 1, color: AppColors.colorLightGrey),
          const SizedBox(height: AppSpacing.m),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: TextStyles.dark16SemiBold),
              Text(FormatterUtil.formatPrice(order!.total), style: TextStyles.primary16Semibold),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressTracking() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      color: AppColors.colorWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Riwayat Pesanan', style: TextStyles.dark14Semibold),
          const SizedBox(height: AppSpacing.m),
          ..._buildTrackingSteps(),
        ],
      ),
    );
  }

  List<Widget> _buildTrackingSteps() {
    final steps = <_TrackingStep>[];

    if (order!.status == OrderStatus.cancelled && order!.cancelledAt != null) {
      steps.add(_TrackingStep(
        title: 'Pesanan Dibatalkan',
        subtitle: order!.cancellationReason ?? 'Pesanan dibatalkan',
        date: order!.cancelledAt!,
        color: AppColors.colorRed,
        isActive: true,
      ));
    }
    if (order!.status == OrderStatus.completed && order!.completedAt != null) {
      steps.add(_TrackingStep(
        title: 'Pesanan Selesai',
        subtitle: 'Pesanan telah selesai',
        date: order!.completedAt!,
        color: AppColors.colorGreen,
        isActive: true,
      ));
    }
    if ((order!.status == OrderStatus.shipped || order!.status == OrderStatus.completed) && order!.trackingNumber != null) {
      steps.add(_TrackingStep(
        title: 'Pesanan Dikirim',
        subtitle: 'No. Resi: ${order!.trackingNumber}',
        date: order!.updatedAt,
        color: AppColors.colorPurple,
        isActive: order!.status == OrderStatus.shipped,
      ));
    }
    if (order!.status.index >= OrderStatus.packing.index && order!.status != OrderStatus.cancelled) {
      steps.add(_TrackingStep(
        title: 'Pesanan Dikemas',
        subtitle: 'Penjual sedang menyiapkan pesanan',
        date: order!.updatedAt,
        color: AppColors.colorBlue,
        isActive: order!.status == OrderStatus.packing,
      ));
    }
    steps.add(_TrackingStep(
      title: 'Pesanan Dibuat',
      subtitle: 'Pesanan berhasil dibuat',
      date: order!.createdAt,
      color: AppColors.colorOrange,
      isActive: order!.status == OrderStatus.ordered,
    ));

    return steps.asMap().entries.map((entry) {
      final index = entry.key;
      final step = entry.value;
      final isLast = index == steps.length - 1;

      return _buildTrackingStepWidget(step, isLast);
    }).toList();
  }

  Widget _buildTrackingStepWidget(_TrackingStep step, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: step.isActive ? step.color : step.color.withOpacity(0.3),
                    shape: BoxShape.circle,
                    border: step.isActive
                        ? Border.all(color: step.color.withOpacity(0.3), width: 3)
                        : null,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.colorLightGrey,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: step.isActive ? TextStyles.dark14Semibold : TextStyles.dark14Regular,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(step.subtitle, style: TextStyles.grey12Regular),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _formatTrackingDate(step.date),
                    style: TextStyles.grey12Regular,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTrackingDate(DateTime date) {
    final days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    final dayName = days[date.weekday - 1];
    return '$dayName, ${FormatterUtil.formatDateTime(date)}';
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.colorWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.colorBlack.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _contactPerson,
            icon: const Icon(Icons.chat_bubble_outline, size: 18),
            label: Text(
              isSeller ? 'Hubungi Pembeli' : 'Hubungi Penjual',
              style: TextStyles.white14SemiBold,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorPrimary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.large),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _contactPerson() async {
    if (order == null) return;

    if (isSeller) {
      // Seller contacts buyer — use storeId as identity
      String buyerName = 'Pembeli';
      try {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(order!.userId)
            .get();
        if (userDoc.exists) {
          buyerName = userDoc.data()?['username'] as String? ??
              userDoc.data()?['fullname'] as String? ??
              'Pembeli';
        }
      } catch (_) {}

      // Fetch the store name for seller identity
      String storeName = order!.sellerName ?? 'Toko';
      try {
        if (storeId != null) {
          final storeDoc = await FirebaseFirestore.instance
              .collection('stores')
              .doc(storeId)
              .get();
          if (storeDoc.exists) {
            storeName = storeDoc.data()?['store_name'] as String? ?? storeName;
          }
        }
      } catch (_) {}

      Get.toNamed(AppRoutes.chatRoom, arguments: {
        'otherUserId': order!.userId,
        'otherUserName': buyerName,
        'contextId': storeId,
        'contextName': storeName,
      });
    } else {
      // Buyer contacts seller/store — default buyer identity (Auth UID)
      Get.toNamed(AppRoutes.chatRoom, arguments: {
        'otherUserId': order!.sellerId,
        'otherUserName': order!.sellerName ?? 'Penjual',
      });
    }
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyles.grey12Regular),
        const SizedBox(width: AppSpacing.m),
        Flexible(
          child: Text(
            value,
            style: TextStyles.dark12SemiBold.copyWith(color: valueColor),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(height: 8, color: AppColors.colorBackground);
  }

  Color _getStatusColor(OrderStatus status) {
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
        return AppColors.colorRed;
    }
  }
}

class _TrackingStep {
  final String title;
  final String subtitle;
  final DateTime date;
  final Color color;
  final bool isActive;

  _TrackingStep({
    required this.title,
    required this.subtitle,
    required this.date,
    required this.color,
    this.isActive = false,
  });
}
