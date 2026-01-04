// Admin Order Details Page
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/admin/order_management_controller.dart';
import '../../common_widgets/loading_widget.dart';

class AdminOrderDetailsPage extends StatefulWidget {
  const AdminOrderDetailsPage({super.key});

  @override
  State<AdminOrderDetailsPage> createState() => _AdminOrderDetailsPageState();
}

class _AdminOrderDetailsPageState extends State<AdminOrderDetailsPage> {
  late OrderManagementController controller;
  String orderId = '';

  @override
  void initState() {
    super.initState();
    try {
      controller = Get.find<OrderManagementController>();
    } catch (e) {
      controller = Get.put(OrderManagementController());
    }
    orderId = Get.parameters['id'] ?? '';

    // Defer loading to after build to avoid setState during build
    if (orderId.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final order = controller.orders.firstWhereOrNull(
          (o) => o.id == orderId,
        );
        if (order != null) {
          controller.selectOrder(order);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: Obx(() {
        final order = controller.selectedOrder.value;
        if (order == null) {
          return const LoadingWidget();
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Card
              Card(
                color: _getStatusColor(order.status),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Status: ${order.status}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Status Actions
              if (order.status == 'Pending')
                ElevatedButton(
                  onPressed: () async {
                    final confirm = await Get.dialog<bool>(
                      AlertDialog(
                        title: const Text('Accept Order'),
                        content: const Text('Accept this order?'),
                        actions: [
                          TextButton(
                            onPressed: () => Get.back(result: false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Get.back(result: true),
                            child: const Text('Accept'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await controller.updateOrderStatus(order.id, 'Accepted');
                    }
                  },
                  child: const Text('Accept Order'),
                ),
              if (order.status == 'Accepted')
                ElevatedButton(
                  onPressed: () async {
                    await controller.updateOrderStatus(order.id, 'Preparing');
                  },
                  child: const Text('Start Preparing'),
                ),
              if (order.status == 'Preparing')
                ElevatedButton(
                  onPressed: () async {
                    await controller.updateOrderStatus(
                      order.id,
                      'OutForDelivery',
                    );
                  },
                  child: const Text('Mark Out for Delivery'),
                ),
              if (order.status == 'OutForDelivery')
                ElevatedButton(
                  onPressed: () async {
                    await controller.updateOrderStatus(order.id, 'Delivered');
                  },
                  child: const Text('Mark as Delivered'),
                ),
              const SizedBox(height: 16),
              // Order Items
              Text(
                'Items',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...order.items.map(
                (item) => Card(
                  child: ListTile(
                    title: Text(item.nameSnapshot),
                    subtitle: Text('Qty: ${item.qty}'),
                    trailing: Text(
                      '\$${(item.priceSnapshot * item.qty).toStringAsFixed(2)}',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Delivery Info
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Delivery Address',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(order.deliveryAddressText),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Total
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '\$${order.totalPrice.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.blue;
      case 'preparing':
        return Colors.purple;
      case 'outfordelivery':
        return Colors.indigo;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
