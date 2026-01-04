// Admin Orders Page with Tabbed Interface
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../controllers/admin/order_management_controller.dart';
import '../../common_widgets/loading_widget.dart';
import '../../common_widgets/empty_state_widget.dart';
import '../../app/routes/app_routes.dart';
import '../../models/order_model.dart';

class AdminOrdersPage extends StatelessWidget {
  const AdminOrdersPage({super.key});

  // Color scheme
  static const Color primaryTeal = Color(0xFF0D7377);
  static const Color secondaryEmerald = Color(0xFF14919B);
  static const Color accentCoral = Color(0xFFFF6B6B);
  static const Color deepPurple = Color(0xFF6C5CE7);
  static const Color warmAmber = Color(0xFFFFB347);
  static const Color successGreen = Color(0xFF00B894);

  @override
  Widget build(BuildContext context) {
    OrderManagementController controller;
    try {
      controller = Get.find<OrderManagementController>();
    } catch (e) {
      controller = Get.put(OrderManagementController());
    }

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
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          title: const Text(
            'Manage Orders',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: () => controller.loadOrders(),
            ),
          ],
          bottom: TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            tabs: [
              Tab(
                child: Obx(() {
                  final pendingCount = controller.allOrdersUnfiltered
                      .where((o) => o.status == 'Pending')
                      .length;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Pending'),
                      if (pendingCount > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accentCoral,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$pendingCount',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                }),
              ),
              const Tab(text: 'Active'),
              const Tab(text: 'History'),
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

          final pendingOrders = controller.allOrdersUnfiltered
              .where((o) => o.status == 'Pending')
              .toList();
          final activeOrders = controller.allOrdersUnfiltered
              .where(
                (o) => [
                  'Accepted',
                  'Preparing',
                  'OutForDelivery',
                ].contains(o.status),
              )
              .toList();
          final historyOrders = controller.allOrdersUnfiltered
              .where((o) => ['Delivered', 'Cancelled'].contains(o.status))
              .toList();

          return TabBarView(
            children: [
              _OrdersList(
                orders: pendingOrders,
                controller: controller,
                type: 'pending',
                emptyTitle: 'No Pending Orders',
                emptyMessage: 'New orders will appear here',
              ),
              _OrdersList(
                orders: activeOrders,
                controller: controller,
                type: 'active',
                emptyTitle: 'No Active Orders',
                emptyMessage: 'Accepted orders in progress will appear here',
              ),
              _OrdersList(
                orders: historyOrders,
                controller: controller,
                type: 'history',
                emptyTitle: 'No Order History',
                emptyMessage: 'Completed and cancelled orders will appear here',
              ),
            ],
          );
        }),
        bottomNavigationBar: _AdminBottomNavBar(currentIndex: 1),
      ),
    );
  }
}

class _OrdersList extends StatelessWidget {
  final List<Order> orders;
  final OrderManagementController controller;
  final String type;
  final String emptyTitle;
  final String emptyMessage;

