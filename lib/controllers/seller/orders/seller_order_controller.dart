import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:second_story/components/modal/text_input_modal.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/services/seller/orders/seller_order_repository.dart';
import 'package:second_story/services/buyer/order/model/order_model.dart';
import 'package:second_story/styles/app_colors.dart';

class SellerOrderController extends GetxController {
  final SellerOrderRepository _repository = locator();


  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxList<OrderModel> filteredOrders = <OrderModel>[].obs;
  final Rx<OrderStatus?> selectedStatus = Rx<OrderStatus?>(OrderStatus.ordered);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isSearchVisible = false.obs;
  bool _hasLoaded = false;

  String? storeId;

  @override
  void onInit() {
    super.onInit();


    final args = Get.arguments;
    if (args is Map) {
      storeId = args['storeId'] as String?;


      final statusParam = args['status'] as String?;
      if (statusParam != null) {
        selectedStatus.value = _getStatusFromParam(statusParam);
      }
    } else if (args is String) {
      storeId = args;
    }

    if (!_hasLoaded) {
      loadOrders();
    }
  }

  OrderStatus? _getStatusFromParam(String param) {
    switch (param) {
      case 'needs_confirmation':
        return OrderStatus.ordered;
      case 'needs_shipment':
        return OrderStatus.packing;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return null;
    }
  }

  Future<void> loadOrders() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      if (storeId == null) {
        errorMessage.value = 'Store ID tidak ditemukan';
        return;
      }

      final result = await _repository.getSellerOrders(
        storeId: storeId!,
      );

      result.fold(
        (error) {
          errorMessage.value = error.message;
        },
        (data) {
          orders.value = data;
          _hasLoaded = true;
          filterOrders();
        },
      );
    } catch (e) {
      errorMessage.value = 'Gagal memuat pesanan: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  void filterOrders() {
    var result = orders;


    if (selectedStatus.value != null) {
      result = orders.where((order) => order.status == selectedStatus.value).toList().obs;
    }


    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      result = result.where((order) {
        final bookTitle = order.item.book.title.toLowerCase();
        final orderId = order.id.toLowerCase();
        final buyerName = (order.shippingAddress?.recipientName ?? '').toLowerCase();

        return bookTitle.contains(query) ||
               orderId.contains(query) ||
               buyerName.contains(query);
      }).toList().obs;
    }

    filteredOrders.value = result;
  }

  void filterByStatus(OrderStatus? status) {
    selectedStatus.value = status;
    filterOrders();
  }

  void searchOrders(String query) {
    searchQuery.value = query;
    filterOrders();
  }

  void toggleSearchVisibility() {
    isSearchVisible.value = !isSearchVisible.value;
    if (!isSearchVisible.value) {
      searchQuery.value = '';
      filterOrders();
    }
  }

  Future<void> refreshOrders() async {
    await loadOrders();
  }

  void contactBuyer(String orderId) {

  }

  Future<void> confirmOrder(String orderId) async {
    try {
      if (storeId == null) return;

      Get.dialog(
        AlertDialog(
          title: const Text('Konfirmasi Pesanan'),
          content: const Text('Apakah Anda yakin ingin menerima pesanan ini?'),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                Get.back();
                
                isLoading.value = true;
                final result = await _repository.confirmOrder(
                  storeId: storeId!,
                  orderId: orderId,
                );

                result.fold(
                  (error) {
                  },
                  (_) {
                    final index = orders.indexWhere((o) => o.id == orderId);
                    if (index != -1) {
                      orders[index] = orders[index].copyWith(status: OrderStatus.packing);
                      filterOrders();
                    }
                  },
                );
                isLoading.value = false;
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.colorPrimary,
              ),
              child: const Text('Konfirmasi'),
            ),
          ],
        ),
      );
    } catch (e) {
    }
  }

  Future<void> rejectOrder(String orderId) async {
    try {
      if (storeId == null) return;

      showTextInputModal(
        title: 'Tolak Pesanan',
        hint: 'Jelaskan alasan penolakan pesanan...',
        confirmText: 'Tolak Pesanan',
        confirmColor: AppColors.colorRed,
        required: true,
        onConfirm: (reason) async {
          isLoading.value = true;
          final result = await _repository.cancelOrderBySeller(
            storeId: storeId!,
            orderId: orderId,
            reason: reason,
          );

          result.fold(
            (error) {
            },
            (_) {
              final index = orders.indexWhere((o) => o.id == orderId);
              if (index != -1) {
                orders[index] = orders[index].copyWith(status: OrderStatus.cancelled);
                filterOrders();
              }
            },
          );
          isLoading.value = false;
        },
      );
    } catch (e) {
    }
  }

  Future<void> arrangeShipping(String orderId) async {
    try {
      if (storeId == null) return;

      showTextInputModal(
        title: 'Input No. Resi Pengiriman',
        hint: 'Masukkan nomor resi pengiriman...',
        maxLines: 1,
        confirmText: 'Kirim',
        confirmColor: AppColors.colorPrimary,
        required: true,
        onConfirm: (trackingNumber) async {
          isLoading.value = true;
          final result = await _repository.shipOrder(
            storeId: storeId!,
            orderId: orderId,
            trackingNumber: trackingNumber,
          );

          result.fold(
            (error) {
            },
            (_) {
              final index = orders.indexWhere((o) => o.id == orderId);
              if (index != -1) {
                orders[index] = orders[index].copyWith(
                  status: OrderStatus.shipped,
                  trackingNumber: trackingNumber,
                );
                filterOrders();
              }
            },
          );
          isLoading.value = false;
        },
      );
    } catch (e) {
    }
  }

  void checkDetails(String orderId) {
    Get.toNamed(AppRoutes.sellerOrderDetail, arguments: orderId);
  }
}
