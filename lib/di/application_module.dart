import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/book/book_repository.dart';
import '../services/auth/auth_service.dart';
import 'data_source_module.dart';
import 'repository_module.dart';

final locator = GetIt.instance;

Future<void> init() async {
  // Firebase instances
  final firebaseAuth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;
  final prefs = await SharedPreferences.getInstance();

  // Register Firebase instances
  locator.registerSingleton<FirebaseAuth>(firebaseAuth);
  locator.registerSingleton<FirebaseFirestore>(firestore);
  locator.registerSingleton<SharedPreferences>(prefs);

  // Register Auth Service
  locator.registerLazySingleton<AuthService>(
    () => AuthService(
      firebaseAuth: locator(),
      firestore: locator(),
      prefs: locator(),
    ),
  );

  initDataSourcesModule(locator);

  locator.registerLazySingleton(() => BookRepository(locator()));

  initHomeDataSource(locator);

  initRepositoriesModule(locator);
}
