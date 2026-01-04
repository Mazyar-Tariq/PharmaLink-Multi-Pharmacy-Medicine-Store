// Medicine Management Controller (CRUD)
import 'package:get/get.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/medicine_model.dart';

class MedicineManagementController extends GetxController {
  final ApiService _apiService = Get.find();
  final AuthService _authService = Get.find();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxList<Medicine> medicines = <Medicine>[].obs;
  final Rx<Medicine?> editingMedicine = Rx<Medicine?>(null);

  String? _pharmacyId;
  
  String? get pharmacyId => _pharmacyId;

  Future<void> loadPharmacyId() async {
    if (_pharmacyId != null) return;
    
    try {
      final user = _authService.getUser();
      if (user == null) return;
      
      // Try to get pharmacy by owner ID endpoint first
      try {
        final response = await _apiService.getPharmacyByOwner(user.id);
        if (response.statusCode == 200) {
          final pharmacy = response.data['pharmacy'] ?? response.data;
          _pharmacyId = pharmacy['id'] ?? pharmacy['_id'];
          return;
        }
      } catch (e) {
        // Endpoint might not exist, try alternative method
        print('getPharmacyByOwner failed, trying alternative: $e');
      }
      
      // Alternative: Get all pharmacies and find one owned by user
      final response = await _apiService.getPharmacies(search: '', nearby: false);
      if (response.statusCode == 200) {
        final responseData = response.data;
        final List<dynamic> data = responseData['pharmacies'] ?? (responseData is List ? responseData : []);
        // Find pharmacy owned by current user
        for (var pharmacy in data) {
          final ownerId = pharmacy['ownerId'] ?? pharmacy['owner_id'];
          if (ownerId == user.id) {
            _pharmacyId = pharmacy['id'] ?? pharmacy['_id'];
            return;
          }
        }
      }
    } catch (e) {
      print('Error loading pharmacy ID: $e');
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadPharmacyId().then((_) => loadMedicines());
  }

  Future<void> loadMedicines() async {
    await loadPharmacyId();
    if (pharmacyId == null) {
      errorMessage.value = 'Pharmacy not found. Please register your pharmacy first.';
      return;
    }

    try {
      isLoading.value = true;
      final response = await _apiService.getPharmacyMedicines(pharmacyId!);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['medicines'] ?? response.data;
        medicines.value = data.map((json) => Medicine.fromJson(json)).toList();
      }
      isLoading.value = false;
    } catch (e) {
      print('Error loading medicines: $e');
      errorMessage.value = 'Error loading medicines: ${e.toString()}';
      isLoading.value = false;
    }
  }

  Future<bool> createMedicine({
    required String name,
    required String category,
    required String description,
    required String dosage,
    required double price,
    required int stockQty,
    DateTime? expiryDate,
    required List<String> imagePaths,
  }) async {
    await loadPharmacyId();
    if (pharmacyId == null) {
      errorMessage.value = 'Pharmacy not found. Please register your pharmacy first.';
      return false;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final data = {
        'name': name.trim(),
        'category': category.trim(),
        'description': description.trim(),
        'dosage': dosage.trim(),
        'price': price,
        'stockQty': stockQty,
        'expiryDate': expiryDate?.toIso8601String(),
      };

      print('Creating medicine for pharmacy: $pharmacyId');
      print('Data: $data');
      
      final response = await _apiService.createMedicine(
        pharmacyId!,
        data,
        imagePaths,
      );

      print('Response status: ${response.statusCode}');
      print('Response data: ${response.data}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        await loadMedicines();
        isLoading.value = false;
        errorMessage.value = '';
        return true;
      } else {
        final resData = response.data;
        if (resData is Map && resData['message'] != null) {
          errorMessage.value = resData['message'].toString();
        } else {
          errorMessage.value = 'Failed to create medicine. Status: ${response.statusCode}';
        }
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      print('Error creating medicine: $e');
      String errorMsg = 'Error creating medicine';
      if (e.toString().contains('404')) {
        errorMsg = 'Pharmacy not found (404). Please make sure your pharmacy is registered and you are logged in as the pharmacy owner.';
      } else if (e.toString().contains('403')) {
        errorMsg = 'You are not authorized to create medicines for this pharmacy.';
      } else if (e.toString().contains('DioException')) {
        if (e.toString().contains('404')) {
          errorMsg = 'Endpoint not found (404). Please check if the pharmacy exists and the API endpoint is correct.';
        } else {
          errorMsg = 'Network error. Please check your connection and try again.';
        }
      } else {
        errorMsg = 'Error: ${e.toString()}';
      }
      errorMessage.value = errorMsg;
      isLoading.value = false;
      return false;
    }
  }

  Future<bool> updateMedicine({
    required String medicineId,
    required String name,
    required String category,
    required String description,
    required String dosage,
    required double price,
    required int stockQty,
    DateTime? expiryDate,
    List<String>? newImagePaths,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final data = {
        'name': name.trim(),
        'category': category.trim(),
        'description': description.trim(),
        'dosage': dosage.trim(),
        'price': price,
        'stockQty': stockQty,
        'expiryDate': expiryDate?.toIso8601String(),
      };

      final response = await _apiService.updateMedicine(
        medicineId,
        data,
        newImagePaths,
      );

      if (response.statusCode == 200) {
        await loadMedicines();
        isLoading.value = false;
        errorMessage.value = '';
        return true;
      } else {
        final resData = response.data;
        if (resData is Map && resData['message'] != null) {
          errorMessage.value = resData['message'].toString();
        } else {
          errorMessage.value = 'Failed to update medicine. Please try again.';
        }
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      print('Error updating medicine: $e');
      errorMessage.value = 'Error: ${e.toString()}';
      isLoading.value = false;
      return false;
    }
  }

  Future<bool> deleteMedicine(String medicineId) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final response = await _apiService.deleteMedicine(medicineId);
      if (response.statusCode == 200) {
        await loadMedicines();
        isLoading.value = false;
        return true;
      } else {
        final resData = response.data;
        if (resData is Map && resData['message'] != null) {
          errorMessage.value = resData['message'].toString();
        } else {
          errorMessage.value = 'Failed to delete medicine.';
        }
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      print('Error deleting medicine: $e');
      errorMessage.value = 'Error: ${e.toString()}';
      isLoading.value = false;
      return false;
    }
  }

  void setEditingMedicine(Medicine? medicine) {
    editingMedicine.value = medicine;
  }
}

