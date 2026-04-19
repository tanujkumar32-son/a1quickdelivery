import 'package:aigohms_delivery/common/widgets/custom_asset_image_widget.dart';
import 'package:aigohms_delivery/features/auth/controllers/auth_controller.dart';
import 'package:aigohms_delivery/features/auth/widgets/pass_view_widget.dart';
import 'package:aigohms_delivery/features/forgot_password/controllers/forgot_password_controller.dart';
import 'package:aigohms_delivery/features/profile/controllers/profile_controller.dart';
import 'package:aigohms_delivery/features/profile/domain/models/profile_model.dart';
import 'package:aigohms_delivery/helper/route_helper.dart';
import 'package:aigohms_delivery/util/dimensions.dart';
import 'package:aigohms_delivery/util/images.dart';
import 'package:aigohms_delivery/util/styles.dart';
import 'package:aigohms_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:aigohms_delivery/common/widgets/custom_button_widget.dart';
import 'package:aigohms_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:aigohms_delivery/common/widgets/custom_text_field_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NewPassScreen extends StatefulWidget {
  final String? resetToken;
  final String? email;
  final bool fromPasswordChange;
  final bool isEmail;

  const NewPassScreen({
    super.key,
    required this.resetToken,
    required this.email,
    required this.fromPasswordChange,
    this.isEmail = false,
  });

  @override
  State<NewPassScreen> createState() => _NewPassScreenState();
}

class _NewPassScreenState extends State<NewPassScreen> {
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final FocusNode _newPasswordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (Get.find<AuthController>().showPassView) {
      Get.find<AuthController>().showHidePass();
    }
  }

  /// 🔥 SUCCESS POPUP
  void _showSuccessDialog() {
    Get.defaultDialog(
      title: "Success",
      middleText: "Password reset successfully",
      barrierDismissible: false,
      textConfirm: "Login",
      confirmTextColor: Colors.white,
      onConfirm: () {
        Get.back();
        Get.offAllNamed(RouteHelper.getSignInRoute());
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
          title: widget.fromPasswordChange
              ? 'change_password'.tr
              : 'reset_password'.tr),
      body: GetBuilder<AuthController>(builder: (authController) {
        return Column(children: [

          /// 🔹 FORM
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                margin: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                padding: const EdgeInsets.only(
                  left: Dimensions.paddingSizeSmall,
                  right: Dimensions.paddingSizeSmall,
                  top: Dimensions.paddingSizeDefault,
                  bottom: 45,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 5)
                  ],
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [

                  const CustomAssetImageWidget(
                    image: Images.changePasswordBgImage,
                    height: 145,
                    width: 160,
                  ),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  /// 🔹 TEXT
                  widget.fromPasswordChange
                      ? SizedBox(
                          width: context.width * 0.6,
                          child: Text(
                            'please_enter_your_new_password_and_confirm_password'.tr,
                            style: robotoRegular.copyWith(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.color
                                  ?.withValues(alpha: 0.5),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : Column(
                          children: [
                            Text('verification_is_successful'.tr,
                                style: robotoBold),
                            const SizedBox(height: 5),
                            Text('please_set_your_new_password'.tr,
                                style: robotoRegular.copyWith(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.color
                                      ?.withValues(alpha: 0.5),
                                )),
                          ],
                        ),

                  const SizedBox(height: 35),

                  /// 🔹 NEW PASSWORD
                  CustomTextFieldWidget(
                    hintText: 'new_password'.tr,
                    controller: _newPasswordController,
                    focusNode: _newPasswordFocus,
                    nextFocus: _confirmPasswordFocus,
                    inputType: TextInputType.visiblePassword,
                    isPassword: true,
                    prefixIcon: Icons.lock,
                    onChanged: (value) {
                      if (!authController.showPassView && value.isNotEmpty) {
                        authController.showHidePass();
                      }
                      if (value.isEmpty && authController.showPassView) {
                        authController.showHidePass();
                      }
                      authController.validPassCheck(value);
                    },
                  ),

                  authController.showPassView
                      ? const Align(
                          alignment: Alignment.centerLeft,
                          child: PassViewWidget())
                      : const SizedBox(),

                  const SizedBox(height: 35),

                  /// 🔹 CONFIRM PASSWORD
                  CustomTextFieldWidget(
                    hintText: 'confirm_password'.tr,
                    controller: _confirmPasswordController,
                    focusNode: _confirmPasswordFocus,
                    inputType: TextInputType.visiblePassword,
                    isPassword: true,
                    prefixIcon: Icons.lock,
                    onChanged: (text) => setState(() {}),
                  ),
                ]),
              ),
            ),
          ),

          /// 🔹 BUTTON
          GetBuilder<ForgotPasswordController>(
            builder: (forgotPasswordController) {
              return SafeArea(
                child: Container(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 5)
                    ],
                  ),
                  child: !forgotPasswordController.isLoading
                      ? CustomButtonWidget(
                          buttonText: 'done'.tr,
                          onPressed: () =>
                              _resetPassword(authController, forgotPasswordController),
                        )
                      : const Center(child: CircularProgressIndicator()),
                ),
              );
            },
          ),
        ]);
      }),
    );
  }

  /// 🔥 RESET PASSWORD FUNCTION
  void _resetPassword(
      AuthController authController,
      ForgotPasswordController forgotPasswordController) {

    String password = _newPasswordController.text.trim();
    String confirmPassword = _confirmPasswordController.text.trim();

    if (password.isEmpty) {
      showCustomSnackBar('enter_password'.tr);

    } else if (password.length < 8) {
      showCustomSnackBar('password_should_be'.tr);

    } else if (password != confirmPassword) {
      showCustomSnackBar('password_does_not_matched'.tr);

    } else if (!authController.spatialCheck ||
        !authController.lowercaseCheck ||
        !authController.uppercaseCheck ||
        !authController.numberCheck ||
        !authController.lengthCheck) {
      showCustomSnackBar('provide_valid_password'.tr);

    } else {

      if (widget.fromPasswordChange) {

        ProfileModel user =
            Get.find<ProfileController>().profileModel!;
        forgotPasswordController.changePassword(user, password);

      } else {

        forgotPasswordController
            .resetPassword(
                widget.resetToken,
                widget.email ?? "",
                password,
                confirmPassword)
            .then((value) {

          if (value.isSuccess) {
            _showSuccessDialog(); // ✅ popup for BOTH email & phone
          } else {
            showCustomSnackBar(value.message);
          }

        });
      }
    }
  }
}