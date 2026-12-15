import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../common/models/config_model.dart';
import '../../../common/widgets/custom_button_widget.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/custom_text_field_widget.dart';
import '../../../features/auth/domain/models/signup_model.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/auth/widgets/auth_hero_scaffold.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/phone_number_checker_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/styles.dart';

class CreateAccountScreen extends StatefulWidget {
  final String? referralCode;
  const CreateAccountScreen({super.key, this.referralCode});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final FocusNode _firstNameFocus = FocusNode();
  final FocusNode _lastNameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();
  final FocusNode _referTextFocus = FocusNode();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _referTextController = TextEditingController();

  String? countryCode;

  @override
  void initState() {
    countryCode = CountryCode.fromCountryCode(
      Provider.of<SplashProvider>(context, listen: false).configModel!.country!,
    ).dialCode;
    Provider.of<AuthProvider>(
      context,
      listen: false,
    ).updateRegistrationErrorMessage('', false);

    if (Provider.of<SplashProvider>(
              context,
              listen: false,
            ).configModel?.referEarnStatus ==
            true &&
        (widget.referralCode?.isNotEmpty ?? false)) {
      _referTextController.text = widget.referralCode ?? '';
    }

    super.initState();
  }

  @override
  void dispose() {
    _firstNameFocus.dispose();
    _lastNameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    _referTextFocus.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _numberController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _referTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel!;

    return CustomPopScopeHandelDeepLinkWidget(
      child: AuthHeroScaffold(
        title: getTranslated('create_account', context),
        subtitle: getTranslated('create_new_account', context),
        maxWidth: 540,
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, child) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // First & Last Name side by side
              Row(
                children: [
                  Expanded(
                    child: CustomTextFieldWidget(
                      title: getTranslated('first_name', context),
                      hintText: getTranslated('first_name', context),
                      isShowBorder: true,
                      controller: _firstNameController,
                      focusNode: _firstNameFocus,
                      nextFocus: _lastNameFocus,
                      inputType: TextInputType.name,
                      capitalization: TextCapitalization.words,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextFieldWidget(
                      title: getTranslated('last_name', context),
                      hintText: getTranslated('last_name', context),
                      isShowBorder: true,
                      controller: _lastNameController,
                      focusNode: _lastNameFocus,
                      nextFocus: _emailFocus,
                      inputType: TextInputType.name,
                      capitalization: TextCapitalization.words,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Mobile Number
              CustomTextFieldWidget(
                countryDialCode: countryCode,
                onCountryChanged: (CountryCode value) {
                  countryCode = value.dialCode;
                },
                hintText: getTranslated('number_hint', context),
                isShowBorder: true,
                controller: _numberController,
                inputType: TextInputType.phone,
                title: getTranslated('mobile_number', context),
              ),
              const SizedBox(height: 16),

              // Referral Code (Optional)
              if (config.referEarnStatus ?? false) ...[
                CustomTextFieldWidget(
                  title:
                      '${getTranslated('refer_code', context)} (${getTranslated('optional', context)})',
                  hintText: '',
                  isShowBorder: true,
                  controller: _referTextController,
                  focusNode: _referTextFocus,
                  nextFocus: _passwordFocus,
                  inputType: TextInputType.text,
                ),
                const SizedBox(height: 16),
              ],

              // Password
              CustomTextFieldWidget(
                title: getTranslated('password', context),
                hintText: getTranslated('password_hint', context),
                isShowBorder: true,
                isPassword: true,
                controller: _passwordController,
                focusNode: _passwordFocus,
                nextFocus: _confirmPasswordFocus,
                isShowSuffixIcon: true,
              ),
              const SizedBox(height: 16),

              // Confirm Password
              CustomTextFieldWidget(
                title: getTranslated('confirm_password', context),
                hintText: getTranslated('password_hint', context),
                isShowBorder: true,
                isPassword: true,
                controller: _confirmPasswordController,
                focusNode: _confirmPasswordFocus,
                isShowSuffixIcon: true,
                inputAction: TextInputAction.done,
              ),
              const SizedBox(height: 16),

              AuthErrorBanner(message: authProvider.registrationErrorMessage),

              CustomButtonWidget(
                isLoading: authProvider.isLoading,
                backgroundColor: JebnahTokens.green,
                borderRadius: 14,
                height: 52,
                buttonText: getTranslated('signup', context),
                onPressed: () => _onSignUpPress(config),
              ),
              const SizedBox(height: 16),

              Center(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    RouteHelper.getLoginRoute(
                      action: RouteAction.pushReplacement,
                    );
                  },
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
                                '${getTranslated('already_have_account', context)} ',
                            style: poppinsRegular.copyWith(
                              fontSize: 13,
                              color: JebnahTokens.textMuted(context),
                            ),
                          ),
                          TextSpan(
                            text: getTranslated('login', context),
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
            ],
          ),
        ),
      ),
    );
  }

  void _onSignUpPress(ConfigModel config) {
    final AuthProvider authProvider = Provider.of<AuthProvider>(
      context,
      listen: false,
    );

    String firstName = _firstNameController.text.trim();
    String lastName = _lastNameController.text.trim();
    String number = _numberController.text.trim();

    String password = _passwordController.text.trim();
    String confirmPassword = _confirmPasswordController.text.trim();

    String cleanNumber = number.replaceAll(RegExp(r'[\s\-()]'), '');
    String phoneWithCountryCode;
    if (cleanNumber.startsWith('+')) {
      phoneWithCountryCode = cleanNumber;
    } else if (countryCode != null &&
        cleanNumber.startsWith(countryCode!.replaceAll('+', ''))) {
      phoneWithCountryCode = '+$cleanNumber';
    } else {
      if (cleanNumber.startsWith('0')) {
        cleanNumber = cleanNumber.substring(1);
      }
      phoneWithCountryCode = '${countryCode ?? ''}$cleanNumber';
    }
    bool isPhoneValid = PhoneNumberCheckerHelper.isPhoneValidWithCountryCode(
      phoneWithCountryCode,
    );

    if (firstName.isEmpty) {
      showCustomSnackBarHelper(getTranslated('enter_first_name', context));
    } else if (lastName.isEmpty) {
      showCustomSnackBarHelper(getTranslated('enter_last_name', context));
    } else if (number.isEmpty) {
      showCustomSnackBarHelper(getTranslated('enter_phone_number', context));
    } else if (!isPhoneValid) {
      showCustomSnackBarHelper(getTranslated('invalid_phone_number', context));
    } else if (password.isEmpty) {
      showCustomSnackBarHelper(getTranslated('enter_password', context));
    } else if (password.length < 6) {
      showCustomSnackBarHelper(getTranslated('password_should_be', context));
    } else if (confirmPassword.isEmpty) {
      showCustomSnackBarHelper(
        getTranslated('enter_confirm_password', context),
      );
    } else if (password != confirmPassword) {
      showCustomSnackBarHelper(
        getTranslated('password_did_not_match', context),
      );
    } else {
      SignUpModel signUpModel = SignUpModel(
        fName: firstName,
        lName: lastName,
        password: password,
        phone: phoneWithCountryCode,
        referralCode: _referTextController.text.trim(),
      );
      authProvider.registration(context, signUpModel, config).then((
        status,
      ) async {
        if (status.isSuccess) {
          RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
        }
      });
    }
  }
}
