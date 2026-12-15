import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:jebnah/common/enums/footer_type_enum.dart';
import 'package:jebnah/common/models/config_model.dart';
import 'package:jebnah/common/widgets/custom_button_widget.dart';
import 'package:jebnah/common/widgets/custom_text_field_widget.dart';
import 'package:jebnah/common/widgets/footer_web_widget.dart';
import 'package:jebnah/common/widgets/web_app_bar_widget.dart';
import 'package:jebnah/features/auth/domain/models/user_log_data.dart';
import 'package:jebnah/features/auth/enum/from_page_enum.dart';
import 'package:jebnah/features/auth/enum/verification_type_enum.dart';
import 'package:jebnah/features/auth/providers/auth_provider.dart';
import 'package:jebnah/features/auth/providers/verification_provider.dart';
import 'package:jebnah/features/auth/widgets/auth_hero_scaffold.dart';
import 'package:jebnah/features/auth/widgets/social_login_widget.dart';
import 'package:jebnah/features/splash/providers/splash_provider.dart';
import 'package:jebnah/helper/auth_helper.dart';
import 'package:jebnah/helper/custom_snackbar_helper.dart';
import 'package:jebnah/helper/phone_number_checker_helper.dart';
import 'package:jebnah/helper/responsive_helper.dart';
import 'package:jebnah/helper/route_helper.dart';
import 'package:jebnah/localization/language_constraints.dart';
import 'package:jebnah/theme/jebnah_design_tokens.dart';
import 'package:jebnah/utill/dimensions.dart';
import 'package:jebnah/utill/styles.dart';
import 'package:provider/provider.dart';

class SendOtpScreen extends StatefulWidget {
  const SendOtpScreen({super.key});

  @override
  State<SendOtpScreen> createState() => _SendOtpScreenState();
}

class _SendOtpScreenState extends State<SendOtpScreen> {
  String? countryCode;
  final TextEditingController _phoneNumberController = TextEditingController();
  final FocusNode _numberFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final AuthProvider authProvider = Provider.of<AuthProvider>(
      context,
      listen: false,
    );
    final ConfigModel configModel = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel!;
    final UserLogData? userData = authProvider.getUserData();

    if (userData != null) {
      if (userData.phoneNumber != null) {
        _phoneNumberController.text = userData.phoneNumber!;
      }
      countryCode ??= userData.countryCode;
    }
    countryCode ??= CountryCode.fromCountryCode(configModel.country!).dialCode;
  }

  @override
  void dispose() {
    _phoneNumberController.dispose();
    _numberFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ConfigModel configModel = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel!;
    final bool isDesktop = ResponsiveHelper.isDesktop(context);

    return Scaffold(
      backgroundColor: JebnahTokens.background(context),
      appBar: isDesktop
          ? const PreferredSize(
              preferredSize: Size.fromHeight(120),
              child: WebAppBarWidget(),
            )
          : null,
      body: Column(
        children: [
          Expanded(
            child: AuthHeroScaffold(
              title: getTranslated('otp_login', context),
              subtitle: getTranslated(
                'please_enter_your_mobile_number_to',
                context,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Phone number field
                  CustomTextFieldWidget(
                    countryDialCode: countryCode,
                    onCountryChanged: (CountryCode value) {
                      setState(() {
                        countryCode = value.dialCode;
                      });
                    },
                    hintText: getTranslated('number_hint', context),
                    title: getTranslated('phone_number', context),
                    isShowBorder: true,
                    controller: _phoneNumberController,
                    focusNode: _numberFocus,
                    inputType: TextInputType.phone,
                    inputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 24),

                  // Get OTP Button
                  Consumer<VerificationProvider>(
                    builder: (context, verificationProvider, _) {
                      return CustomButtonWidget(
                        isLoading: verificationProvider.isLoading,
                        buttonText: getTranslated('get_otp', context),
                        backgroundColor: JebnahTokens.green,
                        borderRadius: 14,
                        height: 52,
                        onPressed: () async {
                          if (_phoneNumberController.text.isEmpty) {
                            showCustomSnackBarHelper(
                              getTranslated('enter_phone_number', context),
                            );
                          } else {
                            String rawNumber =
                                _phoneNumberController.text.trim();
                            String phoneWithCountryCode;
                            if (rawNumber.startsWith('+')) {
                              phoneWithCountryCode = rawNumber;
                            } else if (countryCode != null &&
                                rawNumber.startsWith(
                                  countryCode!.replaceAll('+', ''),
                                )) {
                              phoneWithCountryCode = '+$rawNumber';
                            } else {
                              if (rawNumber.startsWith('0')) {
                                rawNumber = rawNumber.substring(1);
                              }
                              phoneWithCountryCode =
                                  '${countryCode ?? ''}$rawNumber';
                            }
                            if (PhoneNumberCheckerHelper
                                .isPhoneValidWithCountryCode(
                              phoneWithCountryCode,
                            )) {
                              if (AuthHelper.isPhoneVerificationEnable(
                                configModel,
                              )) {
                                await verificationProvider.sendVerificationCode(
                                  context,
                                  configModel,
                                  phoneWithCountryCode,
                                  type: VerificationType.phone.name,
                                  fromPage: FromPage.otp.name,
                                );
                              }
                            } else {
                              showCustomSnackBarHelper(
                                getTranslated('invalid_phone_number', context),
                              );
                            }
                          }
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Social login when manual login is disabled
                  if (AuthHelper.isSocialMediaLoginEnable(configModel) &&
                      !AuthHelper.isManualLoginEnable(configModel)) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Divider(color: JebnahTokens.border(context)),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            getTranslated('or', context),
                            style: poppinsRegular.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              color: JebnahTokens.textMuted(context),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(color: JebnahTokens.border(context)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const SocialLoginWidget(),
                    const SizedBox(height: 20),
                  ],

                  // Guest checkout link
                  if (configModel.isGuestCheckout == true &&
                      !Navigator.canPop(context))
                    Center(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => RouteHelper.getMainRoute(
                          action: RouteAction.pushNamedAndRemoveUntil,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text:
                                      '${getTranslated('continue_as_a', context)} ',
                                  style: poppinsRegular.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                    color: JebnahTokens.textMuted(context),
                                  ),
                                ),
                                TextSpan(
                                  text: getTranslated('guest', context),
                                  style: poppinsSemiBold.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                    color: JebnahTokens.textPrimary(context),
                                  ),
                                ),
                              ],
                            ),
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
      ),
    );
  }
}
