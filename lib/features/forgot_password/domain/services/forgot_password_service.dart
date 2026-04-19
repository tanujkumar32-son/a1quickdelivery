import 'package:aigohms_delivery/common/models/response_model.dart';
import 'package:aigohms_delivery/features/forgot_password/domain/repositories/forgot_password_repository_interface.dart';
import 'package:aigohms_delivery/features/forgot_password/domain/services/forgot_password_service_interface.dart';
import 'package:aigohms_delivery/features/profile/domain/models/profile_model.dart';

class ForgotPasswordService implements ForgotPasswordServiceInterface {
  final ForgotPasswordRepositoryInterface forgotPasswordRepositoryInterface;

  ForgotPasswordService({required this.forgotPasswordRepositoryInterface});

  @override
  Future<ResponseModel> changePassword(ProfileModel userInfoModel, String password) async {
    return await forgotPasswordRepositoryInterface.changePassword(userInfoModel, password);
  }

  // PHONE Forgot Password
  @override
  Future<ResponseModel> forgetPassword(String? phone) async {
    return await forgotPasswordRepositoryInterface.forgetPassword(phone);
  }

  // EMAIL Forgot Password  (NEW)
  @override
  Future<ResponseModel> forgetPasswordEmail(String email, {String phone = ""}) async {
    return await forgotPasswordRepositoryInterface.forgetPasswordEmail(email, phone: phone);
  }

  @override
  Future<ResponseModel> verifyToken(String email, String token) async {
    return await forgotPasswordRepositoryInterface.verifyToken(email, token);
  }

  @override
  Future<ResponseModel> verifyFirebaseOtp({
    required String phoneNumber,
    required String session,
    required String otp,
  }) async {
    return await forgotPasswordRepositoryInterface.verifyFirebaseOtp(
      phoneNumber: phoneNumber,
      session: session,
      otp: otp,
    );
  }

  @override
  Future<ResponseModel> resetPassword(
      String? resetToken, String email, String password, String confirmPassword) async {
    return await forgotPasswordRepositoryInterface.resetPassword(
      resetToken,
      email,
      password,
      confirmPassword,
    );
  }
}
