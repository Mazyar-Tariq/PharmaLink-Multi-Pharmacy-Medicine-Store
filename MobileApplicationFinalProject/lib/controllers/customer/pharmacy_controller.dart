// Pharmacy Details Controller
import 'package:get/get.dart';
import '../../services/api_service.dart';
import '../../services/location_service.dart';
import '../../models/pharmacy_model.dart';
import '../../models/medicine_model.dart';

class PharmacyController extends GetxController {
  final ApiService _apiService = Get.find();
  final LocationService _locationService = Get.find();

  final RxBool isLoading = false.obs;
  final Rx<Pharmacy?> pharmacy = Rx<Pharmacy?>(null);
  final RxList<Medicine> medicines = <Medicine>[].obs;

  void loadPharmacy(String pharmacyId) {
    loadPharmacyDetails(pharmacyId);
    loadPharmacyMedicines(pharmacyId);
  }

  Future<void> loadPharmacyDetails(String pharmacyId) async {
    try {
      isLoading.value = true;
      final response = await _apiService.getPharmacy(pharmacyId);
      if (response.statusCode == 200) {
        pharmacy.value = Pharmacy.fromJson(response.data['pharmacy'] ?? response.data);
        
        // Calculate distance if location available
        final position = _locationService.currentPosition.value;
        if (position != null && pharmacy.value != null) {
          final distance = _locationService.calculateDistance(
            position.latitude,
            position.longitude,
            pharmacy.value!.lat,
            pharmacy.value!.lng,
          );
          pharmacy.value = pharmacy.value!.copyWith(distance: distance);
        }
      }
      isLoading.value = false;
    } catch (e) {
      print('Error loading pharmacy: $e');
      isLoading.value = false;
    }
  }

  Future<void> loadPharmacyMedicines(String pharmacyId) async {
    try {
      final response = await _apiService.getPharmacyMedicines(pharmacyId);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['medicines'] ?? response.data;
        medicines.value = data.map((json) => Medicine.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error loading pharmacy medicines: $e');
    }
  }

  Pharmacy? get pharmacyData => pharmacy.value;
}

