import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:second_story/services/admin/admin_service.dart';
import 'package:second_story/services/admin/models/seller_verification_model.dart';
import '../../screens/admin/admin_sellers_screen.dart';

class SellerVerificationController extends GetxController {
  final AdminService _adminService = Get.find<AdminService>();

  final Rx<VerificationTab> selectedTab = VerificationTab.pending.obs;
  final RxList<SellerVerificationRequest> verifications = <SellerVerificationRequest>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadVerifications();
  }

  Future<void> loadVerifications() async {
    isLoading.value = true;
    try {
      final stream = _adminService.getVerifications();
      await for (final verificationsList in stream.take(1)) {
        verifications.value = verificationsList.map((v) => _convertToRequest(v)).toList();
        break;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load verifications: $e');
    } finally {
      isLoading.value = false;
    }
  }

  SellerVerificationRequest _convertToRequest(dynamic verification) {
    return SellerVerificationRequest(
      id: verification.id ?? '',
      userId: verification.userId ?? '',
      userName: verification.businessName ?? '',
      userEmail: verification.email ?? '',
      fullName: verification.businessName ?? '',
      phoneNumber: verification.phoneNumber ?? '',
      address: verification.address ?? '',
      shippingServices: [],
      status: VerificationStatus.fromString(verification.status ?? 'pending'),
      createdAt: verification.createdAt ?? DateTime.now(),
      updatedAt: verification.updatedAt ?? DateTime.now(),
    );
  }

  void setTab(VerificationTab tab) {
    selectedTab.value = tab;
  }

  List<SellerVerificationRequest> get filteredVerifications {
    switch (selectedTab.value) {
      case VerificationTab.pending:
        return verifications.where((v) => v.status.isPending).toList();
      case VerificationTab.approved:
        return verifications.where((v) => v.status.isApproved).toList();
      case VerificationTab.rejected:
        return verifications.where((v) => v.status.isRejected).toList();
    }
  }

  int get pendingCount => verifications.where((v) => v.status.isPending).length;
  int get approvedCount => verifications.where((v) => v.status.isApproved).length;
  int get rejectedCount => verifications.where((v) => v.status.isRejected).length;

  Future<void> refresh() async {
    await loadVerifications();
  }

  Future<void> approveVerification(String verificationId) async {
    isLoading.value = true;
    try {
      await _adminService.approveSellerVerification(verificationId);
      Get.snackbar(
        'Success',
        'Seller berhasil diverifikasi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      await loadVerifications();
    } catch (e) {
      Get.snackbar('Error', 'Failed to approve: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> rejectVerification(String verificationId, String reason) async {
    isLoading.value = true;
    try {
      await _adminService.rejectSellerVerification(verificationId, reason);
      Get.snackbar(
        'Success',
        'Verifikasi ditolak',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      await loadVerifications();
    } catch (e) {
      Get.snackbar('Error', 'Failed to reject: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
