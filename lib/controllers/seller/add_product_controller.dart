import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../di/application_module.dart';
import '../../services/seller/seller_repository.dart';

class AddProductController extends GetxController {
  final SellerRepository sellerRepository = locator();
  final ImagePicker _imagePicker = ImagePicker();

  // Form fields
  RxString productName = ''.obs;
  RxString title = ''.obs; // For book title
  RxString author = ''.obs; // For book author
  RxString description = ''.obs;
  RxString priceText = ''.obs;
  RxString stockText = ''.obs;
  RxString category = ''.obs;
  RxString weight = ''.obs;
  RxList<XFile> productImages = <XFile>[].obs;

  // Book-specific fields
  RxString selectedBookType = ''.obs;
  RxString selectedGenre = ''.obs;
  RxString selectedCondition = ''.obs;
  RxString selectedUsageDuration = ''.obs;

  // Book Type options
  final List<String> bookTypes = [
    'Fisik',
    'E-Book',
  ];

  // Genre options
  final List<String> genres = [
    'Fiction',
    'Non-Fiction',
    'Fantasy',
    'Romance',
    'Thriller',
    'Science Fiction',
    'Mystery',
    'Biography',
    'History',
    'Self-Help',
    'Business',
    'Children',
    'Horror',
    'Poetry',
    'Young Adult',
  ];

  // Condition options with values
  final List<Map<String, String>> conditions = [
    {'label': 'Seperti Baru (A)', 'value': 'A'},
    {'label': 'Sangat Baik (B)', 'value': 'B'},
    {'label': 'Baik (C)', 'value': 'C'},
    {'label': 'Perlu Perhatian (D)', 'value': 'D'},
  ];

  // Usage Duration options
  final List<Map<String, String>> usageDurations = [
    {'label': '< 1 bulan', 'value': '< 1 month'},
    {'label': '1-3 bulan', 'value': '1-3 months'},
    {'label': '3-6 bulan', 'value': '3-6 months'},
    {'label': '6-12 bulan', 'value': '6-12 months'},
    {'label': '> 1 tahun', 'value': '> 1 year'},
  ];

  // UI States
  RxBool isLoading = false.obs;
  RxBool isUploadingImages = false.obs;
  RxString errorMessage = ''.obs;

  // Store ID (can be set from onboarding controller)
  String? storeId;

  // Categories
  final List<String> categories = [
    'Elektronik',
    'Fashion',
    'Buku',
    'Makanan',
    'Lainnya',
  ];

  // Constants
  static const int minImages = 1;
  static const int maxImages = 10;

  // Validation
  bool get isFormValid {
    // For book products, check title and author
    final hasValidName = title.value.isNotEmpty || productName.value.isNotEmpty;
    final hasAuthor = author.value.isNotEmpty;
    final hasCondition = selectedCondition.value.isNotEmpty;
    final hasUsageDuration = selectedUsageDuration.value.isNotEmpty;
    
    return hasValidName &&
        hasAuthor &&
        hasCondition &&
        hasUsageDuration &&
        priceValue > 0 &&
        productImages.length >= minImages &&
        productImages.length <= maxImages;
  }

  double get priceValue {
    try {
      return double.parse(priceText.value.replaceAll(',', ''));
    } catch (e) {
      return 0;
    }
  }

  int get stockValue {
    try {
      return int.parse(stockText.value);
    } catch (e) {
      return 0;
    }
  }

  bool get canAddMoreImages => productImages.length < maxImages;

  @override
  void onInit() {
    super.onInit();
    // Try to get storeId from arguments if available
    if (Get.arguments != null && Get.arguments is String) {
      storeId = Get.arguments as String;
    }
  }

  void updateProductName(String value) {
    productName.value = value;
  }

  void updateTitle(String value) {
    title.value = value;
  }

  void updateAuthor(String value) {
    author.value = value;
  }

  void updateDescription(String value) {
    description.value = value;
  }

  void updatePrice(String value) {
    priceText.value = value;
  }

  void updateStock(String value) {
    stockText.value = value;
  }

  void updateCategory(String value) {
    category.value = value;
  }

  void updateWeight(String value) {
    weight.value = value;
  }

  void selectBookType(String value) {
    selectedBookType.value = value;
  }

  void selectGenre(String value) {
    selectedGenre.value = value;
  }

  void selectCondition(String value) {
    selectedCondition.value = value;
  }

  void selectUsageDuration(String value) {
    selectedUsageDuration.value = value;
  }

