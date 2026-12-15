import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import '../../../common/widgets/custom_button_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/custom_app_bar_widget.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../common/models/config_model.dart';
import '../../../common/models/response_model.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../features/auth/enum/from_page_enum.dart';
import '../../../features/auth/enum/verification_type_enum.dart';
import '../../../features/auth/providers/verification_provider.dart';
import '../../../features/profile/domain/models/userinfo_model.dart';
import '../../../helper/auth_helper.dart';
import '../../../helper/phone_number_checker_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../localization/app_localization.dart';
import '../../../localization/language_constraints.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../common/widgets/custom_text_field_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../features/profile/widgets/profile_menu_web_widget.dart';
import 'package:provider/provider.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  TextEditingController? _firstNameController;
  TextEditingController? _lastNameController;
  TextEditingController? _emailController;
  TextEditingController? _phoneController;
  TextEditingController? _passwordController;
  TextEditingController? _confirmPasswordController;

  FocusNode? firstNameFocus;
  FocusNode? lastNameFocus;
  FocusNode? emailFocus;
  FocusNode? phoneFocus;
  FocusNode? passwordFocus;
  FocusNode? confirmPasswordFocus;

  String? countryCode;
  final phoneToolTipKey = GlobalKey<State<Tooltip>>();
  final emailToolTipKey = GlobalKey<State<Tooltip>>();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();

    _initLoading();
  }

  @override
  Widget build(BuildContext context) {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );
    final ConfigModel config = splashProvider.configModel!;

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: JebnahTokens.background(context),
        appBar: ResponsiveHelper.isDesktop(context)
            ? const PreferredSize(
                preferredSize: Size.fromHeight(120),
                child: WebAppBarWidget(),
              )
            : CustomAppBarWidget(
                title: getTranslated('update_profile', context),
                isCenter: false,
              ),
        body: ResponsiveHelper.isDesktop(context)
            ? Consumer<ProfileProvider>(
                builder: (context, profileProvider, child) {
                  return ProfileMenuWebWidget(
                    file: profileProvider.data,
                    pickImage: profileProvider.pickImage,
                    confirmPasswordController: _confirmPasswordController,
                    confirmPasswordFocus: confirmPasswordFocus,
                    emailController: _emailController,
                    firstNameController: _firstNameController,
                    firstNameFocus: firstNameFocus,
                    lastNameController: _lastNameController,
                    lastNameFocus: lastNameFocus,
                    emailFocus: emailFocus,
                    passwordController: _passwordController,
                    passwordFocus: passwordFocus,
                    phoneNumberController: _phoneController,
                    phoneNumberFocus: phoneFocus,
                    image: profileProvider.userInfoModel?.image,
                    userInfoModel: profileProvider.userInfoModel,
                  );
                },
              )
            : SafeArea(
                child: Consumer<ProfileProvider>(
                  builder: (context, profileProvider, child) {
                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                      child: Center(
                        child: SizedBox(
                          width: Dimensions.webScreenWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Profile Avatar Card
                              Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 20,
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: JebnahTokens.card(context),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: JebnahTokens.border(context),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    InkWell(
                                      borderRadius: BorderRadius.circular(50),
                                      onTap: () {
                                        if (ResponsiveHelper.isMobilePhone()) {
                                          profileProvider.choosePhoto(context);
                                        } else {
                                          profileProvider.pickImage(context);
                                        }
                                      },
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(3),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: JebnahTokens.green
                                                    .withValues(alpha: 0.45),
                                                width: 2,
                                              ),
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(50),
                                              child: profileProvider.file !=
                                                      null
                                                  ? Image.file(
                                                      profileProvider.file!,
                                                      width: 86,
                                                      height: 86,
                                                      fit: BoxFit.cover,
                                                    )
                                                  : profileProvider.data != null
                                                      ? Image.network(
                                                          profileProvider
                                                              .data!.path,
                                                          width: 86,
                                                          height: 86,
                                                          fit: BoxFit.cover,
                                                        )
                                                      : CustomImageWidget(
                                                          placeholder:
                                                              Images.placeHolder,
                                                          width: 86,
                                                          height: 86,
                                                          fit: BoxFit.cover,
                                                          image: profileProvider
                                                                      .userInfoModel !=
                                                                  null
                                                              ? '${splashProvider.baseUrls!.customerImageUrl}/${profileProvider.userInfoModel!.image}'
                                                              : '',
                                                        ),
                                            ),
                                          ),
                                          PositionedDirectional(
                                            bottom: 0,
                                            end: 0,
                                            child: Container(
                                              width: 30,
                                              height: 30,
                                              decoration: BoxDecoration(
                                                color: JebnahTokens.green,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: JebnahTokens.card(
                                                    context,
                                                  ),
                                                  width: 2,
                                                ),
                                              ),
                                              child: const Center(
                                                child: JebnahIcon(
                                                  JebnahIcons.camera,
                                                  size: 15,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (profileProvider.userInfoModel != null) ...[
                                      const SizedBox(height: 10),
                                      Text(
                                        '${profileProvider.userInfoModel?.fName ?? ''} ${profileProvider.userInfoModel?.lName ?? ''}'
                                            .trim(),
                                        style: poppinsBold.copyWith(
                                          fontSize: 16,
                                          color:
                                              JebnahTokens.textPrimary(context),
                                        ),
                                      ),
                                      if ((profileProvider
                                                  .userInfoModel?.email ??
                                              '')
                                          .isNotEmpty)
                                        Text(
                                          profileProvider.userInfoModel!.email!,
                                          style: poppinsRegular.copyWith(
                                            fontSize: 12.5,
                                            color:
                                                JebnahTokens.textMuted(context),
                                          ),
                                        ),
                                    ],
                                  ],
                                ),
                              ),

                              // Form Card reusing CustomTextFieldWidget
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: JebnahTokens.card(context),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: JebnahTokens.border(context),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomTextFieldWidget(
                                      title: getTranslated(
                                        'first_name',
                                        context,
                                      ),
                                      hintText: getTranslated(
                                        'enter_first_name',
                                        context,
                                      ),
                                      fillColor: JebnahTokens.surface(context),
                                      isShowBorder: true,
                                      controller: _firstNameController,
                                      focusNode: firstNameFocus,
                                      nextFocus: lastNameFocus,
                                    ),
                                    const SizedBox(
                                      height: Dimensions.paddingSizeDefault,
                                    ),

                                    CustomTextFieldWidget(
                                      title: getTranslated(
                                        'last_name',
                                        context,
                                      ),
                                      hintText: getTranslated(
                                        'enter_last_name',
                                        context,
                                      ),
                                      fillColor: JebnahTokens.surface(context),
                                      isShowBorder: true,
                                      controller: _lastNameController,
                                      focusNode: lastNameFocus,
                                      nextFocus: emailFocus,
                                    ),
                                    const SizedBox(
                                      height: Dimensions.paddingSizeDefault,
                                    ),

                                    // for email section
                                    Selector<VerificationProvider, bool>(
                                      selector:
                                          (context, verificationProvider) =>
                                              verificationProvider.isLoading,
                                      builder: (context, isLoading, child) {
                                        return CustomTextFieldWidget(
                                          title: getTranslated(
                                            'email',
                                            context,
                                          ),
                                          hintText: getTranslated(
                                            'enter_email_address',
                                            context,
                                          ),
                                          fillColor:
                                              JebnahTokens.surface(context),
                                          isShowBorder: true,
                                          controller: _emailController,
                                          focusNode: emailFocus,
                                          nextFocus: phoneFocus,
                                          inputType: TextInputType.emailAddress,
                                          isShowSuffixIcon: true,
                                          isToolTipSuffix:
                                              AuthHelper.isEmailVerificationEnable(
                                                    config,
                                                  ) &&
                                                  _emailController!
                                                      .text
                                                      .isNotEmpty,
                                          toolTipMessage:
                                              profileProvider
                                                      .userInfoModel
                                                      ?.emailVerifiedAt ==
                                                  null
                                              ? getTranslated(
                                                  'email_not_verified',
                                                  context,
                                                )
                                              : '',
                                          toolTipKey: emailToolTipKey,
                                          suffixAssetUrl:
                                              AuthHelper.isEmailVerificationEnable(
                                                    config,
                                                  ) &&
                                                  profileProvider
                                                          .userInfoModel
                                                          ?.emailVerifiedAt ==
                                                      null
                                              ? Images.notVerifiedProfileIcon
                                              : Images.verifiedProfileIcon,
                                          onSuffixTap: () {
                                            if (profileProvider
                                                    .userInfoModel
                                                    ?.emailVerifiedAt ==
                                                null) {
                                              final configModel =
                                                  Provider.of<SplashProvider>(
                                                    context,
                                                    listen: false,
                                                  ).configModel;
                                              final VerificationProvider
                                              verificationProvider =
                                                  Provider.of<
                                                    VerificationProvider
                                                  >(context, listen: false);
                                              verificationProvider
                                                  .sendVerificationCode(
                                                    context,
                                                    configModel!,
                                                    _emailController?.text
                                                            .trim() ??
                                                        '',
                                                    type: VerificationType
                                                        .email
                                                        .name,
                                                    fromPage:
                                                        FromPage.profile.name,
                                                  );
                                            }
                                          },
                                        );
                                      },
                                    ),
                                    const SizedBox(
                                      height: Dimensions.paddingSizeDefault,
                                    ),

                                    // for Phone Number section
                                    Selector<AuthProvider, bool>(
                                      selector: (context, authProvider) =>
                                          authProvider.isNumberLogin,
                                      builder: (context, isNumberLogin, child) {
                                        final AuthProvider authProvider =
                                            Provider.of<AuthProvider>(
                                              context,
                                              listen: false,
                                            );
                                        return Selector<
                                          VerificationProvider,
                                          bool
                                        >(
                                          selector:
                                              (context, verificationProvider) =>
                                                  verificationProvider
                                                      .isLoading,
                                          builder: (context, isLoading, child) {
                                            return CustomTextFieldWidget(
                                              countryDialCode: isNumberLogin
                                                  ? countryCode
                                                  : null,
                                              onCountryChanged:
                                                  (CountryCode value) =>
                                                      countryCode =
                                                          value.dialCode,
                                              onChanged: (String text) =>
                                                  AuthHelper.identifyEmailOrNumber(
                                                    text,
                                                    authProvider,
                                                  ),
                                              title: getTranslated(
                                                'phone_number',
                                                context,
                                              ),
                                              hintText: getTranslated(
                                                'enter_phone_number',
                                                context,
                                              ),
                                              isEnabled:
                                                  profileProvider
                                                      .userInfoModel
                                                      ?.isPhoneVerified ==
                                                  0,
                                              isShowBorder: true,
                                              controller: _phoneController,
                                              isShowSuffixIcon: true,
                                              fillColor:
                                                  JebnahTokens.surface(context),
                                              isToolTipSuffix:
                                                  AuthHelper.isPhoneVerificationEnable(
                                                    splashProvider.configModel,
                                                  ),
                                              toolTipMessage:
                                                  profileProvider
                                                          .userInfoModel
                                                          ?.isPhoneVerified ==
                                                      0
                                                  ? getTranslated(
                                                      'phone_number_not_verified',
                                                      context,
                                                    )
                                                  : getTranslated(
                                                      'cant_update_phone_number',
                                                      context,
                                                    ),
                                              toolTipKey: phoneToolTipKey,
                                              suffixAssetUrl:
                                                  AuthHelper.isPhoneVerificationEnable(
                                                        config,
                                                      ) &&
                                                      profileProvider
                                                              .userInfoModel
                                                              ?.isPhoneVerified ==
                                                          0
                                                  ? Images
                                                        .notVerifiedProfileIcon
                                                  : Images.verifiedProfileIcon,
                                              focusNode: phoneFocus,
                                              nextFocus: passwordFocus,
                                              inputType: TextInputType.phone,
                                              onSuffixTap: () {
                                                final configModel =
                                                    Provider.of<SplashProvider>(
                                                      context,
                                                      listen: false,
                                                    ).configModel;
                                                final VerificationProvider
                                                verificationProvider =
                                                    Provider.of<
                                                      VerificationProvider
                                                    >(context, listen: false);
                                                String userInput =
                                                    (countryCode ?? '') +
                                                    (_phoneController?.text
                                                            .trim() ??
                                                        '');
                                                verificationProvider
                                                    .sendVerificationCode(
                                                      context,
                                                      configModel!,
                                                      userInput,
                                                      type: VerificationType
                                                          .phone
                                                          .name,
                                                      fromPage:
                                                          FromPage.profile.name,
                                                    );
                                              },
                                            );
                                          },
                                        );
                                      },
                                    ),
                                    const SizedBox(
                                      height: Dimensions.paddingSizeDefault,
                                    ),

                                    CustomTextFieldWidget(
                                      title: getTranslated('password', context),
                                      hintText: getTranslated(
                                        'password_hint',
                                        context,
                                      ),
                                      fillColor: JebnahTokens.surface(context),
                                      isShowBorder: true,
                                      isPassword: true,
                                      isShowSuffixIcon: true,
                                      controller: _passwordController,
                                      focusNode: passwordFocus,
                                      nextFocus: confirmPasswordFocus,
                                    ),
                                    const SizedBox(
                                      height: Dimensions.paddingSizeDefault,
                                    ),

                                    CustomTextFieldWidget(
                                      title: getTranslated(
                                        'confirm_password',
                                        context,
                                      ),
                                      hintText: getTranslated(
                                        'password_hint',
                                        context,
                                      ),
                                      fillColor: JebnahTokens.surface(context),
                                      isShowBorder: true,
                                      isPassword: true,
                                      isShowSuffixIcon: true,
                                      controller: _confirmPasswordController,
                                      focusNode: confirmPasswordFocus,
                                      inputAction: TextInputAction.done,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),

                              CustomButtonWidget(
                                isLoading: profileProvider.isLoading ||
                                    profileProvider.userInfoModel == null,
                                backgroundColor: JebnahTokens.isDark(context)
                                    ? JebnahTokens.green
                                    : JebnahTokens.navyMid,
                                borderRadius: 28,
                                height: 50,
                                buttonText: getTranslated('save', context),
                                onPressed: () async => _onSubmit(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }

  Future<void> _initLoading() async {
    final ProfileProvider profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    final AuthProvider authProvider = Provider.of<AuthProvider>(
      context,
      listen: false,
    );

    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    firstNameFocus = FocusNode();
    lastNameFocus = FocusNode();
    emailFocus = FocusNode();
    phoneFocus = FocusNode();
    passwordFocus = FocusNode();
    confirmPasswordFocus = FocusNode();

    if (profileProvider.userInfoModel == null) {
      await profileProvider.getUserInfo(true, isUpdate: false).then((_) {
        if (!mounted) return;
        _firstNameController?.text = profileProvider.userInfoModel?.fName ?? '';
        _lastNameController?.text = profileProvider.userInfoModel?.lName ?? '';
        _emailController?.text = profileProvider.userInfoModel?.email ?? '';

        if (profileProvider.userInfoModel?.phone?.isNotEmpty ?? false) {
          authProvider.toggleIsNumberLogin(value: true, isUpdate: false);
          countryCode = PhoneNumberCheckerHelper.getCountryCode(
            profileProvider.userInfoModel?.phone,
          );
          _phoneController?.text = PhoneNumberCheckerHelper.getPhoneNumber(
            profileProvider.userInfoModel?.phone ?? '',
            countryCode ?? '',
          )!;
          profileProvider.setCountryCode(countryCode ?? '', isUpdate: true);
        }
      });
    } else {
      _firstNameController?.text = profileProvider.userInfoModel?.fName ?? '';
      _lastNameController?.text = profileProvider.userInfoModel?.lName ?? '';
      _emailController?.text = profileProvider.userInfoModel?.email ?? '';

      if (profileProvider.userInfoModel?.phone?.isNotEmpty ?? false) {
        authProvider.toggleIsNumberLogin(value: true, isUpdate: false);
        countryCode = PhoneNumberCheckerHelper.getCountryCode(
          profileProvider.userInfoModel?.phone,
        );
        _phoneController?.text = PhoneNumberCheckerHelper.getPhoneNumber(
          profileProvider.userInfoModel?.phone ?? '',
          countryCode ?? '',
        )!;
        profileProvider.setCountryCode(countryCode ?? '', isUpdate: false);
      }
    }

    // _firstNameController?.text = profileProvider.userInfoModel?.fName ?? '';
    // _lastNameController?.text = profileProvider.userInfoModel?.lName ?? '';
    // _emailController?.text = profileProvider.userInfoModel?.email ?? '';
    //
    // if(profileProvider.userInfoModel?.phone?.isNotEmpty ?? false){
    //   print("-------------------------(ORIGINAL)---------------${profileProvider.userInfoModel?.phone ?? ''} ");
    //   authProvider.toggleIsNumberLogin(value: true, isUpdate: false);
    //   countryCode = PhoneNumberCheckerHelper.getCountryCode(profileProvider.userInfoModel?.phone);
    //   _phoneController?.text = PhoneNumberCheckerHelper.getPhoneNumber(profileProvider.userInfoModel?.phone ?? '', countryCode ?? '')!;
    //
    //   print("-----------------(COUNTRY CODE) $countryCode and ------------(PHONE)----------${_phoneController?.text}");
    //
    // }
  }

  Future<void> _onSubmit() async {
    final ProfileProvider profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    final AuthProvider authProvider = Provider.of<AuthProvider>(
      context,
      listen: false,
    );

    String firstName = _firstNameController?.text.trim() ?? '';
    String lastName = _lastNameController?.text.trim() ?? '';
    String phoneNumber =
        (countryCode ?? '') + (_phoneController?.text.trim() ?? '');

    bool isPhoneValid = PhoneNumberCheckerHelper.isPhoneValidWithCountryCode(
      phoneNumber,
    );

    String password = _passwordController?.text.trim() ?? '';
    String confirmPassword = _confirmPasswordController?.text.trim() ?? '';
    if (profileProvider.userInfoModel?.fName == firstName &&
        profileProvider.userInfoModel?.lName == lastName &&
        profileProvider.userInfoModel?.phone == phoneNumber &&
        profileProvider.userInfoModel?.email == _emailController?.text &&
        profileProvider.file == null &&
        profileProvider.data == null &&
        password.isEmpty &&
        confirmPassword.isEmpty) {
      showCustomSnackBarHelper(
        getTranslated('change_something_to_update', context),
      );
    } else if (firstName.isEmpty) {
      showCustomSnackBarHelper(getTranslated('enter_first_name', context));
    } else if (lastName.isEmpty) {
      showCustomSnackBarHelper(getTranslated('enter_last_name', context));
    } else if (phoneNumber.isEmpty) {
      showCustomSnackBarHelper(getTranslated('enter_phone_number', context));
    } else if (!isPhoneValid) {
      showCustomSnackBarHelper(getTranslated('invalid_phone_number', context));
    } else if ((password.isNotEmpty && password.length < 6) ||
        (confirmPassword.isNotEmpty && confirmPassword.length < 6)) {
      showCustomSnackBarHelper(getTranslated('password_should_be', context));
    } else if (password != confirmPassword) {
      showCustomSnackBarHelper(
        getTranslated('password_did_not_match', context),
      );
    } else {
      UserInfoModel? updateUserInfoModel = profileProvider.userInfoModel;
      updateUserInfoModel?.fName = _firstNameController?.text;
      updateUserInfoModel?.lName = _lastNameController?.text;
      updateUserInfoModel?.phone = phoneNumber;
      updateUserInfoModel?.email = _emailController?.text;
      ResponseModel responseModel = await profileProvider.updateUserInfo(
        updateUserInfoModel!,
        password,
        profileProvider.file,
        profileProvider.data,
        authProvider.getUserToken(),
      );

      if (responseModel.isSuccess) {
        profileProvider.getUserInfo(true);
        _passwordController?.text = '';
        _confirmPasswordController?.text = '';

        showCustomSnackBarHelper('updated_successfully'.tr, isError: false);
      } else {
        showCustomSnackBarHelper(responseModel.message!, isError: true);
      }
      setState(() {});
    }
  }
}

void showLoader(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false, // Prevent dismiss by tapping outside
    builder: (BuildContext context) {
      return const CustomLoaderWidget(color: Colors.white);
      // return Dialog(
      //
      //   backgroundColor: Colors.white,
      //   shape: const RoundedRectangleBorder(
      //     borderRadius: BorderRadius.all(Radius.circular(Dimensions.radiusSizeSmall)), // Rectangle shape
      //   ),
      //   child: ConstrainedBox(
      //     constraints: const BoxConstraints(minWidth: 50, maxWidth: 100),
      //     child: const Padding(
      //       padding: EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge),
      //       child: Column(mainAxisSize: MainAxisSize.min, children: [
      //         Center(child: CircularProgressIndicator(),
      //         ),
      //       ]),
      //     ),
      //   ),
      // );
    },
  );
}
