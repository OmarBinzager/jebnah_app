import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/splash/providers/splash_provider.dart';
import '../../helper/route_helper.dart';
import '../../theme/jebnah_design_tokens.dart';
import '../../utill/styles.dart';

/// Unified stacked page header matching the redesigned Personal Info (`profile_screen`)
/// header: bold title on Start, optional badge/actions, and a 38x38 circular back
/// button on End. Works both as a `Scaffold.appBar` and inline inside a `Column`/`Sliver`.
class JebnahStackedAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final Widget? titleBadge;
  final Widget? subTitle;
  final List<Widget>? actions;
  final VoidCallback? onBackPressed;
  final bool showBackButton;
  final Color? backgroundColor;
  final EdgeInsetsGeometry padding;

  const JebnahStackedAppBar({
    super.key,
    required this.title,
    this.titleBadge,
    this.subTitle,
    this.actions,
    this.onBackPressed,
    this.showBackButton = true,
    this.backgroundColor,
    this.padding = const EdgeInsets.fromLTRB(16, 10, 16, 8),
  });

  @override
  Size get preferredSize => Size.fromHeight(subTitle != null ? 74 : 62);

  @override
  Widget build(BuildContext context) {
    final Widget content = SafeArea(
      bottom: false,
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: poppinsBold.copyWith(
                            fontSize: 20,
                            color: JebnahTokens.textPrimary(context),
                          ),
                        ),
                      ),
                      if (titleBadge != null) ...[
                        const SizedBox(width: 8),
                        titleBadge!,
                      ],
                    ],
                  ),
                  if (subTitle != null) ...[
                    const SizedBox(height: 2),
                    subTitle!,
                  ],
                ],
              ),
            ),
            const Spacer(),
            if (actions != null && actions!.isNotEmpty) ...[
              ...actions!,
              if (showBackButton) const SizedBox(width: 8),
            ],
            if (showBackButton)
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onBackPressed ?? () => _defaultBack(context),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: JebnahTokens.card(context),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: JebnahTokens.border(context),
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: JebnahTokens.textPrimary(context),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (backgroundColor != null) {
      return ColoredBox(color: backgroundColor!, child: content);
    }
    return content;
  }

  void _defaultBack(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Provider.of<SplashProvider>(context, listen: false).setPageIndex(0);
      RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
    }
  }
}
