// Pharmacy Profile Controller
import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/pharmacy_model.dart';

class PharmacyProfileController extends GetxController {
  final ApiService _apiService = Get.find();
  final AuthService _authService = Get.find();

  final RxBool isLoading = false.obs;
  final Rx<Pharmacy?> pharmacy = Rx<Pharmacy?>(null);

  @override
  void onInit() {
    super.onInit();
    loadPharmacy();
  }

  Future<void> loadPharmacy() async {
    final user = _authService.getUser();
    if (user == null) return;

    try {
      isLoading.value = true;
      final response = await _apiService.getPharmacyByOwner(user.id);
      if (response.statusCode == 200) {
        pharmacy.value = Pharmacy.fromJson(
          response.data['pharmacy'] ?? response.data,
        );
      }
      isLoading.value = false;
    } catch (e) {
      print('Error loading pharmacy: $e');
      isLoading.value = false;
    }
  }

  Future<bool> updatePharmacy({
    String? name,
    String? address,
    double? lat,
    double? lng,
    String? phone,
    Map<String, String>? hours,
    String? logoPath,
  }) async {
    if (pharmacy.value == null) return false;

    try {
      isLoading.value = true;
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (address != null) data['address'] = address;
      if (lat != null) data['lat'] = lat;
      if (lng != null) data['lng'] = lng;
      if (phone != null) data['phone'] = phone;
      if (hours != null) data['hours'] = hours;

      if (logoPath != null) {
        final dio.Response logoResponse = await _apiService.uploadImage(
          logoPath,
          fieldName: 'logo',
        );
        if (logoResponse.statusCode == 200) {
          final logoData = logoResponse.data;
          if (logoData is Map && logoData['url'] != null) {
            data['logoUrl'] = logoData['url'];
          }
        }
      }

      final dio.Response response = await _apiService.updatePharmacy(
        pharmacy.value!.id,
        data,
      );
      if (response.statusCode == 200) {
        pharmacy.value = Pharmacy.fromJson(
          response.data['pharmacy'] ?? response.data,
        );
        isLoading.value = false;
        return true;
      }
      isLoading.value = false;
      return false;
    } catch (e) {
      print('Error updating pharmacy: $e');
      isLoading.value = false;
      return false;
    }
  }
}
