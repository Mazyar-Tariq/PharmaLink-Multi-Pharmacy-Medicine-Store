// Admin Medicines Page with Enhanced Design
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../app/routes/app_routes.dart';
import '../../controllers/admin/medicine_management_controller.dart';
import '../../common_widgets/loading_widget.dart';
import '../../common_widgets/empty_state_widget.dart';
import '../../common_widgets/status_banner.dart';
import '../../models/medicine_model.dart';

class AdminMedicinesPage extends StatelessWidget {
  const AdminMedicinesPage({super.key});

  @override
  Widget build(BuildContext context) {
    MedicineManagementController controller;
    try {
      controller = Get.find<MedicineManagementController>();
    } catch (e) {
      controller = Get.put(MedicineManagementController());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Medicines'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.loadMedicines(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const LoadingWidget(message: 'Loading medicines...');
        }

        return Column(
          children: [
            // Error Banner
            if (controller.errorMessage.value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: StatusBanner(
                  message: controller.errorMessage.value,
                  type: BannerType.error,
                  onDismiss: () => controller.errorMessage.value = '',
                ),
              ),

            // Stats Header
            if (controller.medicines.isNotEmpty)
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).primaryColor,
                      Theme.of(context).primaryColor.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).primaryColor.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatItem(
                      icon: Icons.medication,
                      label: 'Total',
                      value: controller.medicines.length.toString(),
                    ),
                    _StatItem(
                      icon: Icons.check_circle,
                      label: 'In Stock',
                      value: controller.medicines
                          .where((m) => m.stockQty > 0)
                          .length
                          .toString(),
                    ),
                    _StatItem(
                      icon: Icons.warning,
                      label: 'Low Stock',
                      value: controller.medicines
                          .where((m) => m.stockQty > 0 && m.stockQty < 10)
                          .length
                          .toString(),
                    ),
                    _StatItem(
                      icon: Icons.cancel,
                      label: 'Out of Stock',
                      value: controller.medicines
                          .where((m) => m.stockQty == 0)
                          .length
                          .toString(),
                    ),
                  ],
                ),
              ),

            // Medicines List
            Expanded(
              child: controller.medicines.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.medication_outlined,
                      title: 'No medicines yet',
                      message:
                          'Add your first medicine to start selling to customers',
                      action: ElevatedButton.icon(
                        onPressed: () {
                          controller.setEditingMedicine(null);
                          Get.toNamed(AppRoutes.adminMedicineForm);
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Add Medicine'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: controller.loadMedicines,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        itemCount: controller.medicines.length,
                        itemBuilder: (context, index) {
                          final medicine = controller.medicines[index];
                          return _MedicineListCard(
                            medicine: medicine,
                            onEdit: () {
                              controller.setEditingMedicine(medicine);
                              Get.toNamed(AppRoutes.adminMedicineForm);
                            },
                            onDelete: () => _showDeleteDialog(
                              context,
                              controller,
                              medicine,
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final controller = Get.find<MedicineManagementController>();
          controller.setEditingMedicine(null);
          Get.toNamed(AppRoutes.adminMedicineForm);
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Medicine'),
        elevation: 4,
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    MedicineManagementController controller,
    Medicine medicine,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.delete_outline, color: Colors.red.shade600),
            ),
            const SizedBox(width: 12),
            const Text('Delete Medicine'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to delete "${medicine.name}"?'),
            const SizedBox(height: 8),
            Text(
              'This action cannot be undone.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await controller.deleteMedicine(medicine.id);
              if (success) {
                Get.snackbar(
                  'Success',
                  'Medicine deleted successfully',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green.shade600,
                  colorText: Colors.white,
                  margin: const EdgeInsets.all(16),
                  borderRadius: 10,
                );
              } else {
                Get.snackbar(
                  'Error',
                  controller.errorMessage.value.isNotEmpty
                      ? controller.errorMessage.value
                      : 'Failed to delete medicine',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red.shade600,
                  colorText: Colors.white,
                  margin: const EdgeInsets.all(16),
                  borderRadius: 10,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _MedicineListCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _MedicineListCard({
    required this.medicine,
    required this.onEdit,
    required this.onDelete,
  });

  String _getImageUrl() {
    if (medicine.imageUrls.isEmpty) return '';
    String url = medicine.imageUrls.first;
    if (url.startsWith('/uploads/')) {
      return 'http://10.0.2.2:3000$url';
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _getImageUrl();
    final stockStatus = _getStockStatus();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: imageUrl,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          width: 80,
                          height: 80,
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (_, __, ___) => _ImagePlaceholder(),
                      )
                    : _ImagePlaceholder(),
              ),
              const SizedBox(width: 12),
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            medicine.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: stockStatus.color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: stockStatus.color.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            stockStatus.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: stockStatus.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      medicine.category,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '\$${medicine.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 16,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${medicine.stockQty} in stock',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Actions
              Column(
                children: [
                  IconButton(
                    onPressed: onEdit,
                    icon: Icon(
                      Icons.edit_outlined,
                      color: Theme.of(context).primaryColor,
                    ),
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline,
                      color: Colors.red.shade400,
                    ),
                    tooltip: 'Delete',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  _StockStatus _getStockStatus() {
    if (medicine.stockQty == 0) {
      return _StockStatus('Out of Stock', Colors.red.shade600);
    } else if (medicine.stockQty < 10) {
      return _StockStatus('Low Stock', Colors.orange.shade600);
    } else {
      return _StockStatus('In Stock', Colors.green.shade600);
    }
  }
}

class _StockStatus {
  final String label;
  final Color color;

  _StockStatus(this.label, this.color);
}

class _ImagePlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.medication,
        size: 32,
        color: Colors.grey.shade400,
      ),
    );
  }
}
