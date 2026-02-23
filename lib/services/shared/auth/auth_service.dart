import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/user_model.dart' as app_user;

class AuthService {
  final firebase_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final SharedPreferences _prefs;

  AuthService({
    required firebase_auth.FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
    required SharedPreferences prefs,
  })  : _firebaseAuth = firebaseAuth,
        _firestore = firestore,
        _prefs = prefs;

  Stream<firebase_auth.User?> get authStateChanges => _firebaseAuth.authStateChanges();

  firebase_auth.User? get currentUser => _firebaseAuth.currentUser;

  Future<Either<String, bool>> isUsernameAvailable(String username) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('username', isEqualTo: username.toLowerCase())
          .limit(1)
          .get();

      return Right(querySnapshot.docs.isEmpty);
    } catch (e) {
      return Left('Error checking username: ${e.toString()}');
    }
  }

  Future<Either<String, app_user.User>> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      final usernameCheck = await isUsernameAvailable(username);
      if (usernameCheck.isLeft() || usernameCheck.getOrElse(() => false) == false) {
        return const Left('Username sudah digunakan');
      }

      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user == null) {
        return const Left('Gagal membuat akun');
      }

      final appUser = app_user.User(
        uid: userCredential.user!.uid,
        email: email,
        username: username.toLowerCase(),
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(appUser.uid).set(appUser.toMap());

      await userCredential.user!.updateDisplayName(username);

      await _prefs.setBool('isLoggedIn', true);
      await _prefs.setString('userId', appUser.uid);

      return Right(appUser);
    } on firebase_auth.FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'weak-password':
          errorMessage = 'Password terlalu lemah';
          break;
        case 'email-already-in-use':
          errorMessage = 'Email sudah terdaftar';
          break;
        case 'invalid-email':
          errorMessage = 'Email tidak valid';
          break;
        default:
          errorMessage = 'Gagal membuat akun: ${e.message}';
      }
      return Left(errorMessage);
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, app_user.User>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user == null) {
        return const Left('Gagal masuk');
      }

      final userDoc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (!userDoc.exists) {
        return const Left('Data pengguna tidak ditemukan');
      }

      final appUser = app_user.User.fromMap(
        userDoc.data() as Map<String, dynamic>,
        userDoc.id,
      );

      await _prefs.setBool('isLoggedIn', true);
      await _prefs.setString('userId', appUser.uid);

      return Right(appUser);
    } on firebase_auth.FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'Email tidak terdaftar';
          break;
        case 'wrong-password':
          errorMessage = 'Password salah';
          break;
        case 'invalid-email':
          errorMessage = 'Email tidak valid';
          break;
        case 'user-disabled':
          errorMessage = 'Akun telah dinonaktifkan';
          break;
        default:
          errorMessage = 'Gagal masuk: ${e.message}';
      }
      return Left(errorMessage);
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, void>> signOut() async {
    try {
      await _firebaseAuth.signOut();
      await _prefs.setBool('isLoggedIn', false);
      await _prefs.remove('userId');
      return const Right(null);
    } catch (e) {
      return Left('Error signing out: ${e.toString()}');
    }
  }

  Future<Either<String, app_user.User>> getUserData(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();

      if (!userDoc.exists) {
        return const Left('User not found');
      }

      final appUser = app_user.User.fromMap(
        userDoc.data() as Map<String, dynamic>,
        userDoc.id,
      );

      return Right(appUser);
    } catch (e) {
      return Left('Error getting user data: ${e.toString()}');
    }
  }

  Future<Either<String, void>> updateUserProfile({
    String? fullName,
    String? profileImageUrl,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left('User not authenticated');
      }

      final updates = <String, dynamic>{};
      if (fullName != null) {
        updates['fullName'] = fullName;
        await user.updateDisplayName(fullName);
      }
      if (profileImageUrl != null) {
        updates['profileImageUrl'] = profileImageUrl;
      }

      if (updates.isNotEmpty) {
        await _firestore.collection('users').doc(user.uid).update(updates);
      }

      return const Right(null);
    } catch (e) {
      return Left('Error updating profile: ${e.toString()}');
    }
  }

  bool get isLoggedIn {
    return _prefs.getBool('isLoggedIn') ?? false;
  }

  String? get savedUserId {
    return _prefs.getString('userId');
  }

  Future<Either<String, void>> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return const Right(null);
    } on firebase_auth.FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'Email tidak terdaftar';
          break;
        case 'invalid-email':
          errorMessage = 'Email tidak valid';
          break;
        default:
          errorMessage = 'Gagal mengirim email reset password: ${e.message}';
      }
      return Left(errorMessage);
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, void>> sendEmailVerification() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left('User not authenticated');
      }
      await user.sendEmailVerification();
      return const Right(null);
    } on firebase_auth.FirebaseAuthException catch (e) {
      return Left('Gagal mengirim email verifikasi: ${e.message}');
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, bool>> checkEmailVerified() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left('User not authenticated');
      }
      await user.reload();
      final refreshedUser = _firebaseAuth.currentUser;
      final isVerified = refreshedUser?.emailVerified ?? false;
      
      if (isVerified) {
        await _firestore.collection('users').doc(user.uid).update({
          'emailVerified': true,
        });

        final storeQuery = await _firestore
            .collection('stores')
            .where('user_id', isEqualTo: user.uid)
            .limit(1)
            .get();
        if (storeQuery.docs.isNotEmpty) {
          await storeQuery.docs.first.reference.update({
            'email_verified': true,
            'badge_level': 'verified',
            'product_listing_quota': -1,
          });
        }
      }
      
      return Right(isVerified);
    } catch (e) {
      return Left('Error: ${e.toString()}');
    }
  }

  Future<Either<String, void>> updateUserFields(String uid, Map<String, dynamic> fields) async {
    try {
      await _firestore.collection('users').doc(uid).update(fields);
      return const Right(null);
    } catch (e) {
      return Left('Error updating user: ${e.toString()}');
    }
  }
}
