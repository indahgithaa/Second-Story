import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../di/application_module.dart';
import '../../routes/app_routes.dart';
import '../../services/seller/product/seller_product_repository.dart';
import '../../services/seller/model/seller_product_model.dart';
import '../../services/seller/seller_repository.dart';

class SellerProductController extends GetxController {
  final SellerProductRepository _repository = locator();
  final SellerRepository _sellerRepository = locator();


  final RxList<SellerProductModel> products = <SellerProductModel>[].obs;
  final RxList<SellerProductModel> filteredProducts = <SellerProductModel>[].obs;
  final Rx<ProductStatus?> selectedStatus = Rx<ProductStatus?>(ProductStatus.active);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isSearchVisible = false.obs;

  String? storeId;

  @override
  void onInit() {
    super.onInit();


    final args = Get.arguments;
    if (args is String) {
      storeId = args;
    } else if (args is Map) {
      storeId = args['storeId'] as String?;
    }

    loadProducts();
  }

  Future<void> loadProducts() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      if (storeId == null) {
        errorMessage.value = 'Store ID tidak ditemukan';
        return;
      }

      final result = await _repository.getSellerProducts(
        storeId: storeId!,
      );

      result.fold(
        (error) {
          errorMessage.value = error.message;
        },
        (data) {
          products.value = data;
          filterProducts();
        },
      );

      update();
    } catch (e) {
      errorMessage.value = 'Gagal memuat produk: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  void filterProducts() {
    var result = products;


    if (selectedStatus.value != null) {
      result = products.where((product) => product.productStatus == selectedStatus.value).toList().obs;
    }


    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      result = result.where((product) {
        final title = product.title.toLowerCase();
        final author = product.author.toLowerCase();
        final productId = product.id.toLowerCase();

        return title.contains(query) ||
               author.contains(query) ||
               productId.contains(query);
      }).toList().obs;
    }

    filteredProducts.value = result;
  }

  void filterByStatus(ProductStatus? status) {
    selectedStatus.value = status;
    filterProducts();
    update();
  }

  void searchProducts(String query) {
    searchQuery.value = query;
    filterProducts();
  }

  void toggleSearchVisibility() {
    isSearchVisible.value = !isSearchVisible.value;
    if (!isSearchVisible.value) {
      searchQuery.value = '';
      filterProducts();
    }
  }

  Future<void> refreshProducts() async {
    await loadProducts();
  }


  int getStatusCount(ProductStatus status) {
    return products.where((p) => p.productStatus == status).length;
  }


  void archiveProduct(String productId) {

    loadProducts();
  }

  void deleteProduct(String productId) {

    loadProducts();
  }

  void editProduct(String productId) {
    // Navigate to edit product screen
    Get.toNamed(AppRoutes.sellerEditProduct, arguments: productId);
  }

  Future<void> addProduct() async {
    if (storeId == null) {
      Get.snackbar(
        'Error',
        'Store ID tidak ditemukan',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      // Get store information to check quota
      final storeResult = await _sellerRepository.getStore(storeId!);
      
      await storeResult.fold(
        (error) {
          Get.snackbar(
            'Error',
            'Gagal memuat informasi toko: ${error.message}',
            snackPosition: SnackPosition.BOTTOM,
          );
        },
        (store) async {
          final productListingQuota = store.productListingQuota;
          
          // Check if quota is unlimited
          if (productListingQuota == -1) {
            Get.toNamed(AppRoutes.sellerAddProduct, arguments: storeId);
            return;
          }
          
          // Check current product count
          final currentProductCount = products.length;
          
          if (currentProductCount >= productListingQuota) {
            // Show limit reached dialog
            Get.dialog(
              AlertDialog(
                title: const Text('Batas Produk Tercapai'),
                content: Text(
                  'Anda telah mencapai batas maksimal $productListingQuota buku. '
                  'Verifikasi email dan no. HP untuk menambahkan lebih banyak buku.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('Tutup'),
                  ),
                  TextButton(
                    onPressed: () {
                      Get.back();
                      // Navigate to verification/profile screen
                      Get.until((route) => route.isFirst);
                      Get.toNamed(AppRoutes.main);
                    },
                    child: const Text('Verifikasi Sekarang'),
                  ),
                ],
              ),
            );
          } else {
            // Allow adding product
            Get.toNamed(AppRoutes.sellerAddProduct, arguments: storeId);
          }
        },
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Terjadi kesalahan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void promoteProduct(String productId) {
    // TODO: Implement product promotion
  }
}
