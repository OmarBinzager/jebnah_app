import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:jebnah/features/auth/widgets/auth_hero_scaffold.dart';
import 'package:jebnah/theme/jebnah_design_tokens.dart';
import '../../../common/enums/footer_type_enum.dart';
import '../../../common/models/config_model.dart';
import '../../../common/widgets/custom_button_widget.dart';
import '../../../common/widgets/custom_text_field_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../features/auth/domain/models/user_log_data.dart';
import '../../../features/auth/enum/from_page_enum.dart';
import '../../../features/auth/enum/verification_type_enum.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/auth/providers/verification_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/phone_number_checker_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../main.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';
import 'package:provider/provider.dart';

class OtpRegistrationScreen extends StatefulWidget {
  final String tempToken;
  final String userInput;
  final String? userName;
  const OtpRegistrationScreen({
    super.key,
    required this.tempToken,
    required this.userInput,
    this.userName,
  });

  @override
  State<OtpRegistrationScreen> createState() => _OtpRegistrationScreenState();
}

class _OtpRegistrationScreenState extends State<OtpRegistrationScreen> {
  TextEditingController? _emailController;
  TextEditingController? _nameController;
  TextEditingController? _phoneNumberController;
  TextEditingController? _referCodeController;
  String? countryCode;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _nameController = TextEditingController();
    _phoneNumberController = TextEditingController();
    _referCodeController = TextEditingController();

    final ConfigModel? configModel = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel;
    countryCode ??= CountryCode.fromCountryCode(
      configModel?.country ?? '',
    ).dialCode;

