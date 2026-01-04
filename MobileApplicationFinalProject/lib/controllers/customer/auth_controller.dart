// Customer Auth Controller
import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';

class CustomerAuthController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final AuthService _authService = Get.find<AuthService>();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Login
  Future<bool> login(String email, String password) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _apiService.login(email, password);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> &&
            data['user'] != null &&
            data['token'] != null) {
          final user = User.fromJson(data['user'] as Map<String, dynamic>);
          final token = data['token'] as String;

          // Validate role - customer login only allows customer accounts
          if (user.role != 'customer') {
            errorMessage.value =
                'Invalid account type. Please use customer account.';
            return false;
          }

          await _authService.saveSession(user, token: token);
          return true;
        } else {
          errorMessage.value = 'Invalid server response';
          return false;
        }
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

  // Register Customer
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _apiService.registerCustomer({
        'name': name,
        'email': email,
        'password': password,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      });

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> &&
            data['user'] != null &&
            data['token'] != null) {
          final user = User.fromJson(data['user'] as Map<String, dynamic>);
          final token = data['token'] as String;
          await _authService.saveSession(user, token: token);
          return true;
        } else {
          errorMessage.value = 'Invalid server response';
          return false;
        }
      } else {
        _handleErrorResponse(response.data);
        return false;
      }
    } on dio.DioException catch (e) {
      _handleDioError(e, 'Registration');
      return false;
    } catch (e) {
      errorMessage.value = 'An unexpected error occurred. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _authService.logout();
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
              'Service not available. Please ensure the server is running.';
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
