import 'package:get/get.dart';
import '../../di/application_module.dart';
import '../../services/seller/seller_repository.dart';
import '../../services/seller/model/store_model.dart';
import '../../services/seller/model/add_product_model.dart';

class SellerDashboardController extends GetxController {
  final SellerRepository sellerRepository = locator();

  // Data
  Rx<StoreModel?> store = Rx<StoreModel?>(null);
  RxList<AddProductModel> products = <AddProductModel>[].obs;

  // Order Status Counts
  RxInt needsConfirmationCount = 0.obs;
  RxInt needsShipmentCount = 0.obs;
  RxInt cancelledCount = 0.obs;
  RxInt needsReviewReplyCount = 0.obs;

  // UI States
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
    
    // If we have storeId directly, use it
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
          
          // Load products after store is loaded
          if (storeData.id != null) {
            loadProducts();
          }
        },
      );
      return;
    }
    
    // Otherwise use userId to find store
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
            
            // Load products after store is loaded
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
    // TODO: Implement actual API calls to fetch order counts
    // For now, using placeholder values
    needsConfirmationCount.value = 1;
    needsShipmentCount.value = 0;
    cancelledCount.value = 0;
    needsReviewReplyCount.value = 55;
  }

  void navigateToProducts() {
    if (store.value?.id != null) {
      Get.toNamed('/seller/products', arguments: store.value!.id);
    }
  }

  void navigateToOrders() {
    if (store.value?.id != null) {
      Get.toNamed('/seller/orders', arguments: store.value!.id);
    }
  }

  void navigateToFinance() {
    if (store.value?.id != null) {
      Get.toNamed('/seller/finance', arguments: store.value!.id);
    }
  }

  void navigateToPerformance() {
    if (store.value?.id != null) {
      Get.toNamed('/seller/performance', arguments: store.value!.id);
    }
  }

  void navigateToSettings() {
    if (store.value?.id != null) {
      Get.toNamed('/seller/settings', arguments: store.value!.id);
    }
  }

  void navigateToNotifications() {
    Get.toNamed('/seller/notifications');
  }

  void navigateToChat() {
    Get.toNamed('/seller/chat');
  }

  void visitStore() {
    if (store.value != null) {
      // Navigate to public store view
      Get.toNamed('/store/${store.value!.id}');
    }
  }

  void copyStoreUrl() {
    if (store.value != null) {
      // Copy store URL to clipboard
      // Implement clipboard functionality
      Get.snackbar(
        'Link Disalin',
        'Link toko telah disalin ke clipboard',
        snackPosition: SnackPosition.BOTTOM,
      );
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
    Get.toNamed('/seller/verify-contact');
  }

  // Status Pesanan Navigation Methods
  void navigateToOrderHistory() {
    if (store.value?.id != null) {
      Get.toNamed('/seller/orders', arguments: {'storeId': store.value!.id, 'tab': 'history'});
    }
  }

  void navigateToNeedsConfirmation() {
    if (store.value?.id != null) {
      Get.toNamed('/seller/orders', arguments: {'storeId': store.value!.id, 'status': 'needs_confirmation'});
    }
  }

  void navigateToNeedsShipment() {
    if (store.value?.id != null) {
      Get.toNamed('/seller/orders', arguments: {'storeId': store.value!.id, 'status': 'needs_shipment'});
    }
  }

  void navigateToCancelled() {
    if (store.value?.id != null) {
      Get.toNamed('/seller/orders', arguments: {'storeId': store.value!.id, 'status': 'cancelled'});
    }
  }

  void navigateToNeedsReviewReply() {
    if (store.value?.id != null) {
      Get.toNamed('/seller/reviews', arguments: {'storeId': store.value!.id, 'needsReply': true});
    }
  }
}
