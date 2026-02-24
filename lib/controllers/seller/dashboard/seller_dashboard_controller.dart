import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/services/seller/profile/seller_repository.dart';
import 'package:second_story/services/seller/profile/model/store_model.dart';
import 'package:second_story/services/seller/products/model/add_product_model.dart';
import 'package:second_story/services/buyer/order/model/order_model.dart';
import 'package:second_story/services/seller/orders/seller_order_repository.dart';
import 'package:second_story/services/buyer/review/review_repository.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';

class SellerDashboardController extends GetxController {
  final SellerRepository sellerRepository = locator();
  final SellerOrderRepository sellerOrderRepository = locator();
  final ReviewRepository reviewRepository = locator();


  Rx<StoreModel?> store = Rx<StoreModel?>(null);
  RxList<AddProductModel> products = <AddProductModel>[].obs;


  RxInt needsConfirmationCount = 0.obs;
  RxInt needsShipmentCount = 0.obs;
  RxInt cancelledCount = 0.obs;
  RxInt needsReviewReplyCount = 0.obs;


  RxBool isLoadingStore = false.obs;
  RxBool isLoadingProducts = false.obs;
  RxString errorMessage = ''.obs;
  RxBool showTrustedSellerCongrats = false.obs;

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

  Future<void> loadDashboardData() async {
    await loadStore();
    await Future.wait([
      loadProducts(),
      _loadOrderCountsAndCheckTrusted(),
    ]);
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

  Future<void> _loadOrderCountsAndCheckTrusted() async {
    if (store.value?.id == null) return;

    try {
      final result = await sellerOrderRepository.getSellerOrders(storeId: store.value!.id!);

      result.fold(
        (failure) {
          print('Error loading order data: ${failure.message}');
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

          _loadUnrepliedReviewCount();

          _evaluateTrustedSeller(ordersList);
        },
      );
    } catch (e) {
      print('Error loading order data: $e');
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

  Future<void> _loadUnrepliedReviewCount() async {
    if (store.value?.id == null) return;
    final result = await reviewRepository.getUnrepliedReviewCount(store.value!.id!);
    result.fold(
      (_) {},
      (count) => needsReviewReplyCount.value = count,
    );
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
    if (store.value == null) return false;
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;
    if (user == null) return false;
    return !user.emailVerified;
  }

  String get verificationMessage {
    if (store.value == null) return '';
    return 'Verifikasi Email untuk menjadi Verified Seller dan mulai jual buku tanpa batas.';
  }

  void navigateToVerification() {
    Get.toNamed(AppRoutes.emailVerification)?.then((_) {
      final authController = Get.find<AuthController>();
      authController.refreshUserData();
      loadStore();
    });
  }

  void navigateToEditStoreProfile() {
    if (store.value?.id != null) {
      Get.toNamed(AppRoutes.sellerEditProfile, arguments: store.value!.id)?.then((_) {
        loadStore();
      });
    }
  }

  Future<void> _evaluateTrustedSeller(List<OrderModel> orders) async {
    final storeData = store.value;
    if (storeData == null || storeData.id == null) return;

    try {
      final completedOrders = orders.where((o) => o.status == OrderStatus.completed).length;
      final cancelledOrders = orders.where((o) => o.status == OrderStatus.cancelled).length;
      final totalOrders = completedOrders + cancelledOrders;

      // Check if current trusted seller should be revoked
      if (storeData.badgeLevel == 'trusted') {
        bool shouldRevoke = false;

        if (totalOrders > 0) {
          final cancelRatio = cancelledOrders / totalOrders;
          if (cancelRatio >= 0.10) shouldRevoke = true;
        }

        if (storeData.rating < 4.5) shouldRevoke = true;

        if (shouldRevoke) {
          final firestore = locator<FirebaseFirestore>();
          await firestore.collection('stores').doc(storeData.id).update({
            'badge_level': 'verified',
            'updated_at': DateTime.now().toIso8601String(),
          });

          if (userId != null) {
            await firestore.collection('users').doc(userId).update({
              'sellerLevel': 'verified',
              'isTrustedSeller': false,
            });
          }

          await loadStore();
        }
        return;
      }

      // --- Upgrade to trusted logic ---
      if (completedOrders < 10) return;

      if (totalOrders > 0) {
        final cancelRatio = cancelledOrders / totalOrders;
        if (cancelRatio >= 0.10) return;
      }

      if (storeData.rating < 4.5) return;

      final firestore = locator<FirebaseFirestore>();
      await firestore.collection('stores').doc(storeData.id).update({
        'badge_level': 'trusted',
        'updated_at': DateTime.now().toIso8601String(),
      });

      if (userId != null) {
        await firestore.collection('users').doc(userId).update({
          'sellerLevel': 'trusted',
          'isTrustedSeller': true,
        });
      }

      final prefs = locator<SharedPreferences>();
      final shownKey = 'trusted_seller_shown_${storeData.id}';
      final alreadyShown = prefs.getBool(shownKey) ?? false;

      if (!alreadyShown) {
        showTrustedSellerCongrats.value = true;
        await prefs.setBool(shownKey, true);
      }

      await loadStore();
    } catch (e) {
      print('Error checking trusted seller status: $e');
    }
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
      Get.toNamed(AppRoutes.sellerPerformance, arguments: store.value!.id);
    }
  }
}
