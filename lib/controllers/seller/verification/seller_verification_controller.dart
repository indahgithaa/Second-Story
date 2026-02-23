import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/services/seller/profile/seller_repository.dart';
import 'package:second_story/services/buyer/checkout/checkout_repository.dart';
import 'package:second_story/services/buyer/checkout/model/shipping_address_model.dart';
import 'package:second_story/services/shared/shipping/shipping_repository.dart';
import 'package:second_story/services/shared/shipping/models/shipping_service_model.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';

class SellerVerificationController extends GetxController {
  final SellerRepository sellerRepository = locator();
  final CheckoutRepository checkoutRepository = locator();
  final ShippingRepository shippingRepository = locator();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  RxString fullName = ''.obs;
  RxString birthDate = ''.obs;
  RxString email = ''.obs;
  RxString phoneNumber = ''.obs;
  Rx<ShippingAddressModel?> selectedAddress = Rx<ShippingAddressModel?>(null);
  RxList<String> selectedShippingTypes = <String>[].obs;
  RxList<ShippingAddressModel> availableAddresses = <ShippingAddressModel>[].obs;
  RxList<ShippingServiceModel> availableShippingServices = <ShippingServiceModel>[].obs;

  RxBool isLoading = false.obs;
  RxBool isLoadingAddresses = false.obs;
  RxBool isLoadingShippingServices = false.obs;
  RxString errorMessage = ''.obs;
  
  RxBool isEmailVerified = false.obs;
  RxBool isPhoneVerified = false.obs;
  RxBool canEditEmail = true.obs;
  RxBool agreedToTerms = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    loadAddresses();
    loadShippingServices();
  }

  Future<void> _loadUserData() async {
    final authController = Get.find<AuthController>();
    final currentUser = authController.currentUser.value;
    
    if (currentUser != null) {
      email.value = currentUser.email;
      fullName.value = currentUser.fullName ?? currentUser.username;
      phoneNumber.value = currentUser.phoneNumber ?? '';
      birthDate.value = currentUser.birthDate ?? '';
      isEmailVerified.value = currentUser.emailVerified;
      isPhoneVerified.value = currentUser.phoneVerified;
      
      canEditEmail.value = isPhoneVerified.value;
    }
  }

  bool get isFormValid {
    return fullName.value.isNotEmpty &&
        birthDate.value.isNotEmpty &&
        email.value.isNotEmpty &&
        _isValidEmail(email.value) &&
        phoneNumber.value.isNotEmpty &&
        agreedToTerms.value;
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  void updateFullName(String value) {
    fullName.value = value;
  }

  void updateBirthDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    birthDate.value = '$day/$month/$year';
  }

  void updateEmail(String value) {
    if (canEditEmail.value) {
      email.value = value;
    } else {
      errorMessage.value = 'Email hanya bisa diubah setelah No. HP terverifikasi';
    }
  }

  void updatePhoneNumber(String value) {
    phoneNumber.value = value;
  }

  void toggleTermsAgreement(bool? value) {
    agreedToTerms.value = value ?? false;
  }

  void selectAddress(ShippingAddressModel? address) {
    selectedAddress.value = address;
  }

  void toggleShippingType(String shippingTypeId, bool selected) {
    if (selected) {
      if (!selectedShippingTypes.contains(shippingTypeId)) {
        selectedShippingTypes.add(shippingTypeId);
      }
    } else {
      selectedShippingTypes.remove(shippingTypeId);
    }
  }

  Future<void> loadAddresses() async {
    final authController = Get.find<AuthController>();
    final userId = authController.currentUser.value?.uid;
    
    if (userId == null) return;

    isLoadingAddresses.value = true;
    
    final result = await checkoutRepository.getUserAddresses();
    
    result.fold(
      (failure) {
        print('Error loading addresses: ${failure.message}');
        isLoadingAddresses.value = false;
      },
      (addresses) {
        availableAddresses.assignAll(addresses);
        
        if (selectedAddress.value == null && addresses.isNotEmpty) {
          final defaultAddress = addresses.firstWhereOrNull((addr) => addr.isDefault);
          selectedAddress.value = defaultAddress ?? addresses.first;
        }
        
        isLoadingAddresses.value = false;
      },
    );
  }

  Future<void> loadShippingServices() async {
    isLoadingShippingServices.value = true;
    
    try {
      final services = await shippingRepository.getActiveShippingServices();
      availableShippingServices.assignAll(services);
      
      print('SellerVerificationController: Loaded ${services.length} shipping services');
      
      isLoadingShippingServices.value = false;
    } catch (e) {
      print('SellerVerificationController: Error loading shipping services: $e');
      isLoadingShippingServices.value = false;
    }
  }

  Future<bool> submitVerification(String userId) async {
    if (!isFormValid) {
      if (fullName.value.isEmpty) {
        errorMessage.value = 'Nama lengkap tidak boleh kosong';
      } else if (birthDate.value.isEmpty) {
        errorMessage.value = 'Tanggal lahir tidak boleh kosong';
      } else if (email.value.isEmpty) {
        errorMessage.value = 'Email tidak boleh kosong';
      } else if (!_isValidEmail(email.value)) {
        errorMessage.value = 'Format email tidak valid';
      } else if (phoneNumber.value.isEmpty) {
        errorMessage.value = 'Nomor HP tidak boleh kosong';
      } else if (!agreedToTerms.value) {
        errorMessage.value = 'Anda harus menyetujui syarat dan ketentuan';
      } else {
        errorMessage.value = 'Mohon lengkapi semua data yang diperlukan';
      }
      return false;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final authController = Get.find<AuthController>();
      final currentUser = authController.currentUser.value;
      
      if (currentUser?.phoneNumber != phoneNumber.value) {
        await _firestore.collection('users').doc(userId).update({
          'phoneNumber': phoneNumber.value,
        });
      }
      
      if (currentUser?.email != email.value) {
        await _firestore.collection('users').doc(userId).update({
          'email': email.value,
        });
      }

      final result = await sellerRepository.submitVerification(
        userId: userId,
        fullName: fullName.value,
        birthDate: birthDate.value,
        email: email.value,
        phoneNumber: phoneNumber.value,
      );

      isLoading.value = false;

      return result.fold(
        (failure) {
          errorMessage.value = 'Gagal mengirim verifikasi: ${failure.message}';
          return false;
        },
        (verification) {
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
    fullName.value = '';
    birthDate.value = '';
    email.value = '';
    phoneNumber.value = '';
    selectedAddress.value = null;
    selectedShippingTypes.clear();
    errorMessage.value = '';
  }

  @override
  void onClose() {
    resetForm();
    super.onClose();
  }
}
