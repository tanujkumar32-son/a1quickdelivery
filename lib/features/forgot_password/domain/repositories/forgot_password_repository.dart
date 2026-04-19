import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:aigohms_delivery/api/api_client.dart';
import 'package:aigohms_delivery/common/models/response_model.dart';
import 'package:aigohms_delivery/features/profile/domain/models/profile_model.dart';
import 'package:aigohms_delivery/util/app_constants.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aigohms_delivery/features/forgot_password/domain/repositories/forgot_password_repository_interface.dart';

class ForgotPasswordRepository implements ForgotPasswordRepositoryInterface {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  ForgotPasswordRepository({
    required this.apiClient,
    required this.sharedPreferences,
  });

  @override
  Future<ResponseModel> changePassword(ProfileModel userInfoModel, String password) async {
    Response response = await apiClient.postData(
      AppConstants.updateProfileUri,
      {
        '_method': 'put',
        'f_name': userInfoModel.fName,
        'l_name': userInfoModel.lName,
        'email': userInfoModel.email,
        'password': password,
        'token': _getUserToken(),
      },
      handleError: false,
    );

    return response.statusCode == 200
        ? ResponseModel(true, response.body["message"])
        : ResponseModel(false, response.statusText);
  }

  @override
  Future<ResponseModel> forgetPassword(String? phone) async {
    String? deviceToken = await _saveDeviceToken();

    Response response = await apiClient.postData(
      AppConstants.forgetPasswordUri,
      {"phone": phone, "fcm_token": deviceToken},
      handleError: false,
    );

    return response.statusCode == 200
        ? ResponseModel(true, response.body["message"])
        : ResponseModel(false, response.statusText);
  }

  // ✅ NEW: Forgot Password using Email
  @override
  Future<ResponseModel> forgetPasswordEmail(String email, {String phone = ""}) async {
    String? deviceToken = await _saveDeviceToken();
    Map<String, dynamic> body = {
      "phone": "",
      "email": email,
      "fcm_token": deviceToken,
      };

    Response response = await apiClient.postData(
      AppConstants.forgetPasswordUri,   // <-- Make sure this exists
      {"email": email, "fcm_token": deviceToken},
      handleError: false,
    );
    

    return response.statusCode == 200
        ? ResponseModel(true, response.body["message"])
        : ResponseModel(false, response.statusText);
  }

  @override
  Future<ResponseModel> verifyToken(String? email, String token) async {
    Response response = await apiClient.postData(
      AppConstants.verifyTokenUri,
      {"email": email, "reset_token": token},
      handleError: false,
    );

    return response.statusCode == 200
        ? ResponseModel(true, response.body["message"])
        : ResponseModel(false, response.statusText);
  }

  @override
  Future<ResponseModel> verifyFirebaseOtp({
    required String phoneNumber,
    required String session,
    required String otp,
  }) async {
    Response response = await apiClient.postData(
      AppConstants.firebaseAuthVerify,
      {
        'sessionInfo': session,
        'phoneNumber': phoneNumber,
        'code': otp,
        'is_reset_token': 1,
      },
    );

    return response.statusCode == 200
        ? ResponseModel(true, response.body["message"])
        : ResponseModel(false, response.statusText);
  }

  @override
  Future<ResponseModel> resetPassword(
    String? resetToken,
    String email,
    String password,
    String confirmPassword,
  ) async {
    Response response = await apiClient.postData(
      AppConstants.resetPasswordUri,
      {
        "_method": "put",
        "email": email,
        "reset_token": resetToken,
        "password": password,
        "confirm_password": confirmPassword,
      },
      handleError: false,
    );

    return response.statusCode == 200
        ? ResponseModel(true, response.body["message"])
        : ResponseModel(false, response.statusText);
  }

  String _getUserToken() {
    return sharedPreferences.getString(AppConstants.token) ?? "";
  }

  Future<String?> _saveDeviceToken() async {
    String? deviceToken = '';

    if (!GetPlatform.isWeb) {
      deviceToken = (await FirebaseMessaging.instance.getToken())!;
    }

    debugPrint('----Device Token----- $deviceToken');
    return deviceToken;
  }

  @override
  Future add(value) => throw UnimplementedError();

  @override
  Future delete(int? id) => throw UnimplementedError();

  @override
  Future get(int? id) => throw UnimplementedError();

  @override
  Future getList() => throw UnimplementedError();

  @override
  Future update(Map<String, dynamic> body) => throw UnimplementedError();
}
