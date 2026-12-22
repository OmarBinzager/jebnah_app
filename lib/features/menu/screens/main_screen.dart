import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/widgets/custom_pop_scope_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../features/address/providers/location_provider.dart';
import '../../../features/home/screens/home_screens.dart';
import '../../../features/menu/domain/models/custom_drawer_controller_model.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/refer_and_earn/screens/refer_hint_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class MainScreen extends StatefulWidget {
  final bool isReload;
  final bool fromIntro;
  final CustomDrawerController drawerController;
  const MainScreen({
    super.key,
    required this.drawerController,
    this.isReload = true,
    this.fromIntro = false,
  });

  static const Set<int> _bottomNavPageIndices = {0, 1, 2, 3, 4, 8, 12};

  static bool shouldShowBottomNav(int pageIndex) {
    return _bottomNavPageIndices.contains(pageIndex);
  }

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool canExit = kIsWeb;

  @override
  void initState() {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );
    splashProvider.initializeScreenList();
    if (widget.isReload) {
      HomeScreen.loadData(true, context);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool isDark = JebnahTokens.isDark(context);

    return Consumer<SplashProvider>(
      builder: (context, splash, child) {
        final bool hasCustomHeader =
            splash.pageIndex == 0 ||
            splash.pageIndex == 1 ||
            splash.pageIndex == 2 ||
            splash.pageIndex == 3 ||
            splash.pageIndex == 4 ||
            splash.pageIndex == 12;
        final bool showBottomNav =
            !kIsWeb &&
            !isDesktop &&
            MainScreen.shouldShowBottomNav(splash.pageIndex);

        return CustomPopScopeWidget(
          child: Consumer<ProfileProvider>(
            builder: (context, profileProvider, child) {
              return Consumer<LocationProvider>(
                builder: (context, locationProvider, child) => InkWell(
                  onTap: () {
                    if (!ResponsiveHelper.isDesktop(context) &&
                        !kIsWeb &&
                        widget.drawerController.isOpen()) {
                      widget.drawerController.toggle();
                    }
                  },
                  child: Scaffold(
                    extendBody: showBottomNav,
                    backgroundColor: JebnahTokens.background(context),
                    // Home & Categories render their own custom top header on mobile
                    appBar: (isDesktop || kIsWeb || hasCustomHeader)
                        ? null
                        : AppBar(
                            toolbarHeight: 58,
                            backgroundColor: JebnahTokens.card(context),
                            surfaceTintColor: Colors.transparent,
                            elevation: 0,
                            automaticallyImplyLeading: false,
                            bottom: PreferredSize(
                              preferredSize: const Size.fromHeight(1),
                              child: Divider(
                                height: 1,
                                color: JebnahTokens.border(context),
                              ),
                            ),
                            leading: IconButton(
                              icon: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: JebnahTokens.textPrimary(context),
                                size: 19,
                              ),
                              onPressed: () {
                                if (!splash.popPageIndex()) {
                                  splash.setPageIndex(0);
                                }
                              },
                            ),
                            title: Text(
                              getTranslated(
                                splash.screenList[splash.pageIndex].title,
                                context,
                              ),
                              style: poppinsBold.copyWith(
                                fontSize: Dimensions.fontSizeLarge,
                                color: JebnahTokens.textPrimary(context),
                              ),
                            ),
                            actions: [
                              IconButton(
                                onPressed: () =>
                                    RouteHelper.getSearchProduct(),
                                icon: JebnahIcon(
                                  JebnahIcons.search,
                                  size: 21,
                                  color: JebnahTokens.textPrimary(context),
                                ),
                              ),
                              if (splash.screenList[splash.pageIndex].title ==
                                  'loyalty_point')
                                IconButton(
                                  onPressed: () {
                                    ResponsiveHelper().showDialogOrBottomSheet(
                                      context,
                                      ReferHintWidget(
                                        hintList: profileProvider.hintList,
                                      ),
                                    );
                                  },
                                  icon: Icon(
                                    Icons.info_outline,
                                    color: JebnahTokens.textPrimary(context),
                                  ),
                                ),
                              Consumer<CartProvider>(
                                builder: (context, cartProvider, _) {
                                  final qty =
                                      cartProvider.getTotalCartQuantity();
                                  return IconButton(
                                    onPressed: () => splash.setPageIndex(2),
                                    icon: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        JebnahIcon(
                                          JebnahIcons.bagLine,
                                          size: 22,
                                          color:
                                              JebnahTokens.textPrimary(context),
                                        ),
                                        if (qty > 0)
                                          PositionedDirectional(
                                            top: -4,
                                            end: -5,
                                            child: Container(
                                              padding: const EdgeInsets.all(3),
                                              constraints: const BoxConstraints(
                                                minWidth: 16,
                                                minHeight: 16,
                                              ),
                                              decoration: const BoxDecoration(
                                                color: JebnahTokens.rose,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Center(
                                                child: Text(
                                                  qty > 99 ? '99+' : '$qty',
                                                  style: poppinsBold.copyWith(
                                                    color: Colors.white,
                                                    fontSize: 8.5,
                                                    height: 1,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                onPressed: () =>
                                    RouteHelper.getNotificationScreen(),
                                icon: JebnahIcon(
                                  JebnahIcons.bellLine,
                                  size: 22,
                                  color: JebnahTokens.textPrimary(context),
                                ),
                              ),
                            ],
                          ),
                    bottomNavigationBar: showBottomNav
                        ? _buildBottomNavigationBar(splash, isDark)
                        : null,
                    body: splash.screenList[splash.pageIndex].screen,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildBottomNavigationBar(SplashProvider splash, bool isDark) {
    final List<_NavItem> navItems = [
      _NavItem(
        label: getTranslated('home', context),
        icon: JebnahIcons.homeLine,
        activeIcon: JebnahIcons.homeFill,
        pageIndex: 0,
      ),
      _NavItem(
        label: getTranslated('categories', context),
        icon: JebnahIcons.categoriesLine,
        activeIcon: JebnahIcons.categoriesFill,
        pageIndex: 1,
      ),
      _NavItem(
        label: getTranslated('orders_nav', context),
        icon: JebnahIcons.ordersLine,
        activeIcon: JebnahIcons.ordersFill,
        pageIndex: 4,
        showOrdersBadge: true,
      ),
      _NavItem(
        label: getTranslated('favorites', context),
        icon: JebnahIcons.heartLine,
        activeIcon: JebnahIcons.heartFill,
        pageIndex: 3,
      ),
      _NavItem(
        label: getTranslated('my_account', context),
        icon: JebnahIcons.userLine,
        activeIcon: JebnahIcons.userFill,
        pageIndex: 12,
      ),
    ];

    final Color activeColor =
        isDark ? JebnahTokens.green : JebnahTokens.navyMid;
    final Color inactiveColor = JebnahTokens.textMuted(context);

    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? JebnahTokens.navySurfaceDark : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(
            top: BorderSide(
              color: JebnahTokens.border(context).withValues(alpha: 0.45),
              width: 0.8,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
              blurRadius: 20,
              spreadRadius: 0,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 66,
              child: Row(
              children: navItems.map((item) {
                final bool isSelected = splash.pageIndex == item.pageIndex;
                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => splash.setPageIndex(item.pageIndex),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Top active indicator pill flush with the top edge of the bar
                        Positioned(
                          top: 0,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            width: isSelected ? 28 : 0,
                            height: 4.5,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? activeColor
                                  : Colors.transparent,
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(6),
                              ),
                            ),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 4),
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                JebnahIcon(
                                  isSelected ? item.activeIcon : item.icon,
                                  size: 24,
                                  color:
                                      isSelected ? activeColor : inactiveColor,
                                ),
                                if (item.showOrdersBadge)
                                  Consumer<OrderProvider>(
                                    builder: (context, orderProvider, _) {
                                      final int activeCount = orderProvider
                                              .runningOrderList?.length ??
                                          0;
                                      if (activeCount <= 0) {
                                        return const SizedBox.shrink();
                                      }
                                      return PositionedDirectional(
                                        top: -4,
                                        end: -6,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 1,
                                          ),
                                          constraints: const BoxConstraints(
                                            minWidth: 16,
                                            minHeight: 16,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFCA5A5),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: isDark
                                                  ? JebnahTokens.navySurfaceDark
                                                  : Colors.white,
                                              width: 1.2,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              activeCount > 99
                                                  ? '99+'
                                                  : '$activeCount',
                                              style: poppinsBold.copyWith(
                                                fontSize: 8.5,
                                                color: Colors.white,
                                                height: 1,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: (isSelected
                                      ? poppinsBold
                                      : poppinsMedium)
                                  .copyWith(
                                fontSize: 11,
                                color: isSelected ? activeColor : inactiveColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    ),
    );
  }
}

class _NavItem {
  final String label;
  final String icon;
  final String activeIcon;
  final int pageIndex;
  final bool showOrdersBadge;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.pageIndex,
    this.showOrdersBadge = false,
  });
}
