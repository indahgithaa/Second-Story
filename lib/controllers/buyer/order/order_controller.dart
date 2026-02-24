import 'package:get/get.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/services/buyer/order/order_repository.dart';
import 'package:second_story/services/buyer/order/model/order_model.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';

class OrderController extends GetxController {
  final OrderRepository _orderRepository = locator<OrderRepository>();


  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxList<OrderModel> filteredOrders = <OrderModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final Rx<OrderStatus?> selectedStatus = Rx<OrderStatus?>(null);
  final RxString searchQuery = ''.obs;
  bool _hasLoaded = false;

  @override
  void onInit() {
    super.onInit();
    if (!_hasLoaded) {
      loadOrders();
    }
  }

  Future<void> loadOrders() async {
    isLoading.value = true;
    errorMessage.value = '';

    final authController = Get.find<AuthController>();
    final userId = authController.currentUser.value?.uid ?? '';
    final result = await _orderRepository.getOrders(userId: userId);

    result.fold(
      (error) {
        errorMessage.value = error.message;
        isLoading.value = false;
      },
      (ordersList) {
        orders.value = ordersList;
        _hasLoaded = true;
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


    if (selectedStatus.value != null) {
      result = result.where((order) => order.status == selectedStatus.value).toList();
    }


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

      },
      (_) {
        final index = orders.indexWhere((o) => o.id == orderId);
        if (index != -1) {
          orders[index] = orders[index].copyWith(status: OrderStatus.cancelled);
          applyFilters();
        }
      },
    );
  }

  Future<void> confirmReceived(String orderId) async {
    final result = await _orderRepository.confirmReceived(orderId);

    result.fold(
      (error) {

      },
      (_) {
        final index = orders.indexWhere((o) => o.id == orderId);
        if (index != -1) {
          orders[index] = orders[index].copyWith(status: OrderStatus.completed);
          applyFilters();
        }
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
