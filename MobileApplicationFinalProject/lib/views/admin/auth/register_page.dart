// Admin Register Page with Enhanced Validation UI
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;
import '../../../app/routes/app_routes.dart';
import '../../../controllers/admin/admin_auth_controller.dart';
import '../../../common_widgets/styled_text_field.dart';
import '../../../common_widgets/styled_image_picker.dart';
import '../../../common_widgets/status_banner.dart';
import '../../../common_widgets/form_section.dart';

class AdminRegisterPage extends StatefulWidget {
  const AdminRegisterPage({super.key});

  @override
  State<AdminRegisterPage> createState() => _AdminRegisterPageState();
}

class _AdminRegisterPageState extends State<AdminRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final phoneController = TextEditingController();
  final storeNameController = TextEditingController();
  final licenseIdController = TextEditingController();
  final addressController = TextEditingController();
  String? logoPath;
  bool _showPassword = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    storeNameController.dispose();
    licenseIdController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AdminAuthController controller;
    try {
      controller = Get.find<AdminAuthController>();
    } catch (e) {
      controller = Get.put(AdminAuthController());
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Register Pharmacy'),
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.arrow_back_ios_new,
              size: 18,
              color: Colors.grey.shade800,
            ),
          ),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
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
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.local_pharmacy,
                          size: 48,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Pharmacy Registration',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Fill in the details below to register your pharmacy',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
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

                // Owner Information Section
                FormSection(
                  title: 'Owner Information',
                  subtitle: 'Your personal details',
                  icon: Icons.person_outline,
                  children: [
                    StyledTextField(
                      controller: nameController,
                      label: 'Full Name',
                      hint: 'Enter your full name',
                      prefixIcon: Icons.person,
                      isRequired: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Full name is required';
                        }
                        if (value.trim().length < 2) {
                          return 'Name must be at least 2 characters';
                        }
                        return null;
                      },
                    ),
                    StyledTextField(
                      controller: emailController,
                      label: 'Email Address',
                      hint: 'example@email.com',
                      prefixIcon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      isRequired: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Email is required';
                        }
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                            .hasMatch(value)) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    StyledTextField(
                      controller: phoneController,
                      label: 'Phone Number',
                      hint: '+1 234 567 8900',
                      prefixIcon: Icons.phone,
                      keyboardType: TextInputType.phone,
                      isRequired: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Phone number is required';
                        }
                        if (value.trim().length < 8) {
                          return 'Please enter a valid phone number';
                        }
                        return null;
                      },
                    ),
                  ],
                ),

                // Security Section
                FormSection(
                  title: 'Security',
                  subtitle: 'Set your login password',
                  icon: Icons.lock_outline,
                  children: [
                    StyledTextField(
                      controller: passwordController,
                      label: 'Password',
                      hint: 'Minimum 6 characters',
                      prefixIcon: Icons.lock,
                      obscureText: !_showPassword,
                      isRequired: true,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _showPassword ? Icons.visibility_off : Icons.visibility,
                          color: Colors.grey.shade600,
                        ),
                        onPressed: () {
                          setState(() => _showPassword = !_showPassword);
                        },
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password is required';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    StyledTextField(
                      controller: confirmPasswordController,
                      label: 'Confirm Password',
                      hint: 'Re-enter your password',
                      prefixIcon: Icons.lock_outline,
                      obscureText: !_showPassword,
                      isRequired: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm your password';
                        }
                        if (value != passwordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                  ],
                ),

                // Pharmacy Information Section
                FormSection(
                  title: 'Pharmacy Details',
                  subtitle: 'Information about your pharmacy',
                  icon: Icons.store_outlined,
                  children: [
                    StyledTextField(
                      controller: storeNameController,
                      label: 'Pharmacy Name',
                      hint: 'Enter your pharmacy name',
                      prefixIcon: Icons.store,
                      isRequired: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Pharmacy name is required';
                        }
                        return null;
                      },
                    ),
                    StyledTextField(
                      controller: licenseIdController,
                      label: 'License ID',
                      hint: 'Your pharmacy license number',
                      prefixIcon: Icons.badge,
                      isRequired: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'License ID is required';
                        }
                        return null;
                      },
                    ),
                    StyledTextField(
                      controller: addressController,
                      label: 'Address',
                      hint: 'Full pharmacy address',
                      prefixIcon: Icons.location_on,
                      maxLines: 2,
                      isRequired: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Address is required';
                        }
                        return null;
                      },
                    ),
                    StyledImagePicker(
                      imagePath: logoPath,
                      label: 'Pharmacy Logo',
                      isRequired: false,
                      onImageSelected: (path) {
                        setState(() => logoPath = path);
                      },
                      onRemove: logoPath != null
                          ? () => setState(() => logoPath = null)
                          : null,
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Submit Button
                Obx(() => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 54,
                      child: ElevatedButton(
                        onPressed: controller.isLoading.value
                            ? null
                            : () => _handleRegistration(controller),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: controller.isLoading.value ? 0 : 2,
                        ),
                        child: controller.isLoading.value
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.app_registration, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'Register Pharmacy',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    )),

                const SizedBox(height: 16),

                // Login Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account?',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    TextButton(
                      onPressed: () => Get.toNamed(AppRoutes.adminLogin),
                      child: const Text(
                        'Login',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleRegistration(AdminAuthController controller) async {
    // Clear previous errors
    controller.errorMessage.value = '';

    // Validate form
    if (!_formKey.currentState!.validate()) {
      // Show validation error snackbar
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

    try {
      final success = await controller.registerPharmacy(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        phone: phoneController.text.trim(),
        storeName: storeNameController.text.trim(),
        licenseId: licenseIdController.text.trim(),
        address: addressController.text.trim(),
        lat: 0.0, // In production, get from location picker
        lng: 0.0,
        hours: {
          'monday': '9:00-18:00',
          'tuesday': '9:00-18:00',
          'wednesday': '9:00-18:00',
          'thursday': '9:00-18:00',
          'friday': '9:00-18:00',
          'saturday': '10:00-16:00',
          'sunday': 'Closed',
        },
        logoPath: logoPath,
      );

      if (success) {
        Get.snackbar(
          'Success',
          'Pharmacy registered successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade600,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 10,
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
        Get.offAllNamed(AppRoutes.adminDashboard);
      }
      // Error is handled via errorMessage observable
    } on dio.DioException catch (e) {
      String message = 'Registration failed. Please try again.';
      
      if (e.response?.statusCode == 404) {
        message = 'Service unavailable. Please ensure the server is running.';
      } else if (e.response?.statusCode == 400) {
        final data = e.response?.data;
        if (data is Map && data['message'] != null) {
          message = data['message'].toString();
        } else if (data is Map && data['errors'] != null) {
          final errors = data['errors'] as List?;
          if (errors != null && errors.isNotEmpty) {
            message = errors.map((e) => e['msg']).join(', ');
          }
        }
      } else if (e.type == dio.DioExceptionType.connectionError) {
        message = 'Cannot connect to server. Please check your connection.';
      } else if (e.type == dio.DioExceptionType.connectionTimeout) {
        message = 'Connection timeout. Please try again.';
      }
      
      controller.errorMessage.value = message;
    } catch (e) {
      controller.errorMessage.value = 'An unexpected error occurred. Please try again.';
    }
  }
}
