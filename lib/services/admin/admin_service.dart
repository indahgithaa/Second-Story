import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:second_story/models/seller_verification_model.dart';
import 'package:second_story/models/book_model.dart';
import 'package:second_story/models/complaint_model.dart';
import 'package:second_story/models/user_model.dart';

class AdminService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;
  String? get currentUid => currentUser?.uid;

  Future<bool> isAdmin() async {
    if (currentUid == null) return false;

    try {
      final doc = await _firestore.collection('users').doc(currentUid).get();
      final data = doc.data();
      return data?['isAdmin'] == true;
    } catch (e) {
      return false;
    }
  }

  Stream<List<SellerVerificationModel>> getPendingVerifications() {
    return _firestore
        .collection('seller_verifications')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                SellerVerificationModel.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Stream<List<SellerVerificationModel>> getVerifications(
      {String? statusFilter}) {
    Query<Map<String, dynamic>> query =
        _firestore.collection('seller_verifications');

    if (statusFilter != null) {
      query = query.where('status', isEqualTo: statusFilter);
    }

    return query
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                SellerVerificationModel.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Future<void> approveSellerVerification(String verificationId) async {
    try {
      final verificationDoc = await _firestore
          .collection('seller_verifications')
          .doc(verificationId)
          .get();

      if (!verificationDoc.exists) {
        throw 'Verification not found';
      }

      final verification = SellerVerificationModel.fromFirestore(
          verificationDoc.id, verificationDoc.data()!);

      await _firestore
          .collection('seller_verifications')
          .doc(verificationId)
          .update({
        'status': 'approved',
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewedBy': currentUid,
      });

      await _firestore.collection('users').doc(verification.userId).update({
        'role': 'seller',
        'sellerLevel': 'basic',
        'isPhoneVerified': true,
      });

      Get.snackbar('Success', 'Seller verification approved',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to approve: $e',
          snackPosition: SnackPosition.BOTTOM);
      rethrow;
    }
  }

  Future<void> rejectSellerVerification(
      String verificationId, String reason) async {
    try {
      await _firestore
          .collection('seller_verifications')
          .doc(verificationId)
          .update({
        'status': 'rejected',
        'rejectionReason': reason,
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewedBy': currentUid,
      });

      Get.snackbar('Success', 'Seller verification rejected',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to reject: $e',
          snackPosition: SnackPosition.BOTTOM);
      rethrow;
    }
  }

  Stream<List<BookModel>> getPendingBooks() {
    return _firestore
        .collection('books')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookModel.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Stream<List<BookModel>> getBooks({String? statusFilter}) {
    Query<Map<String, dynamic>> query = _firestore.collection('books');

    if (statusFilter != null) {
      query = query.where('status', isEqualTo: statusFilter);
    }

    return query
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookModel.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Future<void> approveBook(String bookId) async {
    try {
      await _firestore.collection('books').doc(bookId).update({
        'status': 'approved',
        'approvedAt': FieldValue.serverTimestamp(),
        'approvedBy': currentUid,
      });

      Get.snackbar('Success', 'Book approved',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to approve: $e',
          snackPosition: SnackPosition.BOTTOM);
      rethrow;
    }
  }

  Future<void> rejectBook(String bookId, String reason) async {
    try {
      await _firestore.collection('books').doc(bookId).update({
        'status': 'rejected',
        'rejectionReason': reason,
        'approvedAt': FieldValue.serverTimestamp(),
        'approvedBy': currentUid,
      });

      Get.snackbar('Success', 'Book rejected',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to reject: $e',
          snackPosition: SnackPosition.BOTTOM);
      rethrow;
    }
  }

  Stream<List<ComplaintModel>> getOpenComplaints() {
    return _firestore
        .collection('complaints')
        .where('status', isEqualTo: 'open')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ComplaintModel.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Stream<List<ComplaintModel>> getComplaints({String? statusFilter}) {
    Query<Map<String, dynamic>> query = _firestore.collection('complaints');

    if (statusFilter != null) {
      query = query.where('status', isEqualTo: statusFilter);
    }

    return query
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ComplaintModel.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Future<void> resolveComplaint(String complaintId, String resolution) async {
    try {
      await _firestore.collection('complaints').doc(complaintId).update({
        'status': 'resolved',
        'resolution': resolution,
        'resolvedAt': FieldValue.serverTimestamp(),
        'resolvedBy': currentUid,
      });

      Get.snackbar('Success', 'Complaint resolved',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to resolve: $e',
          snackPosition: SnackPosition.BOTTOM);
      rethrow;
    }
  }

  Future<Map<String, int>> getDashboardStats() async {
    try {
      final pendingVerifications = await _firestore
          .collection('seller_verifications')
          .where('status', isEqualTo: 'pending')
          .count()
          .get();

      final pendingBooks = await _firestore
          .collection('books')
          .where('status', isEqualTo: 'pending')
          .count()
          .get();

      final openComplaints = await _firestore
          .collection('complaints')
          .where('status', isEqualTo: 'open')
          .count()
          .get();

      final totalUsers = await _firestore.collection('users').count().get();

      return {
        'pendingVerifications': pendingVerifications.count ?? 0,
        'pendingBooks': pendingBooks.count ?? 0,
        'openComplaints': openComplaints.count ?? 0,
        'totalUsers': totalUsers.count ?? 0,
      };
    } catch (e) {
      print('Error getting stats: $e');
      return {
        'pendingVerifications': 0,
        'pendingBooks': 0,
        'openComplaints': 0,
        'totalUsers': 0,
      };
    }
  }

  Stream<List<UserModel>> getAllUsers() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserModel.fromFirestore(doc.data()))
            .toList());
  }

  Stream<List<UserModel>> searchUsers(String query) {
    return _firestore
        .collection('users')
        .where('fullName', isGreaterThanOrEqualTo: query)
        .where('fullName', isLessThanOrEqualTo: query + '\uf8ff')
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserModel.fromFirestore(doc.data()))
            .toList());
  }
}
