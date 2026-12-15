import 'package:flutter/material.dart';
import '../../../../common/widgets/text_hover_widget.dart';
import '../../../../helper/responsive_helper.dart';
import '../../../../localization/language_constraints.dart';
import '../../../../theme/jebnah_design_tokens.dart';
import '../../../../utill/dimensions.dart';
import '../../../../utill/styles.dart';

class TitleWidget extends StatelessWidget {
  final String? title;
  final Function? onTap;
  final String? badgeText;
  final Color? badgeBackgroundColor;
  final Color? badgeTextColor;
  final Widget? trailingWidget;
  final String? actionText;
  final EdgeInsetsGeometry? padding;

  const TitleWidget({
    super.key,
    required this.title,
    this.onTap,
    this.badgeText,
    this.badgeBackgroundColor,
    this.badgeTextColor,
    this.trailingWidget,
    this.actionText,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool isDark = JebnahTokens.isDark(context);

    return Container(
      padding: padding ??
          EdgeInsets.symmetric(
            horizontal: isDesktop ? 0 : 16,
            vertical: 10,
          ),
      margin: isDesktop
          ? const EdgeInsets.symmetric(horizontal: 5, vertical: 10)
          : EdgeInsets.zero,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    title ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: poppinsBold.copyWith(
                      fontSize: isDesktop
                          ? Dimensions.fontSizeExtraLarge
                          : 16,
                      color: JebnahTokens.textPrimary(context),
                    ),
                  ),
                ),
                if (badgeText != null && badgeText!.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBackgroundColor ??
                          JebnahTokens.greenTint(context),
                      borderRadius: BorderRadius.circular(
                        JebnahTokens.radiusFull,
                      ),
                    ),
                    child: Text(
                      badgeText!,
                      style: poppinsSemiBold.copyWith(
                        fontSize: 11,
                        color: badgeTextColor ?? JebnahTokens.green,
                      ),
                    ),
                  ),
                ],
                if (trailingWidget != null) ...[
                  const SizedBox(width: 8),
                  trailingWidget!,
                ],
              ],
            ),
          ),
          if (onTap != null)
            InkWell(
              borderRadius: BorderRadius.circular(JebnahTokens.radiusSm),
              onTap: onTap as void Function()?,
              child: TextHoverWidget(
                builder: (bool isHovered) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Text(
                    actionText ?? getTranslated('all', context),
                    style: poppinsSemiBold.copyWith(
                      fontSize: isDesktop
                          ? Dimensions.fontSizeDefault
                          : 13,
                      color: isHovered
                          ? JebnahTokens.green
                          : (isDark
                              ? JebnahTokens.green
                              : JebnahTokens.navyMid),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
