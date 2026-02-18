import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../di/application_module.dart';
import '../../services/auth/auth_service.dart';
import '../../services/auth/models/user_model.dart' as app_user;
import '../../routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthService _authService = locator<AuthService>();

  // Observable variables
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

  // Listen to auth state changes
  void _initAuthListener() {
    _authService.authStateChanges.listen((firebase_auth.User? user) async {
      if (user != null) {
        // User is signed in
        final result = await _authService.getUserData(user.uid);
        result.fold(
          (error) {
            print('Error loading user data: $error');
            isAuthenticated.value = false;
            currentUser.value = null;
          },
          (appUser) {
            isAuthenticated.value = true;
            currentUser.value = appUser;
          },
        );
      } else {
        // User is signed out
        isAuthenticated.value = false;
        currentUser.value = null;
      }
    });
  }

  // Check initial auth state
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

  // Check if username is available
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

  // Sign up
  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String username,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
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

  // Sign in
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
          Get.offAllNamed(AppRoutes.main);
        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      isLoading.value = true;
      final result = await _authService.signOut();

      result.fold(
        (error) {
          // Error signing out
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

  // Check auth and redirect to login if needed
  bool requireAuth() {
    if (!isAuthenticated.value) {
      Get.toNamed(AppRoutes.login);
      return false;
    }
    return true;
  }

  // Reset password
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
          // Password reset email sent
        },
      );
    } finally {
      isLoading.value = false;
    }
  }
}
