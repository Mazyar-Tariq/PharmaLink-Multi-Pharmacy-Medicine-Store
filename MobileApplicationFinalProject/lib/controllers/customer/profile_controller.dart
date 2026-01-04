// Profile Controller
import 'package:get/get.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';

class ProfileController extends GetxController {
  final AuthService _authService = Get.find();

  User? get currentUser => _authService.getUser();

  Future<void> logout() async {
    await _authService.logout();
    Get.offAllNamed('/onboarding');
  }

  void updateProfile() {
    // Profile update logic
  }
}

