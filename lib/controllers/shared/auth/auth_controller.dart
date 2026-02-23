import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:second_story/di/application_module.dart';
import 'package:second_story/services/shared/auth/auth_service.dart';
import 'package:second_story/services/shared/auth/models/user_model.dart' as app_user;
import 'package:second_story/routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthService _authService = locator<AuthService>();

  final Rx<app_user.User?> currentUser = Rx<app_user.User?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isAuthenticated = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initAuthListener();
    _checkInitialAuth();
  }

  void _initAuthListener() {
    _authService.authStateChanges.listen((firebase_auth.User? user) async {
      if (user != null) {
        final result = await _authService.getUserData(user.uid);
        result.fold(
          (error) {
            print('Error loading user data: $error');
            isAuthenticated.value = false;
            currentUser.value = null;
          },
          (appUser) {
            print('User authenticated: ${appUser.email}');
            print('   - isAdmin: ${appUser.isAdmin}');
            print('   - isAdminField: ${appUser.isAdminField}');
            print('   - role: ${appUser.role.value}');
            isAuthenticated.value = true;
            currentUser.value = appUser;
          },
        );
      } else {
        isAuthenticated.value = false;
        currentUser.value = null;
      }
    });
  }

  Future<void> _checkInitialAuth() async {
    final user = _authService.currentUser;
    if (user != null) {
      final result = await _authService.getUserData(user.uid);
      result.fold(
        (error) {
          isAuthenticated.value = false;
          currentUser.value = null;
        },
        (appUser) {
          isAuthenticated.value = true;
          currentUser.value = appUser;
        },
      );
    }
  }

  Future<bool> checkUsernameAvailability(String username) async {
    if (username.isEmpty || username.length < 3) {
      return false;
    }

    final result = await _authService.isUsernameAvailable(username);
    return result.fold(
      (error) => false,
      (isAvailable) => isAvailable,
    );
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _authService.signUp(
        email: email,
        password: password,
        username: username,
      );

      result.fold(
        (error) {
          errorMessage.value = error;
        },
        (user) {
          currentUser.value = user;
          isAuthenticated.value = true;
          Get.offAllNamed(AppRoutes.main);
        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _authService.signIn(
        email: email,
        password: password,
      );

      result.fold(
        (error) {
          errorMessage.value = error;
        },
        (user) {
          currentUser.value = user;
          isAuthenticated.value = true;
          
          print('Login successful for: ${user.email}');
          print('   - isAdmin: ${user.isAdmin}');
          print('   - isAdminField: ${user.isAdminField}');
          print('   - role: ${user.role.value}');
          
          if (user.isAdmin || user.isSuperAdmin) {
            print('Redirecting to Admin Dashboard');
            Get.offAllNamed(AppRoutes.adminMain);
          } else {
            print('Redirecting to User Dashboard');
            Get.offAllNamed(AppRoutes.main);
          }
        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    try {
      isLoading.value = true;
      final result = await _authService.signOut();

      result.fold(
        (error) {
        },
        (_) {
          currentUser.value = null;
          isAuthenticated.value = false;
          Get.offAllNamed(AppRoutes.main);
        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  bool requireAuth() {
    if (!isAuthenticated.value) {
      Get.toNamed(AppRoutes.login);
      return false;
    }
    return true;
  }

  Future<void> resetPassword(String email) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _authService.resetPassword(email);

      result.fold(
        (error) {
          errorMessage.value = error;
        },
        (_) {

        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> sendEmailVerification() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _authService.sendEmailVerification();
      return result.fold(
        (error) {
          errorMessage.value = error;
          return false;
        },
        (_) => true,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> checkEmailVerified() async {
    final result = await _authService.checkEmailVerified();
    return result.fold(
      (error) => false,
      (isVerified) {
        if (isVerified && currentUser.value != null) {
          currentUser.value = currentUser.value!.copyWith(emailVerified: true);
        }
        return isVerified;
      },
    );
  }

  Future<void> refreshUserData() async {
    final user = _authService.currentUser;
    if (user != null) {
      final result = await _authService.getUserData(user.uid);
      result.fold(
        (error) {},
        (appUser) {
          currentUser.value = appUser;
        },
      );
    }
  }

  Future<bool> updateUserFields(Map<String, dynamic> fields) async {
    final user = currentUser.value;
    if (user == null) return false;

    final result = await _authService.updateUserFields(user.uid, fields);
    return result.fold(
      (error) {
        errorMessage.value = error;
        return false;
      },
      (_) {
        refreshUserData();
        return true;
      },
    );
  }
}
