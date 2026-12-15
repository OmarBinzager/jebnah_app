import 'package:flutter/services.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../common/widgets/custom_alert_dialog_widget.dart';
import '../../../../common/widgets/jebnah_icon.dart';
import '../../../../features/splash/providers/splash_provider.dart';
import '../../../../helper/responsive_helper.dart';
import '../../../../localization/language_constraints.dart';
import '../../../../theme/jebnah_design_tokens.dart';
import 'package:provider/provider.dart';

class CustomPopScopeWidget extends StatefulWidget {
  final Widget child;
  final Function()? onPopInvoked;
  const CustomPopScopeWidget({
    super.key,
    required this.child,
    this.onPopInvoked,
  });

  @override
  State<CustomPopScopeWidget> createState() => _CustomPopScopeWidgetState();
}

class _CustomPopScopeWidgetState extends State<CustomPopScopeWidget> {
  @override
  Widget build(BuildContext context) {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );

    return PopScope<Object?>(
      canPop: ResponsiveHelper.isWeb() ? true : false,
      onPopInvokedWithResult: (bool didPop, _) {
        if (widget.onPopInvoked != null) {
          widget.onPopInvoked!();
        }

        if (didPop) return;

        if (splashProvider.pageIndex != 0) {
          if (splashProvider.popPageIndex()) {
            return;
          }
          splashProvider.setPageIndex(0);
          return;
        }

        if (splashProvider.pageIndex == 0) {
          if (Platform.isIOS) {
            // On iOS, apps should not prompt to exit or terminate programmatically
            return;
          }
          ResponsiveHelper().showDialogOrBottomSheet(
            context,
            CustomAlertDialogWidget(
              title: getTranslated('close_the_app', context),
              subTitle: getTranslated('do_you_want_to_close_and', context),
              rightButtonText: getTranslated('exit', context),
              buttonColor: JebnahTokens.rose,
              iconWidget: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: JebnahTokens.rose.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: JebnahIcon(
                    JebnahIcons.logoutLine,
                    size: 28,
                    color: JebnahTokens.rose,
                  ),
                ),
              ),
              onPressRight: () {
                if (Platform.isAndroid) {
                  SystemNavigator.pop();
                } else if (!Platform.isIOS) {
                  exit(0);
                }
              },
            ),
          );
        }
      },
      child: widget.child,
    );
  }
}
