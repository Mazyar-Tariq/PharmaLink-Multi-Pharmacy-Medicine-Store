// Medicine Details Controller
import 'package:get/get.dart';
import '../../services/api_service.dart';
import '../../models/medicine_model.dart';
import '../../models/pharmacy_model.dart';

class MedicineController extends GetxController {
  final ApiService _apiService = Get.find();

  final RxBool isLoading = false.obs;
  final Rx<Medicine?> medicine = Rx<Medicine?>(null);
  final Rx<Pharmacy?> pharmacy = Rx<Pharmacy?>(null);

  void loadMedicine(String medicineId) {
    loadMedicineDetails(medicineId);
  }

  Future<void> loadMedicineDetails(String medicineId) async {
    try {
      isLoading.value = true;
      // Since we don't have a direct GET /medicines/:id endpoint,
      // we'll search for it or get it from the list
      final response = await _apiService.getMedicines();
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['medicines'] ?? response.data;
        final found = data.firstWhere(
          (json) => (json['id'] ?? json['_id']) == medicineId,
          orElse: () => null,
        );
        if (found != null) {
          medicine.value = Medicine.fromJson(found);
          // Load pharmacy details
          await loadPharmacyDetails(medicine.value!.pharmacyId);
        }
      }
      isLoading.value = false;
    } catch (e) {
      print('Error loading medicine: $e');
      isLoading.value = false;
    }
  }

  Future<void> loadPharmacyDetails(String pharmacyId) async {
    try {
      final response = await _apiService.getPharmacy(pharmacyId);
      if (response.statusCode == 200) {
        pharmacy.value = Pharmacy.fromJson(response.data['pharmacy'] ?? response.data);
      }
    } catch (e) {
      print('Error loading pharmacy: $e');
    }
  }

  Medicine? get medicineData => medicine.value;
}

