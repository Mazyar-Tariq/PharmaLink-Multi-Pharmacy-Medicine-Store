// Admin Medicine Form Page with Enhanced Validation UI
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/admin/medicine_management_controller.dart';
import '../../common_widgets/loading_widget.dart';
import '../../common_widgets/styled_text_field.dart';
import '../../common_widgets/styled_image_picker.dart';
import '../../common_widgets/status_banner.dart';
import '../../common_widgets/form_section.dart';

class AdminMedicineFormPage extends StatefulWidget {
  const AdminMedicineFormPage({super.key});

  @override
  State<AdminMedicineFormPage> createState() => _AdminMedicineFormPageState();
}

class _AdminMedicineFormPageState extends State<AdminMedicineFormPage> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final categoryController = TextEditingController();
  final descriptionController = TextEditingController();
  final dosageController = TextEditingController();
  final priceController = TextEditingController();
  final stockQtyController = TextEditingController();
  List<String> imagePaths = [];
  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    MedicineManagementController controller;
    try {
      controller = Get.find<MedicineManagementController>();
    } catch (e) {
      controller = Get.put(MedicineManagementController());
    }
    final medicine = controller.editingMedicine.value;
    if (medicine != null) {
      isEditing = true;
      nameController.text = medicine.name;
      categoryController.text = medicine.category;
      descriptionController.text = medicine.description ?? '';
      dosageController.text = medicine.dosage ?? '';
      priceController.text = medicine.price.toString();
      stockQtyController.text = medicine.stockQty.toString();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    categoryController.dispose();
    descriptionController.dispose();
    dosageController.dispose();
    priceController.dispose();
    stockQtyController.dispose();
    super.dispose();
  }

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
        title: Text(isEditing ? 'Edit Medicine' : 'Add Medicine'),
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const LoadingWidget(message: 'Processing...');
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isEditing
                                ? Icons.edit_note
                                : Icons.add_circle_outline,
                            size: 32,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEditing
                                    ? 'Edit Medicine'
                                    : 'Add New Medicine',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isEditing
                                    ? 'Update medicine information'
                                    : 'Fill in the details to add a new medicine',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Error Banner
                  Obx(() {
                    if (controller.errorMessage.value.isNotEmpty) {
                      return StatusBanner(
                        message: controller.errorMessage.value,
                        type: BannerType.error,
                        onDismiss: () => controller.errorMessage.value = '',
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  // Basic Information Section
                  FormSection(
                    title: 'Basic Information',
                    subtitle: 'Medicine name and category',
                    icon: Icons.medication_outlined,
                    children: [
                      StyledTextField(
                        controller: nameController,
                        label: 'Medicine Name',
                        hint: 'Enter medicine name',
                        prefixIcon: Icons.medication,
                        isRequired: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Medicine name is required';
                          }
                          if (value.trim().length < 2) {
                            return 'Name must be at least 2 characters';
                          }
                          return null;
                        },
                      ),
                      StyledTextField(
                        controller: categoryController,
                        label: 'Category',
                        hint: 'e.g., Pain Relief, Antibiotics',
                        prefixIcon: Icons.category,
                        isRequired: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Category is required';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),

                  // Details Section
                  FormSection(
                    title: 'Details',
                    subtitle: 'Description and dosage information',
                    icon: Icons.description_outlined,
                    children: [
                      StyledTextField(
                        controller: descriptionController,
                        label: 'Description',
                        hint: 'Enter medicine description (optional)',
                        prefixIcon: Icons.description,
                        maxLines: 3,
                        isRequired: false,
                      ),
                      StyledTextField(
                        controller: dosageController,
                        label: 'Dosage',
                        hint: 'e.g., 500mg, 10ml',
                        prefixIcon: Icons.science,
                        isRequired: false,
                      ),
                    ],
                  ),

                  // Pricing & Stock Section
                  FormSection(
                    title: 'Pricing & Stock',
                    subtitle: 'Set price and inventory',
                    icon: Icons.attach_money,
                    children: [
                      StyledTextField(
                        controller: priceController,
                        label: 'Price',
                        hint: 'Enter price',
                        prefixIcon: Icons.attach_money,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        isRequired: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Price is required';
                          }
                          final price = double.tryParse(value.trim());
                          if (price == null) {
                            return 'Please enter a valid number';
                          }
                          if (price <= 0) {
                            return 'Price must be greater than 0';
                          }
                          return null;
                        },
                      ),
                      StyledTextField(
                        controller: stockQtyController,
                        label: 'Stock Quantity',
                        hint: 'Enter available quantity',
                        prefixIcon: Icons.inventory,
                        keyboardType: TextInputType.number,
                        isRequired: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Stock quantity is required';
                          }
                          final qty = int.tryParse(value.trim());
                          if (qty == null) {
                            return 'Please enter a valid whole number';
                          }
                          if (qty < 0) {
                            return 'Stock quantity cannot be negative';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),

                  // Images Section
                  FormSection(
                    title: 'Images',
                    subtitle: 'Upload medicine images',
                    icon: Icons.image_outlined,
                    children: [
                      StyledImagePicker(
                        imagePaths: imagePaths,
                        multiple: true,
                        label: 'Medicine Images',
                        isRequired: !isEditing,
                        onImageSelected: (path) {
                          setState(() => imagePaths = [path]);
                        },
                        onMultipleImagesSelected: (paths) {
                          setState(() => imagePaths = paths);
                        },
                        onRemove: imagePaths.isNotEmpty
                            ? () => setState(() => imagePaths = [])
                            : null,
                      ),
                      if (isEditing && imagePaths.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 18,
                                color: Colors.blue.shade700,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Leave empty to keep existing images',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Submit Button
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () => _handleSubmit(controller),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isEditing ? Icons.save : Icons.add_circle,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isEditing ? 'Update Medicine' : 'Create Medicine',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Cancel Button
                  SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Future<void> _handleSubmit(MedicineManagementController controller) async {
    // Clear previous errors
    controller.errorMessage.value = '';

    // Validate form
    if (!_formKey.currentState!.validate()) {
      Get.snackbar(
        'Validation Error',
        'Please fill all required fields correctly',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 10,
        icon: const Icon(Icons.warning_amber, color: Colors.white),
      );
      return;
    }

    // Validate images for new medicine
    if (!isEditing && imagePaths.isEmpty) {
      Get.snackbar(
        'Images Required',
        'Please upload at least one image for the medicine',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 10,
        icon: const Icon(Icons.image_not_supported, color: Colors.white),
      );
      return;
    }

    try {
      final price = double.parse(priceController.text.trim());
      final stockQty = int.parse(stockQtyController.text.trim());

      final success = isEditing
          ? await controller.updateMedicine(
              medicineId: controller.editingMedicine.value!.id,
              name: nameController.text.trim(),
              category: categoryController.text.trim(),
              description: descriptionController.text.trim(),
              dosage: dosageController.text.trim(),
              price: price,
              stockQty: stockQty,
              newImagePaths: imagePaths.isNotEmpty ? imagePaths : null,
            )
          : await controller.createMedicine(
              name: nameController.text.trim(),
              category: categoryController.text.trim(),
              description: descriptionController.text.trim(),
              dosage: dosageController.text.trim(),
              price: price,
              stockQty: stockQty,
              imagePaths: imagePaths,
            );

      if (success) {
        Get.back();
        Get.snackbar(
          'Success',
          isEditing
              ? 'Medicine updated successfully'
              : 'Medicine added successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade600,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 10,
          icon: const Icon(Icons.check_circle, color: Colors.white),
          duration: const Duration(seconds: 2),
        );
      }
      // Error is handled via errorMessage observable
    } catch (e) {
      controller.errorMessage.value = 'An error occurred: ${e.toString()}';
    }
  }
}
