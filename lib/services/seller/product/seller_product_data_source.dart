import 'package:dartz/dartz.dart';
import '../../lib/model/error_response.dart';
import '../model/seller_product_model.dart';
import '../../book/model/book_model.dart';

class SellerProductDataSource {
  /// Get all products for a specific seller/store
  Future<Either<ErrorResponse, List<SellerProductModel>>> getSellerProducts({
    required String storeId,
    ProductStatus? status,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      
      final now = DateTime.now();
      
      final allProducts = [
        // Aktif products
        SellerProductModel(
          book: BookModel(
            id: 'prod_001',
            sellerId: storeId,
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
            sellerId: storeId,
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
            sellerId: storeId,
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
            sellerId: storeId,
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
            sellerId: storeId,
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
            sellerId: storeId,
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
            sellerId: storeId,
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
      
      // Filter by status if provided
      final filteredProducts = status != null
          ? allProducts.where((product) => product.productStatus == status).toList()
          : allProducts;
      
      return Right(filteredProducts);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  /// Get a specific product by ID
  Future<Either<ErrorResponse, SellerProductModel>> getSellerProductById({
    required String storeId,
    required String productId,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      final productsResult = await getSellerProducts(storeId: storeId);
      
      return productsResult.fold(
        (error) => Left(error),
        (products) {
          try {
            final product = products.firstWhere((p) => p.id == productId);
            return Right(product);
          } catch (e) {
            return Left(ErrorResponse(
              code: 404,
              message: 'Produk tidak ditemukan',
            ));
          }
        },
      );
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  /// Archive a product
  Future<Either<ErrorResponse, bool>> archiveProduct({
    required String storeId,
    required String productId,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      
      // TODO: Implement actual archive logic
      // This would update the product status in the backend
      
      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  /// Delete a product
  Future<Either<ErrorResponse, bool>> deleteProduct({
    required String storeId,
    required String productId,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      
      // TODO: Implement actual delete logic
      
      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  /// Update product stock
  Future<Either<ErrorResponse, bool>> updateProductStock({
    required String storeId,
    required String productId,
    required int newStock,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      
      // TODO: Implement actual stock update logic
      
      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }

  /// Toggle product active status
  Future<Either<ErrorResponse, bool>> toggleProductStatus({
    required String storeId,
    required String productId,
    required bool isActive,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      
      // TODO: Implement actual toggle logic
      
      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: e.toString()));
    }
  }
}
