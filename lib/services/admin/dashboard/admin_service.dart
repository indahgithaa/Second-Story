import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:second_story/services/shared/seller_verification/models/seller_verification_model.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/services/shared/complaint/models/complaint_model.dart';
import 'package:second_story/services/shared/auth/models/user_model.dart' as app_user;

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

  Stream<List<SellerVerificationRequest>> getPendingVerifications() {
    return _firestore
        .collection('seller_verifications')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                SellerVerificationRequest.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Stream<List<SellerVerificationRequest>> getVerifications(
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
                SellerVerificationRequest.fromFirestore(doc.id, doc.data()))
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

      final verification = SellerVerificationRequest.fromFirestore(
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

    } catch (e) {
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

    } catch (e) {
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
            .map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return BookModel.fromJson(data);
            })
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
            .map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return BookModel.fromJson(data);
            })
            .toList());
  }

  Future<void> approveBook(String bookId) async {
    try {
      await _firestore.collection('books').doc(bookId).update({
        'status': 'approved',
        'approvedAt': FieldValue.serverTimestamp(),
        'approvedBy': currentUid,
      });

    } catch (e) {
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

    } catch (e) {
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

    } catch (e) {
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

  Stream<List<app_user.User>> getAllUsers() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => app_user.User.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<app_user.User>> searchUsers(String query) {
    return _firestore
        .collection('users')
        .where('fullName', isGreaterThanOrEqualTo: query)
        .where('fullName', isLessThanOrEqualTo: query + '\uf8ff')
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => app_user.User.fromMap(doc.data(), doc.id))
            .toList());
  }
}