  Future<void> pickMultipleImages() async {
    try {
      if (!canAddMoreImages) {
        errorMessage.value = 'Maksimal $maxImages gambar produk';
        Get.snackbar(
          'Peringatan',
          'Maksimal $maxImages gambar produk',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final List<XFile> images = await _imagePicker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (images.isNotEmpty) {
        // Calculate how many images can be added
        final availableSlots = maxImages - productImages.length;
        final imagesToAdd = images.take(availableSlots).toList();

        productImages.addAll(imagesToAdd);
        errorMessage.value = '';

        if (images.length > availableSlots) {
          Get.snackbar(
            'Peringatan',
            'Hanya ${availableSlots} gambar yang ditambahkan. Maksimal $maxImages gambar.',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      }
    } catch (e) {
      errorMessage.value = 'Gagal memilih gambar: ${e.toString()}';
    }
  }

  Future<void> takeSinglePhoto() async {
    try {
      if (!canAddMoreImages) {
        errorMessage.value = 'Maksimal $maxImages gambar produk';
        Get.snackbar(
          'Peringatan',
          'Maksimal $maxImages gambar produk',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        productImages.add(image);
        errorMessage.value = '';
      }
    } catch (e) {
      errorMessage.value = 'Gagal mengambil foto: ${e.toString()}';
    }
  }

  void removeImage(int index) {
    if (index >= 0 && index < productImages.length) {
      productImages.removeAt(index);
    }
  }

  // Alias methods for UI compatibility
  void addProductImage() => pickMultipleImages();
  void takeProductPhoto() => takeSinglePhoto();
  void removeProductImage(int index) => removeImage(index);

  Future<bool> submitProduct([String? providedStoreId]) async {
    final effectiveStoreId = providedStoreId ?? storeId;
    
    if (effectiveStoreId == null) {
      errorMessage.value = 'Store ID tidak ditemukan';
      return false;
    }

    if (!isFormValid) {
      if (title.value.isEmpty && productName.value.isEmpty) {
        errorMessage.value = 'Nama produk tidak boleh kosong';
      } else if (author.value.isEmpty) {
        errorMessage.value = 'Nama penulis tidak boleh kosong';
      } else if (selectedCondition.value.isEmpty) {
        errorMessage.value = 'Kondisi buku harus dipilih';
      } else if (selectedUsageDuration.value.isEmpty) {
        errorMessage.value = 'Lama pemakaian buku harus dipilih';
      } else if (priceValue <= 0) {
        errorMessage.value = 'Harga harus lebih dari 0';
      } else if (productImages.length < minImages) {
        errorMessage.value = 'Minimal $minImages gambar produk';
      } else if (productImages.length > maxImages) {
        errorMessage.value = 'Maksimal $maxImages gambar produk';
      }
      return false;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      // Upload all images first
      List<String> imageUrls = [];
      isUploadingImages.value = true;

      for (var imageFile in productImages) {
        final uploadResult = await sellerRepository.uploadImage(imageFile);

        final success = uploadResult.fold(
          (failure) {
            isUploadingImages.value = false;
            errorMessage.value = 'Gagal mengunggah gambar: ${failure.message}';
            return false;
          },
          (url) {
            imageUrls.add(url);
            return true;
          },
        );

        if (!success) {
          isUploadingImages.value = false;
          isLoading.value = false;
          return false;
        }
      }

      isUploadingImages.value = false;

      // Submit product
      final productTitle = title.value.isNotEmpty ? title.value : productName.value;
      final result = await sellerRepository.addProduct(
        storeId: effectiveStoreId,
        productName: productTitle,
        description: description.value,
        price: priceValue,
        stock: 1, // Default stock for books
        category: selectedGenre.value.isNotEmpty ? selectedGenre.value : 'Buku',
        imageUrls: imageUrls,
      );

      isLoading.value = false;

      return result.fold(
        (failure) {
          errorMessage.value = 'Gagal menambahkan produk: ${failure.message}';
          return false;
        },
        (product) {
          Get.snackbar(
            'Berhasil',
            'Produk berhasil ditambahkan',
            snackPosition: SnackPosition.BOTTOM,
          );
          resetForm();
          return true;
        },
      );
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Terjadi kesalahan: ${e.toString()}';
      return false;
    }
  }

  void resetForm() {
    productName.value = '';
    title.value = '';
    author.value = '';
    description.value = '';
    priceText.value = '';
    stockText.value = '';
    category.value = '';
    weight.value = '';
    selectedBookType.value = '';
    selectedGenre.value = '';
    selectedCondition.value = '';
    selectedUsageDuration.value = '';
    productImages.clear();
    errorMessage.value = '';
  }

  @override
  void onClose() {
    resetForm();
    super.onClose();
  }
}
