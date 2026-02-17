import 'package:get/get.dart';
import '../../di/application_module.dart';
import '../../services/order/order_repository.dart';
import '../../services/order/model/order_model.dart';

class OrderController extends GetxController {
  final OrderRepository _orderRepository = locator<OrderRepository>();

  // Observable state
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxList<OrderModel> filteredOrders = <OrderModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final Rx<OrderStatus?> selectedStatus = Rx<OrderStatus?>(null);
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  Future<void> loadOrders() async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await _orderRepository.getOrders();

    result.fold(
      (error) {
        errorMessage.value = error.message;
        isLoading.value = false;
      },
      (ordersList) {
        orders.value = ordersList;
        applyFilters();
        isLoading.value = false;
      },
    );
  }

  void filterByStatus(OrderStatus? status) {
    selectedStatus.value = status;
    applyFilters();
  }

  void searchOrders(String query) {
    searchQuery.value = query.toLowerCase();
    applyFilters();
  }

  void applyFilters() {
    var result = orders.toList();

    // Filter by status
    if (selectedStatus.value != null) {
      result = result.where((order) => order.status == selectedStatus.value).toList();
    }

    // Filter by search query
    if (searchQuery.value.isNotEmpty) {
      result = result.where((order) {
        final bookTitle = order.item.book.title.toLowerCase();
        final sellerName = (order.sellerName ?? '').toLowerCase();
        final orderId = order.id.toLowerCase();
        
        return bookTitle.contains(searchQuery.value) ||
               sellerName.contains(searchQuery.value) ||
               orderId.contains(searchQuery.value);
      }).toList();
    }

    filteredOrders.value = result;
  }

  Future<void> cancelOrder(String orderId) async {
    final result = await _orderRepository.cancelOrder(orderId);

    result.fold(
      (error) {
        Get.snackbar(
          'Error',
          error.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      (_) {
        Get.snackbar(
          'Berhasil',
          'Pesanan berhasil dibatalkan',
          snackPosition: SnackPosition.BOTTOM,
        );
        loadOrders();
      },
    );
  }

  Future<void> confirmReceived(String orderId) async {
    final result = await _orderRepository.confirmReceived(orderId);

    result.fold(
      (error) {
        Get.snackbar(
          'Error',
          error.message,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      (_) {
        Get.snackbar(
          'Berhasil',
          'Pesanan telah dikonfirmasi diterima',
          snackPosition: SnackPosition.BOTTOM,
        );
        loadOrders();
      },
    );
  }

  int getOrderCountByStatus(OrderStatus? status) {
    if (status == null) {
      return orders.length;
    }
    return orders.where((order) => order.status == status).length;
  }

  String getStatusLabel(OrderStatus status) {
    return status.label;
  }

  Future<void> refreshOrders() async {
    await loadOrders();
  }
}
