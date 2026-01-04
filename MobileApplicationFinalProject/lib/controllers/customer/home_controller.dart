// Customer Home Controller
import 'package:get/get.dart';
import '../../services/api_service.dart';
import '../../services/location_service.dart';
import '../../services/sqlite_service.dart';
import '../../models/pharmacy_model.dart';
import '../../models/medicine_model.dart';

class CustomerHomeController extends GetxController {
  final ApiService _apiService = Get.find();
  final LocationService _locationService = Get.find();
  final SqliteService _dbService = Get.find();

  final RxBool isLoading = false.obs;
  final RxList<Pharmacy> featuredPharmacies = <Pharmacy>[].obs;
  final RxList<Pharmacy> nearbyPharmacies = <Pharmacy>[].obs;
  final RxList<Medicine> recommendedMedicines = <Medicine>[].obs;
  final RxList<String> categories = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    isLoading.value = true;

    // Get current location
    await _locationService.getCurrentPosition();

    // Load featured pharmacies
    await loadFeaturedPharmacies();

    // Load nearby pharmacies
    await loadNearbyPharmacies();

    // Load recommended medicines
    await loadRecommendedMedicines();

    // Load categories
    await loadCategories();

    isLoading.value = false;
  }

  Future<void> loadFeaturedPharmacies() async {
    try {
      final response = await _apiService.getPharmacies(featured: true);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['pharmacies'] ?? response.data;
        final pharmaciesList =
            data.map((json) => Pharmacy.fromJson(json)).toList();
        featuredPharmacies.value = pharmaciesList;
        // Cache pharmacies
        await _dbService.cachePharmacies(pharmaciesList);
      }
    } catch (e) {
      print('Error loading featured pharmacies: $e');
      // Try to load from cache
      featuredPharmacies.value = await _dbService.getCachedPharmacies();
    }
  }

  Future<void> loadNearbyPharmacies() async {
    try {
      final position = _locationService.currentPosition.value;
      if (position != null) {
        final response = await _apiService.getPharmacies(
          nearby: true,
          lat: position.latitude,
          lng: position.longitude,
        );
        if (response.statusCode == 200) {
          final List<dynamic> data = response.data['pharmacies'] ?? response.data;
          nearbyPharmacies.value =
              data.map((json) => Pharmacy.fromJson(json)).toList();
        }
      }
    } catch (e) {
      print('Error loading nearby pharmacies: $e');
    }
  }

  Future<void> loadRecommendedMedicines() async {
    try {
      final response = await _apiService.getMedicines();
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['medicines'] ?? response.data;
        final medicinesList =
            data.map((json) => Medicine.fromJson(json)).toList().take(10).toList();
        recommendedMedicines.value = medicinesList;
        // Cache medicines
        await _dbService.cacheMedicines(medicinesList);
      }
    } catch (e) {
      print('Error loading recommended medicines: $e');
      // Try to load from cache
      recommendedMedicines.value = await _dbService.getCachedMedicines();
    }
  }

  Future<void> loadCategories() async {
    // Extract unique categories from medicines
    final categoriesSet = <String>{};
    for (var medicine in recommendedMedicines) {
      if (medicine.category.isNotEmpty) {
        categoriesSet.add(medicine.category);
      }
    }
    categories.value = categoriesSet.toList();
  }

  void refresh() {
    loadData();
  }
}

