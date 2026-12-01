import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class UserProvider extends ChangeNotifier {
  // Dashboard Services API Data
  List<Map<String, dynamic>> dashboardServices = [];

  bool isDashboardLoading = false;
  String? dashboardError;
  String? signupId;
  String? profileId;
  String? bearerToken;
  String? productId;
  String? selectedCategoryName;
  String? selectedSubcategoryName;
  String? ownerName;
  String? mobileNumber;
  String? email;

  // Product images
  List<String> productImages = [];

  // User selected product colors and sizes
  List<String> selectedProductColors = [];
  List<String> selectedProductSizes = [];

  // API se fetched variant data
  List<String> availableProductColors = [];
  List<String> availableProductSizes = [];

  List<Map<String, dynamic>> productVariants = [];

  String selectedVariantType = 'colour_size';

  // Final product API response
  Map<String, dynamic> finalProductData = {};

  // Step 8 complete product preview data
  Map<String, dynamic> productPreviewData = {};

  // Color map
  Map<String, String> productColorHexMap = {};

  // DASHBOARD SERVICES API
  Future<void> fetchDashboardServices({String? tokenOverride}) async {
    final token = (tokenOverride ?? bearerToken)?.trim();

    if (token == null || token.isEmpty) {
      dashboardError = 'Authentication token is missing.';
      isDashboardLoading = false;
      notifyListeners();
      return;
    }

    try {
      isDashboardLoading = true;
      dashboardError = null;
      notifyListeners();

      final response = await http.get(
        Uri.parse(
          'https://dizitalcodes.com/api/v1/fashion/partner-dashboard',
        ),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('Dashboard API Status: ${response.statusCode}');
      debugPrint('Dashboard API Response: ${response.body}');

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          'Dashboard API failed: ${response.statusCode}',
        );
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map ||
          decoded['success'] != true ||
          decoded['data'] is! List) {
        throw Exception('Invalid dashboard response.');
      }

      dashboardServices = (decoded['data'] as List)
          .whereType<Map>()
          .map(
            (item) => Map<String, dynamic>.from(item),
      )
          .toList();

      debugPrint(
        'Dashboard Services Loaded: ${dashboardServices.length}',
      );
    } catch (e) {
      debugPrint('Dashboard API Error: $e');
      dashboardError = 'Unable to load services.';
    } finally {
      isDashboardLoading = false;
      notifyListeners();
    }
  }

  void setUserData({
    required String signupId,
    required String profileId,
    required String bearerToken,
    required String ownerName,
    required String mobileNumber,
    required String email,
  }) {
    this.signupId = signupId;
    this.profileId = profileId;
    this.bearerToken = bearerToken;
    this.ownerName = ownerName;
    this.mobileNumber = mobileNumber;
    this.email = email;

    clearProductData();
    productId = null;

    notifyListeners();
  }

  void setProductId(String id) {
    productId = id;
    notifyListeners();
  }

  void setSelectedCategoryData({
    required String categoryName,
    required String subcategoryName,
  }) {
    selectedCategoryName = categoryName;
    selectedSubcategoryName = subcategoryName;
    notifyListeners();
  }

  // Images ki list update
  void setProductImages(List<String> images) {
    productImages = List<String>.from(images);
    notifyListeners();
  }

  // Save only user selected colors and sizes
  void setSelectedProductVariants({
    required List<String> colors,
    required List<String> sizes,
  }) {
    selectedProductColors = List<String>.from(colors);
    selectedProductSizes = List<String>.from(sizes);

    notifyListeners();
  }

  // Save API fetched variant data in Provider
  void setProductVariantData({
    required List<String> colors,
    required List<String> sizes,
    required List<Map<String, dynamic>> variants,
    required String variantType,
  }) {
    availableProductColors = List<String>.from(colors);
    availableProductSizes = List<String>.from(sizes);

    productVariants = variants
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    selectedVariantType = variantType;

    notifyListeners();
  }

  // Step 8 ki saved product details Step 9
  void setProductPreviewData(Map<String, dynamic> data) {
    productPreviewData = Map<String, dynamic>.from(data);

    final List<String> serverImages = [];

    // Primary image
    final primaryImage = data['primary_image'];

    if (primaryImage != null &&
        primaryImage.toString().isNotEmpty) {
      serverImages.add(primaryImage.toString());
    }

    // Multiple images
    final multipleImages = data['multiple_images'];

    if (multipleImages is List) {
      serverImages.addAll(
        multipleImages
            .where((image) =>
        image != null &&
            image.toString().isNotEmpty)
            .map((image) => image.toString()),
      );
    }

    // API se images milne par server images save hongi
    if (serverImages.isNotEmpty) {
      productImages = serverImages;
    }

    notifyListeners();
  }

  void addCustomProductColor({
    required String name,
    required String hex,
  }) {
    if (!availableProductColors.contains(name)) {
      availableProductColors.add(name);
    }

    productColorHexMap[name] = hex;

    final updatedColors =
    List<String>.from(selectedProductColors);

    if (!updatedColors.contains(name)) {
      updatedColors.add(name);
    }

    selectedProductColors = updatedColors;
    notifyListeners();
  }

  // Existing preview data or images
  void setFinalProductData(Map<String, dynamic> data) {
    finalProductData = Map<String, dynamic>.from(data);

    // Final response mein images update hongi
    final primaryImage = data['primary_image'];
    final multipleImages = data['multiple_images'];

    final List<String> serverImages = [];

    if (primaryImage != null &&
        primaryImage.toString().isNotEmpty) {
      serverImages.add(primaryImage.toString());
    }

    if (multipleImages is List) {
      serverImages.addAll(
        multipleImages
            .where((image) =>
        image != null &&
            image.toString().isNotEmpty)
            .map((image) => image.toString()),
      );
    }

    if (serverImages.isNotEmpty) {
      productImages = serverImages;
    }

    notifyListeners();
  }

  // Product data clear
  void clearProductData() {
    productImages = [];
    finalProductData = {};
    productPreviewData = {};

    selectedProductColors = [];
    selectedProductSizes = [];
    availableProductColors = [];
    availableProductSizes = [];
    productVariants = [];
    selectedVariantType = 'colour_size';

    selectedCategoryName = null;
    selectedSubcategoryName = null;
    productColorHexMap = {};
  }

  void setSelectedVariantType(String type) {
    selectedVariantType = type;
    notifyListeners();
  }

  // User data clear
  void clearUserData() {
    signupId = null;
    profileId = null;
    bearerToken = null;
    productId = null;

    ownerName = null;
    mobileNumber = null;
    email = null;

    clearProductData();

    notifyListeners();
  }

  void setLoginData({
    required String profileId,
    required String bearerToken,
    required String mobileNumber,
    required String ownerName,
  }) {
    this.profileId = profileId;
    this.bearerToken = bearerToken;
    this.mobileNumber = mobileNumber;
    this.ownerName = ownerName;

    productId = null;
    clearProductData();

    notifyListeners();
  }

  // Update user selected colors and sizes
  void updateSelectedVariants({
    required List<String> colors,
    required List<String> sizes,
  }) {
    selectedProductColors = List<String>.from(colors);
    selectedProductSizes = List<String>.from(sizes);

    notifyListeners();
  }
}

