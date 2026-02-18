import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'models/shipping_service_model.dart';

class ShippingRepository extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Cache untuk menghindari fetch berulang
  final RxList<ShippingServiceModel> _cachedServices = <ShippingServiceModel>[].obs;
  final RxBool _isCached = false.obs;

  /// Fetch all active shipping services from Firestore
  /// Returns cached data if available
  Future<List<ShippingServiceModel>> getActiveShippingServices() async {
    try {
      // Return cache if available
      if (_isCached.value && _cachedServices.isNotEmpty) {
        print('ShippingRepository: Returning ${_cachedServices.length} cached services');
        return _cachedServices;
      }

      print('ShippingRepository: Fetching shipping services from Firestore...');
      
      final querySnapshot = await _firestore
          .collection('shipping_services')
          .where('is_active', isEqualTo: true)
          .orderBy('display_order')
          .get();

      if (querySnapshot.docs.isEmpty) {
        print('ShippingRepository: No active shipping services found in Firestore');
        return [];
      }

      final services = querySnapshot.docs.map((doc) {
        return ShippingServiceModel.fromMap(doc.data(), doc.id);
      }).toList();

      // Update cache
      _cachedServices.value = services;
      _isCached.value = true;

      print('ShippingRepository: Fetched ${services.length} shipping services');
      for (var service in services) {
        print('  - ${service.name} (${service.provider})');
      }

      return services;
    } catch (e) {
      print('ShippingRepository: Error fetching shipping services: $e');
      
      // Return cached data if fetch fails
      if (_cachedServices.isNotEmpty) {
        print('ShippingRepository: Returning ${_cachedServices.length} cached services due to error');
        return _cachedServices;
      }
      
      // Return fallback hardcoded services
      return _getFallbackServices();
    }
  }

  /// Get shipping service by ID
  Future<ShippingServiceModel?> getShippingServiceById(String id) async {
    try {
      // Check cache first
      if (_cachedServices.isNotEmpty) {
        final cached = _cachedServices.firstWhereOrNull((s) => s.id == id);
        if (cached != null) return cached;
      }

      final doc = await _firestore
          .collection('shipping_services')
          .doc(id)
          .get();

      if (!doc.exists) return null;

      return ShippingServiceModel.fromMap(doc.data()!, doc.id);
    } catch (e) {
      print('ShippingRepository: Error fetching service $id: $e');
      return null;
    }
  }

  /// Get multiple shipping services by IDs
  Future<List<ShippingServiceModel>> getShippingServicesByIds(List<String> ids) async {
    if (ids.isEmpty) return [];

    try {
      // Check cache first
      if (_cachedServices.isNotEmpty) {
        final cached = _cachedServices.where((s) => ids.contains(s.id)).toList();
        if (cached.length == ids.length) {
          return cached;
        }
      }

      final services = <ShippingServiceModel>[];
      
      // Firestore 'in' query has limit of 10 items
      for (var i = 0; i < ids.length; i += 10) {
        final batch = ids.skip(i).take(10).toList();
        
        final querySnapshot = await _firestore
            .collection('shipping_services')
            .where(FieldPath.documentId, whereIn: batch)
            .get();

        services.addAll(
          querySnapshot.docs.map((doc) => 
            ShippingServiceModel.fromMap(doc.data(), doc.id)
          )
        );
      }

      return services;
    } catch (e) {
      print('ShippingRepository: Error fetching services by IDs: $e');
      return [];
    }
  }

  /// Force refresh cache from Firestore
  Future<void> refreshCache() async {
    _isCached.value = false;
    _cachedServices.clear();
    await getActiveShippingServices();
  }

  /// Clear cache (useful for testing)
  void clearCache() {
    _cachedServices.clear();
    _isCached.value = false;
  }

  /// Fallback hardcoded services if Firestore fails
  List<ShippingServiceModel> _getFallbackServices() {
    print('ShippingRepository: Using fallback hardcoded shipping services');
    return [
      ShippingServiceModel(
        id: 'jne_reg',
        code: 'JNE_REG',
        name: 'JNE Regular',
        provider: 'JNE',
        type: 'regular',
        description: 'Layanan reguler JNE',
        estimatedDays: 2,
        isActive: true,
        displayOrder: 1,
      ),
      ShippingServiceModel(
        id: 'jne_yes',
        code: 'JNE_YES',
        name: 'JNE YES',
        provider: 'JNE',
        type: 'express',
        description: 'Layanan kilat JNE',
        estimatedDays: 1,
        isActive: true,
        displayOrder: 2,
      ),
      ShippingServiceModel(
        id: 'jnt_reg',
        code: 'JT_REG',
        name: 'J&T Regular',
        provider: 'J&T',
        type: 'regular',
        description: 'Layanan reguler J&T',
        estimatedDays: 2,
        isActive: true,
        displayOrder: 3,
      ),
      ShippingServiceModel(
        id: 'sicepat_reg',
        code: 'SICEPAT_REG',
        name: 'SiCepat Regular',
        provider: 'SiCepat',
        type: 'regular',
        description: 'Layanan reguler SiCepat',
        estimatedDays: 2,
        isActive: true,
        displayOrder: 4,
      ),
    ];
  }
}
