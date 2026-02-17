import 'package:get/get.dart';
import '../../di/application_module.dart';
import '../../services/seller/seller_repository.dart';
import '../../services/seller/model/store_shipping_setting_model.dart';

class ShippingSettingsController extends GetxController {
  final SellerRepository sellerRepository = locator();

  // Data
  RxList<ShippingServiceModel> availableServices = <ShippingServiceModel>[].obs;
  RxList<StoreShippingSettingModel> storeSettings = <StoreShippingSettingModel>[].obs;
  RxMap<String, bool> enabledServices = <String, bool>{}.obs;

  // UI States
  RxBool isLoading = false.obs;
  RxBool isSaving = false.obs;
  RxString errorMessage = ''.obs;

  String? storeId;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is String) {
      storeId = Get.arguments as String;
      loadShippingSettings();
    } else {
      // For onboarding, just load available services
      loadAvailableServicesOnly();
    }
  }

  Future<void> loadAvailableServicesOnly() async {
    isLoading.value = true;

    final servicesResult = await sellerRepository.getAvailableShippingServices();
    
    servicesResult.fold(
      (failure) {
        errorMessage.value = 'Gagal memuat layanan pengiriman: ${failure.message}';
        isLoading.value = false;
      },
      (services) {
        availableServices.assignAll(services);
        isLoading.value = false;
      },
    );
  }

  Future<void> loadShippingSettings() async {
    if (storeId == null) return;

    isLoading.value = true;

    // Load available services
    final servicesResult = await sellerRepository.getAvailableShippingServices();
    
    servicesResult.fold(
      (failure) {
        errorMessage.value = 'Gagal memuat layanan pengiriman: ${failure.message}';
        isLoading.value = false;
      },
      (services) async {
        availableServices.assignAll(services);
        
        // Load store settings
        final settingsResult = await sellerRepository.getStoreShippingSettings(storeId!);
        
        settingsResult.fold(
          (failure) {
            print('Error loading settings: ${failure.message}');
          },
          (settings) {
            storeSettings.assignAll(settings);
            
            // Initialize enabled services map
            for (var setting in settings) {
              enabledServices[setting.shippingServiceId] = setting.isEnabled;
            }
          },
        );
        
        isLoading.value = false;
      },
    );
  }

  bool isServiceEnabled(String serviceId) {
    return enabledServices[serviceId] ?? false;
  }

  Future<void> toggleService(String serviceId, bool enabled) async {
    if (storeId == null) return;

    isSaving.value = true;

    final result = await sellerRepository.toggleShippingService(
      storeId: storeId!,
      shippingServiceId: serviceId,
      isEnabled: enabled,
    );

    result.fold(
      (failure) {
        errorMessage.value = 'Gagal mengubah pengaturan: ${failure.message}';
        isSaving.value = false;
      },
      (setting) {
        enabledServices[serviceId] = enabled;
        
        // Update store settings list
        final index = storeSettings.indexWhere((s) => s.shippingServiceId == serviceId);
        if (index != -1) {
          storeSettings[index] = setting;
        } else {
          storeSettings.add(setting);
        }
        
        isSaving.value = false;
      },
    );
  }

  List<ShippingServiceModel> get regularServices {
    return availableServices.where((s) => s.type == 'regular').toList();
  }

  List<ShippingServiceModel> get cargoServices {
    return availableServices.where((s) => s.type == 'cargo').toList();
  }

  bool get hasEnabledServices {
    return enabledServices.values.any((enabled) => enabled);
  }
}
