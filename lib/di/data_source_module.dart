import 'package:get_it/get_it.dart';
import 'package:second_story/services/shared/book/book_data_source.dart';
import 'package:second_story/services/buyer/home/home_data_source.dart';
import 'package:second_story/services/buyer/profile/profile_data_source.dart';
import 'package:second_story/services/buyer/checkout/checkout_data_source.dart';
import 'package:second_story/services/seller/profile/seller_data_source.dart';
import 'package:second_story/services/buyer/order/order_data_source.dart';
import 'package:second_story/services/seller/orders/seller_order_data_source.dart';
import 'package:second_story/services/seller/products/seller_product_data_source.dart';
import 'package:second_story/services/buyer/report/report_data_source.dart';
import 'package:second_story/services/buyer/favorite/favorite_data_source.dart';
import 'package:second_story/services/buyer/review/review_data_source.dart';
import 'package:second_story/services/shared/chat/chat_data_source.dart';

void initDataSourcesModule(GetIt locator) {
  locator.registerLazySingleton<BookDataSource>(() => BookDataSource());
  locator.registerLazySingleton<ProfileDataSource>(
    () => ProfileDataSource(
      firebaseAuth: locator(),
      firestore: locator(),
    ),
  );
  locator.registerLazySingleton<CheckoutDataSource>(() => CheckoutDataSource());
  locator.registerLazySingleton<SellerDataSource>(() => SellerDataSource());
  locator.registerLazySingleton<OrderDataSource>(() => OrderDataSource());
  locator.registerLazySingleton<SellerOrderDataSource>(() => SellerOrderDataSource());
  locator.registerLazySingleton<SellerProductDataSource>(() => SellerProductDataSource());
  locator.registerLazySingleton<ReportDataSource>(() => ReportDataSource());
  locator.registerLazySingleton<FavoriteDataSource>(
    () => FavoriteDataSource(
      firebaseAuth: locator(),
      firestore: locator(),
    ),
  );
  locator.registerLazySingleton<ReviewDataSource>(() => ReviewDataSource());
  locator.registerLazySingleton<ChatDataSource>(() => ChatDataSource());
}

void initHomeDataSource(GetIt locator) {
  locator.registerLazySingleton<HomeDataSource>(() => HomeDataSource(locator()));
}
