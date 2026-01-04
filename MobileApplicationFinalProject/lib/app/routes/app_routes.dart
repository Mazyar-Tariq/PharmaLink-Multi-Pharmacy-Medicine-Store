// App Routes
class AppRoutes {
  // Common
  static const String splash = '/';
  static const String onboarding = '/onboarding';

  // Customer Auth
  static const String customerLogin = '/customer/login';
  static const String customerRegister = '/customer/register';

  // Customer Main
  static const String customerHome = '/customer/home';
  static const String pharmacyDetails = '/customer/pharmacy/:id';
  static const String medicineDetails = '/customer/medicine/:id';
  static const String search = '/customer/search';
  static const String cart = '/customer/cart';
  static const String checkout = '/customer/checkout';
  static const String orders = '/customer/orders';
  static const String orderDetails = '/customer/order/:id';
  static const String messages = '/customer/messages';
  static const String chat = '/customer/chat/:threadId';
  static const String profile = '/customer/profile';

  // Admin Auth
  static const String adminRegister = '/admin/register';
  static const String adminLogin = '/admin/login';

  // Admin Main
  static const String adminDashboard = '/admin/dashboard';
  static const String adminMedicines = '/admin/medicines';
  static const String adminMedicineForm = '/admin/medicine/form';
  static const String adminOrders = '/admin/orders';
  static const String adminOrderDetails = '/admin/order/:id';
  static const String adminMessages = '/admin/messages';
  static const String adminChat = '/admin/chat/:threadId';
  static const String adminProfile = '/admin/profile';
}

