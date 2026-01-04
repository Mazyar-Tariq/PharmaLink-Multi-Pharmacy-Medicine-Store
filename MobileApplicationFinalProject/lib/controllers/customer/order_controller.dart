// Order Controller
import 'package:get/get.dart';
import '../../services/api_service.dart';
import '../../services/location_service.dart';
import '../../services/sqlite_service.dart';
import '../../models/order_model.dart';
import '../../models/cart_item_model.dart';

class OrderController extends GetxController {
  final ApiService _apiService = Get.find();
  final LocationService _locationService = Get.find();
  final SqliteService _dbService = Get.find();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxList<Order> orders = <Order>[].obs;
  final Rx<Order?> currentOrder = Rx<Order?>(null);

  // Checkout data
  final RxString deliveryAddress = ''.obs;
  final RxDouble deliveryLat = 0.0.obs;
  final RxDouble deliveryLng = 0.0.obs;
  final RxString notes = ''.obs;

  @override
  void onInit() {
    super.onInit();
    print('OrderController: onInit called, loading orders...');
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      print('OrderController: Loading orders...');
      final response = await _apiService.getMyOrders();
      print('OrderController: Response status: ${response.statusCode}');
      print('OrderController: Response data: ${response.data}');

      if (response.statusCode == 200) {
        List<dynamic> data;
        if (response.data is Map && response.data['orders'] != null) {
          data = response.data['orders'] as List<dynamic>;
        } else if (response.data is List) {
          data = response.data as List<dynamic>;
        } else {
          print(
            'OrderController: Unexpected data format: ${response.data.runtimeType}',
          );
          data = [];
        }

        print('OrderController: Parsing ${data.length} orders');
        orders.value = data.map((json) {
          try {
            return Order.fromJson(json as Map<String, dynamic>);
          } catch (e) {
            print('OrderController: Error parsing order: $e, data: $json');
            rethrow;
          }
        }).toList();
        print('OrderController: Successfully loaded ${orders.length} orders');
      } else {
        print('OrderController: Failed with status ${response.statusCode}');
        errorMessage.value = 'Failed to load orders: ${response.statusCode}';
      }
      isLoading.value = false;
    } catch (e, stackTrace) {
      print('OrderController: Error loading orders: $e');
      print('OrderController: Stack trace: $stackTrace');
      errorMessage.value = 'Error: $e';
      isLoading.value = false;
    }
  }

  Future<void> loadOrderDetails(String orderId) async {
    try {
      isLoading.value = true;
      final order = orders.firstWhereOrNull((o) => o.id == orderId);
      if (order != null) {
        currentOrder.value = order;
      }
      isLoading.value = false;
    } catch (e) {
      print('Error loading order details: $e');
      isLoading.value = false;
    }
  }

  Future<void> initializeCheckout() async {
    // Get current location
    final position = await _locationService.getCurrentPosition();
    if (position != null) {
      deliveryLat.value = position.latitude;
      deliveryLng.value = position.longitude;
      deliveryAddress.value = _locationService.currentAddress.value;
    }
  }

  Future<bool> placeOrder({
    required String pharmacyId,
    required List<CartItem> items,
    required String addressText,
    required double lat,
    required double lng,
    String? notes,
  }) async {
    try {
      isLoading.value = true;

      final orderData = {
        'pharmacyId': pharmacyId,
        'items': items
            .map(
              (item) => {
                'medicineId': item.medicineId,
                'nameSnapshot': item.medicineName,
                'priceSnapshot': item.price,
                'qty': item.quantity,
              },
            )
            .toList(),
        'deliveryAddressText': addressText,
        'deliveryLat': lat,
        'deliveryLng': lng,
        'notes': notes,
      };

      final response = await _apiService.createOrder(orderData);
      if (response.statusCode == 201 || response.statusCode == 200) {
        // Clear cart
        await _dbService.clearCart();
        // Reload orders
        await loadOrders();
        isLoading.value = false;
        return true;
      } else {
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      print('Error placing order: $e');
      isLoading.value = false;
      return false;
    }
  }
}