  const _OrdersList({
    required this.orders,
    required this.controller,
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
      onRefresh: () async => controller.loadOrders(),
      color: AdminOrdersPage.primaryTeal,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return _OrderCard(order: order, controller: controller, type: type);
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final OrderManagementController controller;
  final String type;

  const _OrderCard({
    required this.order,
    required this.controller,
    required this.type,
  });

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
                      DateFormat('MMM d, y • h:mm a').format(order.createdAt),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                _StatusChip(status: order.status),
              ],
            ),
          ),
          // Customer & Items Info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.person_outline,
                        size: 20,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.customerName ?? 'Customer',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            order.customerEmail ?? '',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '\$${order.totalPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AdminOrdersPage.primaryTeal,
                            fontSize: 18,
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
                  ],
                ),
                // Order Items Preview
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
                        Text(
                          'Items:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...order.items
                            .take(3)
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
                        if (order.items.length > 3)
                          Text(
                            '+${order.items.length - 3} more items',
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
                // Delivery Address
                if (order.deliveryAddressText.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Colors.grey[500],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          order.deliveryAddressText,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // Action Buttons
          if (type != 'history') ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: _buildActionButtons(context),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    switch (order.status) {
      case 'Pending':
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showRejectDialog(context),
                icon: const Icon(Icons.close, size: 18),
                label: const Text('Reject'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AdminOrdersPage.accentCoral,
                  side: BorderSide(color: AdminOrdersPage.accentCoral),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () =>
                    controller.updateOrderStatus(order.id, 'Accepted'),
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Accept'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminOrdersPage.successGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        );
      case 'Accepted':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () =>
                controller.updateOrderStatus(order.id, 'Preparing'),
            icon: const Icon(Icons.restaurant, size: 18),
            label: const Text('Start Preparing'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminOrdersPage.deepPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        );
      case 'Preparing':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () =>
                controller.updateOrderStatus(order.id, 'OutForDelivery'),
            icon: const Icon(Icons.local_shipping, size: 18),
            label: const Text('Send for Delivery'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        );
      case 'OutForDelivery':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () =>
                controller.updateOrderStatus(order.id, 'Delivered'),
            icon: const Icon(Icons.check_circle, size: 18),
            label: const Text('Mark as Delivered'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminOrdersPage.successGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  void _showRejectDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: AdminOrdersPage.accentCoral,
            ),
            const SizedBox(width: 8),
            const Text('Reject Order'),
          ],
        ),
        content: const Text(
          'Are you sure you want to reject this order? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              controller.updateOrderStatus(order.id, 'Cancelled');
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminOrdersPage.accentCoral,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return AdminOrdersPage.warmAmber;
      case 'Accepted':
        return Colors.blue;
      case 'Preparing':
        return AdminOrdersPage.deepPurple;
      case 'OutForDelivery':
        return Colors.indigo;
      case 'Delivered':
        return AdminOrdersPage.successGreen;
      case 'Cancelled':
        return AdminOrdersPage.accentCoral;
      default:
        return Colors.grey;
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
        color = AdminOrdersPage.warmAmber;
        icon = Icons.schedule;
        break;
      case 'Accepted':
        color = Colors.blue;
        icon = Icons.thumb_up;
        break;
      case 'Preparing':
        color = AdminOrdersPage.deepPurple;
        icon = Icons.restaurant;
        break;
      case 'OutForDelivery':
        color = Colors.indigo;
        icon = Icons.local_shipping;
        label = 'Delivering';
        break;
      case 'Delivered':
        color = AdminOrdersPage.successGreen;
        icon = Icons.check_circle;
        break;
      case 'Cancelled':
        color = AdminOrdersPage.accentCoral;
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

class _AdminBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const _AdminBottomNavBar({required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavBarItem(
                icon: Icons.dashboard_rounded,
                label: 'Dashboard',
                isSelected: currentIndex == 0,
                onTap: () => Get.offAllNamed(AppRoutes.adminDashboard),
              ),
              _NavBarItem(
                icon: Icons.receipt_rounded,
                label: 'Orders',
                isSelected: currentIndex == 1,
                onTap: () {
                  if (currentIndex != 1) Get.offAllNamed(AppRoutes.adminOrders);
                },
              ),
              _NavBarItem(
                icon: Icons.medication_rounded,
                label: 'Medicines',
                isSelected: currentIndex == 2,
                onTap: () => Get.toNamed(AppRoutes.adminMedicines),
              ),
              _NavBarItem(
                icon: Icons.chat_bubble_rounded,
                label: 'Messages',
                isSelected: currentIndex == 3,
                onTap: () => Get.toNamed(AppRoutes.adminMessages),
              ),
              _NavBarItem(
                icon: Icons.person_rounded,
                label: 'Profile',
                isSelected: currentIndex == 4,
                onTap: () => Get.toNamed(AppRoutes.adminProfile),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 16 : 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AdminOrdersPage.primaryTeal.withOpacity(0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AdminOrdersPage.primaryTeal
                  : Colors.grey.shade400,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? AdminOrdersPage.primaryTeal
                    : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
