import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../common/models/config_model.dart';
import '../../../common/widgets/custom_button_widget.dart';
import '../../../common/widgets/custom_pop_scope_widget.dart';
import '../../../common/widgets/custom_text_field_widget.dart';
import '../../../features/auth/domain/models/user_log_data.dart';
import '../../../features/auth/enum/from_page_enum.dart';
import '../../../features/auth/enum/verification_type_enum.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/auth/screens/send_otp_screen.dart';
import '../../../features/auth/widgets/auth_hero_scaffold.dart';
import '../../../features/auth/widgets/only_social_login_screen.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/auth_helper.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/phone_number_checker_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/styles.dart';
import '../widgets/social_login_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  TextEditingController? _emailOrPhoneController;
  TextEditingController? _passwordController;
  GlobalKey<FormState>? _formKeyLogin;
  String? countryCode;

  @override
  void initState() {
    super.initState();
    _initLoading();
  }

  @override
  void dispose() {
    _emailOrPhoneController?.dispose();
    _passwordController?.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);

    return Selector<SplashProvider, ConfigModel?>(
      selector: (ctx, splashProvider) => splashProvider.configModel,
      builder: (ctx, configModel, _) {
        if (!AuthHelper.isManualLoginEnable(configModel) &&
            !AuthHelper.isOtpLoginEnable(configModel)) {
          return const OnlySocialLoginWidget();
        } else if (!AuthHelper.isManualLoginEnable(configModel)) {
          return const SendOtpScreen();
        }

        return CustomPopScopeWidget(
          child: AuthHeroScaffold(
            title: getTranslated('welcome_back_!', context),
            subtitle: getTranslated('sign_in', context),
            topTrailingAction: InkWell(
              borderRadius: BorderRadius.circular(99),
              onTap: () {
                Provider.of<SplashProvider>(
                  context,
                  listen: false,
                ).setPageIndex(0);
                RouteHelper.getMainRoute(
                  action: RouteAction.pushNamedAndRemoveUntil,
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  getTranslated('skip', context),
                  style: poppinsSemiBold.copyWith(
                    color: Colors.white,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
            child: Consumer<AuthProvider>(
              builder: (context, authProvider, child) => Form(
                key: _formKeyLogin,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Selector<AuthProvider, bool>(
                      selector: (context, authProvider) =>
                          authProvider.isNumberLogin,
                      builder: (context, isNumberLogin, child) {
                        return CustomTextFieldWidget(
                          countryDialCode: isNumberLogin ? countryCode : null,
                          onCountryChanged: (CountryCode value) =>
                              countryCode = value.dialCode,
                          onChanged: (String text) =>
                              AuthHelper.identifyEmailOrNumber(
                            text,
                            authProvider,
                          ),
                          hintText: getTranslated('phone', context),
                          title: getTranslated('phone', context),
                          isShowBorder: true,
                          focusNode: _emailFocus,
                          nextFocus: _passwordFocus,
                          controller: _emailOrPhoneController,
                          inputType: TextInputType.emailAddress,
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    CustomTextFieldWidget(
                      hintText: getTranslated('password_hint', context),
                      title: getTranslated('password', context),
                      isShowBorder: true,
                      isPassword: true,
                      isShowSuffixIcon: true,
                      focusNode: _passwordFocus,
                      controller: _passwordController,
                      inputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 12),

                    // Remember Me & Forgot Password
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => authProvider.onChangeRememberMeStatus(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: authProvider.isActiveRememberMe
                                        ? JebnahTokens.green
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: authProvider.isActiveRememberMe
                                          ? JebnahTokens.green
                                          : JebnahTokens.border(context),
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: authProvider.isActiveRememberMe
                                      ? const Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: 14,
                                        )
                                      : const SizedBox.shrink(),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  getTranslated('remember_me', context),
                                  style: poppinsMedium.copyWith(
                                    fontSize: 12.5,
                                    color: JebnahTokens.textMuted(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => RouteHelper.getForgetPasswordScreen(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 6,
                            ),
                            child: Text(
                              getTranslated('forgot_password', context),
                              style: poppinsSemiBold.copyWith(
                                fontSize: 12.5,
                                color: JebnahTokens.green,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    AuthErrorBanner(message: authProvider.loginErrorMessage),

                    CustomButtonWidget(
                      isLoading: authProvider.isLoading,
                      backgroundColor: JebnahTokens.green,
                      borderRadius: 14,
                      height: 52,
                      buttonText: getTranslated('sign_in', context),
                      onPressed: () async => _login(),
                    ),

                    if (AuthHelper.isOtpOrSocialLoginEnable(configModel)) ...[
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Divider(color: JebnahTokens.border(context)),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              getTranslated('OR', context),
                              style: poppinsMedium.copyWith(
                                fontSize: 12,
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

                      if (AuthHelper.isOtpLoginEnable(configModel)) ...[
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => RouteHelper.getSendOtpScreen(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: isDark
                                  ? JebnahTokens.green
                                  : JebnahTokens.navyMid,
                              side: BorderSide(
                                color: JebnahTokens.border(context),
                                width: 1.2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.sms_outlined,
                                  size: 18,
                                  color: isDark
                                      ? JebnahTokens.green
                                      : JebnahTokens.navyMid,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${getTranslated('sign_in_with', context)} ${getTranslated('otp', context)}',
                                  style: poppinsSemiBold.copyWith(
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      if (AuthHelper.isSocialMediaLoginEnable(configModel) &&
                          (AuthHelper.isFacebookLoginEnable(configModel) ||
                              AuthHelper.isGoogleLoginEnable(configModel) ||
                              AuthHelper.isAppleLoginEnable(configModel))) ...[
                        const Center(child: SocialLoginWidget()),
                        const SizedBox(height: 16),
                      ],
                    ],

                    const SizedBox(height: 10),
                    Center(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => RouteHelper.getCreateAccount(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text:
                                      "${getTranslated('do_not_have_an_account', context)} ",
                                  style: poppinsRegular.copyWith(
                                    fontSize: 13,
                                    color: JebnahTokens.textMuted(context),
                                  ),
                                ),
                                TextSpan(
                                  text: getTranslated('sign_up_here', context),
                                  style: poppinsBold.copyWith(
                                    fontSize: 13,
                                    color: JebnahTokens.green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    Center(
                      child: TextButton(
                        onPressed: () {
                          Provider.of<SplashProvider>(
                            context,
                            listen: false,
                          ).setPageIndex(0);
                          RouteHelper.getMainRoute(
                            action: RouteAction.pushNamedAndRemoveUntil,
                          );
                        },
                        child: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text:
                                    '${getTranslated('continue_as_a', context)} ',
                                style: poppinsRegular.copyWith(
                                  fontSize: 12.5,
                                  color: JebnahTokens.textMuted(context),
                                ),
                              ),
                              TextSpan(
                                text: getTranslated('guest', context),
                                style: poppinsBold.copyWith(
                                  color: isDark
                                      ? JebnahTokens.green
                                      : JebnahTokens.navyMid,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _initLoading() {
    final AuthProvider authProvider = Provider.of<AuthProvider>(
      context,
      listen: false,
    );

    authProvider.onChangeLoadingStatus();
    authProvider.socialLogout();

    _formKeyLogin = GlobalKey<FormState>();
    _emailOrPhoneController = TextEditingController();
    _passwordController = TextEditingController();

    final ConfigModel? configModel = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel;

    authProvider.setCountSocialLoginOptions(isReload: true);
    int count = AuthHelper.countSocialLoginOptions(configModel);
    authProvider.setCountSocialLoginOptions(count: count, isReload: false);
    authProvider.onChangeRememberMeStatus(value: false, isUpdate: false);
    authProvider.toggleIsNumberLogin(value: false, isUpdate: false);

    UserLogData? userData = authProvider.getUserData();
    if (userData != null && userData.loginType == FromPage.login.name) {
      if (userData.phoneNumber != null) {
        _emailOrPhoneController!.text =
            PhoneNumberCheckerHelper.getPhoneNumber(
              userData.phoneNumber ?? '',
              userData.countryCode ?? '',
            ) ??
            '';
        authProvider.toggleIsNumberLogin(value: true, isUpdate: false);
        countryCode ??= userData.countryCode;
      } else if (userData.email != null) {
        _emailOrPhoneController!.text = userData.email ?? '';
      }
      _passwordController?.text = userData.password ?? '';
    } else {
      countryCode ??= CountryCode.fromCountryCode(
        configModel?.country ?? "BD",
      ).dialCode;
    }
  }

  void _login() {
    final AuthProvider authProvider = Provider.of<AuthProvider>(
      context,
      listen: false,
    );

    String userInput = _emailOrPhoneController?.text.trim() ?? '';
    String password = _passwordController?.text.trim() ?? '';

    if (userInput.isEmpty) {
      showCustomSnackBarHelper(getTranslated('enter_email_or_phone', context));
    } else if (password.isEmpty) {
      showCustomSnackBarHelper(getTranslated('enter_password', context));
    } else if (password.length < 6) {
      showCustomSnackBarHelper(getTranslated('password_should_be', context));
    } else {
      bool isNumber = PhoneNumberCheckerHelper.isValidPhone(userInput);
      if (isNumber) {
        String cleanNumber = userInput.replaceAll(RegExp(r'[\s\-()]'), '');
        if (cleanNumber.startsWith('+')) {
          userInput = cleanNumber;
        } else if (countryCode != null &&
            cleanNumber.startsWith(countryCode!.replaceAll('+', ''))) {
          userInput = '+$cleanNumber';
        } else {
          if (cleanNumber.startsWith('0')) {
            cleanNumber = cleanNumber.substring(1);
          }
          userInput = '${countryCode ?? ''}$cleanNumber';
        }
      }

      String type = isNumber
          ? VerificationType.phone.name
          : VerificationType.email.name;

      authProvider
          .login(
            context,
            userInput,
            password,
            type,
            fromPage: FromPage.login.name,
          )
          .then((status) async {
            if (status.isSuccess) {
              if (!mounted) return;
              if (authProvider.isActiveRememberMe) {
                authProvider.saveUserNumberAndPassword(
                  UserLogData(
                    countryCode: countryCode,
                    phoneNumber: isNumber ? userInput : null,
                    email: isNumber ? null : userInput,
                    password: password,
                    loginType: FromPage.login.name,
                  ),
                );
              } else {
                authProvider.clearUserLogData();
              }
              Provider.of<SplashProvider>(
                context,
                listen: false,
              ).setPageIndex(0);
              RouteHelper.getMainRoute(
                action: RouteAction.pushNamedAndRemoveUntil,
              );
            }
          });
    }
  }
}
