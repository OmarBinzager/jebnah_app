import 'package:flutter/material.dart';
import 'package:jebnah/common/enums/footer_type_enum.dart';
import 'package:jebnah/common/widgets/custom_button_widget.dart';
import 'package:jebnah/common/widgets/custom_text_field_widget.dart';
import 'package:jebnah/common/widgets/footer_web_widget.dart';
import 'package:jebnah/common/widgets/web_app_bar_widget.dart';
import 'package:jebnah/features/auth/enum/verification_type_enum.dart';
import 'package:jebnah/features/auth/providers/auth_provider.dart';
import 'package:jebnah/features/auth/widgets/auth_hero_scaffold.dart';
import 'package:jebnah/helper/custom_snackbar_helper.dart';
import 'package:jebnah/helper/email_checker_helper.dart';
import 'package:jebnah/helper/responsive_helper.dart';
import 'package:jebnah/helper/route_helper.dart';
import 'package:jebnah/localization/language_constraints.dart';
import 'package:jebnah/theme/jebnah_design_tokens.dart';
import 'package:jebnah/utill/images.dart';
import 'package:provider/provider.dart';

class CreateNewPasswordScreen extends StatefulWidget {
  final String? resetToken;
  final String? userInput;

  const CreateNewPasswordScreen({
    super.key,
    required this.resetToken,
    required this.userInput,
  });

  @override
  State<CreateNewPasswordScreen> createState() =>
      _CreateNewPasswordScreenState();
}

class _CreateNewPasswordScreenState extends State<CreateNewPasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);

    return Scaffold(
      backgroundColor: JebnahTokens.background(context),
      appBar: isDesktop
          ? const PreferredSize(
              preferredSize: Size.fromHeight(120),
              child: WebAppBarWidget(),
            )
          : null,
      body: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          return Column(
            children: [
              Expanded(
                child: AuthHeroScaffold(
                  title: getTranslated('create_new_password', context),
                  subtitle: getTranslated(
                    'enter_password_to_create',
                    context,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Decorative open-lock badge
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
                            Images.openLock,
                            color: JebnahTokens.green,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // New Password
                      CustomTextFieldWidget(
                        hintText: getTranslated('password_hint', context),
                        title: getTranslated('new_password', context),
                        isShowBorder: true,
                        isPassword: true,
                        isShowSuffixIcon: true,
                        focusNode: _passwordFocus,
                        nextFocus: _confirmPasswordFocus,
                        controller: _passwordController,
                      ),
                      const SizedBox(height: 16),

                      // Confirm Password
                      CustomTextFieldWidget(
                        hintText: getTranslated('password_hint', context),
                        title: getTranslated('confirm_password', context),
                        isShowBorder: true,
                        isPassword: true,
                        isShowSuffixIcon: true,
                        focusNode: _confirmPasswordFocus,
                        inputAction: TextInputAction.done,
                        controller: _confirmPasswordController,
                      ),
                      const SizedBox(height: 28),

                      // Save Button
                      CustomButtonWidget(
                        isLoading: auth.isLoading,
                        buttonText: getTranslated('save', context),
                        backgroundColor: JebnahTokens.green,
                        borderRadius: 14,
                        height: 52,
                        onPressed: () {
                          final String password =
                              _passwordController.text.trim();
                          final String confirmPassword =
                              _confirmPasswordController.text.trim();

                          if (password.isEmpty) {
                            showCustomSnackBarHelper(
                              getTranslated('enter_new_password', context),
                            );
                          } else if (password.length < 6) {
                            showCustomSnackBarHelper(
                              getTranslated('password_should_be', context),
                            );
                          } else if (confirmPassword.isEmpty) {
                            showCustomSnackBarHelper(
                              getTranslated('enter_confirm_password', context),
                            );
                          } else if (password != confirmPassword) {
                            showCustomSnackBarHelper(
                              getTranslated(
                                'password_did_not_match',
                                context,
                              ),
                            );
                          } else {
                            final bool isNumber = EmailCheckerHelper.isNotValid(
                              widget.userInput ?? '',
                            );

                            final String successMessage = getTranslated(
                              'password_reset_successfully',
                              context,
                            );

                            auth
                                .resetPassword(
                                  widget.userInput,
                                  widget.resetToken,
                                  password,
                                  confirmPassword,
                                  type: isNumber
                                      ? VerificationType.phone.name
                                      : VerificationType.email.name,
                                )
                                .then((value) {
                                  if (value.isSuccess) {
                                    RouteHelper.getLoginRoute(
                                      action:
                                          RouteAction.pushNamedAndRemoveUntil,
                                    );
                                    showCustomSnackBarHelper(
                                      successMessage,
                                      isError: false,
                                    );
                                  } else {
                                    showCustomSnackBarHelper(value.message);
                                  }
                                });
                          }
                        },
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
