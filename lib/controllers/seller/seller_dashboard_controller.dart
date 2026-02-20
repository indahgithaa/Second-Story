import 'package:get/get.dart';
import '../../di/application_module.dart';
import '../../routes/app_routes.dart';
import '../../services/seller/seller_repository.dart';
import '../../services/seller/model/store_model.dart';
import '../../services/seller/model/add_product_model.dart';
import '../../services/order/model/order_model.dart';
import '../../services/seller/order/seller_order_repository.dart';

class SellerDashboardController extends GetxController {
  final SellerRepository sellerRepository = locator();
  final SellerOrderRepository sellerOrderRepository = locator();


  Rx<StoreModel?> store = Rx<StoreModel?>(null);
  RxList<AddProductModel> products = <AddProductModel>[].obs;


  RxInt needsConfirmationCount = 0.obs;
  RxInt needsShipmentCount = 0.obs;
  RxInt cancelledCount = 0.obs;
  RxInt needsReviewReplyCount = 0.obs;


  RxBool isLoadingStore = false.obs;
  RxBool isLoadingProducts = false.obs;
  RxString errorMessage = ''.obs;

  String? userId;
  String? storeId;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      if (Get.arguments is Map) {
        final args = Get.arguments as Map;
        userId = args['userId'] as String?;
        storeId = args['storeId'] as String?;
      } else if (Get.arguments is String) {
        userId = Get.arguments as String;
      }
      loadDashboardData();
    }
  }

  void loadDashboardData() {
    loadStore();
    loadProducts();
    loadOrderStatusCounts();
  }

  Future<void> loadStore() async {
    if (userId == null && storeId == null) return;

    isLoadingStore.value = true;


    if (storeId != null) {
      final result = await sellerRepository.getStore(storeId!);
      result.fold(
        (failure) {
          errorMessage.value = 'Gagal memuat data toko: ${failure.message}';
          isLoadingStore.value = false;
        },
        (storeData) {
          store.value = storeData;
          isLoadingStore.value = false;


          if (storeData.id != null) {
            loadProducts();
          }
        },
      );
      return;
    }


    if (userId != null) {
      final result = await sellerRepository.getStoreByUserId(userId!);

      result.fold(
        (failure) {
          errorMessage.value = 'Gagal memuat data toko: ${failure.message}';
          isLoadingStore.value = false;
        },
        (storeData) {
          if (storeData != null) {
            store.value = storeData;
            isLoadingStore.value = false;


            if (storeData.id != null) {
              loadProducts();
            }
          } else {
            errorMessage.value = 'Toko tidak ditemukan';
            isLoadingStore.value = false;
          }
        },
      );
    }
  }

  Future<void> loadProducts() async {
    if (store.value?.id == null) return;

    isLoadingProducts.value = true;

    final result = await sellerRepository.getStoreProducts(store.value!.id!);

    result.fold(
      (failure) {
        print('Error loading products: ${failure.message}');
        isLoadingProducts.value = false;
      },
      (productList) {
        products.assignAll(productList);
        isLoadingProducts.value = false;
      },
    );
  }

  Future<void> loadOrderStatusCounts() async {
    if (store.value?.id == null) return;
    
    try {
      final result = await sellerOrderRepository.getSellerOrders(storeId: store.value!.id!);
      
      result.fold(
        (failure) {
          print('Error loading order counts: ${failure.message}');
        },
        (ordersList) {
          needsConfirmationCount.value = ordersList
              .where((order) => order.status == OrderStatus.ordered)
              .length;
          needsShipmentCount.value = ordersList
              .where((order) => order.status == OrderStatus.packing)
              .length;
          cancelledCount.value = ordersList
              .where((order) => order.status == OrderStatus.cancelled)
              .length;
          needsReviewReplyCount.value = 0;
        },
      );
    } catch (e) {
      print('Error loading order counts: $e');
    }
  }

  void navigateToProducts() {
    if (store.value?.id != null) {
      Get.toNamed(AppRoutes.sellerProducts, arguments: store.value!.id);
    }
  }

  void navigateToOrders() {
    if (store.value?.id != null) {
      Get.toNamed(AppRoutes.sellerOrders, arguments: store.value!.id);
    }
  }

  void navigateToFinance() {
    if (store.value?.id != null) {
      Get.toNamed(AppRoutes.sellerFinance, arguments: store.value!.id);
    }
  }

  void navigateToPerformance() {
    if (store.value?.id != null) {
      Get.toNamed(AppRoutes.sellerPerformance, arguments: store.value!.id);
    }
  }

  void navigateToSettings() {
    if (store.value?.id != null) {
      Get.toNamed(AppRoutes.sellerSettings, arguments: store.value!.id);
    }
  }

  void navigateToNotifications() {
    Get.toNamed(AppRoutes.sellerNotifications);
  }

  void navigateToChat() {
    Get.toNamed(AppRoutes.sellerChat);
  }

  void visitStore() {
    if (store.value != null) {

      Get.toNamed('${AppRoutes.storeDetail}/${store.value!.id}');
    }
  }

  void copyStoreUrl() {
    if (store.value != null) {

    }
  }

  bool get needsVerification {
    return store.value != null &&
           (!store.value!.emailVerified || !store.value!.phoneVerified);
  }

  String get verificationMessage {
    if (store.value == null) return '';

    if (!store.value!.emailVerified && !store.value!.phoneVerified) {
      return 'Verifikasi email dan no. HP untuk unlimited quota listing';
    } else if (!store.value!.emailVerified) {
      return 'Verifikasi email untuk unlimited quota listing';
    } else if (!store.value!.phoneVerified) {
      return 'Verifikasi no. HP untuk unlimited quota listing';
    }

    return '';
  }

  void navigateToVerification() {
    Get.toNamed(AppRoutes.sellerVerifyContact);
  }


  void navigateToOrderHistory() {
    if (store.value?.id != null) {
      Get.toNamed(AppRoutes.sellerOrders, arguments: {'storeId': store.value!.id, 'tab': 'history'});
    }
  }

  void navigateToNeedsConfirmation() {
    if (store.value?.id != null) {
      Get.toNamed(AppRoutes.sellerOrders, arguments: {'storeId': store.value!.id, 'status': 'needs_confirmation'});
    }
  }

  void navigateToNeedsShipment() {
    if (store.value?.id != null) {
      Get.toNamed(AppRoutes.sellerOrders, arguments: {'storeId': store.value!.id, 'status': 'needs_shipment'});
    }
  }

  void navigateToCancelled() {
    if (store.value?.id != null) {
      Get.toNamed(AppRoutes.sellerOrders, arguments: {'storeId': store.value!.id, 'status': 'cancelled'});
    }
  }

  void navigateToNeedsReviewReply() {
    if (store.value?.id != null) {
      Get.toNamed(AppRoutes.sellerReviews, arguments: {'storeId': store.value!.id, 'needsReply': true});
    }
  }
}
