import 'package:get_it/get_it.dart';
import '../services/book/book_data_source.dart';
import '../services/home/home_data_source.dart';
import '../services/profile/profile_data_source.dart';
import '../services/checkout/checkout_data_source.dart';

void initDataSourcesModule(GetIt locator) {
  // Register data sources without repository dependencies first
  locator.registerLazySingleton<BookDataSource>(() => BookDataSource());
  locator.registerLazySingleton<ProfileDataSource>(() => ProfileDataSource());
  locator.registerLazySingleton<CheckoutDataSource>(() => CheckoutDataSource());
}

void initHomeDataSource(GetIt locator) {
  // Register HomeDataSource after BookRepository is registered
  locator.registerLazySingleton<HomeDataSource>(() => HomeDataSource(locator()));
}
