import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:jebnah/common/enums/footer_type_enum.dart';
import 'package:jebnah/common/models/config_model.dart';
import 'package:jebnah/common/widgets/custom_button_widget.dart';
import 'package:jebnah/common/widgets/custom_text_field_widget.dart';
import 'package:jebnah/common/widgets/footer_web_widget.dart';
import 'package:jebnah/common/widgets/web_app_bar_widget.dart';
import 'package:jebnah/features/auth/enum/from_page_enum.dart';
import 'package:jebnah/features/auth/enum/verification_type_enum.dart';
import 'package:jebnah/features/auth/providers/auth_provider.dart';
import 'package:jebnah/features/auth/providers/verification_provider.dart';
import 'package:jebnah/features/auth/widgets/auth_hero_scaffold.dart';
import 'package:jebnah/features/splash/providers/splash_provider.dart';
import 'package:jebnah/helper/auth_helper.dart';
import 'package:jebnah/helper/custom_snackbar_helper.dart';
import 'package:jebnah/helper/email_checker_helper.dart';
import 'package:jebnah/helper/phone_number_checker_helper.dart';
import 'package:jebnah/helper/responsive_helper.dart';
import 'package:jebnah/helper/route_helper.dart';
import 'package:jebnah/localization/language_constraints.dart';
import 'package:jebnah/theme/jebnah_design_tokens.dart';
import 'package:jebnah/utill/dimensions.dart';
import 'package:jebnah/utill/images.dart';
import 'package:jebnah/utill/styles.dart';
import 'package:provider/provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailOrPhoneController = TextEditingController();
  final FocusNode _emailOrPhoneFocus = FocusNode();
  String? _countryDialCode;

  @override
  void initState() {
    super.initState();
    _countryDialCode = CountryCode.fromCountryCode(
      Provider.of<SplashProvider>(context, listen: false).configModel!.country!,
    ).dialCode;
  }

  @override
  void dispose() {
    _emailOrPhoneController.dispose();
    _emailOrPhoneFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ConfigModel configModel =
        Provider.of<SplashProvider>(context, listen: false).configModel!;
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool phoneEnabled = (configModel.forgetPassword?.phone ?? 1) == 1 ||
        (configModel.forgetPassword?.firebase ?? 0) == 1;
    final bool emailEnabled = (configModel.forgetPassword?.email ?? 1) == 1;
    final String forgotPasswordMethod = (phoneEnabled && emailEnabled)
        ? 'both'
        : (phoneEnabled ? 'phone' : 'email');

    return Scaffold(
      backgroundColor: JebnahTokens.background(context),
      appBar: isDesktop
          ? const PreferredSize(
              preferredSize: Size.fromHeight(120),
              child: WebAppBarWidget(),
            )
          : null,
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return Column(
            children: [
              Expanded(
                child: AuthHeroScaffold(
                  title: getTranslated('forgot_password', context),
                  subtitle: getTranslated(
                    forgotPasswordMethod == 'phone'
                        ? 'please_enter_your_mobile_number_to'
                        : 'please_enter_your_email_to',
                    context,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Decorative lock badge
                      Center(
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            color: JebnahTokens.greenTint(context),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: JebnahTokens.green.withValues(alpha: 0.25),
                            ),
                          ),
                          padding: const EdgeInsets.all(18),
                          child: Image.asset(
                            Images.closeLock,
                            color: JebnahTokens.green,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Phone or Email input field
                      CustomTextFieldWidget(
                        controller: _emailOrPhoneController,
                        focusNode: _emailOrPhoneFocus,
                        hintText: forgotPasswordMethod == 'phone'
                            ? getTranslated('number_hint', context)
                            : forgotPasswordMethod == 'email'
                                ? getTranslated('demo_gmail', context)
                                : getTranslated('email_or_phone', context),
                        isShowBorder: true,
                        inputAction: TextInputAction.done,
                        inputType: forgotPasswordMethod == 'phone'
                            ? TextInputType.phone
                            : TextInputType.emailAddress,
                        isShowPrefixIcon: forgotPasswordMethod != 'email',
                        prefixAssetUrl: forgotPasswordMethod == 'email'
                            ? Images.emailIcon
                            : null,
                        isIcon: forgotPasswordMethod == 'email',
                        countryDialCode: forgotPasswordMethod != 'email'
                            ? _countryDialCode
                            : null,
                        onCountryChanged: (CountryCode value) {
                          setState(() {
                            _countryDialCode = value.dialCode;
                          });
                        },
                      ),
                      const SizedBox(height: 24),

                      // Send OTP / Reset button
                      Consumer<VerificationProvider>(
                        builder: (context, verificationProvider, _) {
                          return CustomButtonWidget(
                            buttonText: getTranslated('send', context),
                            isLoading: authProvider.isLoading ||
                                verificationProvider.isLoading,
                            backgroundColor: JebnahTokens.green,
                            borderRadius: 14,
                            height: 52,
                            onPressed: () async {
                              String userInput =
                                  _emailOrPhoneController.text.trim();
                              if (userInput.isEmpty) {
                                showCustomSnackBarHelper(
                                  getTranslated(
                                    forgotPasswordMethod == 'phone'
                                        ? 'enter_phone_number'
                                        : 'enter_email_address',
                                    context,
                                  ),
                                );
                                return;
                              }

                              final bool isNumber =
                                  EmailCheckerHelper.isNotValid(userInput);

                              if (isNumber && forgotPasswordMethod == 'email') {
                                showCustomSnackBarHelper(
                                  getTranslated('enter_valid_email', context),
                                );
                                return;
                              }

                              if (!isNumber &&
                                  forgotPasswordMethod == 'phone') {
                                showCustomSnackBarHelper(
                                  getTranslated('invalid_phone_number', context),
                                );
                                return;
                              }

                              if (isNumber) {
                                String rawNumber = userInput;
                                if (rawNumber.startsWith('+')) {
                                  userInput = rawNumber;
                                } else if (_countryDialCode != null &&
                                    rawNumber.startsWith(
                                      _countryDialCode!.replaceAll('+', ''),
                                    )) {
                                  userInput = '+$rawNumber';
                                } else {
                                  if (rawNumber.startsWith('0')) {
                                    rawNumber = rawNumber.substring(1);
                                  }
                                  userInput =
                                      '${_countryDialCode ?? ''}$rawNumber';
                                }

                                if (!PhoneNumberCheckerHelper
                                    .isPhoneValidWithCountryCode(userInput)) {
                                  showCustomSnackBarHelper(
                                    getTranslated(
                                      'invalid_phone_number',
                                      context,
                                    ),
                                  );
                                  return;
                                }
                              }

                              if (AuthHelper.isFirebaseVerificationEnable(
                                    configModel,
                                  ) &&
                                  isNumber) {
                                await verificationProvider
                                    .firebaseVerifyPhoneNumber(
                                      context,
                                      userInput,
                                      FromPage.forget.name,
                                      isForgetPassword: true,
                                    );
                              } else {
                                await authProvider
                                    .forgetPassword(
                                      userInput,
                                      isNumber
                                          ? VerificationType.phone.name
                                          : VerificationType.email.name,
                                    )
                                    .then((value) {
                                      if (value.isSuccess) {
                                        RouteHelper.getVerifyRoute(
                                          userInput,
                                          FromPage.forget.name,
                                        );
                                      } else {
                                        showCustomSnackBarHelper(value.message);
                                      }
                                    });
                              }
                            },
                          );
                        },
                      ),

                      const SizedBox(height: 18),

                      // Back to login link
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            getTranslated('back_to_login', context),
                            style: poppinsMedium.copyWith(
                              color: JebnahTokens.textMuted(context),
                              fontSize: Dimensions.fontSizeDefault,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isDesktop)
                const FooterWebWidget(footerType: FooterType.nonSliver),
            ],
          );
        },
      ),
    );
  }
}
