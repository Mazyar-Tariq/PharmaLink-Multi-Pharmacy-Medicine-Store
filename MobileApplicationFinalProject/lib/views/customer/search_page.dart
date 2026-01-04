// Search Page with Medicines and Pharmacies Views
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../app/routes/app_routes.dart';
import '../../controllers/customer/search_controller.dart';
import '../../controllers/customer/cart_controller.dart';
import '../../models/medicine_model.dart';
import '../../models/pharmacy_model.dart';
import '../../common_widgets/loading_widget.dart';
import '../../common_widgets/empty_state_widget.dart';
import '../../common_widgets/status_banner.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> with SingleTickerProviderStateMixin {
  late PharmacySearchController controller;
  final searchTextController = TextEditingController();
  late TabController _tabController;
  
  String _viewType = 'medicines'; // 'medicines' or 'pharmacies'
  String? _initialCategory;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    try {
      controller = Get.find<PharmacySearchController>();
    } catch (e) {
      controller = Get.put(PharmacySearchController());
    }

    // Get arguments
    final args = Get.arguments;
    if (args != null && args is Map) {
      _viewType = args['type'] ?? 'medicines';
      _initialCategory = args['category'];
      
      // Set initial tab
      if (_viewType == 'pharmacies') {
        _tabController.index = 1;
      }
      
      // Apply category filter if provided
      if (_initialCategory != null && _initialCategory!.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.applyFilters(category: _initialCategory);
        });
      }
    }
    
    _tabController.addListener(() {
      setState(() {
        _viewType = _tabController.index == 0 ? 'medicines' : 'pharmacies';
      });
    });
  }

  @override
  void dispose() {
    searchTextController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse'),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Theme.of(context).primaryColor,
          tabs: const [
            Tab(icon: Icon(Icons.medication), text: 'Medicines'),
            Tab(icon: Icon(Icons.local_pharmacy), text: 'Pharmacies'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.refresh(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Medicines Tab
          _MedicinesView(
            controller: controller,
            searchTextController: searchTextController,
          ),
          // Pharmacies Tab
          _PharmaciesView(controller: controller),
        ],
      ),
    );
  }
}

// Medicines View
class _MedicinesView extends StatelessWidget {
  final PharmacySearchController controller;
  final TextEditingController searchTextController;

