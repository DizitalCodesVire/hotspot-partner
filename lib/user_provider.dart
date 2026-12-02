import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'api_service.dart';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
// ---------- TEMPORARY STATIC LOGIN DATA ----------

const String testAuthToken = 'YOUR_TEST_AUTH_TOKEN';

const int testRestaurantId = 196;
class UserProvider extends ChangeNotifier {
  bool isLoading = false;
  String? errorMessage;
  // RESTAURANT INFORMATION API
  bool isRestaurantInfoLoading = false;
  String? restaurantInfoErrorMessage;
  int? menuImageId;
  int? menuFoodDetailId;

  bool isCustomizationLoading = false;
  String? customizationErrorMessage;
  // CATEGORY LIST DATA
  List<Map<String, dynamic>> categories = [];
  bool isCategoryLoading = false;
  String? categoryErrorMessage;
  // QUANTITY TYPE DETAILS API
  List<Map<String, dynamic>> quantityTypes = [];

  bool isQuantityTypeLoading = false;
  String? quantityTypeErrorMessage;
// LOGIN SE MILNE WALA DATA
  String? authToken;
  int? restaurantId;

// DEVICE LOGIN STATUS
  String? deviceId;
  bool alreadyLoggedIn = false;

// Permanent device ID generate/save karna
  Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();

    String? savedDeviceId = prefs.getString('device_id');

    if (savedDeviceId != null && savedDeviceId.isNotEmpty) {
      deviceId = savedDeviceId;
      return savedDeviceId;
    }

    final random = Random.secure();

    final newDeviceId = List.generate(
      32,
          (_) => random.nextInt(16).toRadixString(16),
    ).join();

    await prefs.setString('device_id', newDeviceId);

    deviceId = newDeviceId;

    return newDeviceId;
  }

