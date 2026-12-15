import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/notification/providers/notification_provider.dart';
import '../../features/splash/providers/splash_provider.dart';
import '../../helper/route_helper.dart';
import '../../localization/language_constraints.dart';
import '../../theme/jebnah_design_tokens.dart';
import '../../utill/styles.dart';
import '../providers/cart_provider.dart';
import 'jebnah_icon.dart';

/// Shared mobile top search bar with cart & notification floating icons,
/// reused across Categories, Favorites, and Orders screens.
class JebnahSearchTopBar extends StatelessWidget {
  final bool showBackButton;
  final bool showDivider;

  const JebnahSearchTopBar({
    super.key,
    this.showBackButton = false,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);

    return Container(
      color: JebnahTokens.background(context),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Row(
                children: [
                  if (showBackButton) ...[
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 19,
                        color: JebnahTokens.textPrimary(context),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 4),
                  ],

                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => RouteHelper.getSearchProduct(),
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? JebnahTokens.navyInputDark
                              : JebnahTokens.surfaceMutedLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: JebnahTokens.border(context)
                                .withValues(alpha: 0.6),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          children: [
                            JebnahIcon(
                              JebnahIcons.search,
                              size: 19,
                              color: JebnahTokens.textMuted(context),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                getTranslated(
                                  'search_categories_hint',
                                  context,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: poppinsRegular.copyWith(
                                  fontSize: 12.5,
                                  color: JebnahTokens.textMuted(context),
                                ),
                              ),
                            ),
                            JebnahIcon(
                              JebnahIcons.camera,
                              size: 19,
                              color: JebnahTokens.textMuted(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 6),

                  Consumer<CartProvider>(
                    builder: (context, cartProvider, _) {
                      final int count = cartProvider.getTotalCartQuantity();
                      return _TopFloatingIcon(
                        icon: JebnahIcons.bagLine,
                        showDot: count > 0,
                        badgeCount: count,
                        onTap: () {
                          Provider.of<SplashProvider>(
                            context,
                            listen: false,
                          ).setPageIndex(2);
                        },
                      );
                    },
                  ),

                  Consumer<NotificationProvider>(
                    builder: (context, notifProvider, _) {
                      final bool hasNotif =
                          notifProvider.notificationList?.isNotEmpty ?? false;
                      return _TopFloatingIcon(
                        icon: JebnahIcons.bellLine,
                        showDot: hasNotif,
                        onTap: () => RouteHelper.getNotificationScreen(),
                      );
                    },
                  ),
                ],
              ),
            ),
            if (showDivider)
              Divider(
                height: 1,
                color: JebnahTokens.border(context).withValues(alpha: 0.7),
              ),
          ],
        ),
      ),
    );
  }
}

class _TopFloatingIcon extends StatelessWidget {
  final String icon;
  final bool showDot;
  final int? badgeCount;
  final VoidCallback onTap;

  const _TopFloatingIcon({
    required this.icon,
    required this.showDot,
    this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasCount = badgeCount != null && badgeCount! > 0;

    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            JebnahIcon(
              icon,
              size: 22,
              color: JebnahTokens.textPrimary(context),
            ),
            if (hasCount)
              PositionedDirectional(
                top: -5,
                end: -6,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: JebnahTokens.rose,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    badgeCount! > 99 ? '99+' : '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                ),
              )
            else if (showDot)
              PositionedDirectional(
                top: -1,
                end: -1,
                child: Container(
                  width: 7.5,
                  height: 7.5,
                  decoration: const BoxDecoration(
                    color: JebnahTokens.rose,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
