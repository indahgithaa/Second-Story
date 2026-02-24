import 'package:get_it/get_it.dart';
import 'package:second_story/services/buyer/home/home_repository.dart';
import 'package:second_story/services/buyer/profile/profile_repository.dart';
import 'package:second_story/services/buyer/checkout/checkout_repository.dart';
import 'package:second_story/services/seller/profile/seller_repository.dart';
import 'package:second_story/services/buyer/order/order_repository.dart';
import 'package:second_story/services/seller/orders/seller_order_repository.dart';
import 'package:second_story/services/seller/products/seller_product_repository.dart';
import 'package:second_story/services/shared/shipping/shipping_repository.dart';
import 'package:second_story/services/buyer/report/report_repository.dart';
import 'package:second_story/services/buyer/favorite/favorite_repository.dart';
import 'package:second_story/services/buyer/review/review_repository.dart';
import 'package:second_story/services/shared/chat/chat_repository.dart';

void initRepositoriesModule(GetIt locator) {
  locator.registerLazySingleton<HomeRepository>(() => HomeRepository(locator()));
  locator.registerLazySingleton<ProfileRepository>(() => ProfileRepository(locator()));
  locator.registerLazySingleton<CheckoutRepository>(() => CheckoutRepository(locator()));
  locator.registerLazySingleton<SellerRepository>(() => SellerRepository(locator()));
  locator.registerLazySingleton<OrderRepository>(() => OrderRepository(locator()));
  locator.registerLazySingleton<SellerOrderRepository>(() => SellerOrderRepository(locator()));
  locator.registerLazySingleton<SellerProductRepository>(() => SellerProductRepository(locator()));
  locator.registerLazySingleton<ShippingRepository>(() => ShippingRepository());
  locator.registerLazySingleton<ReportRepository>(() => ReportRepository(locator()));
  locator.registerLazySingleton<FavoriteRepository>(() => FavoriteRepository(locator()));
  locator.registerLazySingleton<ReviewRepository>(() => ReviewRepository(locator()));
  locator.registerLazySingleton<ChatRepository>(() => ChatRepository(locator()));
}
