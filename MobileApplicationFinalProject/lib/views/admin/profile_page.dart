// Admin Profile Page
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../controllers/admin/pharmacy_profile_controller.dart';
import '../../../services/auth_service.dart';
import '../../common_widgets/loading_widget.dart';

class AdminProfilePage extends StatelessWidget {
  const AdminProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    PharmacyProfileController controller;
    try {
      controller = Get.find<PharmacyProfileController>();
    } catch (e) {
      controller = Get.put(PharmacyProfileController());
    }
    final authService = Get.find<AuthService>();
    final user = authService.getUser();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? const Center(child: Text('Not logged in'))
          : Obx(() {
              if (controller.isLoading.value) {
                return const LoadingWidget();
              }

              return ListView(
                children: [
                  // Pharmacy Info Card
                  Card(
                    margin: const EdgeInsets.all(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const CircleAvatar(
                            radius: 40,
                            child: Icon(Icons.store, size: 40),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            controller.pharmacy.value?.name ?? 'Pharmacy Name',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(user.email),
                          if (controller.pharmacy.value != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              controller.pharmacy.value!.address,
                              style: Theme.of(context).textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  // Menu Items
                  ListTile(
                    leading: const Icon(Icons.edit),
                    title: const Text('Edit Pharmacy Info'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showEditPharmacyDialog(context, controller),
                  ),
                  ListTile(
                    leading: const Icon(Icons.analytics),
                    title: const Text('Analytics'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Get.toNamed(AppRoutes.adminDashboard),
                  ),
                  ListTile(
                    leading: const Icon(Icons.settings),
                    title: const Text('Settings'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // Settings
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text(
                      'Logout',
                      style: TextStyle(color: Colors.red),
                    ),
                    onTap: () async {
                      await authService.logout();
                      Get.offAllNamed(AppRoutes.onboarding);
                    },
                  ),
                ],
              );
            }),
    );
  }

  void _showEditPharmacyDialog(
    BuildContext context,
    PharmacyProfileController controller,
  ) {
    final pharmacy = controller.pharmacy.value;
    if (pharmacy == null) {
      Get.snackbar(
        'Error',
        'Pharmacy data not loaded. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final nameController = TextEditingController(text: pharmacy.name);
    final addressController = TextEditingController(text: pharmacy.address);
    final phoneController = TextEditingController(text: pharmacy.phone);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Pharmacy Info'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Pharmacy Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await controller.updatePharmacy(
                name: nameController.text.isNotEmpty
                    ? nameController.text
                    : null,
                address: addressController.text.isNotEmpty
                    ? addressController.text
                    : null,
                phone: phoneController.text.isNotEmpty
                    ? phoneController.text
                    : null,
              );
              Navigator.pop(context);
              if (success) {
                Get.snackbar(
                  'Success',
                  'Pharmacy info updated',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              } else {
                Get.snackbar(
                  'Error',
                  'Failed to update pharmacy info',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
