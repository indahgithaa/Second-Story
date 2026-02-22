import 'package:get_it/get_it.dart';
import '../services/home/home_repository.dart';
import '../services/profile/profile_repository.dart';
import '../services/checkout/checkout_repository.dart';
import '../services/seller/seller_repository.dart';
import '../services/order/order_repository.dart';
import '../services/seller/order/seller_order_repository.dart';
import '../services/seller/product/seller_product_repository.dart';
import '../services/shipping/shipping_repository.dart';
import '../services/report/report_repository.dart';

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
}
