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
    }
  }

  Future<void> loadProfileData() async {
    try {
      final authController = Get.find<AuthController>();
      if (!authController.isAuthenticated.value) {
        return;
      }
    } catch (e) {
      return;
    }

    // Run all independent loads in parallel
    await Future.wait([
      loadCurrentUser(),
      loadUserBalance(),
      loadCounts(),
    ]);
    // After user is loaded, check store (depends on currentUser)
    await checkIfUserHasStore();
  }

  Future<void> loadCurrentUser() async {
    isLoadingUser.value = true;
    final result = await profileRepository.getCurrentUser();
    result.fold(
      (failure) {
        isLoadingUser.value = false;
      },
      (user) {
        currentUser.value = user;
        isLoadingUser.value = false;
      },
    );
  }

  Future<void> loadUserBalance() async {
    isLoadingBalance.value = true;
    final result = await profileRepository.getUserBalance();
    result.fold(
      (failure) {
        isLoadingBalance.value = false;
      },
      (balance) {
        userBalance.value = balance;
        isLoadingBalance.value = false;
      },
    );
  }

  Future<void> loadCounts() async {
    isLoadingCounts.value = true;

    // Parallelize both count fetches
    final results = await Future.wait([
      profileRepository.getFavoriteCount(),
      profileRepository.getReviewsCount(),
    ]);

    results[0].fold(
      (failure) {},
      (count) => favoriteCount.value = count,
    );

    results[1].fold(
      (failure) {},
      (count) => reviewsCount.value = count,
    );

    isLoadingCounts.value = false;
  }

  void navigateToFavorites() {
    Get.toNamed(AppRoutes.favorites);
  }

  void navigateToReviews() {
  }

  void navigateToBalanceDetail() {
  }

  void navigateToGuide() {
  }

  void navigateToContactUs() {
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
  }
}
