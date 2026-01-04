// Order Management Controller
import 'package:get/get.dart';
import '../../services/api_service.dart';
import '../../models/order_model.dart';

class OrderManagementController extends GetxController {
  final ApiService _apiService = Get.find();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxList<Order> orders = <Order>[].obs;
  final Rx<Order?> selectedOrder = Rx<Order?>(null);
  final RxString filterStatus = 'all'.obs; // all, Pending, Accepted, etc.

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  final RxList<Order> allOrdersUnfiltered = <Order>[].obs;

  Future<void> loadOrders() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      print('OrderManagementController: Loading pharmacy orders...');
      final response = await _apiService.getPharmacyOrders();
      print(
        'OrderManagementController: Response status: ${response.statusCode}',
      );
      print('OrderManagementController: Response data: ${response.data}');

      if (response.statusCode == 200) {
        List<dynamic> data;
        if (response.data is Map && response.data['orders'] != null) {
          data = response.data['orders'] as List<dynamic>;
        } else if (response.data is List) {
          data = response.data as List<dynamic>;
        } else {
          print(
            'OrderManagementController: Unexpected data format: ${response.data.runtimeType}',
          );
          data = [];
        }

        print('OrderManagementController: Parsing ${data.length} orders');
        var parsedOrders = data.map((json) {
          try {
            return Order.fromJson(json as Map<String, dynamic>);
          } catch (e) {
            print(
              'OrderManagementController: Error parsing order: $e, data: $json',
            );
            rethrow;
          }
        }).toList();

        // Store all orders before filtering
        allOrdersUnfiltered.value = parsedOrders;

        // Apply filter
        if (filterStatus.value != 'all') {
          parsedOrders = parsedOrders
              .where((o) => o.status == filterStatus.value)
              .toList();
        }

        orders.value = parsedOrders;
        print(
          'OrderManagementController: Successfully loaded ${orders.length} orders (${allOrdersUnfiltered.length} total)',
        );
      } else {
        print(
          'OrderManagementController: Failed with status ${response.statusCode}',
        );
        errorMessage.value = 'Failed to load orders: ${response.statusCode}';
      }
      isLoading.value = false;
    } catch (e, stackTrace) {
      print('OrderManagementController: Error loading orders: $e');
      print('OrderManagementController: Stack trace: $stackTrace');
      errorMessage.value = 'Error: $e';
      isLoading.value = false;
    }
  }

  void setFilterStatus(String status) {
    filterStatus.value = status;
    loadOrders();
  }

  Future<bool> updateOrderStatus(String orderId, String newStatus) async {
    try {
      isLoading.value = true;
      final response = await _apiService.updateOrderStatus(orderId, newStatus);
      if (response.statusCode == 200) {
        await loadOrders();
        isLoading.value = false;
        return true;
      }
      isLoading.value = false;
      return false;
    } catch (e) {
      print('Error updating order status: $e');
      isLoading.value = false;
      return false;
    }
  }

  void selectOrder(Order order) {
    selectedOrder.value = order;
  }
}
