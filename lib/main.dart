import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:second_story/di/application_module.dart' as di;
import 'package:second_story/firebase_options.dart';
import 'package:second_story/config/supabase_config.dart';
import 'package:second_story/routes/app_routes.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/services/admin/dashboard/admin_service.dart';
import 'package:second_story/screens/shared/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Configure and warm up Firestore connection early
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  // Fire a tiny no-op read to force gRPC channel initialization NOW,
  // so later queries (orders, books) don't pay the cold-start penalty.
  FirebaseFirestore.instance
      .collection('_warmup')
      .limit(1)
      .get()
      .ignore();

  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );
  
  await di.init();
  
  Get.put(AuthController());
  Get.put(AdminService());
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Second Story',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.colorPrimary),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.routes,
      navigatorObservers: [mainRouteObserver],
    );
  }
}
