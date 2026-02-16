import 'package:get/get.dart';
import 'package:second_story/screens/splash/splash_screen.dart';
import 'package:second_story/screens/onboarding/onboarding_screen.dart';
import 'package:second_story/screens/auth/login_screen.dart';
import 'package:second_story/screens/auth/signup_screen.dart';
import 'package:second_story/screens/main_screen.dart';

class AppRoutes {
  static const String splash = "/";
  static const String onboarding = "/onboarding";
  static const String login = "/login";
  static const String signup = "/signup";
  static const String main = "/main";

  static final routes = [
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(name: AppRoutes.onboarding, page: () => const OnboardingScreen()),
    GetPage(name: AppRoutes.login, page: () => const LoginScreen()),
    GetPage(name: AppRoutes.signup, page: () => const SignupScreen()),
    GetPage(name: AppRoutes.main, page: () => const MainScreen()),
  ];
}
