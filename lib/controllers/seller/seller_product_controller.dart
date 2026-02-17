import 'package:get/get.dart';
import '../../di/application_module.dart';
import '../../services/seller/product/seller_product_repository.dart';
import '../../services/seller/model/seller_product_model.dart';

class SellerProductController extends GetxController {
  final SellerProductRepository _repository = locator();

  // Observable variables
  final RxList<SellerProductModel> products = <SellerProductModel>[].obs;
  final RxList<SellerProductModel> filteredProducts = <SellerProductModel>[].obs;
  final Rx<ProductStatus?> selectedStatus = Rx<ProductStatus?>(ProductStatus.active); // Default to "Aktif"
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
      
      update(); // Trigger GetBuilder rebuild
    } catch (e) {
      errorMessage.value = 'Gagal memuat produk: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  void filterProducts() {
    var result = products;

    // Filter by status
    if (selectedStatus.value != null) {
      result = products.where((product) => product.productStatus == selectedStatus.value).toList().obs;
    }

    // Filter by search query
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
    update(); // Trigger GetBuilder rebuild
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

  // Get count for each status
  int getStatusCount(ProductStatus status) {
    return products.where((p) => p.productStatus == status).length;
  }

  // Action handlers
  void archiveProduct(String productId) {
    // TODO: Implement archive product functionality
    Get.snackbar('Info', 'Produk $productId diarsipkan');
    loadProducts();
  }

  void deleteProduct(String productId) {
    // TODO: Implement delete product functionality
    Get.snackbar('Sukses', 'Produk berhasil dihapus');
    loadProducts();
  }

  void editProduct(String productId) {
    // TODO: Navigate to edit product page
    Get.toNamed('/seller/edit-product', arguments: productId);
  }

  void addProduct() {
    // TODO: Navigate to add product page
    Get.toNamed('/seller/add-product', arguments: storeId);
  }

  void promoteProduct(String productId) {
    // TODO: Implement promote product functionality
    Get.snackbar('Info', 'Fitur iklan untuk produk $productId');
  }
}
