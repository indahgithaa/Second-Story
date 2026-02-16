import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/product/product_detail_controller.dart';
import '../../utils/formatter_util.dart';

class ProductDetailScreen extends StatelessWidget {
  final String bookId;
  
  const ProductDetailScreen({
    super.key,
    required this.bookId,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProductDetailController());
    
    // Load book detail when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadBookDetail(bookId);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Text('Error: ${controller.errorMessage.value}'),
          );
        }

        final book = controller.book.value;
        if (book == null) {
          return const Center(child: Text('Buku tidak ditemukan'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cover Image
              if (book.coverImageUrl != null)
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      book.coverImageUrl!,
                      height: 300,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              
              // Title
              Text(
                book.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              
              // Author
              Text(
                'Oleh ${book.author}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 16),
              
              // Price
              Text(
                FormatterUtil.formatPrice(book.price),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 8),
              
              // Condition
              Row(
                children: [
                  const Text('Kondisi: '),
                  Chip(
                    label: Text(book.conditionLabel),
                    backgroundColor: Colors.blue.shade100,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Genre
              if (book.genre != null)
                Row(
                  children: [
                    const Text('Genre: '),
                    Chip(
                      label: Text(book.genre!),
                      backgroundColor: Colors.purple.shade100,
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              
              // Description
              if (book.description != null) ...[
                const Text(
                  'Deskripsi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(book.description!),
                const SizedBox(height: 16),
              ],
              
              // Seller Info
              if (book.sellerInfo != null) ...[
                const Divider(),
                const SizedBox(height: 16),
                const Text(
                  'Informasi Penjual',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(book.sellerInfo!.fullname),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (book.sellerInfo!.location != null)
                        Text(book.sellerInfo!.location!),
                      Text(
                        'Trust Score: ${book.sellerInfo!.trustScore}/5.0',
                      ),
                      Text(
                        '${book.sellerInfo!.totalTransactions} transaksi',
                      ),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 24),
              
              // Buy Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Implement buy functionality
                    Get.snackbar(
                      'Info',
                      'Fitur pembelian belum diimplementasi',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Beli Sekarang',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
