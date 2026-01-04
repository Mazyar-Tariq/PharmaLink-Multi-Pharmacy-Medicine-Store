// Customer Bindings
import 'package:get/get.dart';
import '../../controllers/customer/auth_controller.dart';
import '../../controllers/customer/home_controller.dart';
import '../../controllers/customer/pharmacy_controller.dart';
import '../../controllers/customer/medicine_controller.dart';
import '../../controllers/customer/search_controller.dart';
import '../../controllers/customer/cart_controller.dart';
import '../../controllers/customer/order_controller.dart';
import '../../controllers/customer/message_controller.dart';
import '../../controllers/customer/profile_controller.dart';

class CustomerAuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CustomerAuthController());
  }
}

class CustomerHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CustomerHomeController());
  }
}

class PharmacyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PharmacyController());
  }
}

class MedicineBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => MedicineController());
  }
}

class SearchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PharmacySearchController());
  }
}

class CartBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CartController());
  }
}

class OrderBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => OrderController());
  }
}

class MessageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => MessageController());
  }
}

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ProfileController());
  }
}

