import 'package:flutter/material.dart';
import '../../../../common/enums/footer_type_enum.dart';
import '../../../../helper/responsive_helper.dart';
import '../../../../helper/route_helper.dart';
import '../../../../localization/language_constraints.dart';
import '../../../../theme/jebnah_design_tokens.dart';
import '../../../../utill/styles.dart';
import 'footer_web_widget.dart';

class NotLoggedInWidget extends StatelessWidget {
  final String? title;
  final String? subtitle;

  const NotLoggedInWidget({
    super.key,
    this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool isDark = JebnahTokens.isDark(context);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Center(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 28,
                vertical: isDesktop ? 60 : 24,
              ),
              constraints: BoxConstraints(
                minHeight: isDesktop
                    ? 460
                    : MediaQuery.sizeOf(context).height * 0.72,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/image/guest_mode.png',
                      width: 120,
                      height: 120,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 22),
                    Text(
                      title ??
                          getTranslated('currently_browsing_as_guest', context),
                      textAlign: TextAlign.center,
                      style: poppinsBold.copyWith(
                        fontSize: 17,
                        color: JebnahTokens.textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 300),
                      child: Text(
                        subtitle ??
                            getTranslated('guest_mode_subtitle', context),
                        textAlign: TextAlign.center,
                        style: poppinsRegular.copyWith(
                          fontSize: 13.5,
                          color: JebnahTokens.textMuted(context),
                          height: 1.55,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: 215,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          RouteHelper.getLoginRoute(
                            action: RouteAction.pushNamedAndRemoveUntil,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark
                              ? JebnahTokens.green
                              : JebnahTokens.navyDark,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        child: Text(
                          getTranslated('login', context),
                          style: poppinsBold.copyWith(
                            fontSize: 14.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        RouteHelper.getCreateAccount();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: Text(
                          getTranslated('create_new_account', context),
                          style: poppinsSemiBold.copyWith(
                            fontSize: 13.5,
                            color: JebnahTokens.green,
                            decoration: TextDecoration.underline,
                            decorationColor: JebnahTokens.green,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (ResponsiveHelper.isWeb())
          const FooterWebWidget(footerType: FooterType.sliver),
      ],
    );
  }
}
