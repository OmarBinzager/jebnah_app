import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/custom_loader_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class SignOutDialogWidget extends StatelessWidget {
  const SignOutDialogWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) => Dialog(
        backgroundColor: JebnahTokens.card(context),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: JebnahTokens.border(context)),
        ),
        child: Container(
          width: 340,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: JebnahTokens.rose.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: JebnahIcon(
                    JebnahIcons.logoutLine,
                    size: 30,
                    color: JebnahTokens.rose,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                getTranslated('want_to_sign_out', context),
                style: poppinsBold.copyWith(
                  fontSize: Dimensions.fontSizeLarge,
                  color: JebnahTokens.textPrimary(context),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (auth.isLoading)
                const Center(
                  child: CustomLoaderWidget(color: JebnahTokens.rose),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          side: BorderSide(color: JebnahTokens.border(context)),
                        ),
                        child: Text(
                          getTranslated('no', context),
                          style: poppinsSemiBold.copyWith(
                            color: JebnahTokens.textPrimary(context),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          auth.signOut().then((value) {
                            if (context.mounted) {
                              showCustomSnackBarHelper(
                                getTranslated('logout_successful', context),
                                isError: false,
                              );

                              if (ResponsiveHelper.isWeb()) {
                                RouteHelper.getMainRoute(
                                  action: RouteAction.pushNamedAndRemoveUntil,
                                );
                              } else {
                                RouteHelper.getLoginRoute(
                                  action: RouteAction.pushNamedAndRemoveUntil,
                                );
                              }
                            }
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: JebnahTokens.rose,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          getTranslated('yes', context),
                          style: poppinsBold.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
