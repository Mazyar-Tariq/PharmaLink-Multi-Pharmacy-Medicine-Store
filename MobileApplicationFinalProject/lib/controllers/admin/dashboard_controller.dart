// Admin Dashboard Controller
import 'package:get/get.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/order_model.dart';

class DashboardController extends GetxController {
  final ApiService _apiService = Get.find();
  final AuthService _authService = Get.find();

  final RxBool isLoading = false.obs;
  final RxInt todayOrders = 0.obs;
  final RxInt totalOrders = 0.obs;
  final RxInt pendingOrders = 0.obs;
  final RxDouble totalRevenue = 0.0.obs;
  final RxInt totalCustomers = 0.obs;
  final RxDouble averageRating = 0.0.obs;
  final RxList<Map<String, dynamic>> salesChart = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> bestSellingMedicines =
      <Map<String, dynamic>>[].obs;
  final RxList<Order> recentOrders = <Order>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadAnalytics();
    loadRecentOrders();
  }

  Future<void> loadAnalytics() async {
    try {
      isLoading.value = true;
      print('DashboardController: Loading analytics...');
      final response = await _apiService.getPharmacyAnalytics();
      print('DashboardController: Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;
        todayOrders.value = data['todayOrders'] ?? 0;
        totalOrders.value = data['totalOrders'] ?? 0;
        totalRevenue.value = (data['totalRevenue'] ?? 0.0).toDouble();
        totalCustomers.value = data['totalCustomers'] ?? 0;
        averageRating.value = (data['averageRating'] ?? 0.0).toDouble();
        salesChart.value = List<Map<String, dynamic>>.from(
          data['salesChart'] ?? [],
        );
        bestSellingMedicines.value = List<Map<String, dynamic>>.from(
          data['bestSellingMedicines'] ?? [],
        );
        print('DashboardController: Analytics loaded successfully');
      }
      isLoading.value = false;
    } catch (e) {
      print('DashboardController: Error loading analytics: $e');
      isLoading.value = false;
    }
  }

  Future<void> loadRecentOrders() async {
    try {
      print('DashboardController: Loading recent orders...');
      final response = await _apiService.getPharmacyOrders();

      if (response.statusCode == 200) {
        List<dynamic> data;
        if (response.data is Map && response.data['orders'] != null) {
          data = response.data['orders'] as List<dynamic>;
        } else if (response.data is List) {
          data = response.data as List<dynamic>;
        } else {
          data = [];
        }

        final allOrders = data
            .map((json) => Order.fromJson(json as Map<String, dynamic>))
            .toList();

        // Sort by date descending and take first 5
        allOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        recentOrders.value = allOrders.take(5).toList();

        // Count pending orders
        pendingOrders.value = allOrders
            .where((o) => o.status == 'Pending')
            .length;

        print(
          'DashboardController: Loaded ${recentOrders.length} recent orders, ${pendingOrders.value} pending',
        );
      }
    } catch (e) {
      print('DashboardController: Error loading recent orders: $e');
    }
  }

  Future<void> refresh() async {
    await loadAnalytics();
    await loadRecentOrders();
  }
}
