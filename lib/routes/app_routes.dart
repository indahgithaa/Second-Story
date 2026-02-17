import 'package:get/get.dart';
import 'package:second_story/screens/splash/splash_screen.dart';
import 'package:second_story/screens/onboarding/onboarding_screen.dart';
import 'package:second_story/screens/auth/login_screen.dart';
import 'package:second_story/screens/auth/signup_screen.dart';
import 'package:second_story/screens/main_screen.dart';
import 'package:second_story/screens/search/search_screen.dart';
import 'package:second_story/screens/search/search_result_screen.dart';
import 'package:second_story/screens/book_detail/book_detail_screen.dart';
import 'package:second_story/screens/checkout/checkout_screen.dart';
import 'package:second_story/screens/checkout/shipping_options_screen.dart';

class AppRoutes {
  static const String splash = "/";
  static const String onboarding = "/onboarding";
  static const String login = "/login";
  static const String signup = "/signup";
  static const String main = "/main";
  static const String search = "/search";
  static const String searchResult = "/search-result";
  static const String bookDetail = "/book-detail";
  static const String checkout = "/checkout";
  static const String shippingOptions = "/shipping-options";

  static final routes = [
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(name: AppRoutes.onboarding, page: () => const OnboardingScreen()),
    GetPage(name: AppRoutes.login, page: () => const LoginScreen()),
    GetPage(name: AppRoutes.signup, page: () => const SignupScreen()),
    GetPage(name: AppRoutes.main, page: () => const MainScreen()),
    GetPage(name: AppRoutes.search, page: () => const SearchScreen()),
    GetPage(name: AppRoutes.searchResult, page: () => const SearchResultScreen()),
    GetPage(name: AppRoutes.bookDetail, page: () => const BookDetailScreen()),
    GetPage(name: AppRoutes.checkout, page: () => const CheckoutScreen()),
    GetPage(name: AppRoutes.shippingOptions, page: () => const ShippingOptionsScreen()),
  ];
}
