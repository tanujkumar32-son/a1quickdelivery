import 'package:aigohms_delivery/common/models/response_model.dart';
import 'package:aigohms_delivery/features/profile/domain/models/profile_model.dart';

abstract class ForgotPasswordServiceInterface {
  Future<ResponseModel> changePassword(ProfileModel userInfoModel, String password);

  Future<ResponseModel> forgetPassword(String? phone);

  // ✅ NEW METHOD (email-based)
  Future<ResponseModel> forgetPasswordEmail(String email, {String phone});

  Future<ResponseModel> verifyToken(String email, String token);

  Future<ResponseModel> resetPassword(
    String? resetToken,
    String email,
    String password,
    String confirmPassword,
  );

  Future<ResponseModel> verifyFirebaseOtp({
    required String phoneNumber,
    required String session,
    required String otp,
  });
}
