import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../di/application_module.dart';
import '../../services/seller/product/seller_product_repository.dart';
import '../../services/seller/model/seller_product_model.dart';
import '../../services/seller/seller_repository.dart';
import '../../services/book/model/book_approval_status.dart';

class EditProductController extends GetxController {
  final SellerProductRepository _repository = locator();
  final SellerRepository _sellerRepository = locator();
  final ImagePicker _imagePicker = ImagePicker();

  RxString productId = ''.obs;
  RxString storeId = ''.obs;
  RxString title = ''.obs;
  RxString author = ''.obs;
  RxString description = ''.obs;
  RxString priceText = ''.obs;
  RxString weight = ''.obs;
  RxString pagesText = ''.obs;
  RxString selectedBookType = ''.obs;
  RxString selectedGenre = ''.obs;
  RxString selectedCondition = ''.obs;

  RxList<String> existingImageUrls = <String>[].obs;
  RxList<XFile> newImages = <XFile>[].obs;
  RxList<String> removedImageUrls = <String>[].obs;

  RxBool isLoading = false.obs;
  RxBool isSubmitting = false.obs;
  RxBool isUploadingImages = false.obs;
  RxString errorMessage = ''.obs;
  Rx<ProductStatus> productStatus = ProductStatus.underReview.obs;
  Rx<BookApprovalStatus> approvalStatus = BookApprovalStatus.pending.obs;

  bool get canEdit => approvalStatus.value == BookApprovalStatus.pending || approvalStatus.value == BookApprovalStatus.rejected;

  final List<String> bookTypes = ['Fiksi', 'Non-Fiksi'];

  final List<String> genres = [
    'Fiction', 'Non-Fiction', 'Fantasy', 'Romance', 'Thriller',
    'Science Fiction', 'Mystery', 'Biography', 'History', 'Self-Help',
    'Business', 'Children', 'Horror', 'Poetry', 'Young Adult',
  ];

  final List<Map<String, String>> conditions = [
    {'label': 'Seperti Baru', 'value': 'A'},
    {'label': 'Sangat Baik', 'value': 'B'},
    {'label': 'Baik', 'value': 'C'},
    {'label': 'Perlu Perhatian', 'value': 'D'},
  ];

  static const int minImages = 4;
  static const int maxImages = 10;

  int get totalImageCount => existingImageUrls.length + newImages.length;
  bool get canAddMoreImages => totalImageCount < maxImages;

  bool get isFormValid {
    final hasTitle = title.value.isNotEmpty;
    final hasAuthor = author.value.isNotEmpty;
    final hasCondition = selectedCondition.value.isNotEmpty;
    final hasPages = pagesValue > 0;

    return hasTitle && hasAuthor && hasCondition && hasPages &&
        priceValue > 0 && totalImageCount >= minImages && totalImageCount <= maxImages;
  }

  double get priceValue {
    try {
      return double.parse(priceText.value.replaceAll(',', ''));
    } catch (e) {
      return 0;
    }
  }

  double get weightValue {
    try {
      return double.parse(weight.value.replaceAll(',', ''));
    } catch (e) {
      return 0;
    }
  }

