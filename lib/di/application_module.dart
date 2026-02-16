import 'package:get_it/get_it.dart';
import '../services/book/book_repository.dart';
import 'data_source_module.dart';
import 'repository_module.dart';

final locator = GetIt.instance;

Future<void> init() async {
  // Register in correct dependency order:
  // 1. Data sources without dependencies (BookDataSource, ProfileDataSource)
  initDataSourcesModule(locator);
  
  // 2. Book repository (depends on BookDataSource)
  locator.registerLazySingleton(() => BookRepository(locator()));
  
  // 3. HomeDataSource (depends on BookRepository)  
  initHomeDataSource(locator);
  
  // 4. Other repositories
  initRepositoriesModule(locator);
}
