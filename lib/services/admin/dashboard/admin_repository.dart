import 'package:dartz/dartz.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/services/shared/book/model/book_approval_status.dart';
import 'package:second_story/services/shared/complaint/models/complaint_model.dart';
import 'package:second_story/services/shared/seller_verification/models/seller_verification_model.dart';

class AdminRepository {
  final FirebaseFirestore _firestore;

  AdminRepository({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  Future<Either<String, List<BookModel>>> getAllBooks({int limit = 100}) async {
    try {
      print('🔍 Fetching books from Firestore...');
      
      Query query = _firestore.collection('books').limit(limit);
      
      try {
        query = query.orderBy('created_at', descending: true);
      } catch (e) {
        print('Cannot order by created_at (index might be missing): $e');
      }
      
      final querySnapshot = await query.get();
      print('Found ${querySnapshot.docs.length} documents in Firestore');

      final books = <BookModel>[];
      
      for (final doc in querySnapshot.docs) {
        try {
          final data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          
          print('Processing book: ${doc.id}');
          
          final book = BookModel.fromJson(data);
          books.add(book);
        } catch (e) {
          print('Error parsing book ${doc.id}: $e');
          continue;
        }
      }

      print('Successfully loaded ${books.length} books from Firestore');
      print('Breakdown - Pending: ${books.where((b) => b.approvalStatus.isPending).length}, Approved: ${books.where((b) => b.approvalStatus.isApproved).length}, Rejected: ${books.where((b) => b.approvalStatus.isRejected).length}');
      return Right(books);
    } catch (e) {
      print('Failed to fetch books collection: ${e.toString()}');
      return Left('Failed to fetch books: ${e.toString()}');
    }
  }

  Future<Either<String, List<BookModel>>> getPendingBooks({int limit = 50}) async {
    try {
      final querySnapshot = await _firestore
          .collection('books')
          .where('approval_status', isEqualTo: 'pending')
          .orderBy('created_at', descending: true)
          .limit(limit)
          .get();

      final books = querySnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return BookModel.fromJson(data);
      }).toList();

      return Right(books);
    } catch (e) {
      return Left('Failed to fetch pending books: ${e.toString()}');
    }
  }

  Future<Either<String, bool>> approveBook(String bookId, String adminId) async {
    try {
      await _firestore.collection('books').doc(bookId).update({
        'approval_status': BookApprovalStatus.approved.value,
        'reviewed_by_admin_id': adminId,
        'reviewed_at': FieldValue.serverTimestamp(),
        'is_active': true,
      });

      return const Right(true);
    } catch (e) {
      return Left('Failed to approve book: ${e.toString()}');
    }
  }

  Future<Either<String, bool>> rejectBook(
    String bookId,
    String adminId,
    String reason,
  ) async {
    try {
      await _firestore.collection('books').doc(bookId).update({
        'approval_status': BookApprovalStatus.rejected.value,
        'reviewed_by_admin_id': adminId,
        'reviewed_at': FieldValue.serverTimestamp(),
        'rejection_reason': reason,
        'is_active': false,
      });

      return const Right(true);
    } catch (e) {
      return Left('Failed to reject book: ${e.toString()}');
    }
  }

  Future<Either<String, bool>> cancelApproval(String bookId, String adminId) async {
    try {
      await _firestore.collection('books').doc(bookId).update({
        'approval_status': BookApprovalStatus.pending.value,
        'reviewed_by_admin_id': adminId,
        'reviewed_at': FieldValue.serverTimestamp(),
        'rejection_reason': FieldValue.delete(),
        'is_active': false,
      });

      return const Right(true);
    } catch (e) {
      return Left('Failed to cancel approval: ${e.toString()}');
    }
  }

  Future<Either<String, bool>> cancelRejection(String bookId, String adminId) async {
    try {
      await _firestore.collection('books').doc(bookId).update({
        'approval_status': BookApprovalStatus.pending.value,
        'reviewed_by_admin_id': adminId,
        'reviewed_at': FieldValue.serverTimestamp(),
        'rejection_reason': FieldValue.delete(),
        'is_active': false,
      });

      return const Right(true);
    } catch (e) {
      return Left('Failed to cancel rejection: ${e.toString()}');
    }
  }

  Future<Either<String, Map<String, int>>> getBookApprovalStats() async {
    try {
      final pending = await _firestore
          .collection('books')
          .where('approval_status', isEqualTo: 'pending')
          .count()
          .get();

      final approved = await _firestore
          .collection('books')
          .where('approval_status', isEqualTo: 'approved')
          .count()
          .get();

      final rejected = await _firestore
          .collection('books')
          .where('approval_status', isEqualTo: 'rejected')
          .count()
          .get();

      return Right({
        'pending': pending.count ?? 0,
        'approved': approved.count ?? 0,
        'rejected': rejected.count ?? 0,
      });
    } catch (e) {
      return Left('Failed to fetch stats: ${e.toString()}');
    }
  }