  int get pagesValue {
    try {
      return int.parse(pagesText.value.replaceAll(',', ''));
    } catch (e) {
      return 0;
    }
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      productId.value = args['productId'] as String? ?? '';
      storeId.value = args['storeId'] as String? ?? '';
    } else if (args is String) {
      productId.value = args;
    }
    if (productId.value.isNotEmpty && storeId.value.isNotEmpty) {
      loadProduct();
    }
  }

  Future<void> loadProduct() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _repository.getSellerProductById(
        storeId: storeId.value,
        productId: productId.value,
      );

      result.fold(
        (error) {
          errorMessage.value = error.message;
        },
        (product) {
          _populateFromProduct(product);
        },
      );
    } catch (e) {
      errorMessage.value = 'Gagal memuat data buku: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  void _populateFromProduct(SellerProductModel product) {
    title.value = product.title;
    author.value = product.author;
    description.value = product.description ?? '';
    priceText.value = product.price.toStringAsFixed(0);
    weight.value = product.weight?.toStringAsFixed(0) ?? '';
    pagesText.value = product.book.pages?.toString() ?? '';
    selectedBookType.value = product.bookType ?? '';
    selectedGenre.value = product.genre ?? '';
    selectedCondition.value = product.conditionLevel;
    productStatus.value = product.productStatus;
    approvalStatus.value = product.approvalStatus;

    existingImageUrls.clear();
    if (product.images != null) {
      for (var img in product.images!) {
        existingImageUrls.add(img.imageUrl);
      }
    } else if (product.coverImageUrl != null) {
      existingImageUrls.add(product.coverImageUrl!);
    }
  }

  void updateTitle(String value) => title.value = value;
  void updateAuthor(String value) => author.value = value;
  void updateDescription(String value) => description.value = value;
  void updatePrice(String value) => priceText.value = value;
  void updateWeight(String value) => weight.value = value;
  void updatePages(String value) => pagesText.value = value;
  void selectBookType(String value) => selectedBookType.value = value;
  void selectGenre(String value) => selectedGenre.value = value;
  void selectCondition(String value) => selectedCondition.value = value;

  Future<void> pickMultipleImages() async {
    try {
      if (!canAddMoreImages) {
        errorMessage.value = 'Maksimal $maxImages gambar buku';
        return;
      }

      final List<XFile> images = await _imagePicker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (images.isNotEmpty) {
        final availableSlots = maxImages - totalImageCount;
        final imagesToAdd = images.take(availableSlots).toList();
        newImages.addAll(imagesToAdd);
        errorMessage.value = '';
      }
    } catch (e) {
      errorMessage.value = 'Gagal memilih gambar: ${e.toString()}';
    }
  }

  Future<void> takeSinglePhoto() async {
    try {
      if (!canAddMoreImages) {
        errorMessage.value = 'Maksimal $maxImages gambar buku';
        return;
      }

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        newImages.add(image);
        errorMessage.value = '';
      }
    } catch (e) {
      errorMessage.value = 'Gagal mengambil foto: ${e.toString()}';
    }
  }

  void removeExistingImage(int index) {
    if (index >= 0 && index < existingImageUrls.length) {
      removedImageUrls.add(existingImageUrls[index]);
      existingImageUrls.removeAt(index);
    }
  }

  void removeNewImage(int index) {
    if (index >= 0 && index < newImages.length) {
      newImages.removeAt(index);
    }
  }

  Future<bool> submitEdit() async {
    if (!canEdit) {
      errorMessage.value = 'Buku yang sudah aktif tidak dapat diedit';
      return false;
    }

    if (!isFormValid) {
      if (title.value.isEmpty) {
        errorMessage.value = 'Judul buku tidak boleh kosong';
      } else if (author.value.isEmpty) {
        errorMessage.value = 'Nama penulis tidak boleh kosong';
      } else if (selectedCondition.value.isEmpty) {
        errorMessage.value = 'Kondisi buku harus dipilih';
      } else if (pagesValue <= 0) {
        errorMessage.value = 'Jumlah halaman harus diisi';
      } else if (priceValue <= 0) {
        errorMessage.value = 'Harga harus lebih dari 0';
      } else if (totalImageCount < minImages) {
        errorMessage.value = 'Minimal $minImages gambar buku';
      }
      return false;
    }

    isSubmitting.value = true;
    errorMessage.value = '';

    try {
      List<String> uploadedUrls = [];
      if (newImages.isNotEmpty) {
        isUploadingImages.value = true;
        for (var imageFile in newImages) {
          final uploadResult = await _sellerRepository.uploadImage(imageFile);
          final success = uploadResult.fold(
            (failure) {
              errorMessage.value = 'Gagal mengunggah gambar: ${failure.message}';
              return false;
            },
            (url) {
              uploadedUrls.add(url);
              return true;
            },
          );
          if (!success) {
            isUploadingImages.value = false;
            isSubmitting.value = false;
            return false;
          }
        }
        isUploadingImages.value = false;
      }

      for (var imageUrl in removedImageUrls) {
        await _sellerRepository.deleteImage(imageUrl);
      }

      final allImageUrls = [...existingImageUrls, ...uploadedUrls];

      final updateData = <String, dynamic>{
        'product_name': title.value,
        'author': author.value,
        'description': description.value,
        'price': priceValue,
        'weight': weightValue,
        'pages': pagesValue > 0 ? pagesValue : null,
        'condition_level': selectedCondition.value,
        'images': allImageUrls,
      };

      if (selectedBookType.value.isNotEmpty) {
        updateData['book_type'] = selectedBookType.value;
      }
      if (selectedGenre.value.isNotEmpty) {
        updateData['category'] = selectedGenre.value;
      }

      final result = await _repository.updateProduct(
        productId: productId.value,
        data: updateData,
      );

      isSubmitting.value = false;

      return result.fold(
        (failure) {
          errorMessage.value = 'Gagal menyimpan perubahan: ${failure.message}';
          return false;
        },
        (success) {
          return true;
        },
      );
    } catch (e) {
      isSubmitting.value = false;
      errorMessage.value = 'Terjadi kesalahan: ${e.toString()}';
      return false;
    }
  }
}
