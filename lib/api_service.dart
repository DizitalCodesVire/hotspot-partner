import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
class ApiService {

// LOGIN API
  static Future<http.Response> loginApi({
    required String contact,
    required String password,
    required String deviceId,
    bool forceLogoutExisting = false,
  }) async {
    final url = Uri.parse(
      'https://dizitalcodes.com/api/v1/login',
    );

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'role_id': 5,
        'contact': contact,
        'password': password,
        'device_id': deviceId,
        'force_logout_existing': forceLogoutExisting,
        'fcm_key': 'rghgrtucvffhfdhgfghfghdjhrfh',
      }),
    );

    return response;
  }

// MENU IMAGE API
  static Future<http.Response> menuImageApi({
    required String token,
    required int restaurantId,
    required List<XFile> images,
    XFile? video,
  }) async {
    final url = Uri.parse(
      'https://dizitalcodes.com/api/v1/menu-image',
    );

    // Sabhi images ko parallel mein compress aur Base64 convert karein
    final List<String> convertedImages = await Future.wait(
      images.map((image) => _imageToBase64(image)),
    );

    // First image = product_image
    final String primaryImage = convertedImages.first;

    // Remaining images = multiple_images
    final List<String> multipleImages = convertedImages.skip(1).toList();

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'restaurant_id': restaurantId,
        'product_image': primaryImage,
        'multiple_images': multipleImages,
        'video': video == null ? '' : await _videoToBase64(video),
      }),
    );

    return response;
  }


  // CATEGORY LIST API
  static Future<http.Response> categoryListApi({
    required String token,
    required int restaurantId,
  }) async {
    final url = Uri.parse(
      'https://dizitalcodes.com/api/v1/category-list',
    );

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'restaurant_id': restaurantId,
      }),
    );

    return response;
  }

  // MENU FOOD DETAIL API
  static Future<http.Response> menuFoodDetailApi({
    required String token,
    required int id,
    required String foodType,

    required int categoryId,
    required String productName,
    required String makingTime,
    required String spicyStatus,
    required String description,
  }) async {
    final url = Uri.parse(
      'https://dizitalcodes.com/api/v1/menu-food-detail',
    );

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'id': id,
        'food_type': foodType,
        'category_id': categoryId,
        'product_name': productName,
        'making_time': makingTime,
        'spicy_status': spicyStatus,
        'description': description,
      }),
    );

    return response;
  }

  // MENU CUSTOMIZATION API
  static Future<http.Response> menuCustomizationApi({
    required String token,
    required int id,
    required int customization,
  }) async {
    final url = Uri.parse(
      'https://dizitalcodes.com/api/v1/menu-customization',
    );

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'id': id,
        'customization': customization,
      }),
    );

    return response;
  }

  // MENU ADDONS API
  static Future<http.Response> menuAddonsApi({
    required String token,
    required int menuId,
    required String otherItem,
    required String otherPrice,
    required String otherFoodType,
    required String otherGstCategory,
    required String otherGstLiability,
    required String otherGst,
    required int includeItemPrice,
  }) async {
    final url = Uri.parse(
      'https://dizitalcodes.com/api/v1/menu-addons',
    );

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'menu_id': menuId,
        'other_item': otherItem,
        'other_price': otherPrice,
        'other_food_type': otherFoodType,
        'other_gst_category': otherGstCategory,
        'other_gst_liability': otherGstLiability,
        'other_gst': otherGst,
        'include_item_price': includeItemPrice,
      }),
    );

    return response;
  }

  // ADD-ONS DETAILS API
  static Future<http.Response> addonsDetailsApi({
    required String token,
    required int restaurantId,
  }) async {
    final url = Uri.parse(
      'https://dizitalcodes.com/api/v1/add-ons-details',
    );

    return await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'restaurant_id': restaurantId,
      }),
    );
  }

  // SELECTED ADD-ONS ITEM API
  static Future<http.Response> selectedAddonsItemApi({
    required String token,
    required int menuId,
  }) async {
    final url = Uri.parse(
      'https://dizitalcodes.com/api/v1/selected-add-ons-item',
    );

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'menu_id': menuId,
      }),
    );

    return response;
  }

  // MENU PRICING API
  static Future<http.Response> menuPricingApi({
    required String token,
    required int menuId,
    required List<Map<String, dynamic>> prices,
  }) async {
    final url = Uri.parse(
      'https://dizitalcodes.com/api/v1/menu-pricing',
    );

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'id': menuId,
        'prices': prices,
      }),
    );

    return response;
  }

  // IMAGE KO BASE64 DATA URI MEIN CONVERT KARNA
  // Compress image and convert to Base64
  static Future<String> _imageToBase64(XFile image) async {
    final bytes = await image.readAsBytes();

    final compressedBytes =
    await FlutterImageCompress.compressWithList(
      bytes,
      minWidth: 1280,
      minHeight: 1280,
      quality: 70,
      format: CompressFormat.jpeg,
    );

    return 'data:image/jpeg;base64,${base64Encode(compressedBytes)}';
  }

// VIDEO TO BASE64
static Future<String> _videoToBase64(XFile video) async {
final bytes = await video.readAsBytes();

final extension = video.name.split('.').last.toLowerCase();

String mimeType = 'video/mp4';

if (extension == 'mov') {
mimeType = 'video/quicktime';
} else if (extension == 'avi') {
mimeType = 'video/x-msvideo';
} else if (extension == 'webm') {
mimeType = 'video/webm';
}

return 'data:$mimeType;base64,${base64Encode(bytes)}';
}

// MENU TIMING API
  static Future<http.Response> menuTimingApi({
    required String token,
    required int id,
    required int itemTiming,
    required String startTime,
    required String endTime,
    required List<Map<String, dynamic>> days,
  }) async {
    final url = Uri.parse(
      'https://dizitalcodes.com/api/v1/menu-timing',
    );

    return await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'id': id,
        'item_timing': itemTiming,
        'start_time': startTime,
        'end_time': endTime,
        'days': days,
      }),
    );
  }
// QUANTITY TYPE DETAILS API

  static Future<http.Response> quantityTypeDetailsApi({
    required String token,
  }) async {
    final url = Uri.parse(
      'https://dizitalcodes.com/api/v1/quantity-type-details',
    );

    return await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

// RESTAURANT INFORMATION API

  static Future<http.Response> restaurantInformationApi({
    required String token,
    required int restaurantId,
    required String restaurantName,
    required String contact,
    required String password,
    required String passwordConfirmation,
    required String restaurantType,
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
    final url = Uri.parse(
      'https://dizitalcodes.com/api/v1/restaurant-information',
    );

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'restaurant_id': restaurantId,
        'role_id': 5,
        'restaurent_name': restaurantName,
        'contact': contact,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'home_status': 0, // 0->Restaurant, 1->Home Made, 2->Tiffin Service
        'restaurant_type': '1', // 1->Main, 2->Branch
        'state': state,
        'city': city,
        'owner': owner,
        'emailid': email,
        'days': days,
        'opening_time': openingTime,
        'closing_time': closingTime,
        'latitude': latitude,
        'longitude': longitude,
        'restaurent_address': restaurantAddress,
        'service_category': 'EATS',
        'restaurant_image': restaurantImage,
        'restaurant_logo': restaurantLogo,
      }),
    );

    return response;
  }

// RESTAURANT LOGOUT API
  static Future<http.Response> restaurantLogoutApi({
    required String token,
    required String deviceId,
  }) async {
    final url = Uri.parse(
      'https://dizitalcodes.com/api/v1/restaurant-logout',
    );

    return await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'device_id': deviceId,
      }),
    );
  }

}