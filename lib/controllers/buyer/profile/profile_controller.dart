import 'package:get/get.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/services/buyer/profile/profile_repository.dart';
import 'package:second_story/services/buyer/profile/model/user_model.dart';
import 'package:second_story/services/seller/profile/seller_repository.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';

class ProfileController extends GetxController {
  final ProfileRepository profileRepository = locator();
  final SellerRepository sellerRepository = locator();

  Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  RxDouble userBalance = 0.0.obs;
  RxInt favoriteCount = 0.obs;
  RxInt reviewsCount = 0.obs;

  RxBool isLoadingUser = false.obs;
  RxBool isLoadingBalance = false.obs;
  RxBool isLoadingCounts = false.obs;
  RxBool isAuthenticated = false.obs;
  RxBool hasStore = false.obs;

  @override
  void onInit() {
    super.onInit();
    try {
      final authController = Get.find<AuthController>();
      if (authController.isAuthenticated.value) {
        loadProfileData();
      }
    } catch (e) {
      print('AuthController not found, skipping profile data load');
    }
  }

  void loadProfileData() {
    try {
      final authController = Get.find<AuthController>();
      if (!authController.isAuthenticated.value) {
        return;
      }
    } catch (e) {
      return;
    }
    
    loadCurrentUser();
    loadUserBalance();
    loadCounts();
    checkIfUserHasStore();
  }

  Future<void> loadCurrentUser() async {
    try {
      final authController = Get.find<AuthController>();
      if (!authController.isAuthenticated.value) {
        return;
      }
    } catch (e) {
      return;
    }
    
    isLoadingUser.value = true;
    final result = await profileRepository.getCurrentUser();
    result.fold(
      (failure) {
        print('Error loading user: ${failure.message}');
        isLoadingUser.value = false;
      },
      (user) {
        currentUser.value = user;
        isLoadingUser.value = false;
      },
    );
  }

  Future<void> loadUserBalance() async {
    try {
      final authController = Get.find<AuthController>();
      if (!authController.isAuthenticated.value) {
        return;
      }
    } catch (e) {
      return;
    }
    
    isLoadingBalance.value = true;
    final result = await profileRepository.getUserBalance();
    result.fold(
      (failure) {
        print('Error loading balance: ${failure.message}');
        isLoadingBalance.value = false;
      },
      (balance) {
        userBalance.value = balance;
        isLoadingBalance.value = false;
      },
    );
  }

  Future<void> loadCounts() async {
    try {
      final authController = Get.find<AuthController>();
      if (!authController.isAuthenticated.value) {
        return;
      }
    } catch (e) {
      return;
    }
    
    isLoadingCounts.value = true;

    final favoriteResult = await profileRepository.getFavoriteCount();
    favoriteResult.fold(
      (failure) => print('Error loading favorite count: ${failure.message}'),
      (count) => favoriteCount.value = count,
    );

    final reviewsResult = await profileRepository.getReviewsCount();
    reviewsResult.fold(
      (failure) => print('Error loading reviews count: ${failure.message}'),
      (count) => reviewsCount.value = count,
    );

    isLoadingCounts.value = false;
  }

  void navigateToFavorites() {
    Get.toNamed(AppRoutes.favorites);
  }

  void navigateToReviews() {
    print('Navigate to reviews');
  }

  void navigateToBalanceDetail() {
    print('Navigate to balance detail');
  }

  void navigateToGuide() {
    print('Navigate to guide');
  }

  void navigateToContactUs() {
    print('Navigate to contact us');
  }

  void navigateToEditProfile() {
    Get.toNamed(AppRoutes.editProfile)?.then((_) {
      loadCurrentUser();
    });
  }

  Future<void> checkIfUserHasStore() async {
    if (currentUser.value == null) return;

    final result = await sellerRepository.getStoreByUserId(currentUser.value!.id);
    result.fold(
      (failure) {
        hasStore.value = false;
      },
      (store) {
        hasStore.value = store != null;
      },
    );
  }

  void navigateToSellBooks() {
    if (currentUser.value == null) return;

    checkIfUserHasStore().then((_) {
      if (hasStore.value) {
        Get.toNamed(AppRoutes.sellerDashboard, arguments: currentUser.value!.id);
      } else {
        Get.toNamed(AppRoutes.sellerOnboarding, arguments: currentUser.value!.id);
      }
    });
  }

  void navigateToAuth() {
    print('Navigate to authentication screen');
  }
}
