// Auth Service - handles authentication and token management
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'sqlite_service.dart';

class AuthService extends GetxService {
  final Rx<User?> currentUser = Rx<User?>(null);
  final RxBool isLoggedIn = false.obs;
  final RxString userRole = 'customer'.obs;

  late SharedPreferences _prefs;
  late SqliteService _dbService;

  @override
  Future<void> onInit() async {
    super.onInit();
    _prefs = await SharedPreferences.getInstance();
    _dbService = Get.find<SqliteService>();
    await loadSession();
  }

  // Load session from local storage
  Future<void> loadSession() async {
    final token = _prefs.getString('auth_token');
    final role = _prefs.getString('user_role');
    final userId = _prefs.getString('user_id');
    final userName = _prefs.getString('user_name');
    final userEmail = _prefs.getString('user_email');

    if (token != null && userId != null) {
      currentUser.value = User(
        id: userId,
        name: userName ?? '',
        email: userEmail ?? '',
        role: role ?? 'customer',
        token: token,
      );
      userRole.value = role ?? 'customer';
      isLoggedIn.value = true;
    }
  }

  // Save session to local storage
  Future<void> saveSession(User user, {required String token}) async {
    await _prefs.setString('auth_token', token);
    await _prefs.setString('user_id', user.id);
    await _prefs.setString('user_name', user.name);
    await _prefs.setString('user_email', user.email);
    await _prefs.setString('user_role', user.role);

    // Also save to SQLite
    await _dbService.saveSessionToken(token);
    await _dbService.saveUserRole(user.role);

    // Store user with token for current session
    currentUser.value = user.copyWith(token: token);
    userRole.value = user.role;
    isLoggedIn.value = true;
  }

  // Get current token
  String? getToken() {
    return currentUser.value?.token ?? _prefs.getString('auth_token');
  }

  // Get current user
  User? getUser() {
    return currentUser.value;
  }

  // Check if user is logged in
  bool get isAuthenticated => isLoggedIn.value;

  // Check if user is pharmacy owner
  bool get isPharmacyOwner => userRole.value == 'pharmacyOwner';

  // Check if user is customer
  bool get isCustomer => userRole.value == 'customer';

  // Logout
  Future<void> logout() async {
    await _prefs.remove('auth_token');
    await _prefs.remove('user_id');
    await _prefs.remove('user_name');
    await _prefs.remove('user_email');
    await _prefs.remove('user_role');

    await _dbService.clearSession();

    currentUser.value = null;
    userRole.value = 'customer';
    isLoggedIn.value = false;
  }
}