// LOGIN API
  Future<bool> loginUser({
    required String contact,
    required String password,
    bool forceLogoutExisting = false,
  }) async {
    isLoading = true;
    errorMessage = null;
    alreadyLoggedIn = false;
    notifyListeners();

    try {
      final currentDeviceId = await getDeviceId();

      final response = await ApiService.loginApi(
        contact: contact,
        password: password,
        deviceId: currentDeviceId,
        forceLogoutExisting: forceLogoutExisting,
      );

      debugPrint('Login Status Code: ${response.statusCode}');
      debugPrint('Login Response: ${response.body}');

      final data = jsonDecode(response.body);

      // Dusre device par pehle se login hai
      if (response.statusCode == 409 &&
          data is Map &&
          data['already_logged_in'] == true) {
        alreadyLoggedIn = true;

        errorMessage = data['message']?.toString() ??
            'Your account is already logged in on another device.';

        return false;
      }

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data is Map &&
          data['success'] == true) {
        final userData = data['data'];

        if (userData is Map) {
          final receivedToken = userData['token']?.toString();

          final receivedId = int.tryParse(
            userData['id']?.toString() ?? '',
          );

          if (receivedToken != null &&
              receivedToken.isNotEmpty &&
              receivedId != null) {
            authToken = receivedToken;
            restaurantId = receivedId;

            alreadyLoggedIn = false;

            return true;
          }
        }

        errorMessage = 'Login token or restaurant ID not found';
        return false;
      }

      errorMessage = data is Map
          ? data['message']?.toString() ?? 'Login failed'
          : 'Login failed';

      return false;
    } catch (e) {
      errorMessage = 'Something went wrong: $e';
      debugPrint('Login Error: $e');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // MENU IMAGE API
  Future<bool> uploadMenuImages({
    required List<XFile> images,
    XFile? video,
  }) async {
    if (authToken == null || restaurantId == null) {
      errorMessage = 'Please login again';
      return false;
    }

    if (images.isEmpty) {
      errorMessage = 'Please select at least one image';
      return false;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.menuImageApi(
        token: authToken!,
        restaurantId: restaurantId!,
        images: images,
        video: video,
      );

      debugPrint('Menu Image Status Code: ${response.statusCode}');

      final data = jsonDecode(response.body);

      debugPrint('Menu Image Response: $data');

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data is Map &&
          data['success'] == true) {

        final imageData = data['data'];

        if (imageData is Map) {
          menuImageId = int.tryParse(
            imageData['id']?.toString() ?? '',
          );
        }

        if (menuImageId != null) {
          debugPrint('Dynamic Menu Image ID: $menuImageId');
          return true;
        }

        errorMessage = 'Menu image ID not found';
        return false;
      }

      errorMessage = data is Map
          ? data['message']?.toString() ?? 'Image upload failed'
          : 'Image upload failed';

      return false;
    } catch (e) {
      errorMessage = 'Something went wrong: $e';
      debugPrint('Menu Image Error: $e');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // CATEGORY LIST API
  Future<bool> fetchCategories() async {
    if (authToken == null || restaurantId == null) {
      categoryErrorMessage = 'Please login again';
      return false;
    }

    isCategoryLoading = true;
    categoryErrorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.categoryListApi(
        token: authToken!,
        restaurantId: restaurantId!,
      );

      debugPrint('Category List Status Code: ${response.statusCode}');

      final data = jsonDecode(response.body);

      debugPrint('Category List Response: $data');

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data is Map &&
          data['success'] == true) {

        final List<dynamic> categoryData = data['data'] ?? [];

        categories = categoryData
            .where((item) => item is Map)
            .map<Map<String, dynamic>>((item) {
          return {
            'id': int.tryParse(item['id']?.toString() ?? ''),
            'category': item['category']?.toString() ?? '',
          };
        }).where((item) =>
        item['id'] != null &&
            item['category'].toString().isNotEmpty
        ).toList();

        return true;
      }

      categoryErrorMessage = data is Map
          ? data['message']?.toString() ?? 'Category loading failed'
          : 'Category loading failed';

      return false;
    } catch (e) {
      categoryErrorMessage = 'Something went wrong: $e';
      debugPrint('Category List Error: $e');
      return false;
    } finally {
      isCategoryLoading = false;
      notifyListeners();
    }
  }

  // MENU FOOD DETAIL API
  Future<bool> saveMenuFoodDetails({
    required int id,
    required String foodType,
    required int categoryId,
    required String productName,
    required String makingTime,
    required String spicyStatus,
    required String description,
  }) async {
    if (authToken == null) {
      errorMessage = 'Please login again';
      return false;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.menuFoodDetailApi(
        token: authToken!,
        id: id,
        foodType: foodType,
        categoryId: categoryId,
        productName: productName,
        makingTime: makingTime,
        spicyStatus: spicyStatus,
        description: description,
      );

      debugPrint(
        'Menu Food Detail Status Code: ${response.statusCode}',
      );

      final data = jsonDecode(response.body);

      debugPrint('Menu Food Detail Response: $data');

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data is Map &&
          data['success'] == true) {

        final foodData = data['data'];

        if (foodData is Map) {
          menuFoodDetailId = int.tryParse(
            foodData['id']?.toString() ?? '',
          );
        }

        debugPrint('Menu Food Detail ID: $menuFoodDetailId');

        return menuFoodDetailId != null;
      }

      errorMessage = data is Map
          ? data['message']?.toString() ?? 'Food details save failed'
          : 'Food details save failed';

      return false;
    } catch (e) {
      errorMessage = 'Something went wrong: $e';
      debugPrint('Menu Food Detail Error: $e');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
  // MENU CUSTOMIZATION API
  Future<bool> saveMenuCustomization({
    required int customization,
  }) async {
    if (authToken == null) {
      customizationErrorMessage = 'Please login again';
      return false;
    }

    if (menuFoodDetailId == null) {
      customizationErrorMessage = 'Food item ID not found';
      return false;
    }

    isCustomizationLoading = true;
    customizationErrorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.menuCustomizationApi(
        token: authToken!,
        id: menuFoodDetailId!,
        customization: customization,
      );

      debugPrint(
        'Menu Customization Status Code: ${response.statusCode}',
      );

      final data = jsonDecode(response.body);

      debugPrint('Menu Customization Response: $data');

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data is Map &&
          data['success'] == true) {
        return true;
      }

      customizationErrorMessage = data is Map
          ? data['message']?.toString() ?? 'Customization save failed'
          : 'Customization save failed';

      return false;
    } catch (e) {
      customizationErrorMessage = 'Something went wrong: $e';
      debugPrint('Menu Customization Error: $e');
      return false;
    } finally {
      isCustomizationLoading = false;
      notifyListeners();
    }
  }

  // MENU ADDONS API
  bool isAddonsLoading = false;
  String? addonsErrorMessage;

  // ADD-ONS DETAILS LIST API
  List<Map<String, dynamic>> addonsDetails = [];

  bool isAddonsDetailsLoading = false;
  String? addonsDetailsErrorMessage;

  // SELECTED ADD-ONS ITEM API
  bool isSelectedAddonsItemLoading = false;
  String? selectedAddonsItemErrorMessage;

