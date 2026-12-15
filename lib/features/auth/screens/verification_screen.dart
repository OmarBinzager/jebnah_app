import 'package:flutter/material.dart';
import 'package:jebnah/features/auth/widgets/auth_hero_scaffold.dart';
import 'package:jebnah/theme/jebnah_design_tokens.dart';
import '../../../common/enums/footer_type_enum.dart';
import '../../../common/models/config_model.dart';
import '../../../common/enums/app_mode_enum.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../features/auth/domain/models/user_log_data.dart';
import '../../../features/auth/enum/from_page_enum.dart';
import '../../../features/auth/enum/verification_type_enum.dart';
import '../../../features/auth/providers/verification_provider.dart';
import '../../../helper/auth_helper.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/email_checker_helper.dart';
import '../../../helper/phone_number_checker_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../main.dart';
import '../../../utill/app_constants.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';
import '../../../common/widgets/custom_button_widget.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';

class VerificationScreen extends StatefulWidget {
  final String userInput;
  final String fromPage;
  final String? session;
  const VerificationScreen({
    super.key,
    this.session,
    required this.userInput,
    required this.fromPage,
  });

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final TextEditingController inputPinTextController = TextEditingController();

  @override
  void initState() {
    final VerificationProvider verificationProvider =
        Provider.of<VerificationProvider>(context, listen: false);
    verificationProvider.startVerifyTimer();
    verificationProvider.updateVerificationCode('', 6, isUpdate: false);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final isPhone = EmailCheckerHelper.isNotValid(widget.userInput);
    final ConfigModel? config = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel;
    final bool isFirebaseOTP = AuthHelper.isFirebaseVerificationEnable(config);
    String userInput = widget.userInput;
    if (!userInput.contains('+') && isPhone) {
      userInput = '+${widget.userInput.replaceAll(' ', '')}';
    }
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: isDesktop
            ? const PreferredSize(
                preferredSize: Size.fromHeight(120),
                child: WebAppBarWidget(),
              )
            : null,
        body: Consumer<VerificationProvider>(
          builder: (context, verificationProvider, child) => Column(
            children: [
              Expanded(
                child: AuthHeroScaffold(
                  title: getTranslated('otp_verification', context),
                  subtitle:
                      '${getTranslated('we_have_sent_verification_code', context)} ${widget.userInput.length > 9 ? '${widget.userInput.substring(0, 6)}****${widget.userInput.substring(widget.userInput.length - 3)}' : widget.userInput}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Verification badge
                      Center(
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: JebnahTokens.greenTint(context),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: JebnahTokens.green.withValues(alpha: 0.25),
                            ),
                          ),
                          padding: const EdgeInsets.all(18),
                          child: Image.asset(
                            isPhone
                                ? Images.phoneVerificationBackgroundIcon
                                : Images.emailVerificationBackgroundIcon,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (AppMode.demo == AppConstants.appMode && !isFirebaseOTP)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: Dimensions.paddingSizeSmall,
                          ),
                          child: Text(
                            getTranslated('for_demo_purpose_use', context),
                            textAlign: TextAlign.center,
                            style: poppinsMedium.copyWith(
                              color: JebnahTokens.textMuted(context),
                            ),
                          ),
                        ),

                      // PIN Code Field
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeSmall,
                          vertical: Dimensions.paddingSizeDefault,
                        ),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: PinCodeTextField(
                            controller: inputPinTextController,
                            length: 6,
                            appContext: context,
                            obscureText: false,
                            enabled: true,
                            keyboardType: TextInputType.number,
                            animationType: AnimationType.fade,
                            textStyle: poppinsSemiBold.copyWith(
                              fontSize: 18,
                              color: JebnahTokens.textPrimary(context),
                            ),
                            pinTheme: PinTheme(
                              shape: PinCodeFieldShape.box,
                              fieldHeight: 52,
                              fieldWidth: 42,
                              borderWidth: 1.5,
                              borderRadius: BorderRadius.circular(12),
                              selectedColor: JebnahTokens.green,
                              selectedFillColor: JebnahTokens.card(context),
                              inactiveFillColor:
                                  JebnahTokens.background(context),
                              inactiveColor: JebnahTokens.border(context),
                              activeColor: JebnahTokens.green,
                              activeFillColor: JebnahTokens.card(context),
                            ),
                            animationDuration: const Duration(
                              milliseconds: 300,
                            ),
                            backgroundColor: Colors.transparent,
                            enableActiveFill: true,
                            onChanged: (query) => verificationProvider
                                .updateVerificationCode(query, 6),
                            beforeTextPaste: (text) {
                              return true;
                            },
                          ),
                        ),
                      ),

                      Consumer<AuthProvider>(
                        builder: (context, authProvider, _) {
                          int? days, hours, minutes, seconds;

                          Duration duration = Duration(
                            seconds: verificationProvider.currentTime ?? 0,
                          );
                          days = duration.inDays;
                          hours = duration.inHours - days * 24;
                          minutes =
                              duration.inMinutes -
                              (24 * days * 60) -
                              (hours * 60);
                          seconds =
                              duration.inSeconds -
                              (24 * days * 60 * 60) -
                              (hours * 60 * 60) -
                              (minutes * 60);

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 4,
                                children: [
                                  Text(
                                    getTranslated(
                                      'did_not_receive_the_code',
                                      context,
                                    ),
                                    style: poppinsMedium.copyWith(
                                      color: JebnahTokens.textMuted(context),
                                    ),
                                  ),
                                  verificationProvider.resendLoadingStatus
                                      ? CustomLoaderWidget(
                                          color: JebnahTokens.green,
                                        )
                                      : TextButton(
                                          onPressed:
                                              verificationProvider.currentTime! >
                                                  0
                                              ? null
                                              : () async {
                                                  if (widget.fromPage !=
                                                      FromPage.forget.name) {
                                                    await verificationProvider
                                                        .sendVerificationCode(
                                                          context,
                                                          config!,
                                                          userInput,
                                                          type: isPhone
                                                              ? VerificationType
                                                                    .phone
                                                                    .name
                                                              : VerificationType
                                                                    .email
                                                                    .name,
                                                          fromPage:
                                                              widget.fromPage,
                                                        );
                                                  } else {
                                                    bool isNumber =
                                                        EmailCheckerHelper.isNotValid(
                                                          userInput,
                                                        );
                                                    if (isNumber &&
                                                        isFirebaseOTP) {
                                                      verificationProvider
                                                          .firebaseVerifyPhoneNumber(
                                                            context,
                                                            userInput,
                                                            widget.fromPage,
                                                            isForgetPassword:
                                                                true,
                                                          );
                                                    } else {
                                                      await authProvider
                                                          .forgetPassword(
                                                            userInput,
                                                            isNumber
                                                                ? VerificationType
                                                                      .phone
                                                                      .name
                                                                : VerificationType
                                                                      .email
                                                                      .name,
                                                          )
                                                          .then((value) {
                                                            verificationProvider
                                                                .startVerifyTimer();
                                                            if (value
                                                                .isSuccess) {
                                                              showCustomSnackBarHelper(
                                                                getTranslated(
                                                                  'resend_code_successful',
                                                                  Get.context!,
                                                                ),
                                                                isError: false,
                                                              );
                                                            } else {
                                                              showCustomSnackBarHelper(
                                                                value.message!,
                                                              );
                                                            }
                                                          });
                                                    }
                                                  }
                                                },
                                          child: Directionality(
                                            textDirection: TextDirection.ltr,
                                            child: Text(
                                              (verificationProvider
                                                              .currentTime !=
                                                          null &&
                                                      verificationProvider
                                                              .currentTime! >
                                                          0)
                                                  ? '${getTranslated('resend', context)} (${minutes > 0 ? '${minutes}m :' : ''}${seconds}s)'
                                                  : getTranslated(
                                                      'resend_it',
                                                      context,
                                                    ),
                                              textAlign: TextAlign.end,
                                              style: poppinsSemiBold.copyWith(
                                                color:
                                                    verificationProvider
                                                                .currentTime !=
                                                            null &&
                                                        verificationProvider
                                                                .currentTime! >
                                                            0
                                                    ? JebnahTokens.textMuted(
                                                        context,
                                                      )
                                                    : JebnahTokens.green,
                                              ),
                                            ),
                                          ),
                                        ),
                                ],
                              ),
                              const SizedBox(height: 28),

                              if (verificationProvider.isEnableVerificationCode &&
                                  !verificationProvider.resendLoadingStatus)
                                CustomButtonWidget(
                                  isLoading:
                                      verificationProvider.isLoading ||
                                      (isFirebaseOTP && authProvider.isLoading),
                                  buttonText: getTranslated('verify', context),
                                  backgroundColor: JebnahTokens.green,
                                  borderRadius: 14,
                                  height: 52,
                                  onPressed: () {
                                    if (widget.fromPage == FromPage.otp.name) {
                                      if (isPhone &&
                                          AuthHelper.isFirebaseVerificationEnable(
                                            config,
                                          )) {
                                        authProvider.firebaseOtpLogin(
                                          context,
                                          phoneNumber: widget.userInput,
                                          session: '${widget.session}',
                                          otp: verificationProvider
                                              .verificationCode,
                                        );
                                      } else if (isPhone &&
                                          AuthHelper.isPhoneVerificationEnable(
                                            config,
                                          )) {
                                        verificationProvider
                                            .verifyPhoneForOtp(userInput)
                                            .then((value) {
                                              final (
                                                responseModel,
                                                tempToken,
                                              ) = value;
                                              if ((responseModel != null &&
                                                      responseModel
                                                          .isSuccess) &&
                                                  tempToken == null) {
                                                if (authProvider
                                                    .isActiveRememberMe) {
                                                  String userCountryCode =
                                                      PhoneNumberCheckerHelper.getCountryCode(
                                                        userInput,
                                                      )!;
                                                  authProvider
                                                      .saveUserNumberAndPassword(
                                                        UserLogData(
                                                          countryCode:
                                                              userCountryCode,
                                                          phoneNumber:
                                                              PhoneNumberCheckerHelper.getPhoneNumber(
                                                                userInput,
                                                                userCountryCode,
                                                              ),
                                                          email: null,
                                                          password: null,
                                                          loginType: FromPage
                                                              .otp
                                                              .name,
                                                        ),
                                                      );
                                                } else {
                                                  authProvider
                                                      .clearUserLogData();
                                                }
                                                RouteHelper.getMainRoute(
                                                  action: RouteAction
                                                      .pushNamedAndRemoveUntil,
                                                );
                                              } else if ((responseModel !=
                                                          null &&
                                                      responseModel
                                                          .isSuccess) &&
                                                  tempToken != null) {
                                                RouteHelper.getOtpRegistration(
                                                  tempToken,
                                                  userInput,
                                                  action: RouteAction
                                                      .pushNamedAndRemoveUntil,
                                                );
                                              }
                                            });
                                      }
                                    } else if (widget.fromPage ==
                                        FromPage.login.name) {
                                      if (AuthHelper.isCustomerVerificationEnable(
                                        config,
                                      )) {
                                        if (isPhone && isFirebaseOTP) {
                                          authProvider.firebaseOtpLogin(
                                            context,
                                            phoneNumber: userInput,
                                            session: '${widget.session}',
                                            otp: verificationProvider
                                                .verificationCode,
                                          );
                                        } else if (isPhone &&
                                            AuthHelper.isPhoneVerificationEnable(
                                              config,
                                            )) {
                                          verificationProvider
                                              .verifyPhone(userInput.trim())
                                              .then((value) {
                                                if (value.isSuccess) {
                                                  if (authProvider
                                                      .isActiveRememberMe) {
                                                    String userCountryCode =
                                                        PhoneNumberCheckerHelper.getCountryCode(
                                                          userInput,
                                                        )!;
                                                    authProvider
                                                        .saveUserNumberAndPassword(
                                                          UserLogData(
                                                            countryCode:
                                                                userCountryCode,
                                                            phoneNumber:
                                                                PhoneNumberCheckerHelper.getPhoneNumber(
                                                                  userInput,
                                                                  userCountryCode,
                                                                ),
                                                            email: null,
                                                            password: null,
                                                            loginType: FromPage
                                                                .login
                                                                .name,
                                                          ),
                                                        );
                                                  } else {
                                                    authProvider
                                                        .clearUserLogData();
                                                  }
                                                  RouteHelper.getMainRoute(
                                                    action: RouteAction
                                                        .pushNamedAndRemoveUntil,
                                                  );
                                                }
                                              });
                                        } else if (!isPhone &&
                                            AuthHelper.isEmailVerificationEnable(
                                              config,
                                            )) {
                                          verificationProvider
                                              .verifyEmail(userInput)
                                              .then((value) {
                                                if (value.isSuccess) {
                                                  if (authProvider
                                                      .isActiveRememberMe) {
                                                    authProvider
                                                        .saveUserNumberAndPassword(
                                                          UserLogData(
                                                            countryCode: null,
                                                            phoneNumber: null,
                                                            email: userInput,
                                                            password: null,
                                                            loginType: FromPage
                                                                .login
                                                                .name,
                                                          ),
                                                        );
                                                  }
                                                  RouteHelper.getMainRoute(
                                                    action: RouteAction
                                                        .pushNamedAndRemoveUntil,
                                                  );
                                                }
                                              });
                                        }
                                      }
                                    } else if (widget.fromPage ==
                                        FromPage.profile.name) {
                                      String type = isPhone ? 'phone' : 'email';
                                      verificationProvider
                                          .verifyProfileInfo(
                                            userInput,
                                            type,
                                            widget.session,
                                          )
                                          .then((value) {
                                            if (value.isSuccess) {
                                              RouteHelper.getProfileEditRoute(
                                                action: RouteAction
                                                    .pushNamedAndRemoveUntil,
                                              );
                                            }
                                          });
                                    } else {
                                      if (isFirebaseOTP && isPhone) {
                                        authProvider.firebaseOtpLogin(
                                          context,
                                          phoneNumber: userInput,
                                          session: '${widget.session}',
                                          otp: verificationProvider
                                              .verificationCode,
                                          isForgetPassword: true,
                                        );
                                      } else {
                                        verificationProvider
                                            .verifyToken(widget.userInput)
                                            .then((value) {
                                              if (value.isSuccess) {
                                                RouteHelper.getNewPassRoute(
                                                  widget.userInput,
                                                  verificationProvider
                                                      .verificationCode,
                                                  action: RouteAction
                                                      .pushReplacement,
                                                );
                                              } else {
                                                showCustomSnackBarHelper(
                                                  value.message!,
                                                );
                                              }
                                            });
                                      }
                                    }
                                  },
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              if (isDesktop)
                const FooterWebWidget(footerType: FooterType.nonSliver),
            ],
          ),
        ),
      ),
    );
  }
}
