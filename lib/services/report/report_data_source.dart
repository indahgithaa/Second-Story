import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../lib/model/error_response.dart';
import 'model/report_model.dart';

class ReportDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _generateTicketNumber() {
    final now = DateTime.now();
    final random = Random().nextInt(9999).toString().padLeft(4, '0');
    return 'RPT-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-$random';
  }

  String? get _currentUserId => _auth.currentUser?.uid;

  // Create a new report (book or complaint)
  Future<Either<ErrorResponse, ReportModel>> createReport({
    required ReportType type,
    required String description,
    List<String> attachmentUrls = const [],
    ReportBookInfo? bookInfo,
    String? category,
    String? topic,
    String? title,
    required String reporterName,
  }) async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        return Left(ErrorResponse(code: 401, message: 'User belum login'));
      }

      final ticketNumber = _generateTicketNumber();
      final now = DateTime.now();

      final report = ReportModel(
        id: '',
        ticketNumber: ticketNumber,
        type: type,
        status: ReportStatus.open,
        bookInfo: bookInfo,
        category: category,
        topic: topic,
        title: title,
        description: description,
        attachmentUrls: attachmentUrls,
        reporterId: userId,
        reporterName: reporterName,
        createdAt: now,
        updatedAt: now,
      );

      final docRef = await _firestore.collection('reports').add(report.toFirestore());

      return Right(report.copyWith(id: docRef.id));
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal membuat laporan: $e'));
    }
  }

  // Get reports by current user
  Future<Either<ErrorResponse, List<ReportModel>>> getMyReports({
    ReportStatus? status,
  }) async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        return Left(ErrorResponse(code: 401, message: 'User belum login'));
      }

      Query query = _firestore
          .collection('reports')
          .where('reporter_id', isEqualTo: userId)
          .orderBy('created_at', descending: true);

      if (status != null) {
        query = _firestore
            .collection('reports')
            .where('reporter_id', isEqualTo: userId)
            .where('status', isEqualTo: status.value)
            .orderBy('created_at', descending: true);
      }

      final snapshot = await query.get();
      final reports = snapshot.docs.map((doc) {
        return ReportModel.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();

      return Right(reports);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal memuat laporan: $e'));
    }
  }

  // Get all reports (admin)
  Future<Either<ErrorResponse, List<ReportModel>>> getAllReports({
    ReportStatus? status,
  }) async {
    try {
      Query query = _firestore
          .collection('reports')
          .orderBy('created_at', descending: true);

      if (status != null) {
        query = _firestore
            .collection('reports')
            .where('status', isEqualTo: status.value)
            .orderBy('created_at', descending: true);
      }

      final snapshot = await query.get();
      final reports = snapshot.docs.map((doc) {
        return ReportModel.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();

      return Right(reports);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal memuat laporan: $e'));
    }
  }

  // Get single report by id
  Future<Either<ErrorResponse, ReportModel>> getReportById(String reportId) async {
    try {
      final doc = await _firestore.collection('reports').doc(reportId).get();
      if (!doc.exists) {
        return Left(ErrorResponse(code: 404, message: 'Laporan tidak ditemukan'));
      }

      final report = ReportModel.fromFirestore(doc.id, doc.data()!);

      // Load replies
      final repliesSnapshot = await _firestore
          .collection('reports')
          .doc(reportId)
          .collection('replies')
          .orderBy('created_at', descending: false)
          .get();

      final replies = repliesSnapshot.docs.map((replyDoc) {
        return ReportReply.fromFirestore(replyDoc.id, replyDoc.data());
      }).toList();

      return Right(report.copyWith(replies: replies));
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal memuat detail laporan: $e'));
    }
  }

  // Add reply to report
  Future<Either<ErrorResponse, ReportReply>> addReply({
    required String reportId,
    required String message,
    required String senderName,
    required String senderRole,
    List<String> attachmentUrls = const [],
  }) async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        return Left(ErrorResponse(code: 401, message: 'User belum login'));
      }

      final now = DateTime.now();
      final reply = ReportReply(
        id: '',
        reportId: reportId,
        senderId: userId,
        senderName: senderName,
        senderRole: senderRole,
        message: message,
        attachmentUrls: attachmentUrls,
        createdAt: now,
      );

      final docRef = await _firestore
          .collection('reports')
          .doc(reportId)
          .collection('replies')
          .add(reply.toFirestore());

      // Update report status and unread indicator
      final updateData = <String, dynamic>{
        'updated_at': Timestamp.fromDate(now),
        'last_reply_by': senderRole,
      };

      if (senderRole == 'admin') {
        // Admin reply sets status to inProgress and marks unread for buyer
        updateData['status'] = ReportStatus.inProgress.value;
        updateData['has_unread_reply'] = true;
      } else {
        // Buyer reply marks unread for admin
        updateData['has_unread_reply'] = true;
      }

      await _firestore.collection('reports').doc(reportId).update(updateData);

      return Right(reply.copyWith(id: docRef.id));
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal mengirim balasan: $e'));
    }
  }

  // Update report status
  Future<Either<ErrorResponse, bool>> updateReportStatus({
    required String reportId,
    required ReportStatus newStatus,
  }) async {
    try {
      await _firestore.collection('reports').doc(reportId).update({
        'status': newStatus.value,
        'updated_at': Timestamp.fromDate(DateTime.now()),
      });

      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal memperbarui status: $e'));
    }
  }

  // Delete (cancel) a report
  Future<Either<ErrorResponse, bool>> deleteReport(String reportId) async {
    try {
      // Delete all replies first
      final repliesSnapshot = await _firestore
          .collection('reports')
          .doc(reportId)
          .collection('replies')
          .get();

      for (final doc in repliesSnapshot.docs) {
        await doc.reference.delete();
      }

      await _firestore.collection('reports').doc(reportId).delete();

      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal menghapus laporan: $e'));
    }
  }

  // Mark report as read (clear unread indicator)
  Future<Either<ErrorResponse, bool>> markAsRead(String reportId) async {
    try {
      await _firestore.collection('reports').doc(reportId).update({
        'has_unread_reply': false,
      });
      return const Right(true);
    } catch (e) {
      return Left(ErrorResponse(code: 500, message: 'Gagal memperbarui status baca: $e'));
    }
  }
}
