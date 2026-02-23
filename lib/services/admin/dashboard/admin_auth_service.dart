import 'package:cloud_functions/cloud_functions.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:second_story/services/shared/auth/models/user_role.dart';

class AdminAuthService {
  final FirebaseFunctions _functions;
  final FirebaseAuth _auth;

  AdminAuthService({
    required FirebaseFunctions functions,
    required FirebaseAuth auth,
  })  : _functions = functions,
        _auth = auth;

  Future<Either<String, bool>> promoteUser(String targetUserId, UserRole newRole) async {
    try {
      final callable = _functions.httpsCallable('promoteUser');
      
      final result = await callable.call({
        'targetUserId': targetUserId,
        'newRole': newRole.value,
      });

      if (result.data['success'] == true) {
        return const Right(true);
      } else {
        return Left(result.data['message'] ?? 'Failed to promote user');
      }
    } on FirebaseFunctionsException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'unauthenticated':
          errorMessage = 'You must be logged in to perform this action';
          break;
        case 'permission-denied':
          errorMessage = 'You do not have permission to promote users';
          break;
        case 'invalid-argument':
          errorMessage = e.message ?? 'Invalid arguments provided';
          break;
        default:
          errorMessage = 'Error: ${e.message}';
      }
      return Left(errorMessage);
    } catch (e) {
      return Left('Unexpected error: ${e.toString()}');
    }
  }

  Future<Either<String, bool>> demoteUser(String targetUserId) async {
    try {
      final callable = _functions.httpsCallable('demoteUser');
      
      final result = await callable.call({
        'targetUserId': targetUserId,
      });

      if (result.data['success'] == true) {
        return const Right(true);
      } else {
        return Left(result.data['message'] ?? 'Failed to demote user');
      }
    } on FirebaseFunctionsException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'unauthenticated':
          errorMessage = 'You must be logged in to perform this action';
          break;
        case 'permission-denied':
          errorMessage = 'You do not have permission to demote users';
          break;
        default:
          errorMessage = 'Error: ${e.message}';
      }
      return Left(errorMessage);
    } catch (e) {
      return Left('Unexpected error: ${e.toString()}');
    }
  }

  Future<Either<String, UserRole>> getUserRole() async {
    try {
      final callable = _functions.httpsCallable('getUserRole');
      final result = await callable.call();
      
      final roleString = result.data['role'] as String;
      final role = UserRole.fromString(roleString);
      
      return Right(role);
    } catch (e) {
      return Left('Failed to get user role: ${e.toString()}');
    }
  }

  Future<Either<String, bool>> refreshToken() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return const Left('No user logged in');
      }

      await user.getIdToken(true);
      
      return const Right(true);
    } catch (e) {
      return Left('Failed to refresh token: ${e.toString()}');
    }
  }

  Future<bool> isAdmin() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final idTokenResult = await user.getIdTokenResult();
      final role = idTokenResult.claims?['role'] as String?;
      
      return role == 'admin' || role == 'super_admin';
    } catch (e) {
      return false;
    }
  }

  Future<bool> isSuperAdmin() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final idTokenResult = await user.getIdTokenResult();
      final role = idTokenResult.claims?['role'] as String?;
      
      return role == 'super_admin';
    } catch (e) {
      return false;
    }
  }
}
