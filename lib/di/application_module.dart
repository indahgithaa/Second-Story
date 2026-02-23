import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:second_story/services/shared/book/book_repository.dart';
import 'package:second_story/services/shared/auth/auth_service.dart';
import 'package:second_story/services/admin/dashboard/admin_repository.dart';
import 'package:second_story/services/admin/dashboard/admin_auth_service.dart';
import 'data_source_module.dart';
import 'repository_module.dart';

final locator = GetIt.instance;

Future<void> init() async {
  final firebaseAuth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;
  final functions = FirebaseFunctions.instance;
  final prefs = await SharedPreferences.getInstance();

  locator.registerSingleton<FirebaseAuth>(firebaseAuth);
  locator.registerSingleton<FirebaseFirestore>(firestore);
  locator.registerSingleton<FirebaseFunctions>(functions);
  locator.registerSingleton<SharedPreferences>(prefs);

  locator.registerLazySingleton<AuthService>(
    () => AuthService(
      firebaseAuth: locator(),
      firestore: locator(),
      prefs: locator(),
    ),
  );

  locator.registerLazySingleton<AdminRepository>(
    () => AdminRepository(firestore: locator()),
  );

  locator.registerLazySingleton<AdminAuthService>(
    () => AdminAuthService(
      functions: locator(),
      auth: locator(),
    ),
  );

  initDataSourcesModule(locator);

  locator.registerLazySingleton(() => BookRepository(locator()));

  initHomeDataSource(locator);

  initRepositoriesModule(locator);
}
