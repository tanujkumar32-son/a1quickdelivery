import 'dart:async';
import 'package:aigohms_delivery/features/splash/controllers/splash_controller.dart';
import 'package:aigohms_delivery/features/forgot_password/controllers/forgot_password_controller.dart';
import 'package:aigohms_delivery/helper/route_helper.dart';
import 'package:aigohms_delivery/util/dimensions.dart';
import 'package:aigohms_delivery/util/styles.dart';
import 'package:aigohms_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:aigohms_delivery/common/widgets/custom_button_widget.dart';
import 'package:aigohms_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:aigohms_delivery/util/images.dart';

class VerificationScreen extends StatefulWidget {
  final String? numberOrEmail;
  final String? firebaseSession;
  final bool isEmail;

  const VerificationScreen({
    super.key,
    required this.numberOrEmail,
    this.firebaseSession,
    this.isEmail = false,
  });

  @override
  VerificationScreenState createState() => VerificationScreenState();
}

class VerificationScreenState extends State<VerificationScreen> {
  String? _numberOrEmail;
  Timer? _timer;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    _numberOrEmail = widget.numberOrEmail!;
    _startTimer();
  }

  void _startTimer() {
    _seconds = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _seconds--;
      if (_seconds == 0) {
        timer.cancel();
        _timer?.cancel();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _showSuccessDialog(ForgotPasswordController controller) {
    Get.defaultDialog(
      title: "Success",
      middleText: "OTP Verified Successfully",
      barrierDismissible: false,
      textConfirm: "Continue",
      confirmTextColor: Colors.white,
      onConfirm: () {
        Get.back();
        Get.toNamed(
          RouteHelper.getResetPasswordRoute(
            _numberOrEmail,
            controller.verificationCode,
            'reset-password',
            isEmail: widget.isEmail,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
        title: widget.isEmail
            ? 'email_verification'.tr
            : 'phone_verification'.tr,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: SizedBox(
              width: 1170,
              child: GetBuilder<ForgotPasswordController>(
                builder: (forgotPasswordController) {
                  return Column(
                    children: [
                      Image.asset(Images.logo, height: 200),
                      const SizedBox(height: 20),

                      Get.find<SplashController>().configModel!.demo!
                          ? Text('for_demo_purpose'.tr, style: robotoRegular)
                          : RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: widget.isEmail
                                        ? 'enter_the_verification_sent_to_email'.tr
                                        : 'enter_the_verification_sent_to'.tr,
                                    style: robotoRegular.copyWith(
                                      color: Theme.of(context).disabledColor,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' $_numberOrEmail',
                                    style: robotoMedium.copyWith(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyLarge!
                                          .color,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeDefault,
                          vertical: 35,
                        ),
                        child: PinCodeTextField(
                          length: 6,
                          appContext: context,
                          keyboardType: TextInputType.number,
                          animationType: AnimationType.slide,
                          pinTheme: PinTheme(
                            shape: PinCodeFieldShape.box,
                            fieldHeight: 60,
                            fieldWidth: 50,
                            borderWidth: 1,
                            borderRadius: BorderRadius.circular(
                                Dimensions.radiusSmall),
                                selectedColor: Colors.blue,
                                activeColor: Colors.green,
                                inactiveColor: Colors.grey,

                                selectedFillColor: Colors.white,
                                activeFillColor: Colors.white,
                                inactiveFillColor: Colors.white,
                          ),
                          animationDuration:
                              const Duration(milliseconds: 300),
                          backgroundColor: Colors.transparent,
                          enableActiveFill: true,
                          onChanged: forgotPasswordController
                              .updateVerificationCode,
                        ),
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'did_not_receive_the_code'.tr,
                            style: robotoRegular.copyWith(
                              color: Theme.of(context).disabledColor,
                            ),
                          ),
                          TextButton(
                            onPressed: _seconds < 1
                                ? () async {
                                    if (widget.isEmail) {
                                      await forgotPasswordController
                                          .forgetPasswordEmail(
                                              _numberOrEmail!);
                                    } else {
                                      await forgotPasswordController
                                          .forgetPassword(_numberOrEmail!);
                                    }
                                    _startTimer();
                                    showCustomSnackBar(
                                      'resend_code_successful'.tr,
                                      isError: false,
                                    );
                                  }
                                : null,
                            child: Text(
                              '${'resend'.tr}${_seconds > 0 ? ' ($_seconds)' : ''}',
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      forgotPasswordController.verificationCode.length == 6
                          ? CustomButtonWidget(
                              buttonText: 'verify'.tr,
                              onPressed: () {
                                if (!widget.isEmail &&
                                    widget.firebaseSession != null) {
                                  forgotPasswordController
                                      .verifyFirebaseOtp(
                                    phoneNumber: _numberOrEmail!,
                                    session: widget.firebaseSession!,
                                    otp: forgotPasswordController
                                        .verificationCode,
                                  )
                                      .then((value) {
                                    if (value.isSuccess) {
                                      _showSuccessDialog(
                                          forgotPasswordController);
                                    } else {
                                      showCustomSnackBar(value.message);
                                    }
                                  });
                                } else {
                                  forgotPasswordController
                                      .verifyToken(_numberOrEmail)
                                      .then((value) {
                                    if (value.isSuccess) {
                                      _showSuccessDialog(
                                          forgotPasswordController);
                                    } else {
                                      showCustomSnackBar(value.message);
                                    }
                                  });
                                }
                              },
                            )
                          : const SizedBox.shrink(),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}