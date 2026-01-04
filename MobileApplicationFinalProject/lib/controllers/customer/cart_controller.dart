// Cart Controller
import 'package:get/get.dart';
import '../../services/sqlite_service.dart';
import '../../services/api_service.dart';
import '../../models/cart_item_model.dart';
import '../../models/medicine_model.dart';
import '../../models/pharmacy_model.dart';

class CartController extends GetxController {
  final SqliteService _dbService = Get.find();
  final ApiService _apiService = Get.find();

  final RxList<CartItem> cartItems = <CartItem>[].obs;
  final RxString cartPharmacyId = ''.obs;
  final RxString cartPharmacyName = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  Future<void> loadCart() async {
    cartItems.value = await _dbService.getCartItems();
    final pharmacyId = await _dbService.getCartPharmacyId();
    cartPharmacyId.value = pharmacyId ?? '';
    if (cartItems.isNotEmpty) {
      cartPharmacyName.value = cartItems.first.pharmacyName;
    }
  }

  // Full method with all parameters
  Future<void> addToCart(
    Medicine medicine,
    Pharmacy pharmacy,
    int quantity,
  ) async {
    // Check if cart is empty or from same pharmacy
    if (cartItems.isNotEmpty && cartPharmacyId.value != pharmacy.id) {
      Get.snackbar(
        'Different Pharmacy',
        'Your cart contains items from another pharmacy. Please clear cart first.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final cartItem = CartItem(
      medicineId: medicine.id,
      medicineName: medicine.name,
      pharmacyId: pharmacy.id,
      pharmacyName: pharmacy.name,
      price: medicine.price,
      quantity: quantity,
      imageUrl: medicine.imageUrls.isNotEmpty ? medicine.imageUrls.first : null,
    );

    await _dbService.addToCart(cartItem);
    await loadCart();
  }

  // Simplified method - fetches pharmacy data automatically
  Future<bool> addToCartSimple(Medicine medicine, {int quantity = 1}) async {
    try {
      isLoading.value = true;

      // Check if cart has items from different pharmacy
      if (cartItems.isNotEmpty && cartPharmacyId.value != medicine.pharmacyId) {
        Get.snackbar(
          'Different Pharmacy',
          'Your cart contains items from another pharmacy. Clear cart first.',
          snackPosition: SnackPosition.BOTTOM,
        );
        isLoading.value = false;
        return false;
      }

      // Get pharmacy name if not already in cart
      String pharmacyName = cartPharmacyName.value;
      if (pharmacyName.isEmpty || cartPharmacyId.value != medicine.pharmacyId) {
        try {
          final response = await _apiService.getPharmacy(medicine.pharmacyId);
          if (response.statusCode == 200) {
            final pharmacy = response.data['pharmacy'] ?? response.data;
            pharmacyName = pharmacy['name']?.toString() ?? 'Unknown Pharmacy';
          }
        } catch (e) {
          pharmacyName = 'Unknown Pharmacy';
        }
      }

      final cartItem = CartItem(
        medicineId: medicine.id,
        medicineName: medicine.name,
        pharmacyId: medicine.pharmacyId,
        pharmacyName: pharmacyName,
        price: medicine.price,
        quantity: quantity,
        imageUrl: medicine.imageUrls.isNotEmpty
            ? medicine.imageUrls.first
            : null,
      );

      await _dbService.addToCart(cartItem);
      await loadCart();
      isLoading.value = false;
      return true;
    } catch (e) {
      print('Error adding to cart: $e');
      isLoading.value = false;
      return false;
    }
  }

  Future<void> updateQuantity(String medicineId, int quantity) async {
    await _dbService.updateCartItemQuantity(medicineId, quantity);
    await loadCart();
  }

  Future<void> removeFromCart(String medicineId) async {
    await _dbService.removeFromCart(medicineId);
    await loadCart();
  }

  Future<void> clearCart() async {
    await _dbService.clearCart();
    cartPharmacyId.value = '';
    cartPharmacyName.value = '';
    await loadCart();
  }

  double get totalPrice {
    return cartItems.fold(0.0, (sum, item) => sum + item.total);
  }

  int get totalItems {
    return cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  bool get isEmpty => cartItems.isEmpty;
}
