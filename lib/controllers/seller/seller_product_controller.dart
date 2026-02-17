import 'package:get/get.dart';
import '../../services/seller/model/seller_product_model.dart';
import '../../services/book/model/book_model.dart';

class SellerProductController extends GetxController {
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

      // TODO: Replace with actual API call
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock data for demonstration
      products.value = _getMockProducts();
      
      filterProducts();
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

  // Mock data for demonstration
  List<SellerProductModel> _getMockProducts() {
    final now = DateTime.now();
    
    return [
      // Aktif products
      SellerProductModel(
        book: BookModel(
          id: 'prod_001',
          sellerId: storeId ?? 'store_001',
          title: 'GANTUNGAN KUNCI LABUBU M/A',
          author: 'The Monsters',
          description: 'Gantungan kunci karakter Labubu ukuran M/A',
          price: 50000,
          conditionLevel: 'Baru',
          genre: 'Mainan & Hobi',
          status: 'Available',
          isActive: true,
          viewsCount: 0,
          coverImageUrl: 'https://down-id.img.susercontent.com/file/id-11134207-7r98o-lxvq8z8z8z8z8z',
          createdAt: now.subtract(const Duration(days: 5)),
          updatedAt: now.subtract(const Duration(days: 1)),
        ),
        stock: 4,
        soldCount: 0,
        favoriteCount: 0,
        productStatus: ProductStatus.active,
      ),
      
      SellerProductModel(
        book: BookModel(
          id: 'prod_002',
          sellerId: storeId ?? 'store_001',
          title: 'GANTUNGAN KUNCI LABUBU FULL BODY 5"',
          author: 'The Monsters',
          description: 'Gantungan kunci karakter Labubu full body ukuran 5 inch',
          price: 34999,
          conditionLevel: 'Baru',
          genre: 'Mainan & Hobi',
          status: 'Available',
          isActive: true,
          viewsCount: 41,
          coverImageUrl: null,
          createdAt: now.subtract(const Duration(days: 10)),
          updatedAt: now.subtract(const Duration(days: 2)),
        ),
        stock: 18,
        soldCount: 2,
        favoriteCount: 0,
        productStatus: ProductStatus.active,
      ),
      
      SellerProductModel(
        book: BookModel(
          id: 'prod_003',
          sellerId: storeId ?? 'store_001',
          title: 'Harry Potter dan Batu Bertuah',
          author: 'J.K. Rowling',
          description: 'Novel fantasi pertama dari seri Harry Potter',
          price: 85000,
          conditionLevel: 'Seperti Baru',
          genre: 'Fiksi',
          status: 'Available',
          isActive: true,
          viewsCount: 124,
          coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1474154022i/3.jpg',
          createdAt: now.subtract(const Duration(days: 15)),
          updatedAt: now.subtract(const Duration(days: 3)),
        ),
        stock: 3,
        soldCount: 12,
        favoriteCount: 8,
        productStatus: ProductStatus.active,
      ),
      
      SellerProductModel(
        book: BookModel(
          id: 'prod_004',
          sellerId: storeId ?? 'store_001',
          title: 'Laskar Pelangi',
          author: 'Andrea Hirata',
          description: 'Novel tentang perjuangan anak-anak di Belitung',
          price: 75000,
          conditionLevel: 'Baik',
          genre: 'Novel Indonesia',
          status: 'Available',
          isActive: true,
          viewsCount: 89,
          coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1388193878i/1362193.jpg',
          createdAt: now.subtract(const Duration(days: 20)),
          updatedAt: now.subtract(const Duration(days: 5)),
        ),
        stock: 5,
        soldCount: 7,
        favoriteCount: 3,
        productStatus: ProductStatus.active,
      ),
      
      SellerProductModel(
        book: BookModel(
          id: 'prod_005',
          sellerId: storeId ?? 'store_001',
          title: 'Bumi Manusia',
          author: 'Pramoedya Ananta Toer',
          description: 'Novel sejarah Indonesia karya Pramoedya',
          price: 95000,
          conditionLevel: 'Seperti Baru',
          genre: 'Novel Indonesia',
          status: 'Available',
          isActive: true,
          viewsCount: 156,
          coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1398034075i/1398034.jpg',
          createdAt: now.subtract(const Duration(days: 25)),
          updatedAt: now.subtract(const Duration(days: 7)),
        ),
        stock: 8,
        soldCount: 15,
        favoriteCount: 12,
        productStatus: ProductStatus.active,
      ),
      
      // Reserved (stok habis tapi masih ada pembeli yang reserved)
      SellerProductModel(
        book: BookModel(
          id: 'prod_006',
          sellerId: storeId ?? 'store_001',
          title: 'Negeri 5 Menara',
          author: 'Ahmad Fuadi',
          description: 'Novel tentang perjuangan santri di Ponpes Gontor',
          price: 78000,
          conditionLevel: 'Baik',
          genre: 'Novel Indonesia',
          status: 'Reserved',
          isActive: true,
          viewsCount: 201,
          coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1320527613i/7346208.jpg',
          createdAt: now.subtract(const Duration(days: 30)),
          updatedAt: now.subtract(const Duration(days: 2)),
        ),
        stock: 0,
        soldCount: 25,
        favoriteCount: 18,
        productStatus: ProductStatus.reserved,
      ),
      
      // Sedang Diperiksa (under review)
      SellerProductModel(
        book: BookModel(
          id: 'prod_007',
          sellerId: storeId ?? 'store_001',
          title: 'Ronggeng Dukuh Paruk',
          author: 'Ahmad Tohari',
          description: 'Trilogi Ronggeng Dukuh Paruk',
          price: 65000,
          conditionLevel: 'Baik',
          genre: 'Novel Indonesia',
          status: 'Under Review',
          isActive: false,
          viewsCount: 87,
          coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1458115743i/2998613.jpg',
          createdAt: now.subtract(const Duration(days: 35)),
          updatedAt: now.subtract(const Duration(days: 1)),
        ),
        stock: 3,
        soldCount: 10,
        favoriteCount: 5,
        productStatus: ProductStatus.underReview,
      ),
    ];
  }
}
