// Customer Orders Page with Improved Design
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../app/routes/app_routes.dart';
import '../../../controllers/customer/order_controller.dart';
import '../../common_widgets/loading_widget.dart';
import '../../common_widgets/empty_state_widget.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  // Color scheme
  static const Color primaryTeal = Color(0xFF0D7377);
  static const Color secondaryEmerald = Color(0xFF14919B);
  static const Color accentCoral = Color(0xFFFF6B6B);
  static const Color deepPurple = Color(0xFF6C5CE7);
  static const Color warmAmber = Color(0xFFFFB347);
  static const Color successGreen = Color(0xFF00B894);

  @override
  Widget build(BuildContext context) {
    OrderController controller;
    try {
      controller = Get.find<OrderController>();
    } catch (e) {
      controller = Get.put(OrderController());
    }

    // Load orders when page opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadOrders();
    });

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F5F9),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: primaryTeal,
          title: const Text(
            'My Orders',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: () => controller.loadOrders(),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Active'),
              Tab(text: 'History'),
            ],
          ),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const LoadingWidget();
          }

          // Show error message if any
          if (controller.errorMessage.value.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: accentCoral),
                    const SizedBox(height: 16),
                    const Text(
                      'Failed to load orders',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      controller.errorMessage.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => controller.loadOrders(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryTeal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final pendingOrders = controller.orders
              .where((o) => o.status == 'Pending')
              .toList();
          final activeOrders = controller.orders
              .where(
                (o) => [
                  'Accepted',
                  'Preparing',
                  'OutForDelivery',
                ].contains(o.status),
              )
              .toList();
          final historyOrders = controller.orders
              .where((o) => ['Delivered', 'Cancelled'].contains(o.status))
              .toList();

          return TabBarView(
            children: [
              _OrdersList(
                orders: pendingOrders,
                type: 'pending',
                emptyTitle: 'No Pending Orders',
                emptyMessage: 'Your pending orders will appear here',
              ),
              _OrdersList(
                orders: activeOrders,
                type: 'active',
                emptyTitle: 'No Active Orders',
                emptyMessage: 'Orders being prepared will appear here',
              ),
              _OrdersList(
                orders: historyOrders,
                type: 'history',
                emptyTitle: 'No Order History',
                emptyMessage: 'Your completed orders will appear here',
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _OrdersList extends StatelessWidget {
  final List<dynamic> orders;
  final String type;
  final String emptyTitle;
  final String emptyMessage;

  const _OrdersList({
    required this.orders,
    required this.type,
    required this.emptyTitle,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.receipt_long_outlined,
        title: emptyTitle,
        message: emptyMessage,
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final controller = Get.find<OrderController>();
        await controller.loadOrders();
      },
      color: OrdersPage.primaryTeal,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return _OrderCard(order: order);
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final dynamic order;

  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () =>
              Get.toNamed(AppRoutes.orderDetails.replaceFirst(':id', order.id)),
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getStatusColor(order.status).withOpacity(0.08),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${order.id.substring(0, 8).toUpperCase()}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat(
                            'MMM d, y • h:mm a',
                          ).format(order.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    _StatusChip(status: order.status),
                  ],
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Pharmacy Info
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: OrdersPage.primaryTeal.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.local_pharmacy,
                            size: 20,
                            color: OrdersPage.primaryTeal,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.pharmacyName ?? 'Pharmacy',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${order.items.length} item${order.items.length != 1 ? 's' : ''}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '\$${order.totalPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: OrdersPage.primaryTeal,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    // Items Preview
                    if (order.items.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ...order.items
                                .take(2)
                                .map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${item.nameSnapshot} x${item.qty}',
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                        Text(
                                          '\$${(item.priceSnapshot * item.qty).toStringAsFixed(2)}',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            if (order.items.length > 2)
                              Text(
                                '+${order.items.length - 2} more items',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    // Status Message
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          _getStatusIcon(order.status),
                          size: 16,
                          color: _getStatusColor(order.status),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _getStatusMessage(order.status),
                          style: TextStyle(
                            fontSize: 13,
                            color: _getStatusColor(order.status),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return OrdersPage.warmAmber;
      case 'Accepted':
        return Colors.blue;
      case 'Preparing':
        return OrdersPage.deepPurple;
      case 'OutForDelivery':
        return Colors.indigo;
      case 'Delivered':
        return OrdersPage.successGreen;
      case 'Cancelled':
        return OrdersPage.accentCoral;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Pending':
        return Icons.schedule;
      case 'Accepted':
        return Icons.thumb_up;
      case 'Preparing':
        return Icons.restaurant;
      case 'OutForDelivery':
        return Icons.local_shipping;
      case 'Delivered':
        return Icons.check_circle;
      case 'Cancelled':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  String _getStatusMessage(String status) {
    switch (status) {
      case 'Pending':
        return 'Waiting for pharmacy to accept';
      case 'Accepted':
        return 'Order accepted by pharmacy';
      case 'Preparing':
        return 'Your order is being prepared';
      case 'OutForDelivery':
        return 'On the way to you!';
      case 'Delivered':
        return 'Order delivered successfully';
      case 'Cancelled':
        return 'Order was cancelled';
      default:
        return 'Unknown status';
    }
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;
    String label = status;

    switch (status) {
      case 'Pending':
        color = OrdersPage.warmAmber;
        icon = Icons.schedule;
        break;
      case 'Accepted':
        color = Colors.blue;
        icon = Icons.thumb_up;
        break;
      case 'Preparing':
        color = OrdersPage.deepPurple;
        icon = Icons.restaurant;
        break;
      case 'OutForDelivery':
        color = Colors.indigo;
        icon = Icons.local_shipping;
        label = 'Delivering';
        break;
      case 'Delivered':
        color = OrdersPage.successGreen;
        icon = Icons.check_circle;
        break;
      case 'Cancelled':
        color = OrdersPage.accentCoral;
        icon = Icons.cancel;
        break;
      default:
        color = Colors.grey;
        icon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
