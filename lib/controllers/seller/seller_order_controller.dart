import 'package:get/get.dart';
import '../../services/order/model/order_model.dart';
import '../../services/book/model/book_model.dart';
import '../../services/checkout/model/shipping_address_model.dart';

class SellerOrderController extends GetxController {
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

      // TODO: Replace with actual API call
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock data for demonstration
      orders.value = _getMockOrders();
      
      filterOrders();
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

  // Mock data for demonstration
  List<OrderModel> _getMockOrders() {
    final now = DateTime.now();
    
    return [
      // Belum Bayar
      OrderModel(
        id: '#250722S4HQ7TGC',
        userId: 'user_001',
        sellerId: storeId ?? 'store_001',
        status: OrderStatus.unpaid,
        item: OrderItemModel(
          id: 'item_001',
          book: BookModel(
            id: 'book_001',
            sellerId: storeId ?? 'store_001',
            title: 'Harry Potter dan Batu Bertuah',
            author: 'J.K. Rowling',
            price: 45000,
            conditionLevel: 'Seperti Baru',
            coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1474154022i/3.jpg',
            createdAt: now,
            updatedAt: now,
          ),
          quantity: 1,
          price: 45000,
        ),
        shippingAddress: ShippingAddressModel(
          id: 'addr_001',
          userId: 'user_001',
          recipientName: 'Budi Santoso',
          phoneNumber: '081234567890',
          address: 'Jl. Sudirman No. 123',
          city: 'Jakarta Selatan',
          province: 'DKI Jakarta',
          postalCode: '12190',
          createdAt: now,
          updatedAt: now,
        ),
        shippingMethod: 'JNE REG',
        shippingCost: 15000,
        paymentMethod: 'Transfer Bank',
        subtotal: 45000,
        serviceFee: 2000,
        discount: 0,
        total: 62000,
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      
      // Perlu Dikonfirmasi
      OrderModel(
        id: '#250718S3XY9ZAB',
        userId: 'user_002',
        sellerId: storeId ?? 'store_001',
        status: OrderStatus.pending,
        item: OrderItemModel(
          id: 'item_002',
          book: BookModel(
            id: 'book_002',
            sellerId: storeId ?? 'store_001',
            title: 'Sikat Sepatu Multifungsi dengan Lubang',
            author: 'Unknown',
            price: 20000,
            conditionLevel: 'Baru',
            coverImageUrl: null,
            createdAt: now,
            updatedAt: now,
          ),
          quantity: 1,
          price: 20000,
        ),
        shippingAddress: ShippingAddressModel(
          id: 'addr_002',
          userId: 'user_002',
          recipientName: 'Siti Nurhaliza',
          phoneNumber: '082345678901',
          address: 'Jl. Gatot Subroto No. 45',
          city: 'Bandung',
          province: 'Jawa Barat',
          postalCode: '40262',
          createdAt: now,
          updatedAt: now,
        ),
        shippingMethod: 'JNE REG',
        shippingCost: 12000,
        paymentMethod: 'Transfer Bank',
        subtotal: 20000,
        serviceFee: 1000,
        discount: 0,
        total: 33000,
        messageForSeller: 'Mohon kirim / arrange pickup sebelum 23 Jul 2025 untuk menghindari keterlambatan pengiriman.',
        createdAt: now.subtract(const Duration(hours: 5)),
        updatedAt: now.subtract(const Duration(hours: 5)),
      ),
      
      OrderModel(
        id: '#250717S2MN4KLM',
        userId: 'user_003',
        sellerId: storeId ?? 'store_001',
        status: OrderStatus.pending,
        item: OrderItemModel(
          id: 'item_003',
          book: BookModel(
            id: 'book_003',
            sellerId: storeId ?? 'store_001',
            title: 'Laskar Pelangi',
            author: 'Andrea Hirata',
            price: 65000,
            conditionLevel: 'Baik',
            coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1388193878i/1362193.jpg',
            createdAt: now,
            updatedAt: now,
          ),
          quantity: 1,
          price: 65000,
        ),
        shippingAddress: ShippingAddressModel(
          id: 'addr_003',
          userId: 'user_003',
          recipientName: 'Ahmad Rifai',
          phoneNumber: '083456789012',
          address: 'Jl. Ahmad Yani No. 78',
          city: 'Surabaya',
          province: 'Jawa Timur',
          postalCode: '60234',
          createdAt: now,
          updatedAt: now,
        ),
        shippingMethod: 'SiCepat REG',
        shippingCost: 18000,
        paymentMethod: 'Transfer Bank',
        subtotal: 65000,
        serviceFee: 3000,
        discount: 0,
        total: 86000,
        createdAt: now.subtract(const Duration(hours: 8)),
        updatedAt: now.subtract(const Duration(hours: 8)),
      ),
      
      // Perlu Dikirim
      OrderModel(
        id: '#250716S1PQ5RST',
        userId: 'user_004',
        sellerId: storeId ?? 'store_001',
        status: OrderStatus.packing,
        item: OrderItemModel(
          id: 'item_004',
          book: BookModel(
            id: 'book_004',
            sellerId: storeId ?? 'store_001',
            title: 'Bumi Manusia',
            author: 'Pramoedya Ananta Toer',
            price: 75000,
            conditionLevel: 'Seperti Baru',
            coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1398034075i/1398034.jpg',
            createdAt: now,
            updatedAt: now,
          ),
          quantity: 1,
          price: 75000,
        ),
        shippingAddress: ShippingAddressModel(
          id: 'addr_004',
          userId: 'user_004',
          recipientName: 'Dewi Lestari',
          phoneNumber: '084567890123',
          address: 'Jl. Diponegoro No. 56',
          city: 'Yogyakarta',
          province: 'DI Yogyakarta',
          postalCode: '55221',
          createdAt: now,
          updatedAt: now,
        ),
        shippingMethod: 'JNE YES',
        shippingCost: 25000,
        paymentMethod: 'Transfer Bank',
        subtotal: 75000,
        serviceFee: 3500,
        discount: 0,
        total: 103500,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      
      // Dikirim
      OrderModel(
        id: '#250715S9UV6WXY',
        userId: 'user_005',
        sellerId: storeId ?? 'store_001',
        status: OrderStatus.shipped,
        item: OrderItemModel(
          id: 'item_005',
          book: BookModel(
            id: 'book_005',
            sellerId: storeId ?? 'store_001',
            title: 'Ronggeng Dukuh Paruk',
            author: 'Ahmad Tohari',
            price: 55000,
            conditionLevel: 'Baik',
            coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1458115743i/2998613.jpg',
            createdAt: now,
            updatedAt: now,
          ),
          quantity: 1,
          price: 55000,
        ),
        shippingAddress: ShippingAddressModel(
          id: 'addr_005',
          userId: 'user_005',
          recipientName: 'Fitri Handayani',
          phoneNumber: '085678901234',
          address: 'Jl. Pahlawan No. 89',
          city: 'Semarang',
          province: 'Jawa Tengah',
          postalCode: '50134',
          createdAt: now,
          updatedAt: now,
        ),
        shippingMethod: 'JNE REG',
        shippingCost: 16000,
        paymentMethod: 'Transfer Bank',
        subtotal: 55000,
        serviceFee: 2500,
        discount: 0,
        total: 73500,
        trackingNumber: 'JP123456789ID',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      
      OrderModel(
        id: '#250714S8CD7EFG',
        userId: 'user_006',
        sellerId: storeId ?? 'store_001',
        status: OrderStatus.shipped,
        item: OrderItemModel(
          id: 'item_006',
          book: BookModel(
            id: 'book_006',
            sellerId: storeId ?? 'store_001',
            title: 'Negeri 5 Menara',
            author: 'Ahmad Fuadi',
            price: 68000,
            conditionLevel: 'Seperti Baru',
            coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1320527613i/7346208.jpg',
            createdAt: now,
            updatedAt: now,
          ),
          quantity: 1,
          price: 68000,
        ),
        shippingAddress: ShippingAddressModel(
          id: 'addr_006',
          userId: 'user_006',
          recipientName: 'Hendra Gunawan',
          phoneNumber: '086789012345',
          address: 'Jl. Veteran No. 34',
          city: 'Malang',
          province: 'Jawa Timur',
          postalCode: '65112',
          createdAt: now,
          updatedAt: now,
        ),
        shippingMethod: 'SiCepat HALU',
        shippingCost: 20000,
        paymentMethod: 'Transfer Bank',
        subtotal: 68000,
        serviceFee: 3000,
        discount: 0,
        total: 91000,
        trackingNumber: 'SC987654321ID',
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      
      // Selesai
      OrderModel(
        id: '#250708S7HI8JKL',
        userId: 'user_007',
        sellerId: storeId ?? 'store_001',
        status: OrderStatus.completed,
        item: OrderItemModel(
          id: 'item_007',
          book: BookModel(
            id: 'book_007',
            sellerId: storeId ?? 'store_001',
            title: 'Perahu Kertas',
            author: 'Dee Lestari',
            price: 58000,
            conditionLevel: 'Baik',
            coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1313739714i/9428812.jpg',
            createdAt: now,
            updatedAt: now,
          ),
          quantity: 1,
          price: 58000,
        ),
        shippingAddress: ShippingAddressModel(
          id: 'addr_007',
          userId: 'user_007',
          recipientName: 'Indah Permata',
          phoneNumber: '087890123456',
          address: 'Jl. Merdeka No. 12',
          city: 'Denpasar',
          province: 'Bali',
          postalCode: '80114',
          createdAt: now,
          updatedAt: now,
        ),
        shippingMethod: 'JNE REG',
        shippingCost: 22000,
        paymentMethod: 'Transfer Bank',
        subtotal: 58000,
        serviceFee: 2800,
        discount: 0,
        total: 82800,
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now.subtract(const Duration(days: 3)),
        completedAt: now.subtract(const Duration(days: 3)),
      ),
      
      // Pembatalan
      OrderModel(
        id: '#250705S6MN9OPQ',
        userId: 'user_008',
        sellerId: storeId ?? 'store_001',
        status: OrderStatus.cancelled,
        item: OrderItemModel(
          id: 'item_008',
          book: BookModel(
            id: 'book_008',
            sellerId: storeId ?? 'store_001',
            title: 'Sang Pemimpi',
            author: 'Andrea Hirata',
            price: 62000,
            conditionLevel: 'Baik',
            coverImageUrl: 'https://images-na.ssl-images-amazon.com/images/S/compressed.photo.goodreads.com/books/1320433673i/2827614.jpg',
            createdAt: now,
            updatedAt: now,
          ),
          quantity: 1,
          price: 62000,
        ),
        shippingAddress: ShippingAddressModel(
          id: 'addr_008',
          userId: 'user_008',
          recipientName: 'Joko Widodo',
          phoneNumber: '088901234567',
          address: 'Jl. Pemuda No. 67',
          city: 'Solo',
          province: 'Jawa Tengah',
          postalCode: '57126',
          createdAt: now,
          updatedAt: now,
        ),
        shippingMethod: 'JNE REG',
        shippingCost: 14000,
        paymentMethod: 'Transfer Bank',
        subtotal: 62000,
        serviceFee: 3000,
        discount: 0,
        total: 79000,
        messageForSeller: 'Maaf, saya ingin membatalkan pesanan ini karena salah pesan.',
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(days: 4)),
        cancelledAt: now.subtract(const Duration(days: 4)),
      ),
    ];
  }
}
