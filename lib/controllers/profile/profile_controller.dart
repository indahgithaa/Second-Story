import 'package:get/get.dart';
import '../../di/application_module.dart';
import '../../routes/app_routes.dart';
import '../../services/profile/profile_repository.dart';
import '../../services/profile/model/user_model.dart';
import '../../services/seller/seller_repository.dart';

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
    loadProfileData();
    super.onInit();
  }

  void loadProfileData() {
    loadCurrentUser();
    loadUserBalance();
    loadCounts();
    checkIfUserHasStore();
  }

  Future<void> loadCurrentUser() async {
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
    print('Navigate to favorites');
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
    print('Navigate to edit profile');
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

    // Check if user has store first
    checkIfUserHasStore().then((_) {
      if (hasStore.value) {
        // Navigate to seller dashboard
        Get.toNamed(AppRoutes.sellerDashboard, arguments: currentUser.value!.id);
      } else {
        // Navigate to seller onboarding
        Get.toNamed(AppRoutes.sellerOnboarding, arguments: currentUser.value!.id);
      }
    });
  }

  void navigateToAuth() {
    print('Navigate to authentication screen');
  }
}
