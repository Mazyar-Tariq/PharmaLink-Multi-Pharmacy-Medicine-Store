// App Pages - GetX route configuration
import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../bindings/initial_binding.dart';
import '../bindings/customer_bindings.dart';
import '../bindings/admin_bindings.dart';
import '../middlewares/auth_middleware.dart';

// Common pages
import '../../views/common/splash_page.dart';
import '../../views/common/onboarding_page.dart';

// Customer Auth pages
import '../../views/customer/auth/login_page.dart';
import '../../views/customer/auth/register_page.dart';

// Customer Main pages
import '../../views/customer/home_page.dart';
import '../../views/customer/pharmacy_details_page.dart';
import '../../views/customer/medicine_details_page.dart';
import '../../views/customer/search_page.dart';
import '../../views/customer/cart_page.dart';
import '../../views/customer/checkout_page.dart';
import '../../views/customer/orders_page.dart';
import '../../views/customer/order_details_page.dart';
import '../../views/customer/messages_page.dart';
import '../../views/customer/chat_page.dart';
import '../../views/customer/profile_page.dart';

// Admin Auth pages
import '../../views/admin/auth/register_page.dart';
import '../../views/admin/auth/login_page.dart';

// Admin Main pages
import '../../views/admin/dashboard_page.dart';
import '../../views/admin/medicines_page.dart';
import '../../views/admin/medicine_form_page.dart';
import '../../views/admin/orders_page.dart';
import '../../views/admin/order_details_page.dart';
import '../../views/admin/messages_page.dart';
import '../../views/admin/chat_page.dart';
import '../../views/admin/profile_page.dart';

class AppPages {
  static final List<GetPage> routes = [
    // Initial
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashPage(),
      binding: InitialBinding(),
    ),
    GetPage(name: AppRoutes.onboarding, page: () => const OnboardingPage()),

    // Customer Auth
    GetPage(
      name: AppRoutes.customerLogin,
      page: () => const CustomerLoginPage(),
      binding: CustomerAuthBinding(),
    ),
    GetPage(
      name: AppRoutes.customerRegister,
      page: () => const CustomerRegisterPage(),
      binding: CustomerAuthBinding(),
    ),

    // Customer Main (Protected by CustomerMiddleware)
    GetPage(
      name: AppRoutes.customerHome,
      page: () => const CustomerHomePage(),
      binding: CustomerHomeBinding(),
      middlewares: [CustomerMiddleware()],
    ),
    GetPage(
      name: AppRoutes.pharmacyDetails,
      page: () => const PharmacyDetailsPage(),
      binding: PharmacyBinding(),
    ),
    GetPage(
      name: AppRoutes.medicineDetails,
      page: () => const MedicineDetailsPage(),
      binding: MedicineBinding(),
    ),
    GetPage(
      name: AppRoutes.search,
      page: () => const SearchPage(),
      binding: SearchBinding(),
    ),
    GetPage(
      name: AppRoutes.cart,
      page: () => const CartPage(),
      binding: CartBinding(),
    ),
    GetPage(
      name: AppRoutes.checkout,
      page: () => const CheckoutPage(),
      binding: CartBinding(),
    ),
    GetPage(
      name: AppRoutes.orders,
      page: () => const OrdersPage(),
      binding: OrderBinding(),
    ),
    GetPage(
      name: AppRoutes.orderDetails,
      page: () => const OrderDetailsPage(),
      binding: OrderBinding(),
    ),
    GetPage(
      name: AppRoutes.messages,
      page: () => const MessagesPage(),
      binding: MessageBinding(),
    ),
    GetPage(
      name: AppRoutes.chat,
      page: () => const ChatPage(),
      binding: MessageBinding(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfilePage(),
      binding: ProfileBinding(),
    ),

    // Admin Auth
    GetPage(
      name: AppRoutes.adminRegister,
      page: () => const AdminRegisterPage(),
      binding: AdminAuthBinding(),
    ),
    GetPage(
      name: AppRoutes.adminLogin,
      page: () => const AdminLoginPage(),
      binding: AdminAuthBinding(),
    ),

    // Admin Main (Protected by AdminMiddleware)
    GetPage(
      name: AppRoutes.adminDashboard,
      page: () => const AdminDashboardPage(),
      binding: DashboardBinding(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: AppRoutes.adminMedicines,
      page: () => const AdminMedicinesPage(),
      binding: MedicineManagementBinding(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: AppRoutes.adminMedicineForm,
      page: () => const AdminMedicineFormPage(),
      binding: MedicineManagementBinding(),
    ),
    GetPage(
      name: AppRoutes.adminOrders,
      page: () => const AdminOrdersPage(),
      binding: OrderManagementBinding(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: AppRoutes.adminOrderDetails,
      page: () => const AdminOrderDetailsPage(),
      binding: OrderManagementBinding(),
    ),
    GetPage(
      name: AppRoutes.adminMessages,
      page: () => const AdminMessagesPage(),
      binding: AdminMessageBinding(),
    ),
    GetPage(
      name: AppRoutes.adminChat,
      page: () => const AdminChatPage(),
      binding: AdminMessageBinding(),
    ),
    GetPage(
      name: AppRoutes.adminProfile,
      page: () => const AdminProfilePage(),
      binding: PharmacyProfileBinding(),
    ),
  ];
}
