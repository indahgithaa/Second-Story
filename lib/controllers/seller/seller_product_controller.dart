import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/dialog/confirmation_dialog.dart';
import '../../di/application_module.dart';
import '../../routes/app_routes.dart';
import '../../services/seller/product/seller_product_repository.dart';
import '../../services/seller/model/seller_product_model.dart';
import '../../services/seller/seller_repository.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';
import '../../utils/formatter_util.dart';

class SellerProductController extends GetxController {
  final SellerProductRepository _repository = locator();
  final SellerRepository _sellerRepository = locator();


  final RxList<SellerProductModel> products = <SellerProductModel>[].obs;
  final RxList<SellerProductModel> filteredProducts = <SellerProductModel>[].obs;
  final Rx<ProductStatus?> selectedStatus = Rx<ProductStatus?>(null);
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
    if (storeId == null) return;

    showConfirmationDialog(
      title: 'Arsipkan Buku?',
      message: 'Buku yang diarsipkan tidak akan tampil di etalase. Anda dapat mengembalikannya nanti.',
      confirmText: 'Arsipkan',
      cancelText: 'Batal',
      onConfirm: (_) async {
        try {
          final result = await _repository.archiveProduct(
            storeId: storeId!,
            productId: productId,
          );

          result.fold(
            (error) {
              Get.snackbar('Error', error.message, snackPosition: SnackPosition.BOTTOM);
            },
            (_) {
              Get.snackbar('Berhasil', 'Buku berhasil diarsipkan', snackPosition: SnackPosition.BOTTOM);
              loadProducts();
            },
          );
        } catch (e) {
          Get.snackbar('Error', 'Gagal mengarsipkan buku', snackPosition: SnackPosition.BOTTOM);
        }
      },
    );
  }

  void deleteProduct(String productId) {
    if (storeId == null) return;

    showConfirmationDialog(
      title: 'Hapus Buku?',
      message: 'Buku yang dihapus tidak dapat dikembalikan. Apakah Anda yakin?',
      confirmText: 'Hapus',
      cancelText: 'Batal',
      confirmColor: const Color(0xFFE53935),
      onConfirm: (_) async {
        try {
          final result = await _repository.deleteProduct(
            storeId: storeId!,
            productId: productId,
          );

          result.fold(
            (error) {
              Get.snackbar('Error', error.message, snackPosition: SnackPosition.BOTTOM);
            },
            (_) {
              Get.snackbar('Berhasil', 'Buku berhasil dihapus', snackPosition: SnackPosition.BOTTOM);
              loadProducts();
            },
          );
        } catch (e) {
          Get.snackbar('Error', 'Gagal menghapus buku', snackPosition: SnackPosition.BOTTOM);
        }
      },
    );
  }

  void editProduct(String productId) {
    Get.toNamed(
      AppRoutes.sellerEditProduct,
      arguments: {
        'productId': productId,
        'storeId': storeId,
      },
    )?.then((result) {
      if (result == true) {
        loadProducts();
      }
    });
  }

  void viewBookDetail(String productId) {
    Get.toNamed(
      AppRoutes.bookDetail,
      arguments: {
        'bookId': productId,
        'viewOnly': true,
      },
    );
  }

  void showRejectionInfo(SellerProductModel product) {
    final reason = product.book.rejectionReason ?? 'Tidak ada alasan';
    final reviewedAt = product.book.reviewedAt;

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.colorWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        title: Text(
          'Detail Penolakan',
          style: TextStyles.primary16Semibold,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Alasan Penolakan:', style: TextStyles.dark14Semibold),
            const SizedBox(height: AppSpacing.xs),
            Text(reason, style: TextStyles.dark14Regular),
            const SizedBox(height: AppSpacing.m),
            Text('Ditolak pada:', style: TextStyles.dark14Semibold),
            const SizedBox(height: AppSpacing.xs),
            Text(
              reviewedAt != null ? FormatterUtil.formatDateTime(reviewedAt) : '-',
              style: TextStyles.dark14Regular,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.colorPrimary,
              foregroundColor: AppColors.colorWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            child: Text('Tutup', style: TextStyles.white14Bold),
          ),
        ],
      ),
    );
  }

  void activateProduct(SellerProductModel product) {
    if (storeId == null) return;

    final approvalStatus = product.approvalStatus;
    String dialogTitle;
    String dialogMessage;
    bool resubmitForReview;

    if (approvalStatus.isPending) {
      dialogTitle = 'Aktifkan Buku';
      dialogMessage = 'Buku ini sedang diperiksa. Ajukan ulang pemeriksaan buku?';
      resubmitForReview = true;
    } else if (approvalStatus.isApproved) {
      dialogTitle = 'Aktifkan Buku';
      dialogMessage = 'Tampilkan kembali buku ke Etalase Toko?';
      resubmitForReview = false;
    } else {
      dialogTitle = 'Aktifkan Buku';
      dialogMessage = 'Buku ini ditolak sebelumnya. Ajukan ulang pemeriksaan buku?';
      resubmitForReview = true;
    }

    showConfirmationDialog(
      title: dialogTitle,
      message: dialogMessage,
      confirmText: 'Aktifkan',
      cancelText: 'Batal',
      onConfirm: (_) async {
        try {
          final result = await _repository.unarchiveProduct(
            storeId: storeId!,
            productId: product.id,
            resubmitForReview: resubmitForReview,
          );

          result.fold(
            (error) {
              Get.snackbar('Error', error.message, snackPosition: SnackPosition.BOTTOM);
            },
            (_) {
              Get.snackbar('Berhasil', 'Buku berhasil diaktifkan', snackPosition: SnackPosition.BOTTOM);
              loadProducts();
            },
          );
        } catch (e) {
          Get.snackbar('Error', 'Gagal mengaktifkan buku', snackPosition: SnackPosition.BOTTOM);
        }
      },
    );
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
          
          if (productListingQuota == -1) {
            Get.toNamed(AppRoutes.sellerAddProduct, arguments: storeId)?.then((result) {
              if (result == true) loadProducts();
            });
            return;
          }
          
          final activeAndPendingCount = products.where((p) => 
            p.productStatus == ProductStatus.active || 
            p.productStatus == ProductStatus.underReview
          ).length;
          
          if (activeAndPendingCount >= productListingQuota) {
            Get.dialog(
              AlertDialog(
                title: const Text('Batas Produk Tercapai'),
                content: Text(
                  'Anda telah mencapai batas maksimal $productListingQuota buku (aktif + pending). '
                  'Verifikasi email untuk menjadi Verified Seller dan jual buku tanpa batas.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('Tutup'),
                  ),
                  TextButton(
                    onPressed: () {
                      Get.back();
                      Get.toNamed(AppRoutes.emailVerification);
                    },
                    child: const Text('Verifikasi Sekarang'),
                  ),
                ],
              ),
            );
          } else {
            Get.toNamed(AppRoutes.sellerAddProduct, arguments: storeId)?.then((result) {
              if (result == true) loadProducts();
            });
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
}
