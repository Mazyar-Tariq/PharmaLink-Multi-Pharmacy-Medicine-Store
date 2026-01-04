// Admin Bindings
import 'package:get/get.dart';
import '../../controllers/admin/admin_auth_controller.dart';
import '../../controllers/admin/dashboard_controller.dart';
import '../../controllers/admin/medicine_management_controller.dart';
import '../../controllers/admin/order_management_controller.dart';
import '../../controllers/admin/admin_message_controller.dart';
import '../../controllers/admin/pharmacy_profile_controller.dart';

class AdminAuthBinding extends Bindings {
  @override
  void dependencies() {
    // Use put instead of lazyPut to ensure controller is available immediately
    Get.put(AdminAuthController(), permanent: false);
  }
}

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => DashboardController());
  }
}

class MedicineManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => MedicineManagementController());
  }
}

class OrderManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => OrderManagementController());
  }
}

class AdminMessageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AdminMessageController());
  }
}

class PharmacyProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PharmacyProfileController());
  }
}

