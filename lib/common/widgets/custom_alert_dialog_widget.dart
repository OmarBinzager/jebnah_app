import 'package:flutter/material.dart';

import '../../../../common/widgets/custom_asset_image_widget.dart';
import '../../../../common/widgets/custom_loader_widget.dart';
import '../../../../helper/responsive_helper.dart';
import '../../../../localization/language_constraints.dart';
import '../../../../theme/jebnah_design_tokens.dart';
import '../../../../utill/dimensions.dart';
import '../../../../utill/styles.dart';

class CustomAlertDialogWidget extends StatelessWidget {
  final String? image;
  final IconData? icon;
  final String? title;
  final String? subTitle;
  final String? leftButtonText;
  final String? rightButtonText;
  final Function? onPressLeft;
  final Function? onPressRight;
  final Color? iconColor;
  final Widget? child;
  final bool? isLoading;
  final Color? buttonColor;
  final Widget? iconWidget;

  const CustomAlertDialogWidget({
    super.key,
    this.image,
    this.icon,
    this.title,
    this.subTitle,
    this.leftButtonText,
    this.rightButtonText,
    this.onPressLeft,
    this.onPressRight,
    this.iconColor,
    this.child,
    this.isLoading = false,
    this.buttonColor,
    this.iconWidget,
  });

  @override
  Widget build(BuildContext context) {
    final Color confirmColor = buttonColor ?? JebnahTokens.rose;

    return _CustomAlertDialogShape(
      child:
          child ??
          Container(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            width: ResponsiveHelper.isDesktop(context)
                ? (Dimensions.webScreenWidth / 2)
                : MediaQuery.sizeOf(context).width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (ResponsiveHelper.isDesktop(context))
                  const SizedBox(height: 12),

                if (image != null) ...[
                  CustomAssetImageWidget(image!, width: 52),
                  const SizedBox(height: 14),
                ],

                if (icon != null) ...[
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: (iconColor ?? confirmColor).withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon!,
                      size: 30,
                      color: iconColor ?? confirmColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                if (iconWidget != null) ...[
                  iconWidget!,
                  const SizedBox(height: 14),
                ],

                if (title != null)
                  Text(
                    title!,
                    style: poppinsBold.copyWith(
                      fontSize: 18,
                      color: JebnahTokens.textPrimary(context),
                    ),
                    textAlign: TextAlign.center,
                  ),

                if (subTitle != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    subTitle!,
                    style: poppinsRegular.copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                      color: JebnahTokens.textMuted(context),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],

                const SizedBox(height: 24),

                if (isLoading ?? false)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: CustomLoaderWidget(color: confirmColor),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            if (onPressLeft != null) {
                              onPressLeft!();
                            } else {
                              Navigator.pop(context);
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            side: BorderSide(
                              color: JebnahTokens.border(context),
                            ),
                          ),
                          child: Text(
                            leftButtonText ?? getTranslated('no', context),
                            style: poppinsSemiBold.copyWith(
                              color: JebnahTokens.textPrimary(context),
                              fontSize: Dimensions.fontSizeDefault,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (onPressRight != null) {
                              onPressRight!();
                            } else {
                              Navigator.pop(context);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: confirmColor,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            rightButtonText ?? getTranslated('yes', context),
                            style: poppinsBold.copyWith(
                              color: Colors.white,
                              fontSize: Dimensions.fontSizeDefault,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
    );
  }
}

class _CustomAlertDialogShape extends StatelessWidget {
  final Widget child;
  const _CustomAlertDialogShape({required this.child});

  @override
  Widget build(BuildContext context) {
    return ResponsiveHelper.isDesktop(context)
        ? Dialog(
            backgroundColor: JebnahTokens.card(context),
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: JebnahTokens.border(context)),
            ),
            child: SizedBox(
              width: 400,
              child: Stack(
                children: [
                  child,
                  Positioned(
                    top: 10,
                    right: 10,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: JebnahTokens.surfaceMuted(context),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: JebnahTokens.textPrimary(context),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        : SafeArea(
            top: false,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.72,
              ),
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              decoration: BoxDecoration(
                color: JebnahTokens.card(context),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                border: Border(
                  top: BorderSide(color: JebnahTokens.border(context)),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 4,
                    width: 42,
                    decoration: BoxDecoration(
                      color: JebnahTokens.border(context),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Flexible(child: child),
                ],
              ),
            ),
          );
  }
}
