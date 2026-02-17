import 'package:get/get.dart';
import '../../di/application_module.dart';
import '../../services/seller/order/seller_order_repository.dart';
import '../../services/order/model/order_model.dart';

class SellerOrderController extends GetxController {
  final SellerOrderRepository _repository = locator();

  // Observable variables
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxList<OrderModel> filteredOrders = <OrderModel>[].obs;
  final Rx<OrderStatus?> selectedStatus = Rx<OrderStatus?>(OrderStatus.pending); // Default to "Perlu Dikonfirmasi"
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isSearchVisible = false.obs;

  String? storeId;

  @override
  void onInit() {
    super.onInit();
    
    // Get storeId from arguments
    final args = Get.arguments;
    if (args is Map) {
      storeId = args['storeId'] as String?;
      
      // Check if there's a specific status to show
      final statusParam = args['status'] as String?;
      if (statusParam != null) {
        selectedStatus.value = _getStatusFromParam(statusParam);
      }
    } else if (args is String) {
      storeId = args;
    }
    
    loadOrders();
  }

  OrderStatus? _getStatusFromParam(String param) {
    switch (param) {
      case 'needs_confirmation':
        return OrderStatus.pending;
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

    // Filter by status
    if (selectedStatus.value != null) {
      result = orders.where((order) => order.status == selectedStatus.value).toList().obs;
    }

    // Filter by search query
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

  // Action handlers
  void contactBuyer(String orderId) {
    // TODO: Implement contact buyer functionality
    Get.snackbar('Info', 'Menghubungi pembeli untuk pesanan $orderId');
  }

  void confirmOrder(String orderId) {
    // TODO: Implement confirm order functionality
    Get.snackbar('Sukses', 'Pesanan $orderId berhasil dikonfirmasi');
    loadOrders();
  }

  void arrangeShipping(String orderId) {
    // TODO: Implement arrange shipping functionality
    Get.toNamed('/seller/arrange-shipping', arguments: orderId);
  }

  void checkDetails(String orderId) {
    // TODO: Implement check details functionality
    Get.toNamed('/seller/order-detail', arguments: orderId);
  }
}
