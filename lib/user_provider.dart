
import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  String? signupId;
  String? profileId;
  String? bearerToken;
  String? productId;

  String? ownerName;
  String? mobileNumber;
  String? email;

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
    productId = null;

    notifyListeners();
  }

  void setProductId(String id) {
    productId = id;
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

    notifyListeners();
  }
}