  const _MedicinesView({
    required this.controller,
    required this.searchTextController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search Bar
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.05),
          ),
          child: Column(
            children: [
              TextField(
                controller: searchTextController,
                decoration: InputDecoration(
                  hintText: 'Search medicines...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: Obx(() => controller.currentQuery.value.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            searchTextController.clear();
                            controller.clearSearch();
                          },
                        )
                      : const SizedBox.shrink()),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Theme.of(context).primaryColor,
                      width: 2,
                    ),
                  ),
                ),
                onSubmitted: (query) => controller.search(query),
                onChanged: (query) {
                  if (query.isEmpty) {
                    controller.clearSearch();
                  }
                },
              ),
              const SizedBox(height: 12),
              // Filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Obx(() => Row(
                      children: [
                        _FilterChip(
                          label: 'In Stock Only',
                          isSelected: controller.inStockOnly.value,
                          onTap: () {
                            controller.applyFilters(
                              inStock: !controller.inStockOnly.value,
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Under \$50',
                          isSelected: controller.maxPrice.value == 50,
                          onTap: () {
                            if (controller.maxPrice.value == 50) {
                              controller.clearFilters();
                            } else {
                              controller.applyFilters(max: 50);
                            }
                          },
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Under \$100',
                          isSelected: controller.maxPrice.value == 100,
                          onTap: () {
                            if (controller.maxPrice.value == 100) {
                              controller.clearFilters();
                            } else {
                              controller.applyFilters(max: 100);
                            }
                          },
                        ),
                        if (controller.selectedCategory.value.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: controller.selectedCategory.value,
                            isSelected: true,
                            onTap: () {
                              controller.applyFilters(category: '');
                            },
                            showClose: true,
                          ),
                        ],
                      ],
                    )),
              ),
            ],
          ),
        ),

        // Error Banner
        Obx(() {
          if (controller.errorMessage.value.isNotEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: StatusBanner(
                message: controller.errorMessage.value,
                type: BannerType.error,
                onDismiss: () => controller.errorMessage.value = '',
              ),
            );
          }
          return const SizedBox.shrink();
        }),

        // Results Header
        Obx(() => Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    controller.currentQuery.value.isNotEmpty
                        ? 'Results for "${controller.currentQuery.value}"'
                        : 'All Medicines',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${controller.searchResults.length} items',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )),

        // Results
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const LoadingWidget(message: 'Loading medicines...');
            }

            if (controller.searchResults.isEmpty) {
              return EmptyStateWidget(
                icon: Icons.medication_outlined,
                title: 'No medicines found',
                message: controller.currentQuery.value.isNotEmpty
                    ? 'Try a different search term'
                    : 'No medicines available at the moment',
              );
            }

            return RefreshIndicator(
              onRefresh: () async => controller.refresh(),
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: controller.searchResults.length,
                itemBuilder: (context, index) {
                  return _MedicineCard(
                    medicine: controller.searchResults[index],
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }
}

// Pharmacies View
class _PharmaciesView extends StatelessWidget {
  final PharmacySearchController controller;

  const _PharmaciesView({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search Bar
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.05),
          ),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search pharmacies...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Theme.of(context).primaryColor,
                  width: 2,
                ),
              ),
            ),
            onSubmitted: (query) => controller.searchPharmacies(query),
          ),
        ),

        // Results Header
        Obx(() => Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'All Pharmacies',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${controller.pharmacyResults.length} pharmacies',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )),

        // Pharmacies List
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const LoadingWidget(message: 'Loading pharmacies...');
            }

            if (controller.pharmacyResults.isEmpty) {
              return const EmptyStateWidget(
                icon: Icons.local_pharmacy_outlined,
                title: 'No pharmacies found',
                message: 'No pharmacies available at the moment',
              );
            }

            return RefreshIndicator(
              onRefresh: () async => controller.loadAllPharmacies(),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.pharmacyResults.length,
                itemBuilder: (context, index) {
                  return _PharmacyListCard(
                    pharmacy: controller.pharmacyResults[index],
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showClose;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.showClose = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).primaryColor
                : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey.shade700,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
            if (showClose) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.close,
                size: 16,
                color: isSelected ? Colors.white : Colors.grey.shade700,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MedicineCard extends StatelessWidget {
  final Medicine medicine;

  const _MedicineCard({required this.medicine});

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

    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => Get.toNamed(
          AppRoutes.medicineDetails.replaceAll(':id', medicine.id),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: imageUrl,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                            errorWidget: (_, __, ___) => Container(
                              color: Colors.grey.shade200,
                              child: Icon(
                                Icons.medication,
                                size: 40,
                                color: Colors.grey.shade400,
                              ),
                            ),
                          )
                        : Container(
                            color: Colors.grey.shade200,
                            child: Icon(
                              Icons.medication,
                              size: 40,
                              color: Colors.grey.shade400,
                            ),
                          ),
                  ),
                  // Stock badge
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: medicine.isInStock
                            ? Colors.green.shade500
                            : Colors.red.shade500,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        medicine.isInStock ? 'In Stock' : 'Out',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Details
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medicine.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          medicine.category,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '\$${medicine.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        if (medicine.isInStock)
                          InkWell(
                            onTap: () async {
                              try {
                                final cartController = Get.find<CartController>();
                                final success =
                                    await cartController.addToCartSimple(medicine);
                                if (success) {
                                  Get.snackbar(
                                    'Added to Cart',
                                    '${medicine.name} added',
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.green.shade600,
                                    colorText: Colors.white,
                                    duration: const Duration(seconds: 2),
                                    margin: const EdgeInsets.all(16),
                                    borderRadius: 10,
                                  );
                                }
                              } catch (e) {
                                // Cart controller not found
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color:
                                    Theme.of(context).primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.add_shopping_cart,
                                size: 18,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PharmacyListCard extends StatelessWidget {
  final Pharmacy pharmacy;

  const _PharmacyListCard({required this.pharmacy});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => Get.toNamed(
          AppRoutes.pharmacyDetails.replaceAll(':id', pharmacy.id),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Logo
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: pharmacy.logoUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: pharmacy.logoUrl!,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Icon(
                            Icons.local_pharmacy,
                            size: 32,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      )
                    : Icon(
                        Icons.local_pharmacy,
                        size: 32,
                        color: Colors.grey.shade400,
                      ),
              ),
              const SizedBox(width: 16),
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pharmacy.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 14,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            pharmacy.address,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.star,
                                size: 14,
                                color: Colors.amber.shade600,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                pharmacy.ratingAvg.toStringAsFixed(1),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.amber.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (pharmacy.distance != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.directions_walk,
                                  size: 14,
                                  color: Colors.blue.shade600,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${pharmacy.distance!.toStringAsFixed(1)} km',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // Arrow
              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
