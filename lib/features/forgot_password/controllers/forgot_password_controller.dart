import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:aigohms_delivery/features/profile/domain/models/profile_model.dart';
import 'package:aigohms_delivery/common/models/response_model.dart';
import 'package:aigohms_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:get/get.dart';
import 'package:aigohms_delivery/features/forgot_password/domain/services/forgot_password_service_interface.dart';
import 'package:aigohms_delivery/helper/route_helper.dart';

class ForgotPasswordController extends GetxController implements GetxService {
  final ForgotPasswordServiceInterface forgotPasswordServiceInterface;
  ForgotPasswordController({required this.forgotPasswordServiceInterface});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _verificationCode = '';
  String get verificationCode => _verificationCode;

  // ✅ SAFE UPDATE METHOD
  void _safeUpdate() {
    Future.microtask(() {
      update();
    });
  }

  // ===================== CHANGE PASSWORD =====================
  Future<bool> changePassword(ProfileModel updatedUserModel, String password) async {
    _isLoading = true;
    _safeUpdate();

    ResponseModel responseModel =
        await forgotPasswordServiceInterface.changePassword(updatedUserModel, password);

    _isLoading = false;

    if (responseModel.isSuccess) {
      Get.back();
      showCustomSnackBar(responseModel.message, isError: false);
    } else {
      showCustomSnackBar(responseModel.message, isError: true);
    }

    _safeUpdate();
    return responseModel.isSuccess;
  }

  // ===================== PHONE =====================
  Future<ResponseModel> forgetPassword(String phone) async {
    _isLoading = true;
    _safeUpdate();

    ResponseModel responseModel =
        await forgotPasswordServiceInterface.forgetPassword(phone);

    _isLoading = false;
    _safeUpdate();

    return responseModel;
  }

  // ===================== EMAIL =====================
  Future<ResponseModel> forgetPasswordEmail(String email, {String phone = ""}) async {
    _isLoading = true;
    _safeUpdate();

    ResponseModel responseModel =
        await forgotPasswordServiceInterface.forgetPasswordEmail(email, phone: phone);

    _isLoading = false;
    _safeUpdate();

    return responseModel;
  }

  // ===================== VERIFY TOKEN =====================
  Future<ResponseModel> verifyToken(String? number) async {
    _isLoading = true;
    _safeUpdate();

    ResponseModel responseModel =
        await forgotPasswordServiceInterface.verifyToken(number!, _verificationCode);

    _isLoading = false;
    _safeUpdate();

    return responseModel;
  }

  // ===================== FIREBASE OTP =====================
  Future<ResponseModel> verifyFirebaseOtp({
    required String phoneNumber,
    required String session,
    required String otp,
  }) async {
    _isLoading = true;
    _safeUpdate();

    ResponseModel responseModel =
        await forgotPasswordServiceInterface.verifyFirebaseOtp(
      phoneNumber: phoneNumber,
      session: session,
      otp: otp,
    );

    _isLoading = false;
    _safeUpdate();

    return responseModel;
  }

  // ===================== RESET PASSWORD =====================
  Future<ResponseModel> resetPassword(
      String? resetToken, String phone, String password, String confirmPassword) async {
    _isLoading = true;
    _safeUpdate();

    ResponseModel responseModel =
        await forgotPasswordServiceInterface.resetPassword(
      resetToken,
      phone,
      password,
      confirmPassword,
    );

    _isLoading = false;
    _safeUpdate();

    return responseModel;
  }

  // ✅ FIXED FUNCTION (MAIN BUG HERE)
  void updateVerificationCode(String query) {
    _verificationCode = query;
    _safeUpdate(); // ✅ no more crash
  }

  // ===================== FIREBASE PHONE =====================
  Future<void> firebaseVerifyPhoneNumber(String phoneNumber, {bool canRoute = true}) async {
    _isLoading = true;
    _safeUpdate();

    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) {},

      verificationFailed: (FirebaseAuthException e) {
        _isLoading = false;
        _safeUpdate();

        if (e.code == 'invalid-phone-number') {
          showCustomSnackBar('please_submit_a_valid_phone_number'.tr);
        } else {
          showCustomSnackBar(e.message?.replaceAll('_', ' '));
        }
      },

      codeSent: (String vId, int? resendToken) {
        _isLoading = false;
        _safeUpdate();

        if (canRoute) {
          Get.toNamed(RouteHelper.getVerificationRoute(phoneNumber, session: vId));
        }
      },

      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }
}