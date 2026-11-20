import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  String? signupId;
  String? profileId;
  String? bearerToken;
  String? productId;

  String? ownerName;
  String? mobileNumber;
  String? email;

  // Product images
  List<String> productImages = [];

  // Final product API response
  Map<String, dynamic> finalProductData = {};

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

  // Images ki list update karne ke liye
  void setProductImages(List<String> images) {
    productImages = List<String>.from(images);
    notifyListeners();
  }

  // Final API response save karne ke liye
  void setFinalProductData(Map<String, dynamic> data) {
    finalProductData = Map<String, dynamic>.from(data);

    final primaryImage = data['primary_image'];
    final multipleImages = data['multiple_images'];

    productImages = [
      if (primaryImage != null &&
          primaryImage.toString().isNotEmpty)
        primaryImage.toString(),

      if (multipleImages is List)
        ...multipleImages.map((image) => image.toString()),
    ];

    notifyListeners();
  }

  void clearProductData() {
    productImages = [];
    finalProductData = {};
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
}
