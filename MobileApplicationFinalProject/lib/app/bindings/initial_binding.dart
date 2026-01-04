// Initial Binding - initializes all services
import 'package:get/get.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../services/sqlite_service.dart';
import '../../services/location_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Initialize services
    Get.put(SqliteService(), permanent: true);
    Get.put(ApiService(), permanent: true);
    Get.put(AuthService(), permanent: true);
    Get.put(LocationService(), permanent: true);
  }
}

