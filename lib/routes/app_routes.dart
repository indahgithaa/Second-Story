import 'package:get/get.dart';
import 'package:second_story/screens/splash/splash_screen.dart';
import 'package:second_story/screens/onboarding/onboarding_screen.dart';

class AppRoutes {
  static const String splash = "/";
  static const String onboarding = "/onboarding";

  static final routes = [
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(name: AppRoutes.onboarding, page: () => const OnboardingScreen()),
  ];
}
