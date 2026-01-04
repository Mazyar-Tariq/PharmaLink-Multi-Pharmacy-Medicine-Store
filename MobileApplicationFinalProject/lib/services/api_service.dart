// API Service using Dio
import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'auth_service.dart';

class ApiService extends GetxService {
  late dio.Dio _dio;
  // For Android Emulator: use 'http://10.0.2.2:3000/api'
  // For iOS Simulator: use 'http://localhost:3000/api'
  // For Physical Device: use your computer's IP address
  final String baseUrl = 'http://10.0.2.2:3000/api'; // Android emulator default

  @override
  void onInit() {
    super.onInit();
    _dio = dio.Dio(
      dio.BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Add interceptor for auth token
    _dio.interceptors.add(
      dio.InterceptorsWrapper(
        onRequest: (options, handler) {
          final authService = Get.find<AuthService>();
          final token = authService.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401) {
            // Token expired, logout
            final authService = Get.find<AuthService>();
            authService.logout();
          }
          return handler.next(error);
        },
      ),
    );
  }

  // Auth Endpoints
  Future<dio.Response> registerCustomer(Map<String, dynamic> data) async {
    return await _dio.post('/auth/register-customer', data: data);
  }

  Future<dio.Response> registerPharmacy(Map<String, dynamic> data) async {
    return await _dio.post('/auth/register-pharmacy', data: data);
  }

  Future<dio.Response> login(String email, String password) async {
    return await _dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
  }

  // Pharmacy Endpoints
  Future<dio.Response> getPharmacies({
    bool? featured,
    bool? nearby,
    String? search,
    double? lat,
    double? lng,
  }) async {
    final queryParams = <String, dynamic>{};
    if (featured != null) queryParams['featured'] = featured;
    if (nearby != null) queryParams['nearby'] = nearby;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (lat != null) queryParams['lat'] = lat;
    if (lng != null) queryParams['lng'] = lng;

    return await _dio.get('/pharmacies', queryParameters: queryParams);
  }

  Future<dio.Response> getPharmacy(String id) async {
    return await _dio.get('/pharmacies/$id');
  }

  // Get pharmacy by owner ID
  Future<dio.Response> getPharmacyByOwner(String ownerId) async {
    return await _dio.get('/pharmacies/owner/$ownerId');
  }

  Future<dio.Response> updatePharmacy(
    String id,
    Map<String, dynamic> data,
  ) async {
    return await _dio.put('/pharmacies/$id', data: data);
  }

  // Medicine Endpoints
  Future<dio.Response> getMedicines({
    String? search,
    double? minPrice,
    double? maxPrice,
    bool? inStock,
    String? pharmacyId,
    String? category,
  }) async {
    final queryParams = <String, dynamic>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (minPrice != null) queryParams['minPrice'] = minPrice;
    if (maxPrice != null) queryParams['maxPrice'] = maxPrice;
    if (inStock != null) queryParams['inStock'] = inStock;
    if (pharmacyId != null) queryParams['pharmacyId'] = pharmacyId;
    if (category != null) queryParams['category'] = category;

    return await _dio.get('/medicines', queryParameters: queryParams);
  }

  Future<dio.Response> getPharmacyMedicines(String pharmacyId) async {
    return await _dio.get('/pharmacies/$pharmacyId/medicines');
  }

  Future<dio.Response> createMedicine(
    String pharmacyId,
    Map<String, dynamic> data,
    List<String> imagePaths,
  ) async {
    final formData = dio.FormData.fromMap(data);
    for (var i = 0; i < imagePaths.length; i++) {
      formData.files.add(
        MapEntry(
          'images',
          await dio.MultipartFile.fromFile(
            imagePaths[i],
            filename: 'image_$i.jpg',
          ),
        ),
      );
    }
    return await _dio.post('/pharmacies/$pharmacyId/medicines', data: formData);
  }

  Future<dio.Response> updateMedicine(
    String medicineId,
    Map<String, dynamic> data,
    List<String>? newImagePaths,
  ) async {
    final formData = dio.FormData.fromMap(data);
    if (newImagePaths != null) {
      for (var i = 0; i < newImagePaths.length; i++) {
        formData.files.add(
          MapEntry(
            'images',
            await dio.MultipartFile.fromFile(
              newImagePaths[i],
              filename: 'image_$i.jpg',
            ),
          ),
        );
      }
    }
    return await _dio.put('/medicines/$medicineId', data: formData);
  }

  Future<dio.Response> deleteMedicine(String medicineId) async {
    return await _dio.delete('/medicines/$medicineId');
  }

  // Order Endpoints
  Future<dio.Response> createOrder(Map<String, dynamic> data) async {
    return await _dio.post('/orders', data: data);
  }

  Future<dio.Response> getMyOrders() async {
    return await _dio.get('/orders/my');
  }

  Future<dio.Response> getPharmacyOrders() async {
    return await _dio.get('/orders/pharmacy');
  }

  Future<dio.Response> updateOrderStatus(String orderId, String status) async {
    return await _dio.patch(
      '/orders/$orderId/status',
      data: {'status': status},
    );
  }

  // Message Endpoints
  Future<dio.Response> createOrFindThread(String pharmacyId) async {
    return await _dio.post('/threads', data: {'pharmacyId': pharmacyId});
  }

  Future<dio.Response> getMyThreads() async {
    return await _dio.get('/threads/my');
  }

  Future<dio.Response> getPharmacyThreads() async {
    return await _dio.get('/threads/pharmacy');
  }

  Future<dio.Response> getThreadMessages(String threadId) async {
    return await _dio.get('/threads/$threadId/messages');
  }

  Future<dio.Response> sendMessage(String threadId, String text) async {
    return await _dio.post('/threads/$threadId/messages', data: {'text': text});
  }

  // Analytics Endpoints
  Future<dio.Response> getPharmacyAnalytics() async {
    return await _dio.get('/pharmacy/analytics');
  }

  // Upload Image (generic)
  Future<dio.Response> uploadImage(
    String imagePath, {
    String? fieldName,
  }) async {
    final formData = dio.FormData.fromMap({
      fieldName ?? 'image': await dio.MultipartFile.fromFile(
        imagePath,
        filename: 'image.jpg',
      ),
    });
    return await _dio.post('/upload', data: formData);
  }
}
