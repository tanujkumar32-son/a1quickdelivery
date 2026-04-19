import 'package:aigohms_delivery/features/forgot_password/controllers/forgot_password_controller.dart';
import 'package:aigohms_delivery/helper/route_helper.dart';
import 'package:aigohms_delivery/util/dimensions.dart';
import 'package:aigohms_delivery/util/images.dart';
import 'package:aigohms_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:aigohms_delivery/common/widgets/custom_button_widget.dart';
import 'package:aigohms_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgetPassScreen extends StatefulWidget {
  const ForgetPassScreen({super.key});

  @override
  State<ForgetPassScreen> createState() => _ForgetPassScreenState();
}

class _ForgetPassScreenState extends State<ForgetPassScreen> {
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose(); // ✅ memory leak fix
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: 'forgot_password'.tr),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: SizedBox(
              width: MediaQuery.of(context).size.width, // ✅ responsive fix
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(Images.forgot, height: 220),
                  const SizedBox(height: 20),

                  /// ✅ Email Input Field
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: 'email'.tr,
                      hintText: 'enter_email'.tr,
                      border: const OutlineInputBorder(),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Image.asset(
                          Images.mail,
                          width: 22,
                          height: 22,
                        ),
                      ),
                    ),
                    onSubmitted: (text) =>
                        GetPlatform.isWeb ? _forgetPass() : null,
                  ),

                  const SizedBox(height: Dimensions.paddingSizeLarge),

                  /// ✅ Button with loading protection
                  GetBuilder<ForgotPasswordController>(
                    builder: (controller) {
                      return controller.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : CustomButtonWidget(
                              buttonText: 'next'.tr,
                              onPressed: () {
                                if (!controller.isLoading) {
                                  _forgetPass();
                                }
                              },
                            );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _forgetPass() {
    FocusScope.of(context).unfocus(); // ✅ keyboard hide

    String email = _emailController.text.trim();

    /// ✅ Validation
    if (email.isEmpty) {
      showCustomSnackBar('enter_email'.tr);
      return;
    } else if (!GetUtils.isEmail(email)) {
      showCustomSnackBar('invalid_email'.tr);
      return;
    }

    /// ✅ API Call
    Get.find<ForgotPasswordController>()
        .forgetPasswordEmail(email)
        .then((status) {
      if (status != null && status.isSuccess) {
        Get.toNamed(
          RouteHelper.getVerificationRoute(email, isEmail: true),
        );
      } else {
        showCustomSnackBar(status?.message ?? 'Something went wrong');
      }
    }).catchError((error) {
      showCustomSnackBar('Server error, try again later');
    });
  }
}