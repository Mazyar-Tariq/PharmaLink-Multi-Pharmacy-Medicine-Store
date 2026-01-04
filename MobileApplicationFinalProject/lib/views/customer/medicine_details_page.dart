// Medicine Details Page
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/customer/medicine_controller.dart';
import '../../../controllers/customer/cart_controller.dart';
import '../../../models/pharmacy_model.dart';
import '../../common_widgets/loading_widget.dart';

class MedicineDetailsPage extends StatelessWidget {
  const MedicineDetailsPage({super.key});

  String _getImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.startsWith('/uploads/')) {
      return 'http://10.0.2.2:3000$url';
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    final medicineId = Get.parameters['id'] ?? '';
    MedicineController medicineController;
    CartController cartController;
    try {
      medicineController = Get.find<MedicineController>();
    } catch (e) {
      medicineController = Get.put(MedicineController());
    }
    try {
      cartController = Get.find<CartController>();
    } catch (e) {
      cartController = Get.put(CartController());
    }

    if (medicineId.isNotEmpty) {
      medicineController.loadMedicine(medicineId);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Medicine Details')),
      body: Obx(() {
        if (medicineController.isLoading.value ||
            medicineController.medicine.value == null) {
          return const LoadingWidget();
        }

        final medicine = medicineController.medicine.value!;
        final pharmacy = medicineController.pharmacy.value;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Images
              if (medicine.imageUrls.isNotEmpty)
                SizedBox(
                  height: 300,
                  child: PageView.builder(
                    itemCount: medicine.imageUrls.length,
                    itemBuilder: (context, index) {
                      return Image.network(
                        _getImageUrl(medicine.imageUrls[index]),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.broken_image, size: 50),
                          );
                        },
                      );
                    },
                  ),
                )
              else
                Container(
                  height: 300,
                  color: Colors.grey[300],
                  child: const Icon(Icons.medication, size: 100),
                ),
              // Details
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicine.name,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${medicine.price.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    if (medicine.description != null) ...[
                      Text(
                        'Description',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(medicine.description!),
                      const SizedBox(height: 16),
                    ],
                    if (medicine.dosage != null) ...[
                      Text(
                        'Dosage',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(medicine.dosage!),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      'Stock: ${medicine.stockQty}',
                      style: TextStyle(
                        color: medicine.isInStock ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (pharmacy != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        'From: ${pharmacy.name}',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      }),
      bottomNavigationBar: Obx(() {
        final medicine = medicineController.medicine.value;
        final pharmacy = medicineController.pharmacy.value;
        if (medicine == null || pharmacy == null) return const SizedBox();

        return Container(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: medicine.isInStock
                ? () async {
                    await cartController.addToCart(medicine, pharmacy, 1);
                    Get.snackbar(
                      'Success',
                      'Added to cart',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  }
                : null,
            icon: const Icon(Icons.shopping_cart),
            label: Text(medicine.isInStock ? 'Add to Cart' : 'Out of Stock'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
        );
      }),
    );
  }
}
