import 'package:get/get.dart';
import '../../di/application_module.dart';
import '../../routes/app_routes.dart';
import '../../services/seller/seller_repository.dart';
import '../../services/checkout/checkout_repository.dart';
import '../../services/checkout/model/shipping_address_model.dart';

class StoreInfoController extends GetxController {
  final SellerRepository sellerRepository = locator();
  final CheckoutRepository checkoutRepository = locator();


  RxString storeName = ''.obs;
  Rx<ShippingAddressModel?> selectedAddress = Rx<ShippingAddressModel?>(null);
  RxList<String> selectedShippingServices = <String>[].obs;


  String? createdStoreId;
  RxBool hasExistingStore = false.obs;
  String? userId;


  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;
  RxList<ShippingAddressModel> availableAddresses = <ShippingAddressModel>[].obs;
  RxBool isLoadingAddresses = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadAddresses();
  }

  Future<void> checkExistingStore(String userId) async {
    this.userId = userId;
    final result = await sellerRepository.getStoreByUserId(userId);

    result.fold(
      (failure) {

        hasExistingStore.value = false;
      },
      (store) {
        if (store != null) {
          hasExistingStore.value = true;
          createdStoreId = store.id;

          storeName.value = store.storeName;

        }
      },
    );
  }


  bool get isFormValid {
    return storeName.value.isNotEmpty &&
        selectedAddress.value != null &&
        selectedShippingServices.isNotEmpty;
  }

  void updateStoreName(String value) {
    storeName.value = value;
  }

  void selectAddress(ShippingAddressModel address) {
    selectedAddress.value = address;
  }

  void toggleShippingService(String service) {
    if (selectedShippingServices.contains(service)) {
      selectedShippingServices.remove(service);
    } else {
      selectedShippingServices.add(service);
    }
  }

  Future<void> loadAddresses() async {
    isLoadingAddresses.value = true;

    final result = await checkoutRepository.getShippingAddresses();

    result.fold(
      (failure) {
        print('Error loading addresses: ${failure.message}');
        isLoadingAddresses.value = false;
      },
      (addresses) {
        availableAddresses.assignAll(addresses);


        if (selectedAddress.value == null) {
          final defaultAddress = addresses.firstWhereOrNull((addr) => addr.isDefault);
          if (defaultAddress != null) {
            selectedAddress.value = defaultAddress;
          }
        }

        isLoadingAddresses.value = false;
      },
    );
  }

  Future<bool> createStore(String userId) async {
    if (!isFormValid) {
      if (storeName.value.isEmpty) {
        errorMessage.value = 'Nama toko tidak boleh kosong';
      } else if (selectedAddress.value == null) {
        errorMessage.value = 'Alamat toko harus dipilih';
      } else if (selectedShippingServices.isEmpty) {
        errorMessage.value = 'Pilih minimal satu jasa pengiriman';
      } else {
        errorMessage.value = 'Mohon lengkapi semua data yang diperlukan';
      }
      return false;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await sellerRepository.createStore(
        userId: userId,
        storeName: storeName.value,
        email: null,
        phoneNumber: null,
        storeAddressId: selectedAddress.value!.id,
      );

      isLoading.value = false;

      return result.fold(
        (failure) {
          errorMessage.value = 'Gagal membuat toko: ${failure.message}';
          return false;
        },
        (store) {
          createdStoreId = store.id;
          final message = hasExistingStore.value
              ? 'Informasi toko berhasil diperbarui'
              : 'Toko "${store.storeName}" berhasil dibuat';
          Get.snackbar(
            'Berhasil',
            message,
            snackPosition: SnackPosition.BOTTOM,
          );
          return true;
        },
      );
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Terjadi kesalahan: $e';
      return false;
    }
  }

  void navigateToAddAddress() {


    Get.toNamed(AppRoutes.addressAdd);
  }

  void clearForm() {
    storeName.value = '';
    selectedAddress.value = null;
    selectedShippingServices.clear();
    errorMessage.value = '';
  }
}
