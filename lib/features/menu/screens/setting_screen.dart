import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/models/config_model.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/providers/currency_provider.dart';
import '../../../common/providers/localization_provider.dart';
import '../../../common/providers/theme_provider.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/main_app_bar_widget.dart';
import '../../../features/address/providers/location_provider.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/menu/widgets/acount_delete_dialog_widget.dart';
import '../../../features/menu/widgets/currency_dialog_widget.dart';
import '../../../features/menu/widgets/language_dialog_widget.dart';
import '../../../features/menu/widgets/sign_out_dialog_widget.dart';
import '../../../features/notification/providers/notification_provider.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/dialog_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/app_constants.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateUserData();
  }

  Future<void> _initializeData() async {
    if (!mounted) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isLoggedIn = authProvider.isLoggedIn();

    if (mounted) {
      setState(() {
        _isLoggedIn = isLoggedIn;
      });
    }

    if (isLoggedIn) {
      final profileProvider =
          Provider.of<ProfileProvider>(context, listen: false);
      final locationProvider =
          Provider.of<LocationProvider>(context, listen: false);

      await profileProvider.getUserInfo(true);
      if (!mounted) return;
      await locationProvider.initAddressList();
    } else {
      if (!mounted) return;
      Provider.of<CartProvider>(context, listen: false).getCartData();
    }
  }

  void _updateUserData() {
    if (!mounted) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isLoggedIn = authProvider.isLoggedIn();

    if (_isLoggedIn != isLoggedIn) {
      if (mounted) {
        setState(() {
          _isLoggedIn = isLoggedIn;
        });
      }

      if (isLoggedIn && mounted) {
        Provider.of<ProfileProvider>(context, listen: false).getUserInfo(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<SplashProvider>(context, listen: false).setFromSetting(true);
    final authProvider = Provider.of<AuthProvider>(context);
    final splashProvider = Provider.of<SplashProvider>(context);
    final profileProvider = Provider.of<ProfileProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final currencyProvider = Provider.of<CurrencyProvider>(context);
    final localizationProvider = Provider.of<LocalizationProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    final notificationProvider = Provider.of<NotificationProvider>(context);

    final bool isLoggedIn = authProvider.isLoggedIn();
    final userInfo = profileProvider.userInfoModel;
    final bool hasUserData = isLoggedIn && userInfo != null;
    final bool isDesktop = ResponsiveHelper.isDesktop(context) || kIsWeb;

    final List<SocialMediaLink> activeSocialMediaList =
        splashProvider.configModel?.socialMediaLink
            ?.where(
              (item) =>
                  (item.status == 1 || item.status == null) &&
                  item.link != null &&
                  item.link!.trim().isNotEmpty,
            )
            .toList() ??
        [];

    final int langIndex = localizationProvider.getCurrentLanguageIndex() ?? 0;
    final String currentLangName =
        (langIndex >= 0 && langIndex < AppConstants.languages.length)
            ? (AppConstants.languages[langIndex].languageName ?? '')
            : '';
    final String currentCurrencyCode =
        currencyProvider.selectedCurrency?.currencyCode ??
        splashProvider.configModel?.currencySymbol ??
        '';

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: isDesktop ? const MainAppBarWidget() : null,
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1170),
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  16,
                  isDesktop ? 24 : 8,
                  16,
                  100,
                ),
                children: [
                  if (!isDesktop) ...[
                    _buildMobileHeader(
                      context,
                      hasNotifications:
                          (notificationProvider.notificationList?.isNotEmpty ??
                          false),
                      cartCount: cartProvider.cartList.length,
                    ),
                    const SizedBox(height: 14),
                  ],

                  // 1. User Profile / Guest Card
                  _buildProfileHeaderCard(
                    context,
                    isLoggedIn: isLoggedIn,
                    hasUserData: hasUserData,
                    userInfo: userInfo,
                    splashProvider: splashProvider,
                  ),

                  // 2. Referral / Invite Friends Banner
                  if (splashProvider.configModel?.referEarnStatus == true) ...[
                    const SizedBox(height: 12),
                    _buildReferralBanner(context),
                  ],

                  const SizedBox(height: 20),

                  // 3. Account & Orders Section
                  _buildSectionLabel(
                    context,
                    getTranslated('account_and_orders', context),
                  ),
                  const SizedBox(height: 8),
                  _buildGroupedCard(
                    context,
                    items: [
                      if (splashProvider.configModel?.walletStatus == true)
                        _AccountRowItem(
                          icon: JebnahIcons.walletLine,
                          title: getTranslated('wallet', context),
                          subtitle: getTranslated('wallet_subtitle', context),
                          badgeText: isLoggedIn
                              ? PriceConverterHelper.convertPrice(
                                  context,
                                  userInfo?.walletBalance ?? 0,
                                )
                              : null,
                          badgeIsPositive: true,
                          onTap: () => RouteHelper.getWalletRoute(),
                        ),
                      if (splashProvider.configModel?.loyaltyPointStatus ==
                          true)
                        _AccountRowItem(
                          icon: JebnahIcons.awardLine,
                          title: getTranslated('loyalty_point', context),
                          subtitle: getTranslated('loyalty_subtitle', context),
                          badgeText: isLoggedIn
                              ? '${(userInfo?.point ?? 0).toInt()} ${getTranslated('points', context)}'
                              : null,
                          badgeIsPositive: true,
                          onTap: () => RouteHelper.getLoyaltyScreen(),
                        ),
                      _AccountRowItem(
                        icon: JebnahIcons.ticketLine,
                        title: getTranslated('coupon', context),
                        subtitle: getTranslated('coupon_subtitle', context),
                        onTap: () => RouteHelper.getCouponRoute(),
                      ),
                      _AccountRowItem(
                        icon: JebnahIcons.locationLine,
                        title: getTranslated('address', context),
                        subtitle: getTranslated('address_subtitle', context),
                        onTap: () => RouteHelper.getAddressListScreen(),
                      ),
                      _AccountRowItem(
                        icon: JebnahIcons.boxLine,
                        title: getTranslated('my_order', context),
                        subtitle: getTranslated('orders_subtitle', context),
                        onTap: () => RouteHelper.getOrderListScreen(),
                      ),
                      _AccountRowItem(
                        icon: JebnahIcons.heartLine,
                        title: getTranslated('favorites', context),
                        subtitle: getTranslated('favorites', context),
                        onTap: () {
                          if (ResponsiveHelper.isDesktop(context)) {
                            RouteHelper.getFavoriteRoute();
                          } else {
                            splashProvider.setPageIndex(3);
                          }
                        },
                      ),
                      _AccountRowItem(
                        icon: JebnahIcons.bellLine,
                        title: getTranslated('notifications', context),
                        subtitle:
                            getTranslated('notifications_subtitle', context),
                        onTap: () => RouteHelper.getNotificationScreen(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 4. Preferences & Support Section
                  _buildSectionLabel(
                    context,
                    getTranslated('preferences_and_support', context),
                  ),
                  const SizedBox(height: 8),
                  _buildGroupedCard(
                    context,
                    items: [
                      _AccountRowItem(
                        icon: JebnahIcons.moonLine,
                        title: getTranslated('dark_theme', context),
                        subtitle:
                            getTranslated('dark_theme_subtitle', context),
                        trailing: Switch.adaptive(
                          value: themeProvider.darkTheme,
                          activeTrackColor: JebnahTokens.green,
                          onChanged: (_) => themeProvider.toggleTheme(),
                        ),
                        onTap: () => themeProvider.toggleTheme(),
                      ),
                      _AccountRowItem(
                        icon: JebnahIcons.globeLine,
                        title: getTranslated('language', context),
                        subtitle: currentLangName,
                        onTap: () => showDialogHelper(
                          context,
                          const LanguageDialogWidget(),
                        ),
                      ),
                      _AccountRowItem(
                        icon: JebnahIcons.tagLine,
                        title: getTranslated('currency', context),
                        subtitle: currentCurrencyCode,
                        onTap: () => showDialogHelper(
                          context,
                          const CurrencyDialogWidget(),
                        ),
                      ),
                      _AccountRowItem(
                        icon: JebnahIcons.headsetLine,
                        title: getTranslated('help_and_support', context),
                        subtitle: getTranslated('help_subtitle', context),
                        onTap: () => _showSupportSheet(context),
                      ),
                      _AccountRowItem(
                        icon: JebnahIcons.shieldCheckLine,
                        title: getTranslated('terms_and_policies', context),
                        subtitle: getTranslated('terms_subtitle', context),
                        onTap: () => _showPoliciesSheet(
                          context,
                          splashProvider,
                        ),
                      ),
                      if (isLoggedIn)
                        _AccountRowItem(
                          icon: JebnahIcons.trashLine,
                          title: getTranslated('delete_account', context),
                          isDestructive: true,
                          onTap: () => showDialogHelper(
                            context,
                            AccountDeleteDialogWidget(
                              icon: Icons.warning_amber_rounded,
                              title: getTranslated(
                                'are_you_sure_to_delete_account',
                                context,
                              ),
                              description: getTranslated(
                                'it_will_remove_your_all_information',
                                context,
                              ),
                              onTapFalseText: getTranslated('no', context),
                              onTapTrueText: getTranslated('yes', context),
                              isFailed: true,
                              onTapFalse: () => Navigator.of(context).pop(),
                              onTapTrue: () =>
                                  authProvider.deleteUser(context),
                            ),
                            dismissible: false,
                            isFlip: true,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 5. Brand & Social Footer
                  _buildBrandFooter(context, activeSocialMediaList),

                  if (isLoggedIn) ...[
                    const SizedBox(height: 16),
                    _buildLogoutButton(context),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileHeader(
    BuildContext context, {
    required bool hasNotifications,
    required int cartCount,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            getTranslated('my_account', context),
            style: poppinsBold.copyWith(
              fontSize: 22,
              color: JebnahTokens.textPrimary(context),
            ),
          ),
          Row(
            children: [
              _HeaderIconButton(
                icon: JebnahIcons.bagLine,
                showDot: cartCount > 0,
                badgeCount: cartCount,
                onTap: () => RouteHelper.getCartScreen(),
              ),
              const SizedBox(width: 8),
              _HeaderIconButton(
                icon: JebnahIcons.bellLine,
                showDot: hasNotifications,
                onTap: () => RouteHelper.getNotificationScreen(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeaderCard(
    BuildContext context, {
    required bool isLoggedIn,
    required bool hasUserData,
    required dynamic userInfo,
    required SplashProvider splashProvider,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: isLoggedIn
          ? () => RouteHelper.getProfileScreen()
          : () => RouteHelper.getLoginRoute(),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: JebnahTokens.card(context),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: JebnahTokens.border(context)),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: JebnahTokens.surfaceMuted(context),
                shape: BoxShape.circle,
                border: Border.all(color: JebnahTokens.border(context)),
              ),
              clipBehavior: Clip.antiAlias,
              child: hasUserData &&
                      (userInfo.image != null &&
                          userInfo.image.toString().isNotEmpty)
                  ? CustomImageWidget(
                      placeholder: Images.profile,
                      image:
                          '${splashProvider.baseUrls?.customerImageUrl}/${userInfo.image}',
                      fit: BoxFit.cover,
                    )
                  : Center(
                      child: JebnahIcon(
                        JebnahIcons.userLine,
                        size: 24,
                        color: JebnahTokens.textPrimary(context),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isLoggedIn
                        ? (hasUserData
                            ? '${userInfo.fName ?? ''} ${userInfo.lName ?? ''}'.trim()
                            : getTranslated('profile', context))
                        : getTranslated('welcome_guest', context),
                    style: poppinsBold.copyWith(
                      fontSize: Dimensions.fontSizeLarge,
                      color: JebnahTokens.textPrimary(context),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isLoggedIn
                        ? (hasUserData
                            ? (userInfo.phone ?? userInfo.email ?? '')
                            : '...')
                        : getTranslated('login_to_manage_orders', context),
                    style: poppinsRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: JebnahTokens.textMuted(context),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (!isLoggedIn)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: JebnahTokens.isDark(context)
                      ? JebnahTokens.green
                      : JebnahTokens.navyDark,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  getTranslated('login', context),
                  style: poppinsSemiBold.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: Colors.white,
                  ),
                ),
              )
            else
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: JebnahTokens.textMuted(context),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildReferralBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: JebnahTokens.greenTint(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: JebnahTokens.green.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: JebnahTokens.card(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: JebnahIcon(
                JebnahIcons.giftLine,
                size: 22,
                color: JebnahTokens.isDark(context)
                    ? JebnahTokens.green
                    : JebnahTokens.navyMid,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getTranslated('invite_friends_earn', context),
                  style: poppinsBold.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: JebnahTokens.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  getTranslated('invite_friends_desc', context),
                  style: poppinsRegular.copyWith(
                    fontSize: Dimensions.fontSizeExtraSmall,
                    color: JebnahTokens.textMuted(context),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => RouteHelper.getReferAndEarnRoute(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: JebnahTokens.card(context),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: JebnahTokens.border(context)),
              ),
              child: Text(
                getTranslated('share_link', context),
                style: poppinsSemiBold.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        label,
        style: poppinsMedium.copyWith(
          fontSize: Dimensions.fontSizeSmall,
          color: JebnahTokens.textMuted(context),
        ),
      ),
    );
  }

  Widget _buildGroupedCard(
    BuildContext context, {
    required List<_AccountRowItem> items,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: JebnahTokens.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: JebnahTokens.border(context)),
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final bool isLast = index == items.length - 1;
          final Color iconColor = item.isDestructive
              ? JebnahTokens.rose
              : JebnahTokens.textPrimary(context);

          return Column(
            children: [
              InkWell(
                borderRadius: BorderRadius.vertical(
                  top: index == 0 ? const Radius.circular(18) : Radius.zero,
                  bottom: isLast ? const Radius.circular(18) : Radius.zero,
                ),
                onTap: item.onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: item.isDestructive
                              ? JebnahTokens.rose.withValues(alpha: 0.1)
                              : JebnahTokens.surfaceMuted(context),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: JebnahIcon(
                            item.icon,
                            size: 20,
                            color: iconColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    item.title,
                                    style: poppinsSemiBold.copyWith(
                                      fontSize: Dimensions.fontSizeDefault,
                                      color: item.isDestructive
                                          ? JebnahTokens.rose
                                          : JebnahTokens.textPrimary(context),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (item.badgeText != null) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: item.badgeIsPositive
                                          ? JebnahTokens.greenTint(context)
                                          : JebnahTokens.surfaceMuted(context),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      item.badgeText!,
                                      style: poppinsSemiBold.copyWith(
                                        fontSize: Dimensions.fontSizeExtraSmall,
                                        color: item.badgeIsPositive
                                            ? JebnahTokens.green
                                            : JebnahTokens.textMuted(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (item.subtitle != null &&
                                item.subtitle!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                item.subtitle!,
                                style: poppinsRegular.copyWith(
                                  fontSize: Dimensions.fontSizeExtraSmall,
                                  color: JebnahTokens.textMuted(context),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      item.trailing ??
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 15,
                            color: JebnahTokens.textMuted(context),
                          ),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                Divider(
                  height: 1,
                  indent: 66,
                  endIndent: 14,
                  color: JebnahTokens.border(context),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildBrandFooter(
    BuildContext context,
    List<SocialMediaLink> socialMediaList,
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Jebnah',
              style: poppinsBold.copyWith(
                fontSize: 16,
                color: JebnahTokens.textPrimary(context),
              ),
            ),
            Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              decoration: const BoxDecoration(
                color: JebnahTokens.green,
                shape: BoxShape.circle,
              ),
            ),
            Text(
              'جبناه',
              style: poppinsBold.copyWith(
                fontSize: 16,
                color: JebnahTokens.textPrimary(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            getTranslated('follow_us_social_desc', context),
            textAlign: TextAlign.center,
            style: poppinsRegular.copyWith(
              fontSize: Dimensions.fontSizeExtraSmall,
              color: JebnahTokens.textMuted(context),
              height: 1.5,
            ),
          ),
        ),
        if (socialMediaList.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: socialMediaList
                .map((social) => _buildSocialIcon(context, social))
                .toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildSocialIcon(BuildContext context, SocialMediaLink socialMedia) {
    final String name = (socialMedia.name ?? '').trim().toLowerCase();
    String? assetImage;
    IconData? fallbackIcon;

    if (name.contains('facebook')) {
      assetImage = Images.facebook;
    } else if (name.contains('instagram')) {
      assetImage = Images.inStaGramIcon;
    } else if (name.contains('twitter') || name == 'x') {
      assetImage = Images.twitter;
    } else if (name.contains('youtube')) {
      assetImage = Images.youtube;
    } else if (name.contains('linkedin')) {
      assetImage = Images.linkedInIcon;
    } else if (name.contains('pinterest')) {
      assetImage = Images.pinterest;
    } else if (name.contains('whatsapp')) {
      assetImage = Images.whatsapp;
    } else if (name.contains('telegram')) {
      assetImage = Images.telegram;
    } else if (name.contains('messenger')) {
      assetImage = Images.messenger;
    } else if (name.contains('snapchat')) {
      fallbackIcon = Icons.camera_alt_outlined;
    } else if (name.contains('tiktok')) {
      fallbackIcon = Icons.music_note_outlined;
    } else {
      fallbackIcon = Icons.public_rounded;
    }

    return InkWell(
      onTap: () {
        if (socialMedia.link != null && socialMedia.link!.trim().isNotEmpty) {
          _launchSocialURL(socialMedia.link!);
        }
      },
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 42,
        height: 42,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: JebnahTokens.card(context),
          shape: BoxShape.circle,
          border: Border.all(color: JebnahTokens.border(context)),
        ),
        child: assetImage != null
            ? Image.asset(
                assetImage,
                fit: BoxFit.contain,
                color: JebnahTokens.isDark(context)
                    ? JebnahTokens.textPrimary(context)
                    : null,
              )
            : Icon(
                fallbackIcon,
                size: 18,
                color: JebnahTokens.textPrimary(context),
              ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Center(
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
    );
  }

  void _showSupportSheet(BuildContext context) {
    _showBottomOptionsSheet(
      context,
      title: getTranslated('help_and_support', context),
      items: [
        _AccountRowItem(
          icon: JebnahIcons.headsetLine,
          title: getTranslated('live_chat', context),
          onTap: () {
            Navigator.pop(context);
            RouteHelper.getChatRoute(
              orderId: '',
              profileImage: '',
              userName: '',
              senderType: 'admin',
            );
          },
        ),
        _AccountRowItem(
          icon: JebnahIcons.shieldCheckLine,
          title: getTranslated('faq', context),
          onTap: () {
            Navigator.pop(context);
            RouteHelper.getFaqRoute();
          },
        ),
      ],
    );
  }

  void _showPoliciesSheet(
    BuildContext context,
    SplashProvider splashProvider,
  ) {
    _showBottomOptionsSheet(
      context,
      title: getTranslated('terms_and_policies', context),
      items: [
        _AccountRowItem(
          icon: JebnahIcons.shieldCheckLine,
          title: getTranslated('terms_and_condition', context),
          onTap: () {
            Navigator.pop(context);
            RouteHelper.getTermsRoute();
          },
        ),
        _AccountRowItem(
          icon: JebnahIcons.shieldCheckLine,
          title: getTranslated('privacy_policy', context),
          onTap: () {
            Navigator.pop(context);
            RouteHelper.getPolicyRoute();
          },
        ),
        if (splashProvider.configModel?.returnPolicyStatus ?? true)
          _AccountRowItem(
            icon: JebnahIcons.boxLine,
            title: getTranslated('return_policy', context),
            onTap: () {
              Navigator.pop(context);
              RouteHelper.getReturnPolicyRoute();
            },
          ),
        if (splashProvider.configModel?.cancellationPolicyStatus ?? true)
          _AccountRowItem(
            icon: JebnahIcons.boxLine,
            title: getTranslated('cancellation_policy', context),
            onTap: () {
              Navigator.pop(context);
              RouteHelper.getCancellationPolicyRoute();
            },
          ),
        _AccountRowItem(
          icon: JebnahIcons.globeLine,
          title: getTranslated('about_us', context),
          onTap: () {
            Navigator.pop(context);
            RouteHelper.getAboutUsRoute();
          },
        ),
      ],
    );
  }

  void _showBottomOptionsSheet(
    BuildContext context, {
    required String title,
    required List<_AccountRowItem> items,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: JebnahTokens.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: JebnahTokens.border(context),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: poppinsBold.copyWith(
                  fontSize: Dimensions.fontSizeLarge,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
              const SizedBox(height: 12),
              _buildGroupedCard(context, items: items),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchSocialURL(String url) async {
    String formattedUrl = url.trim();
    if (!formattedUrl.startsWith('http://') &&
        !formattedUrl.startsWith('https://')) {
      formattedUrl = 'https://$formattedUrl';
    }
    final Uri uri = Uri.parse(formattedUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      showCustomSnackBarHelper('Could not launch $url');
    }
  }
}

class _HeaderIconButton extends StatelessWidget {
  final String icon;
  final bool showDot;
  final int? badgeCount;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.showDot,
    this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasCount = badgeCount != null && badgeCount! > 0;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: SizedBox(
        width: 38,
        height: 38,
        child: Stack(
          alignment: Alignment.center,
          children: [
            JebnahIcon(
              icon,
              size: 22,
              color: JebnahTokens.textPrimary(context),
            ),
            if (hasCount)
              PositionedDirectional(
                top: 2,
                end: 1,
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
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 7,
                  height: 7,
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

class _AccountRowItem {
  final String icon;
  final String title;
  final String? subtitle;
  final String? badgeText;
  final bool badgeIsPositive;
  final bool isDestructive;
  final Widget? trailing;
  final VoidCallback onTap;

  const _AccountRowItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.badgeText,
    this.badgeIsPositive = false,
    this.isDestructive = false,
    this.trailing,
    required this.onTap,
  });
}
