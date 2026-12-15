import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../common/enums/footer_type_enum.dart';
import '../../../../common/widgets/jebnah_icon.dart';
import '../../../../features/splash/providers/splash_provider.dart';
import '../../../../helper/responsive_helper.dart';
import '../../../../helper/route_helper.dart';
import '../../../../localization/app_localization.dart';
import '../../../../localization/language_constraints.dart';
import '../../../../theme/jebnah_design_tokens.dart';
import '../../../../utill/dimensions.dart';
import '../../../../utill/styles.dart';
import 'footer_web_widget.dart';

class NoDataWidget extends StatelessWidget {
  final bool isShowButton;
  final bool isFooter;
  final String? title;
  final String? subTitle;
  final String? image;
  final String? icon;

  const NoDataWidget({
    super.key,
    this.isShowButton = true,
    required this.title,
    this.image,
    this.subTitle,
    this.isFooter = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;
    return ResponsiveHelper.isDesktop(context)
        ? SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: height * 0.65,
                  width: double.infinity,
                  child: NoDataView(
                    image: image,
                    icon: icon,
                    title: title,
                    subTitle: subTitle,
                    isShowButton: isShowButton,
                  ),
                ),
                isFooter
                    ? const FooterWebWidget(footerType: FooterType.nonSliver)
                    : const SizedBox(),
              ],
            ),
          )
        : NoDataView(
            image: image,
            icon: icon,
            title: title,
            subTitle: subTitle,
            isShowButton: isShowButton,
          );
  }
}

class NoDataView extends StatelessWidget {
  const NoDataView({
    super.key,
    this.image,
    this.icon,
    this.title,
    this.subTitle,
    this.isShowButton = true,
  });

  final String? image;
  final String? icon;
  final String? title;
  final String? subTitle;
  final bool isShowButton;

  String _resolveIcon() {
    if (icon != null) return icon!;
    final String img = (image ?? '').toLowerCase();
    if (img.contains('order')) return JebnahIcons.boxLine;
    if (img.contains('coupon') || img.contains('offer')) {
      return JebnahIcons.ticketLine;
    }
    if (img.contains('address') || img.contains('location')) {
      return JebnahIcons.locationLine;
    }
    if (img.contains('cart') || img.contains('bag')) {
      return JebnahIcons.bagLine;
    }
    if (img.contains('notif')) return JebnahIcons.bellLine;
    if (img.contains('wish') || img.contains('fav')) {
      return JebnahIcons.heartLine;
    }
    return JebnahIcons.search;
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 106,
              height: 106,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: JebnahTokens.surfaceMuted(context),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: JebnahIcon(
                        _resolveIcon(),
                        size: 38,
                        color: JebnahTokens.textPrimary(context),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 8,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: JebnahTokens.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    left: 8,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white70 : JebnahTokens.navyDark,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            Text(
              title ?? getTranslated('no_result_found', context),
              style: poppinsBold.copyWith(
                color: JebnahTokens.textPrimary(context),
                fontSize: 18,
              ),
              textAlign: TextAlign.center,
            ),

            if (subTitle != null && subTitle!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                subTitle!,
                style: poppinsRegular.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: JebnahTokens.textMuted(context),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],

            if (isShowButton) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Provider.of<SplashProvider>(
                    context,
                    listen: false,
                  ).setPageIndex(0);
                  RouteHelper.getMainRoute(
                    action: RouteAction.pushNamedAndRemoveUntil,
                  );
                },
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: isDark
                      ? JebnahTokens.green
                      : JebnahTokens.navyDark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: Text(
                  'lets_shop'.tr,
                  style: poppinsSemiBold.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
