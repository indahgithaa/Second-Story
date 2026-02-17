import 'package:get/get.dart';
import '../../di/application_module.dart';
import '../../services/seller/seller_repository.dart';

class SellerVerificationController extends GetxController {
  final SellerRepository sellerRepository = locator();

  // Form fields
  RxString fullName = ''.obs;
  RxString birthDate = ''.obs;
  RxString email = ''.obs;
  RxString phoneNumber = ''.obs;
  RxBool agreedToTerms = false.obs;

  // UI States
  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;

  // Validation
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
    // Format: dd/MM/yyyy
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    birthDate.value = '$day/$month/$year';
  }

  void updateEmail(String value) {
    email.value = value;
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
          // Reset form on success
          Get.snackbar(
            'Berhasil',
            'Data diri berhasil disimpan',
            snackPosition: SnackPosition.BOTTOM,
          );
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