// ADD-ONS DETAILS API
  Future<bool> fetchAddonsDetails() async {
    if (authToken == null || authToken!.isEmpty || restaurantId == null) {
      addonsDetailsErrorMessage = 'Please login again';
      return false;
    }

    isAddonsDetailsLoading = true;
    addonsDetailsErrorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.addonsDetailsApi(
        token: authToken!,
        restaurantId: restaurantId!,
      );

      debugPrint('Add-ons Details Status Code: ${response.statusCode}');
      debugPrint('Add-ons Details Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data is Map &&
          data['success'] == true) {

        final List<dynamic> responseData = data['data'] ?? [];

        addonsDetails = responseData
            .where((item) => item is Map)
            .map<Map<String, dynamic>>((item) {
          return Map<String, dynamic>.from(item);
        }).toList();

        return true;
      }

      addonsDetailsErrorMessage = data is Map
          ? data['message']?.toString() ?? 'Add-ons details loading failed'
          : 'Add-ons details loading failed';

      return false;
    } catch (e) {
      addonsDetailsErrorMessage = 'Something went wrong: $e';
      debugPrint('Add-ons Details Error: $e');
      return false;
    } finally {
      isAddonsDetailsLoading = false;
      notifyListeners();
    }
  }

  // SELECTED ADD-ONS ITEM API
  Future<bool> fetchSelectedAddonsItem({
    required int menuId,
  }) async {
    if (authToken == null || authToken!.isEmpty) {
      selectedAddonsItemErrorMessage = 'Please login again';
      return false;
    }

    isSelectedAddonsItemLoading = true;
    selectedAddonsItemErrorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.selectedAddonsItemApi(
        token: authToken!,
        menuId: menuId,
      );

      debugPrint(
        'Selected Add-ons Item Status Code: ${response.statusCode}',
      );

      debugPrint(
        'Selected Add-ons Item Response: ${response.body}',
      );

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data is Map &&
          data['success'] == true) {
        return true;
      }

      selectedAddonsItemErrorMessage = data is Map
          ? data['message']?.toString() ??
          'Selected add-ons item save failed'
          : 'Selected add-ons item save failed';

      return false;
    } catch (e) {
      selectedAddonsItemErrorMessage =
      'Something went wrong: $e';

      debugPrint('Selected Add-ons Item Error: $e');

      return false;
    } finally {
      isSelectedAddonsItemLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveMenuAddons({
    required String otherItem,
    required String otherPrice,
    required String otherFoodType,
    required String otherGstCategory,
    required String otherGstLiability,
    required String otherGst,
    required int includeItemPrice,
  }) async {
    if (authToken == null) {
      addonsErrorMessage = 'Please login again';
      return false;
    }

    if (menuFoodDetailId == null) {
      addonsErrorMessage = 'Food item ID not found';
      return false;
    }

    isAddonsLoading = true;
    addonsErrorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.menuAddonsApi(
        token: authToken!,
        menuId: menuFoodDetailId!,
        otherItem: otherItem,
        otherPrice: otherPrice,
        otherFoodType: otherFoodType,
        otherGstCategory: otherGstCategory,
        otherGstLiability: otherGstLiability,
        otherGst: otherGst,
        includeItemPrice: includeItemPrice,
      );

      debugPrint('Menu Addons Status Code: ${response.statusCode}');
      debugPrint('Menu Addons Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data is Map &&
          data['success'] == true) {
        return true;
      }

      addonsErrorMessage = data is Map
          ? data['message']?.toString() ?? 'Add-ons save failed'
          : 'Add-ons save failed';

      return false;
    } catch (e) {
      addonsErrorMessage = 'Something went wrong: $e';
      debugPrint('Menu Addons Error: $e');
      return false;
    } finally {
      isAddonsLoading = false;
      notifyListeners();
    }
  }

  // MENU PRICING API
  bool isPricingLoading = false;
  String? pricingErrorMessage;

  Future<bool> saveMenuPricing({
    required List<Map<String, dynamic>> prices,
  }) async {
    if (authToken == null) {
      pricingErrorMessage = 'Please login again';
      return false;
    }

    if (menuFoodDetailId == null) {
      pricingErrorMessage = 'Food item ID not found';
      return false;
    }

    isPricingLoading = true;
    pricingErrorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.menuPricingApi(
        token: authToken!,
        menuId: menuFoodDetailId!,
        prices: prices,
      );

      debugPrint('Menu Pricing Status Code: ${response.statusCode}');
      debugPrint('Menu Pricing Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data is Map &&
          data['success'] == true) {
        return true;
      }

      pricingErrorMessage = data is Map
          ? data['message']?.toString() ?? 'Pricing save failed'
          : 'Pricing save failed';

      return false;
    } catch (e) {
      pricingErrorMessage = 'Something went wrong: $e';
      debugPrint('Menu Pricing Error: $e');
      return false;
    } finally {
      isPricingLoading = false;
      notifyListeners();
    }
  }

