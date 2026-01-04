// Auth Middlewares for Role-Based Access Control
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/auth_service.dart';
import '../routes/app_routes.dart';

/// Middleware to protect customer routes - only allows 'customer' role
class CustomerMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    try {
      final authService = Get.find<AuthService>();

      // If not logged in, redirect to customer login
      if (!authService.isAuthenticated) {
        return const RouteSettings(name: AppRoutes.customerLogin);
      }

      // If logged in but not a customer, redirect to admin dashboard
      if (authService.isPharmacyOwner) {
        return const RouteSettings(name: AppRoutes.adminDashboard);
      }

      // User is authenticated customer, allow access
      return null;
    } catch (e) {
      // AuthService not available, redirect to onboarding
      return const RouteSettings(name: AppRoutes.onboarding);
    }
  }
}

/// Middleware to protect admin routes - only allows 'pharmacyOwner' role
class AdminMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    try {
      final authService = Get.find<AuthService>();

      // If not logged in, redirect to admin login
      if (!authService.isAuthenticated) {
        return const RouteSettings(name: AppRoutes.adminLogin);
      }

      // If logged in but not a pharmacy owner, redirect to customer home
      if (!authService.isPharmacyOwner) {
        return const RouteSettings(name: AppRoutes.customerHome);
      }

      // User is authenticated pharmacy owner, allow access
      return null;
    } catch (e) {
      // AuthService not available, redirect to onboarding
      return const RouteSettings(name: AppRoutes.onboarding);
    }
  }
}