  Future<Either<String, List<ComplaintModel>>> getComplaints({
    ComplaintStatus? status,
    int limit = 50,
  }) async {
    try {
      Query query = _firestore
          .collection('complaints')
          .orderBy('created_at', descending: true)
          .limit(limit);

      if (status != null) {
        query = query.where('status', isEqualTo: status.value);
      }

      final querySnapshot = await query.get();

      final complaints = querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return ComplaintModel.fromJson(data);
      }).toList();

      return Right(complaints);
    } catch (e) {
      return Left('Failed to fetch complaints: ${e.toString()}');
    }
  }

  Future<Either<String, bool>> updateComplaintStatus(
    String complaintId,
    ComplaintStatus status,
    String adminId, {
    String? response,
  }) async {
    try {
      final updates = <String, dynamic>{
        'status': status.value,
        'handled_by_admin_id': adminId,
        'updated_at': FieldValue.serverTimestamp(),
      };

      if (response != null) {
        updates['admin_response'] = response;
      }

      if (status == ComplaintStatus.resolved) {
        updates['resolved_at'] = FieldValue.serverTimestamp();
      }

      await _firestore.collection('complaints').doc(complaintId).update(updates);

      return const Right(true);
    } catch (e) {
      return Left('Failed to update complaint: ${e.toString()}');
    }
  }

  Future<Either<String, Map<String, int>>> getComplaintStats() async {
    try {
      final open = await _firestore
          .collection('complaints')
          .where('status', isEqualTo: 'open')
          .count()
          .get();

      final investigating = await _firestore
          .collection('complaints')
          .where('status', isEqualTo: 'investigating')
          .count()
          .get();

      final resolved = await _firestore
          .collection('complaints')
          .where('status', isEqualTo: 'resolved')
          .count()
          .get();

      return Right({
        'open': open.count ?? 0,
        'investigating': investigating.count ?? 0,
        'resolved': resolved.count ?? 0,
      });
    } catch (e) {
      return Left('Failed to fetch stats: ${e.toString()}');
    }
  }

  Future<Either<String, List<SellerVerificationRequest>>> getPendingVerifications({
    int limit = 50,
  }) async {
    try {
      final querySnapshot = await _firestore
          .collection('seller_verifications')
          .where('status', isEqualTo: 'pending')
          .orderBy('created_at', descending: true)
          .limit(limit)
          .get();

      final requests = querySnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return SellerVerificationRequest.fromJson(data);
      }).toList();

      return Right(requests);
    } catch (e) {
      return Left('Failed to fetch verification requests: ${e.toString()}');
    }
  }

  Future<Either<String, bool>> approveSellerVerification(
    String verificationId,
    String userId,
    String adminId,
  ) async {
    try {
      final batch = _firestore.batch();

      batch.update(
        _firestore.collection('seller_verifications').doc(verificationId),
        {
          'status': VerificationStatus.approved.value,
          'reviewed_by_admin_id': adminId,
          'reviewed_at': FieldValue.serverTimestamp(),
        },
      );

      batch.update(
        _firestore.collection('users').doc(userId),
        {
          'isTrustedSeller': true,
          'role': 'seller',
        },
      );

      await batch.commit();

      return const Right(true);
    } catch (e) {
      return Left('Failed to approve seller: ${e.toString()}');
    }
  }

  Future<Either<String, bool>> rejectSellerVerification(
    String verificationId,
    String adminId,
    String reason,
  ) async {
    try {
      await _firestore.collection('seller_verifications').doc(verificationId).update({
        'status': VerificationStatus.rejected.value,
        'reviewed_by_admin_id': adminId,
        'reviewed_at': FieldValue.serverTimestamp(),
        'rejection_reason': reason,
      });

      return const Right(true);
    } catch (e) {
      return Left('Failed to reject verification: ${e.toString()}');
    }
  }

  Future<Either<String, bool>> revokeTrustedSeller(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isTrustedSeller': false,
      });

      return const Right(true);
    } catch (e) {
      return Left('Failed to revoke trusted seller: ${e.toString()}');
    }
  }

  Future<Either<String, List<Map<String, dynamic>>>> getUsers({
    String? role,
    int limit = 100,
  }) async {
    try {
      Query query = _firestore.collection('users').limit(limit);

      if (role != null) {
        query = query.where('role', isEqualTo: role);
      }

      final querySnapshot = await query.get();

      final users = querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['uid'] = doc.id;
        return data;
      }).toList();

      return Right(users);
    } catch (e) {
      return Left('Failed to fetch users: ${e.toString()}');
    }
  }

  Future<Either<String, Map<String, dynamic>>> getDashboardStats() async {
    try {
      final results = await Future.wait([
        _firestore.collection('users').count().get(),
        _firestore.collection('books').where('approval_status', isEqualTo: 'pending').count().get(),
        _firestore.collection('complaints').where('status', whereIn: ['open', 'investigating']).count().get(),
        _firestore.collection('seller_verifications').where('status', isEqualTo: 'pending').count().get(),
      ]);

      return Right({
        'total_users': results[0].count ?? 0,
        'pending_books': results[1].count ?? 0,
        'active_complaints': results[2].count ?? 0,
        'pending_verifications': results[3].count ?? 0,
      });
    } catch (e) {
      return Left('Failed to fetch dashboard stats: ${e.toString()}');
    }
  }
}
