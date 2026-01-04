// Pharmacy Search Controller
import 'package:get/get.dart';
import '../../services/api_service.dart';
import '../../services/sqlite_service.dart';
import '../../models/medicine_model.dart';
import '../../models/pharmacy_model.dart';

class PharmacySearchController extends GetxController {
  final ApiService _apiService = Get.find();
  final SqliteService _dbService = Get.find();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString currentQuery = ''.obs;

  // Medicines
  final RxList<Medicine> searchResults = <Medicine>[].obs;
  final RxList<Medicine> allMedicines = <Medicine>[].obs;
  final RxList<String> recentSearches = <String>[].obs;

  // Pharmacies
  final RxList<Pharmacy> pharmacyResults = <Pharmacy>[].obs;
  final RxList<Pharmacy> allPharmacies = <Pharmacy>[].obs;

  // Filters
  final RxDouble minPrice = 0.0.obs;
  final RxDouble maxPrice = 10000.0.obs;
  final RxBool inStockOnly = false.obs;
  final RxString selectedCategory = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadRecentSearches();
    loadAllMedicines();
    loadAllPharmacies();
  }

  Future<void> loadRecentSearches() async {
    try {
      recentSearches.value = await _dbService.getRecentSearches();
    } catch (e) {
      print('Error loading recent searches: $e');
    }
  }

  Future<void> loadAllMedicines() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _apiService.getMedicines();

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['medicines'] ?? response.data;
        allMedicines.value = data.map((json) => Medicine.fromJson(json)).toList();
        searchResults.value = allMedicines;
      }

      isLoading.value = false;
    } catch (e) {
      print('Error loading medicines: $e');
      errorMessage.value = 'Failed to load medicines. Please try again.';
      isLoading.value = false;
    }
  }

  Future<void> loadAllPharmacies() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _apiService.getPharmacies();

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['pharmacies'] ?? response.data;
        allPharmacies.value = data.map((json) => Pharmacy.fromJson(json)).toList();
        pharmacyResults.value = allPharmacies;
      }

      isLoading.value = false;
    } catch (e) {
      print('Error loading pharmacies: $e');
      errorMessage.value = 'Failed to load pharmacies. Please try again.';
      isLoading.value = false;
    }
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      searchResults.value = allMedicines;
      currentQuery.value = '';
      return;
    }

    try {
      isLoading.value = true;
      currentQuery.value = query;
      errorMessage.value = '';

      // Save to recent searches
      try {
        await _dbService.saveRecentSearch(query, 'medicine');
        await loadRecentSearches();
      } catch (e) {
        print('Error saving recent search: $e');
      }

      final response = await _apiService.getMedicines(
        search: query,
        minPrice: minPrice.value > 0 ? minPrice.value : null,
        maxPrice: maxPrice.value < 10000 ? maxPrice.value : null,
        inStock: inStockOnly.value ? true : null,
        category: selectedCategory.value.isNotEmpty ? selectedCategory.value : null,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['medicines'] ?? response.data;
        searchResults.value = data.map((json) => Medicine.fromJson(json)).toList();
      }

      isLoading.value = false;
    } catch (e) {
      print('Error searching: $e');
      errorMessage.value = 'Search failed. Please try again.';
      isLoading.value = false;
    }
  }

  Future<void> searchPharmacies(String query) async {
    if (query.trim().isEmpty) {
      pharmacyResults.value = allPharmacies;
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _apiService.getPharmacies(search: query);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['pharmacies'] ?? response.data;
        pharmacyResults.value = data.map((json) => Pharmacy.fromJson(json)).toList();
      }

      isLoading.value = false;
    } catch (e) {
      print('Error searching pharmacies: $e');
      errorMessage.value = 'Search failed. Please try again.';
      isLoading.value = false;
    }
  }

  void applyFilters({
    double? min,
    double? max,
    bool? inStock,
    String? category,
  }) {
    if (min != null) minPrice.value = min;
    if (max != null) maxPrice.value = max;
    if (inStock != null) inStockOnly.value = inStock;
    if (category != null) selectedCategory.value = category;

    // Re-search with new filters
    if (currentQuery.value.isNotEmpty) {
      search(currentQuery.value);
    } else {
      _applyLocalFilters();
    }
  }

  void _applyLocalFilters() {
    searchResults.value = allMedicines.where((medicine) {
      bool matches = true;

      if (minPrice.value > 0) {
        matches = matches && medicine.price >= minPrice.value;
      }
      if (maxPrice.value < 10000) {
        matches = matches && medicine.price <= maxPrice.value;
      }
      if (inStockOnly.value) {
        matches = matches && medicine.isInStock;
      }
      if (selectedCategory.value.isNotEmpty) {
        matches = matches &&
            medicine.category.toLowerCase().contains(
                  selectedCategory.value.toLowerCase(),
                );
      }

      return matches;
    }).toList();
  }

  void clearFilters() {
    minPrice.value = 0.0;
    maxPrice.value = 10000.0;
    inStockOnly.value = false;
    selectedCategory.value = '';

    if (currentQuery.value.isNotEmpty) {
      search(currentQuery.value);
    } else {
      searchResults.value = allMedicines;
    }
  }

  void clearSearch() {
    currentQuery.value = '';
    searchResults.value = allMedicines;
  }

  void refresh() {
    loadAllMedicines();
    loadAllPharmacies();
  }
}
