import 'package:get/get.dart';
import 'package:second_story/screens/shared/splash/splash_screen.dart';
import 'package:second_story/screens/shared/onboarding/onboarding_screen.dart';
import 'package:second_story/screens/shared/auth/login_screen.dart';
import 'package:second_story/screens/shared/auth/signup_screen.dart';
import 'package:second_story/screens/shared/main_screen.dart';
import 'package:second_story/screens/buyer/search/search_screen.dart';
import 'package:second_story/screens/buyer/search/search_result_screen.dart';
import 'package:second_story/screens/buyer/book_detail/book_detail_screen.dart';
import 'package:second_story/screens/buyer/checkout/checkout_screen.dart';
import 'package:second_story/screens/buyer/checkout/shipping_options_screen.dart';
import 'package:second_story/screens/buyer/order/orders_screen.dart';
import 'package:second_story/screens/seller/onboarding/seller_onboarding_screen.dart';
import 'package:second_story/screens/seller/dashboard/seller_dashboard_screen.dart';
import 'package:second_story/screens/seller/orders/seller_orders_screen.dart';
import 'package:second_story/screens/seller/products/seller_products_screen.dart';
import 'package:second_story/screens/seller/shipping/shipping_settings_screen.dart';
import 'package:second_story/screens/seller/products/seller_add_product_screen.dart';
import 'package:second_story/screens/seller/products/seller_edit_product_screen.dart';
import 'package:second_story/screens/seller/shipping/seller_address_selection_screen.dart';
import 'package:second_story/screens/seller/shipping/seller_shipping_selection_screen.dart';
import 'package:second_story/screens/buyer/address/address_selection_screen.dart';
import 'package:second_story/screens/buyer/payment_method/payment_method_screen.dart';
import 'package:second_story/screens/buyer/voucher/voucher_screen.dart';
import 'package:second_story/screens/admin/dashboard/admin_main_screen.dart';
import 'package:second_story/screens/admin/dashboard/admin_dashboard_screen.dart';
import 'package:second_story/screens/buyer/report/report_book_screen.dart';
import 'package:second_story/screens/buyer/report/report_success_screen.dart';
import 'package:second_story/screens/buyer/report/my_reports_screen.dart';
import 'package:second_story/screens/buyer/report/report_detail_screen.dart';
import 'package:second_story/screens/buyer/report/report_issue_screen.dart';
import 'package:second_story/screens/admin/reports/admin_reports_screen.dart';
import 'package:second_story/screens/admin/reports/admin_report_detail_screen.dart';
import 'package:second_story/screens/shared/auth/email_verification_screen.dart';
import 'package:second_story/screens/buyer/profile/edit_profile_screen.dart';
import 'package:second_story/screens/seller/profile/seller_edit_profile_screen.dart';
import 'package:second_story/screens/buyer/favorite/favorite_screen.dart';
import 'package:second_story/screens/buyer/review/create_review_screen.dart';
import 'package:second_story/screens/buyer/review/view_review_screen.dart';
import 'package:second_story/screens/seller/performance/seller_performance_screen.dart';
import 'package:second_story/screens/shared/order_detail/order_detail_screen.dart';
import 'package:second_story/screens/shared/chat/chat_list_screen.dart';
import 'package:second_story/screens/shared/chat/chat_room_screen.dart';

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
  static const String orders = "/orders";
  static const String addressSelection = "/address-selection";
  static const String paymentMethod = "/payment-method";
  static const String voucher = "/voucher";
  static const String addressAdd = "/address/add";

  static const String sellerOnboarding = "/seller/onboarding";
  static const String sellerDashboard = "/seller/dashboard";
  static const String sellerOrders = "/seller/orders";
  static const String sellerProducts = "/seller/products";
  static const String shippingSettings = "/seller/shipping-settings";
  static const String sellerAddressSelection = "/seller/address-selection";
  static const String sellerShippingSelection = "/seller/shipping-selection";
  static const String sellerFinance = "/seller/finance";
  static const String sellerPerformance = "/seller/performance";
  static const String sellerSettings = "/seller/settings";
  static const String sellerNotifications = "/seller/notifications";
  static const String sellerChat = "/seller/chat";
  static const String sellerVerifyContact = "/seller/verify-contact";
  static const String sellerReviews = "/seller/reviews";
  static const String sellerEditProduct = "/seller/edit-product";
  static const String sellerAddProduct = "/seller/add-product";
  static const String sellerArrangeShipping = "/seller/arrange-shipping";
  static const String sellerOrderDetail = "/seller/order-detail";
  static const String storeDetail = "/store";

  static const String adminMain = "/admin/main";
  static const String adminDashboard = "/admin/dashboard";

  static const String reportBook = "/report/book";
  static const String reportSuccess = "/report/success";
  static const String myReports = "/report/my-reports";
  static const String reportDetail = "/report/detail";
  static const String reportIssue = "/report/issue";
  static const String adminReports = "/admin/reports";
  static const String adminReportDetail = "/admin/report-detail";

  static const String emailVerification = "/email-verification";
  static const String editProfile = "/profile/edit";
  static const String sellerEditProfile = "/seller/edit-profile";
  static const String favorites = "/favorites";
  static const String createReview = "/review/create";
  static const String viewReview = "/review/view";
  static const String chatList = "/chat";
  static const String chatRoom = "/chat/room";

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
    GetPage(name: AppRoutes.orders, page: () => const OrdersScreen()),
    GetPage(name: AppRoutes.addressSelection, page: () => const AddressSelectionScreen()),
    GetPage(name: AppRoutes.paymentMethod, page: () => const PaymentMethodScreen()),
    GetPage(name: AppRoutes.voucher, page: () => const VoucherScreen()),
    GetPage(name: AppRoutes.sellerOnboarding, page: () => const SellerOnboardingScreen()),
    GetPage(name: AppRoutes.sellerDashboard, page: () => const SellerDashboardScreen()),
    GetPage(name: AppRoutes.sellerOrders, page: () => const SellerOrdersScreen()),
    GetPage(name: AppRoutes.adminMain, page: () => const AdminMainScreen()),
    GetPage(name: AppRoutes.adminDashboard, page: () => const AdminDashboardScreen()),
    GetPage(name: AppRoutes.sellerProducts, page: () => const SellerProductsScreen()),
    GetPage(name: AppRoutes.shippingSettings, page: () => const ShippingSettingsScreen()),
    GetPage(name: AppRoutes.sellerAddressSelection, page: () => const SellerAddressSelectionScreen()),
    GetPage(name: AppRoutes.sellerShippingSelection, page: () => const SellerShippingSelectionScreen()),
    GetPage(name: AppRoutes.sellerAddProduct, page: () => const SellerAddProductScreen()),
    GetPage(name: AppRoutes.sellerEditProduct, page: () => const SellerEditProductScreen()),
    GetPage(name: AppRoutes.reportBook, page: () => const ReportBookScreen()),
    GetPage(name: AppRoutes.reportSuccess, page: () => const ReportSuccessScreen()),
    GetPage(name: AppRoutes.myReports, page: () => const MyReportsScreen()),
    GetPage(name: AppRoutes.reportDetail, page: () => const ReportDetailScreen()),
    GetPage(name: AppRoutes.reportIssue, page: () => const ReportIssueScreen()),
    GetPage(name: AppRoutes.adminReports, page: () => const AdminReportsScreen()),
    GetPage(name: AppRoutes.adminReportDetail, page: () => const AdminReportDetailScreen()),
    GetPage(name: AppRoutes.emailVerification, page: () => const EmailVerificationScreen()),
    GetPage(name: AppRoutes.editProfile, page: () => const EditProfileScreen()),
    GetPage(name: AppRoutes.sellerEditProfile, page: () => const SellerEditProfileScreen()),
    GetPage(name: AppRoutes.favorites, page: () => const FavoriteScreen()),
    GetPage(name: AppRoutes.createReview, page: () => const CreateReviewScreen()),
    GetPage(name: AppRoutes.viewReview, page: () => const ViewReviewScreen()),
    GetPage(name: AppRoutes.sellerPerformance, page: () => const SellerPerformanceScreen()),
    GetPage(name: AppRoutes.sellerOrderDetail, page: () => const OrderDetailScreen()),
    GetPage(name: AppRoutes.chatList, page: () {
      final args = Get.arguments;
      if (args is Map) {
        return ChatListScreen(
          contextId: args['contextId'] as String?,
          contextName: args['contextName'] as String?,
        );
      }
      return const ChatListScreen();
    }),
    GetPage(name: AppRoutes.chatRoom, page: () => const ChatRoomScreen()),
  ];
}
