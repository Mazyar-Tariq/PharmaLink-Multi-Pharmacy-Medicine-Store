// Admin (Pharmacy Owner) Auth Controller
import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;

import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';

class AdminAuthController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final AuthService _authService = Get.find<AuthService>();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Register Pharmacy Owner
  Future<bool> registerPharmacy({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String storeName,
    required String licenseId,
    required String address,
    required double lat,
    required double lng,
    required Map<String, String> hours,
    String? logoPath,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final Map<String, dynamic> data = {
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
        'storeName': storeName,
        'licenseId': licenseId,
        'address': address,
        'lat': lat,
        'lng': lng,
        'hours': hours,
      };

      // Try to upload logo if provided, but don't fail registration if upload fails
      if (logoPath != null && logoPath.isNotEmpty) {
        try {
          final dio.Response logoResponse = await _apiService.uploadImage(
            logoPath,
            fieldName: 'logo',
          );

          if (logoResponse.statusCode == 200 ||
              logoResponse.statusCode == 201) {
            final logoData = logoResponse.data;
            if (logoData is Map && logoData['url'] != null) {
              data['logoUrl'] = logoData['url'];
            }
          }
        } catch (uploadError) {
          // Logo upload failed, but continue with registration without logo
          print('Logo upload failed (non-critical): $uploadError');
        }
      }

      final dio.Response response = await _apiService.registerPharmacy(data);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final resData = response.data;

        if (resData is Map<String, dynamic>) {
          final userJson = resData['user'];
          final token = resData['token'];

          if (userJson == null || token == null) {
            errorMessage.value =
                'Invalid server response: missing user or token';
            return false;
          }

          final user = User.fromJson(userJson as Map<String, dynamic>);
          final tokenString = token.toString();

          await _authService.saveSession(user, token: tokenString);
          return true;
        }

        errorMessage.value = 'Invalid server response';
        return false;
      } else {
        _handleErrorResponse(response.data);
        return false;
      }
    } on dio.DioException catch (e) {
      _handleDioError(e, 'Registration');
      return false;
    } catch (e) {
      print('Registration error: $e');
      errorMessage.value = 'An unexpected error occurred. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Login
  Future<bool> login(String email, String password) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final dio.Response response = await _apiService.login(email, password);

      if (response.statusCode == 200) {
        final resData = response.data;

        if (resData is Map<String, dynamic>) {
          final userJson = resData['user'];
          final token = resData['token'];

          if (userJson == null || token == null) {
            errorMessage.value =
                'Invalid server response: missing user or token';
            return false;
          }

          final user = User.fromJson(userJson as Map<String, dynamic>);
          final tokenString = token.toString();

          if (user.role != 'pharmacyOwner') {
            errorMessage.value =
                'Invalid account type. Please use pharmacy owner account.';
            return false;
          }

          await _authService.saveSession(user, token: tokenString);
          return true;
        }

        errorMessage.value = 'Invalid server response';
        return false;
      } else {
        _handleErrorResponse(response.data);
        return false;
      }
    } on dio.DioException catch (e) {
      _handleDioError(e, 'Login');
      return false;
    } catch (e) {
      errorMessage.value = 'An unexpected error occurred. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Handle error response from server
  void _handleErrorResponse(dynamic resData) {
    if (resData is Map) {
      if (resData['message'] != null) {
        errorMessage.value = resData['message'].toString();
      } else if (resData['errors'] != null) {
        final errors = resData['errors'];
        if (errors is List && errors.isNotEmpty) {
          errorMessage.value = errors
              .map((e) => e['msg'] ?? e.toString())
              .join(', ');
        } else {
          errorMessage.value = 'Invalid input. Please check your data.';
        }
      } else {
        errorMessage.value = 'Operation failed. Please try again.';
      }
    } else {
      errorMessage.value = 'Operation failed. Please try again.';
    }
  }

  // Handle Dio exceptions with user-friendly messages
  void _handleDioError(dio.DioException e, String operation) {
    print('$operation Dio error: ${e.type} - ${e.message}');

    switch (e.type) {
      case dio.DioExceptionType.connectionTimeout:
      case dio.DioExceptionType.sendTimeout:
      case dio.DioExceptionType.receiveTimeout:
        errorMessage.value =
            'Connection timeout. Please check your internet and try again.';
        break;
      case dio.DioExceptionType.connectionError:
        errorMessage.value =
            'Cannot connect to server. Please ensure the server is running.';
        break;
      case dio.DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 404) {
          errorMessage.value =
              'Service not available. Please ensure the server is running correctly.';
        } else if (statusCode == 400) {
          _handleErrorResponse(e.response?.data);
        } else if (statusCode == 401) {
          errorMessage.value =
              'Invalid credentials. Please check your email and password.';
        } else if (statusCode == 500) {
          errorMessage.value = 'Server error. Please try again later.';
        } else {
          errorMessage.value = '$operation failed. Please try again.';
        }
        break;
      case dio.DioExceptionType.cancel:
        errorMessage.value = 'Request was cancelled.';
        break;
      default:
        errorMessage.value = '$operation failed. Please check your connection.';
    }
  }
}
