import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:second_story/services/admin/dashboard/model/profile_model.dart';
import 'package:second_story/services/admin/dashboard/model/admin_log_model.dart';
import 'package:second_story/services/admin/dashboard/model/admin_statistics_model.dart';

class SupabaseAdminService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<Either<String, ProfileModel>> getCurrentUserProfile() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        return const Left('User not authenticated');
      }

      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();

      final profile = ProfileModel.fromJson(response);
      return Right(profile);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, List<ProfileModel>>> getAllUsers({
    UserRole? filterByRole,
    bool? filterByActive,
    int limit = 100,
    int offset = 0,
  }) async {
    try {
      dynamic query = _supabase
          .from('profiles')
          .select();

      if (filterByRole != null) {
        query = query.eq('role', filterByRole.value);
      }

      if (filterByActive != null) {
        query = query.eq('is_active', filterByActive);
      }

      query = query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final response = await query;
      final users = (response as List)
          .map((json) => ProfileModel.fromJson(json))
          .toList();

      return Right(users);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, List<ProfileModel>>> searchUsers(String query) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .or('full_name.ilike.%$query%,email.ilike.%$query%')
          .limit(50);

      final users = (response as List)
          .map((json) => ProfileModel.fromJson(json))
          .toList();

      return Right(users);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, Map<String, dynamic>>> promoteUserToAdmin({
    required String userId,
    String? reason,
  }) async {
    try {
      final response = await _supabase.rpc(
        'promote_user_to_admin',
        params: {
          'target_user_id': userId,
          'reason': reason,
        },
      );

      return Right(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, Map<String, dynamic>>> demoteAdminToUser({
    required String userId,
    required UserRole newRole,
    String? reason,
  }) async {
    try {
      if (newRole != UserRole.buyer && newRole != UserRole.seller) {
        return const Left('Can only demote to buyer or seller role');
      }

      final response = await _supabase.rpc(
        'demote_admin_to_user',
        params: {
          'target_user_id': userId,
          'new_role': newRole.value,
          'reason': reason,
        },
      );

      return Right(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, List<Map<String, dynamic>>>> getAllBooks({
    String? statusFilter,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      dynamic query = _supabase
          .from('books')
          .select('''
            *,
            seller:profiles!seller_id(id, full_name, email),
            approver:profiles!approved_by(id, full_name)
          ''');

      if (statusFilter != null) {
        query = query.eq('status', statusFilter);
      }

      query = query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final response = await query;
      return Right(response);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, Map<String, dynamic>>> getBookById(String bookId) async {
    try {
      final response = await _supabase
          .from('books')
          .select('''
            *,
            seller:profiles!seller_id(id, full_name, email),
            approver:profiles!approved_by(id, full_name)
          ''')
          .eq('id', bookId)
          .single();

      return Right(response);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, Map<String, dynamic>>> approveBook({
    required String bookId,
    String? notes,
  }) async {
    try {
      final response = await _supabase.rpc(
        'approve_book',
        params: {
          'book_id': bookId,
          'notes': notes,
        },
      );

      return Right(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, Map<String, dynamic>>> rejectBook({
    required String bookId,
    required String rejectionReason,
  }) async {
    try {
      if (rejectionReason.trim().isEmpty) {
        return const Left('Rejection reason is required');
      }

      final response = await _supabase.rpc(
        'reject_book',
        params: {
          'book_id': bookId,
          'rejection_reason': rejectionReason,
        },
      );

      return Right(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, List<Map<String, dynamic>>>> getAllVerifications({
    String? statusFilter,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      dynamic query = _supabase
          .from('seller_verifications')
          .select('''
            *,
            user:profiles!user_id(id, full_name, email),
            reviewer:profiles!reviewed_by(id, full_name)
          ''');

      if (statusFilter != null) {
        query = query.eq('status', statusFilter);
      }

      query = query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final response = await query;
      return Right(response);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, Map<String, dynamic>>> approveSellerVerification({
    required String verificationId,
    String? notes,
  }) async {
    try {
      final response = await _supabase.rpc(
        'approve_seller_verification',
        params: {
          'verification_id': verificationId,
          'notes': notes,
        },
      );

      return Right(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, Map<String, dynamic>>> rejectSellerVerification({
    required String verificationId,
    required String rejectionReason,
  }) async {
    try {
      if (rejectionReason.trim().isEmpty) {
        return const Left('Rejection reason is required');
      }

      final response = await _supabase.rpc(
        'reject_seller_verification',
        params: {
          'verification_id': verificationId,
          'rejection_reason': rejectionReason,
        },
      );

      return Right(response as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, List<Map<String, dynamic>>>> getAllComplaints({
    String? statusFilter,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      dynamic query = _supabase
          .from('complaints')
          .select('''
            *,
            complainant:profiles!complainant_id(id, full_name, email),
            assigned_admin:profiles!assigned_to(id, full_name),
            book:books(id, title)
          ''');

      if (statusFilter != null) {
        query = query.eq('status', statusFilter);
      }

      query = query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final response = await query;
      return Right(response);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, void>> updateComplaintStatus({
    required String complaintId,
    required String status,
    String? resolutionNotes,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'status': status,
        'assigned_to': _supabase.auth.currentUser?.id,
      };

      if (status == 'resolved' || status == 'closed') {
        updateData['resolved_at'] = DateTime.now().toIso8601String();
        if (resolutionNotes != null) {
          updateData['resolution_notes'] = resolutionNotes;
        }
      }

      await _supabase
          .from('complaints')
          .update(updateData)
          .eq('id', complaintId);

      return const Right(null);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, List<AdminLogModel>>> getAdminLogs({
    String? actionFilter,
    String? adminIdFilter,
    int limit = 100,
    int offset = 0,
  }) async {
    try {
      dynamic query = _supabase
          .from('admin_logs')
          .select('''
            *,
            admin:profiles!admin_id(id, full_name, email)
          ''');

      if (actionFilter != null) {
        query = query.eq('action', actionFilter);
      }

      if (adminIdFilter != null) {
        query = query.eq('admin_id', adminIdFilter);
      }

      query = query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final response = await query;
      final logs = (response as List)
          .map((json) => AdminLogModel.fromJson(json))
          .toList();

      return Right(logs);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, AdminStatisticsModel>> getAdminStatistics() async {
    try {
      final response = await _supabase.rpc('get_admin_statistics');
      final stats = AdminStatisticsModel.fromJson(response as Map<String, dynamic>);
      return Right(stats);
    } on PostgrestException catch (e) {
      return Left('Database error: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<bool> isCurrentUserAdmin() async {
    final result = await getCurrentUserProfile();
    return result.fold(
      (error) => false,
      (profile) => profile.role.isAdmin,
    );
  }

  Future<bool> isCurrentUserSuperAdmin() async {
    final result = await getCurrentUserProfile();
    return result.fold(
      (error) => false,
      (profile) => profile.role.isSuperAdmin,
    );
  }

  Future<UserRole?> getCurrentUserRole() async {
    final result = await getCurrentUserProfile();
    return result.fold(
      (error) => null,
      (profile) => profile.role,
    );
  }
}
