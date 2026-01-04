// Checkout Page
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../controllers/customer/order_controller.dart';
import '../../../controllers/customer/cart_controller.dart';
import '../../common_widgets/loading_widget.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    OrderController orderController;
    CartController cartController;
    try {
      orderController = Get.find<OrderController>();
    } catch (e) {
      orderController = Get.put(OrderController());
    }
    try {
      cartController = Get.find<CartController>();
    } catch (e) {
      cartController = Get.put(CartController());
    }
    final addressController = TextEditingController();
    final notesController = TextEditingController();

    orderController.initializeCheckout();

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Obx(() {
        if (cartController.isEmpty) {
          return const Center(child: Text('Cart is empty'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order Summary',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),
                      ...cartController.cartItems.map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${item.medicineName} x ${item.quantity}'),
                                Text('\$${item.total.toStringAsFixed(2)}'),
                              ],
                            ),
                          )),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            '\$${cartController.totalPrice.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Delivery Address
              Text(
                'Delivery Address',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: addressController
                  ..text = orderController.deliveryAddress.value,
                decoration: const InputDecoration(
                  hintText: 'Enter delivery address',
                  prefixIcon: Icon(Icons.location_on),
                ),
                maxLines: 3,
                onChanged: (value) {
                  orderController.deliveryAddress.value = value;
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  // Get GPS location
                  // Address will be auto-filled
                },
                icon: const Icon(Icons.my_location),
                label: const Text('Use Current Location'),
              ),
              const SizedBox(height: 24),
              // Notes
              Text(
                'Notes (Optional)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  hintText: 'Add any special instructions...',
                ),
                maxLines: 3,
                onChanged: (value) {
                  orderController.notes.value = value;
                },
              ),
              const SizedBox(height: 32),
              // Place Order Button
              Obx(() => orderController.isLoading.value
                  ? const LoadingWidget()
                  : ElevatedButton(
                      onPressed: () async {
                        if (addressController.text.isEmpty) {
                          Get.snackbar(
                            'Error',
                            'Please enter delivery address',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                          return;
                        }

                        final success = await orderController.placeOrder(
                          pharmacyId: cartController.cartPharmacyId.value ?? '',
                          items: cartController.cartItems,
                          addressText: addressController.text,
                          lat: orderController.deliveryLat.value,
                          lng: orderController.deliveryLng.value,
                          notes: notesController.text.isEmpty
                              ? null
                              : notesController.text,
                        );

                        if (success) {
                          Get.offAllNamed(AppRoutes.orders);
                          Get.snackbar(
                            'Success',
                            'Order placed successfully',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        } else {
                          Get.snackbar(
                            'Error',
                            'Failed to place order',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: const Text('Place Order'),
                    )),
            ],
          ),
        );
      }),
    );
  }
}

