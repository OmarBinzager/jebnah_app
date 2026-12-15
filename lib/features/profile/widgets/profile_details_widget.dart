import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/custom_button_widget.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../features/menu/widgets/sign_out_dialog_widget.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class ProfileDetailsWidget extends StatelessWidget {
  const ProfileDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);

    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, _) {
        if (profileProvider.isLoading || profileProvider.userInfoModel == null) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: CustomLoaderWidget(color: JebnahTokens.green),
            ),
          );
        }

        final userInfo = profileProvider.userInfoModel!;
        final String fullName =
            '${userInfo.fName ?? ''} ${userInfo.lName ?? ''}'.trim();
        final bool isEmailVerified =
            userInfo.emailVerifiedAt != null &&
            userInfo.emailVerifiedAt!.isNotEmpty;
        final bool isPhoneVerified = userInfo.isPhoneVerified == 1;

        return Center(
          child: Container(
            width: isDesktop ? Dimensions.webScreenWidth : double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 0 : 16,
              vertical: 8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ProfileInfoFieldCard(
                  icon: JebnahIcons.userLine,
                  label: getTranslated('full_name', context),
                  value: fullName.isNotEmpty ? fullName : '-',
                ),
                const SizedBox(height: 12),

                _ProfileInfoFieldCard(
                  icon: JebnahIcons.mailLine,
                  label: getTranslated('email', context),
                  value: (userInfo.email != null && userInfo.email!.isNotEmpty)
                      ? userInfo.email!
                      : '-',
                  trailing: isEmailVerified ? const _VerifiedBadge() : null,
                ),
                const SizedBox(height: 12),

                _ProfileInfoFieldCard(
                  icon: JebnahIcons.phoneLine,
                  label: getTranslated('mobile_number', context),
                  value: (userInfo.phone != null && userInfo.phone!.isNotEmpty)
                      ? userInfo.phone!
                      : '-',
                  trailing: isPhoneVerified ? const _VerifiedBadge() : null,
                ),
                const SizedBox(height: 18),

                // Privacy & encryption notice banner
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: JebnahTokens.greenTint(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: JebnahTokens.green.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Row(
                    children: [
                      JebnahIcon(
                        JebnahIcons.shieldCheckLine,
                        size: 22,
                        color: JebnahTokens.isDark(context)
                            ? JebnahTokens.green
                            : JebnahTokens.navyMid,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          getTranslated('data_privacy_notice', context),
                          style: poppinsRegular.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            color: JebnahTokens.textPrimary(context),
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (!isDesktop) ...[
                  const SizedBox(height: 18),
                  CustomButtonWidget(
                    buttonText: getTranslated('update_profile', context),
                    backgroundColor: JebnahTokens.green,
                    borderRadius: 14,
                    height: 50,
                    onPressed: () => RouteHelper.getProfileEditRoute(),
                  ),
                ],

                const SizedBox(height: 20),

                // Logout button
                Center(
                  child: TextButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const SignOutDialogWidget(),
                      );
                    },
                    icon: const JebnahIcon(
                      JebnahIcons.logoutLine,
                      size: 20,
                      color: JebnahTokens.rose,
                    ),
                    label: Text(
                      getTranslated('logout', context),
                      style: poppinsSemiBold.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: JebnahTokens.rose,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileInfoFieldCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Widget? trailing;

  const _ProfileInfoFieldCard({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: JebnahTokens.card(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: JebnahTokens.border(context)),
      ),
      child: Row(
        children: [
          JebnahIcon(
            icon,
            size: 21,
            color: JebnahTokens.textMuted(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: poppinsRegular.copyWith(
                    fontSize: Dimensions.fontSizeExtraSmall,
                    color: JebnahTokens.textMuted(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: poppinsSemiBold.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: JebnahTokens.textPrimary(context),
                  ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class _VerifiedBadge extends StatelessWidget {
  const _VerifiedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: JebnahTokens.greenTint(context),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 14,
            color: JebnahTokens.green,
          ),
          const SizedBox(width: 4),
          Text(
            getTranslated('verified', context),
            style: poppinsSemiBold.copyWith(
              fontSize: Dimensions.fontSizeExtraSmall,
              color: JebnahTokens.green,
            ),
          ),
        ],
      ),
    );
  }
}