    if (widget.userName != null && widget.userName!.isNotEmpty) {
      _nameController?.text = widget.userName!;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isNumber = PhoneNumberCheckerHelper.isValidPhone(
      widget.userInput.trim().replaceAll('+', ''),
    );
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    return Scaffold(
      backgroundColor: JebnahTokens.background(context),
      appBar: isDesktop
          ? const PreferredSize(
              preferredSize: Size.fromHeight(100),
              child: WebAppBarWidget(),
            )
          : null,
      body: Column(
        children: [
          Expanded(
            child: AuthHeroScaffold(
              title: getTranslated('sign_up', context),
              subtitle: getTranslated(
                'just_one_step_away_will_help_make_your_profile',
                context,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextFieldWidget(
                    isShowBorder: true,
                    controller: _nameController,
                    inputType: TextInputType.name,
                    title: getTranslated('name', context),
                    hintText: getTranslated('write_your_name', context),
                    prefixAssetUrl: Images.userIcon,
                    isShowPrefixIcon: true,
                    prefixAssetImageColor: JebnahTokens.textMuted(context),
                  ),
                  const SizedBox(height: 16),

                  isNumber
                      ? CustomTextFieldWidget(
                          hintText: getTranslated('demo_gmail', context),
                          isShowBorder: true,
                          controller: _emailController,
                          inputType: TextInputType.emailAddress,
                          title: getTranslated('email', context),
                          prefixAssetUrl: Images.emailIcon,
                          isShowPrefixIcon: true,
                          prefixAssetImageColor:
                              JebnahTokens.textMuted(context),
                        )
                      : CustomTextFieldWidget(
                          countryDialCode: countryCode,
                          onCountryChanged: (CountryCode value) {
                            setState(() {
                              countryCode = value.dialCode;
                            });
                          },
                          isShowBorder: true,
                          hintText: getTranslated('number_hint', context),
                          controller: _phoneNumberController,
                          inputType: TextInputType.phone,
                          title: getTranslated('mobile_number', context),
                        ),
                  const SizedBox(height: 16),

                  CustomTextFieldWidget(
                    isShowBorder: true,
                    isShowPrefixIcon: true,
                    prefixAssetUrl: Images.referralIcon,
                    prefixAssetImageColor: JebnahTokens.textMuted(context),
                    hintText: getTranslated('hint_refer_text', context),
                    controller: _referCodeController,
                    inputType: TextInputType.text,
                    title: getTranslated('referral_code', context),
                  ),
                  const SizedBox(height: 24),

                  Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      return CustomButtonWidget(
                        isLoading: authProvider.isLoading,
                        buttonText: getTranslated('done', context),
                        backgroundColor: JebnahTokens.green,
                        borderRadius: 14,
                        height: 52,
                        textStyle: poppinsBold.copyWith(
                          color: Colors.white,
                          fontSize: Dimensions.fontSizeDefault,
                        ),
                        onPressed: () {
                          String name = _nameController!.text.trim();
                          String email = _emailController!.text.trim();
                          String phone = _phoneNumberController!.text.trim();

                          if (_nameController!.text.isEmpty) {
                            showCustomSnackBarHelper(
                              getTranslated('enter_your_name', context),
                            );
                          } else if (!isNumber && phone.isEmpty) {
                            showCustomSnackBarHelper(
                              getTranslated('enter_phone_number', context),
                            );
                          } else {
                            if (isNumber) {
                              authProvider
                                  .registerWithOtp(
                                    name,
                                    email: email,
                                    phone: widget.userInput,
                                    referralCode: _referCodeController?.text
                                        .trim(),
                                  )
                                  .then((value) {
                                    if (value.isSuccess) {
                                      if (authProvider.isActiveRememberMe) {
                                        String userCountryCode =
                                            PhoneNumberCheckerHelper.getCountryCode(
                                              widget.userInput,
                                            )!;

                                        authProvider.saveUserNumberAndPassword(
                                          UserLogData(
                                            countryCode: userCountryCode,
                                            phoneNumber:
                                                PhoneNumberCheckerHelper.getPhoneNumber(
                                                  widget.userInput,
                                                  userCountryCode,
                                                ),
                                            email: email,
                                            password: null,
                                            loginType: FromPage.otp.name,
                                          ),
                                        );
                                      } else {
                                        authProvider.clearUserLogData();
                                      }
                                      RouteHelper.getMainRoute(
                                        action:
                                            RouteAction.pushNamedAndRemoveUntil,
                                      );
                                    }
                                  });
                            } else {
                              String cleanPhone = phone.replaceAll(
                                RegExp(r'[\s\-()]'),
                                '',
                              );
                              if (cleanPhone.startsWith('+')) {
                                phone = cleanPhone;
                              } else if (countryCode != null &&
                                  cleanPhone.startsWith(
                                    countryCode!.replaceAll('+', ''),
                                  )) {
                                phone = '+$cleanPhone';
                              } else {
                                if (cleanPhone.startsWith('0')) {
                                  cleanPhone = cleanPhone.substring(1);
                                }
                                phone = '${countryCode ?? ''}$cleanPhone';
                              }
                              bool isNumberValid =
                                  PhoneNumberCheckerHelper.isPhoneValidWithCountryCode(
                                    phone,
                                  );
                              if (!isNumberValid) {
                                showCustomSnackBarHelper(
                                  getTranslated(
                                    'invalid_phone_number',
                                    context,
                                  ),
                                );
                              } else {
                                authProvider
                                    .registerWithSocialMedia(
                                      name,
                                      email: widget.userInput,
                                      phone: phone,
                                      referralCode: _referCodeController?.text
                                          .trim(),
                                    )
                                    .then((value) {
                                      final (responseModel, tempToken) = value;
                                      if (responseModel.isSuccess &&
                                          tempToken == null) {
                                        authProvider.clearUserLogData();
                                        RouteHelper.getMainRoute(
                                          action: RouteAction
                                              .pushNamedAndRemoveUntil,
                                        );
                                      } else if (responseModel.isSuccess &&
                                          tempToken != null) {
                                        final VerificationProvider
                                        verificationProvider =
                                            Provider.of<VerificationProvider>(
                                              Get.context!,
                                              listen: false,
                                            );
                                        final ConfigModel configModel =
                                            Provider.of<SplashProvider>(
                                              Get.context!,
                                              listen: false,
                                            ).configModel!;

                                        verificationProvider
                                            .sendVerificationCode(
                                              Get.context!,
                                              configModel,
                                              phone,
                                              type: VerificationType.phone.name,
                                              fromPage: FromPage.login.name,
                                            );
                                      }
                                    });
                              }
                            }
                          }
                        },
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
    );
  }
}