// MENU TIMING API
  bool isTimingLoading = false;
  String? timingErrorMessage;

  Future<bool> saveMenuTiming({
    required int itemTiming,
    required String startTime,
    required String endTime,
    required List<Map<String, dynamic>> days,
  }) async {
    if (authToken == null) {
      timingErrorMessage = 'Please login again';
      return false;
    }

    if (menuFoodDetailId == null) {
      timingErrorMessage = 'Food item ID not found';
      return false;
    }

    isTimingLoading = true;
    timingErrorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.menuTimingApi(
        token: authToken!,
        id: menuFoodDetailId!,
        itemTiming: itemTiming,
        startTime: startTime,
        endTime: endTime,
        days: days,
      );

      debugPrint('Menu Timing Status Code: ${response.statusCode}');
      debugPrint('Menu Timing Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data is Map &&
          data['success'] == true) {
        return true;
      }

      timingErrorMessage = data is Map
          ? data['message']?.toString() ?? 'Timing save failed'
          : 'Timing save failed';

      return false;
    } catch (e) {
      timingErrorMessage = 'Something went wrong: $e';
      debugPrint('Menu Timing Error: $e');
      return false;
    } finally {
      isTimingLoading = false;
      notifyListeners();
    }
  }
// QUANTITY TYPE DETAILS API

  Future<bool> fetchQuantityTypes() async {
    if (authToken == null) {
      quantityTypeErrorMessage = 'Please login again';
      return false;
    }

    isQuantityTypeLoading = true;
    quantityTypeErrorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.quantityTypeDetailsApi(
        token: authToken!,
      );

      debugPrint(
        'Quantity Type Status Code: ${response.statusCode}',
      );

      debugPrint(
        'Quantity Type Response: ${response.body}',
      );

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data is Map &&
          data['success'] == true) {

        final List<dynamic> responseData = data['data'] ?? [];

        quantityTypes = responseData
            .where((item) => item is Map)
            .map<Map<String, dynamic>>((item) {
          return {
            'id': int.tryParse(item['id']?.toString() ?? ''),
            'qty_type': item['qty_type']?.toString() ?? '',
          };
        }).where((item) =>
        item['id'] != null &&
            item['qty_type'].toString().isNotEmpty
        ).toList();

        return true;
      }

      quantityTypeErrorMessage = data is Map
          ? data['message']?.toString() ?? 'Quantity type loading failed'
          : 'Quantity type loading failed';

      return false;

    } catch (e) {
      quantityTypeErrorMessage = 'Something went wrong: $e';

      debugPrint('Quantity Type Error: $e');

      return false;

    } finally {
      isQuantityTypeLoading = false;
      notifyListeners();
    }
  }

  // RESTAURANT INFORMATION API

  Future<bool> saveRestaurantInformation({
    required String restaurantName,
    required String contact,
    required String password,
    required String passwordConfirmation,
    required String owner,
    required String email,
    required String days,
    required String openingTime,
    required String closingTime,
    required int state,
    required int city,
    required String latitude,
    required String longitude,
    required String restaurantAddress,
    required String restaurantImage,
    required String restaurantLogo,
  }) async {
    if (testAuthToken.isEmpty) {
      restaurantInfoErrorMessage = 'Please login again';
      return false;
    }

    isRestaurantInfoLoading = true;
    restaurantInfoErrorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.restaurantInformationApi(
        token: testAuthToken,
        restaurantId: testRestaurantId,
        restaurantName: restaurantName,
        contact: contact,
        password: password,
        passwordConfirmation: passwordConfirmation,
        restaurantType: '1',
        owner: owner,
        email: email,
        days: days,
        openingTime: openingTime,
        closingTime: closingTime,
        state: state,
        city: city,
        latitude: latitude,
        longitude: longitude,
        restaurantAddress: restaurantAddress,
        restaurantImage: restaurantImage,
        restaurantLogo: restaurantLogo,
      );

      debugPrint(
        'Restaurant Information Status Code: ${response.statusCode}',
      );

      debugPrint(
        'Restaurant Information Response: ${response.body}',
      );

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data is Map &&
          data['success'] == true) {
        return true;
      }

      restaurantInfoErrorMessage = data is Map
          ? data['message']?.toString() ??
          'Restaurant information save failed'
          : 'Restaurant information save failed';

      return false;
    } catch (e) {
      restaurantInfoErrorMessage = 'Something went wrong: $e';

      debugPrint('Restaurant Information Error: $e');

      return false;
    } finally {
      isRestaurantInfoLoading = false;
      notifyListeners();
    }
  }

  // LOGOUT API
  bool isLogoutLoading = false;
  String? logoutErrorMessage;

  Future<bool> logoutUser() async {
    if (authToken == null || authToken!.isEmpty) {
      logoutErrorMessage = 'Please login again';
      return false;
    }

    isLogoutLoading = true;
    logoutErrorMessage = null;
    notifyListeners();

    try {
      final currentDeviceId = await getDeviceId();

      final response = await ApiService.restaurantLogoutApi(
        token: authToken!,
        deviceId: currentDeviceId,
      );

      debugPrint('Logout Status Code: ${response.statusCode}');
      debugPrint('Logout Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data is Map &&
          data['success'] == true) {

        // Login session clear karein
        authToken = null;
        restaurantId = null;

        // Purane menu data IDs bhi clear karein
        menuImageId = null;
        menuFoodDetailId = null;

        return true;
      }

      logoutErrorMessage = data is Map
          ? data['message']?.toString() ?? 'Logout failed'
          : 'Logout failed';

      return false;
    } catch (e) {
      logoutErrorMessage = 'Something went wrong: $e';
      debugPrint('Logout Error: $e');
      return false;
    } finally {
      isLogoutLoading = false;
      notifyListeners();
    }
  }



  // ==========================================================
  // FASHION PARTNER - VARIABLES
  // ==========================================================

  // Dashboard Services API Data
  List<Map<String, dynamic>> dashboardServices = [];
  bool isDashboardLoading = false;
  String? dashboardError;

  // Fashion Partner login/profile data
  String? signupId;
  String? profileId;
  String? bearerToken;
  String? productId;
  String? selectedCategoryName;
  String? selectedSubcategoryName;
  String? ownerName;
  String? mobileNumber;
  String? email;

  // Fashion product images
  List<String> productImages = [];

  // Fashion product selected colors and sizes
  List<String> selectedProductColors = [];
  List<String> selectedProductSizes = [];

  // Fashion API fetched variant data
  List<String> availableProductColors = [];
  List<String> availableProductSizes = [];
  List<Map<String, dynamic>> productVariants = [];
  String selectedVariantType = 'colour_size';

  // Fashion final product API response
  Map<String, dynamic> finalProductData = {};

  // Fashion Step 8 saved product preview data
  Map<String, dynamic> productPreviewData = {};

  // Fashion product color map
  Map<String, String> productColorHexMap = {};

  // ==========================================================
  // FASHION PARTNER - DASHBOARD SERVICES API
  // ==========================================================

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
        Uri.parse('https://dizitalcodes.com/api/v1/fashion/partner-dashboard'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('Fashion Dashboard API Status: ${response.statusCode}');
      debugPrint('Fashion Dashboard API Response: ${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Dashboard API failed: ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map ||
          decoded['success'] != true ||
          decoded['data'] is! List) {
        throw Exception('Invalid dashboard response.');
      }

      dashboardServices = (decoded['data'] as List)
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      debugPrint('Fashion Dashboard Services Loaded: ${dashboardServices.length}');
    } catch (e) {
      debugPrint('Fashion Dashboard API Error: $e');
      dashboardError = 'Unable to load services.';
    } finally {
      isDashboardLoading = false;
      notifyListeners();
    }
  }

  // ==========================================================
  // FASHION PARTNER - USER / PROFILE DATA
  // ==========================================================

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

  // ==========================================================
  // FASHION PARTNER - PRODUCT DATA / VARIANTS
  // ==========================================================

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

  void setProductImages(List<String> images) {
    productImages = List<String>.from(images);
    notifyListeners();
  }

  void setSelectedProductVariants({
    required List<String> colors,
    required List<String> sizes,
  }) {
    selectedProductColors = List<String>.from(colors);
    selectedProductSizes = List<String>.from(sizes);
    notifyListeners();
  }

  void updateSelectedVariants({
    required List<String> colors,
    required List<String> sizes,
  }) {
    selectedProductColors = List<String>.from(colors);
    selectedProductSizes = List<String>.from(sizes);
    notifyListeners();
  }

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

  void setSelectedVariantType(String type) {
    selectedVariantType = type;
    notifyListeners();
  }

  // ==========================================================
  // FASHION PARTNER - PRODUCT PREVIEW / FINAL RESPONSE
  // ==========================================================

  void setProductPreviewData(Map<String, dynamic> data) {
    productPreviewData = Map<String, dynamic>.from(data);

    final List<String> serverImages = [];
    final primaryImage = data['primary_image'];

    if (primaryImage != null && primaryImage.toString().isNotEmpty) {
      serverImages.add(primaryImage.toString());
    }

    final multipleImages = data['multiple_images'];

    if (multipleImages is List) {
      serverImages.addAll(
        multipleImages
            .where((image) => image != null && image.toString().isNotEmpty)
            .map((image) => image.toString()),
      );
    }

    if (serverImages.isNotEmpty) {
      productImages = serverImages;
    }

    notifyListeners();
  }

  void setFinalProductData(Map<String, dynamic> data) {
    finalProductData = Map<String, dynamic>.from(data);

    final primaryImage = data['primary_image'];
    final multipleImages = data['multiple_images'];
    final List<String> serverImages = [];

    if (primaryImage != null && primaryImage.toString().isNotEmpty) {
      serverImages.add(primaryImage.toString());
    }

    if (multipleImages is List) {
      serverImages.addAll(
        multipleImages
            .where((image) => image != null && image.toString().isNotEmpty)
            .map((image) => image.toString()),
      );
    }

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

    final updatedColors = List<String>.from(selectedProductColors);
    if (!updatedColors.contains(name)) {
      updatedColors.add(name);
    }

    selectedProductColors = updatedColors;
    notifyListeners();
  }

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

}
