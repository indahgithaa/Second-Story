import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../di/application_module.dart';
import '../../services/seller/seller_repository.dart';
import '../auth/auth_controller.dart';

class SellerVerificationController extends GetxController {
  final SellerRepository sellerRepository = locator();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Form fields
  RxString fullName = ''.obs;
  RxString birthDate = ''.obs;
  RxString email = ''.obs;
  RxString phoneNumber = ''.obs;
  RxBool agreedToTerms = false.obs;

  // Loading and error states
  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;
  
  // User verification status
  RxBool isEmailVerified = false.obs;
  RxBool isPhoneVerified = false.obs;
  RxBool canEditEmail = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
  }

  // Load user data from AuthController
  Future<void> _loadUserData() async {
    final authController = Get.find<AuthController>();
    final currentUser = authController.currentUser.value;
    
    if (currentUser != null) {
      email.value = currentUser.email;
      fullName.value = currentUser.fullName;
      phoneNumber.value = currentUser.phoneNumber ?? '';
      isEmailVerified.value = currentUser.emailVerified;
      isPhoneVerified.value = currentUser.phoneVerified;
      
      // Email can only be changed if phone is verified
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

  void toggleAgreedToTerms(bool value) {
    agreedToTerms.value = value;
  }

  void toggleTermsAgreement(bool? value) {
    agreedToTerms.value = value ?? false;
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
        errorMessage.value = 'Anda harus menyetujui syarat & ketentuan';
      } else {
        errorMessage.value = 'Mohon lengkapi semua data yang diperlukan';
      }
      return false;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      // Update user's phone number if it was just added
      final authController = Get.find<AuthController>();
      final currentUser = authController.currentUser.value;
      
      if (currentUser?.phoneNumber != phoneNumber.value) {
        await _firestore.collection('users').doc(userId).update({
          'phoneNumber': phoneNumber.value,
        });
      }

      // Submit verification
      final result = await sellerRepository.submitVerification(
        userId: userId,
        businessType: 'perorangan',
        ktpImageUrl: '',
        fullName: fullName.value,
        nik: '',
        agreedToTerms: agreedToTerms.value,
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
    agreedToTerms.value = false;
    errorMessage.value = '';
  }

  @override
  void onClose() {
    resetForm();
    super.onClose();
  }
}
