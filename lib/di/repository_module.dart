import 'package:get_it/get_it.dart';
import '../services/home/home_repository.dart';

void initRepositoriesModule(GetIt locator) {
  locator.registerLazySingleton<HomeRepository>(() => HomeRepository(locator()));
}
