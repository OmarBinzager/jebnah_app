import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../common/enums/footer_type_enum.dart';
import '../../../common/models/config_model.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/jebnah_stacked_app_bar.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/styles.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool isDark = JebnahTokens.isDark(context);
    final ConfigModel? config =
        Provider.of<SplashProvider>(context, listen: false).configModel;

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: isDesktop
            ? const PreferredSize(
                preferredSize: Size.fromHeight(120),
                child: WebAppBarWidget(),
              )
            : JebnahStackedAppBar(
                title: getTranslated('help_and_support', context),
              ),
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Center(
                child: SizedBox(
                  width: isDesktop ? 820 : double.infinity,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      isDesktop ? 28 : 12,
                      16,
                      28,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. Navy Radial Hero Support Card (Web-parity)
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            gradient: JebnahTokens.brandRadialGradient,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: JebnahTokens.cardShadow(context),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: const Center(
                                  child: JebnahIcon(
                                    JebnahIcons.headsetLine,
                                    size: 30,
                                    color: JebnahTokens.green,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                getTranslated('support_hero_title', context),
                                textAlign: TextAlign.center,
                                style: poppinsExtraBold.copyWith(
                                  fontSize: 20,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                getTranslated('support_hero_subtitle', context),
                                textAlign: TextAlign.center,
                                style: poppinsRegular.copyWith(
                                  fontSize: 13,
                                  height: 1.55,
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                              const SizedBox(height: 18),
                              SizedBox(
                                width: isDesktop ? 280 : double.infinity,
                                height: 48,
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    RouteHelper.getChatRoute(
                                      orderId: '',
                                      senderType: 'admin',
                                      userName: '',
                                      profileImage: '',
                                    );
                                  },
                                  icon: const JebnahIcon(
                                    JebnahIcons.chatFill,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                  label: Text(
                                    getTranslated('send_a_message', context),
                                    style: poppinsBold.copyWith(
                                      fontSize: 14.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: JebnahTokens.green,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 2. Contact Channels Card (Phone, Email, Store Address)
                        Text(
                          getTranslated('contact_us', context),
                          style: poppinsBold.copyWith(
                            fontSize: 16,
                            color: JebnahTokens.textPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: JebnahTokens.card(context),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: JebnahTokens.border(context),
                            ),
                          ),
                          child: Column(
                            children: [
                              if ((config?.ecommercePhone ?? '').isNotEmpty)
                                _SupportChannelTile(
                                  icon: JebnahIcons.phoneLine,
                                  iconBg: isDark
                                      ? JebnahTokens.greenDarkTint
                                      : JebnahTokens.greenLight,
                                  iconColor: JebnahTokens.green,
                                  title: getTranslated('call_now', context),
                                  subtitle: config!.ecommercePhone!,
                                  onTap: () => launchUrlString(
                                    'tel:${config.ecommercePhone}',
                                  ),
                                ),
                              if ((config?.ecommerceEmail ?? '').isNotEmpty) ...[
                                Divider(
                                  height: 1,
                                  indent: 62,
                                  color: JebnahTokens.border(context)
                                      .withValues(alpha: 0.6),
                                ),
                                _SupportChannelTile(
                                  icon: JebnahIcons.mailLine,
                                  iconBg: isDark
                                      ? JebnahTokens.amberDarkTint
                                      : JebnahTokens.amberTint,
                                  iconColor: JebnahTokens.amber,
                                  title: getTranslated('email', context),
                                  subtitle: config!.ecommerceEmail!,
                                  onTap: () => launchUrlString(
                                    'mailto:${config.ecommerceEmail}',
                                  ),
                                ),
                              ],
                              if ((config?.ecommerceAddress ?? '').isNotEmpty) ...[
                                Divider(
                                  height: 1,
                                  indent: 62,
                                  color: JebnahTokens.border(context)
                                      .withValues(alpha: 0.6),
                                ),
                                _SupportChannelTile(
                                  icon: JebnahIcons.locationLine,
                                  iconBg: JebnahTokens.surface(context),
                                  iconColor: JebnahTokens.textPrimary(context),
                                  title:
                                      getTranslated('store_address', context),
                                  subtitle: config!.ecommerceAddress!,
                                  showArrow: false,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 3. Helpful Links (FAQ, Return Policy, Terms, Privacy)
                        Text(
                          getTranslated('quick_links', context),
                          style: poppinsBold.copyWith(
                            fontSize: 16,
                            color: JebnahTokens.textPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: JebnahTokens.card(context),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: JebnahTokens.border(context),
                            ),
                          ),
                          child: Column(
                            children: [
                              _SupportChannelTile(
                                icon: JebnahIcons.headsetLine,
                                iconBg: JebnahTokens.surface(context),
                                iconColor: JebnahTokens.textPrimary(context),
                                title: getTranslated('faq', context),
                                onTap: () => RouteHelper.getFaqRoute(),
                              ),
                              Divider(
                                height: 1,
                                indent: 62,
                                color: JebnahTokens.border(context)
                                    .withValues(alpha: 0.6),
                              ),
                              _SupportChannelTile(
                                icon: JebnahIcons.shieldCheckLine,
                                iconBg: JebnahTokens.surface(context),
                                iconColor: JebnahTokens.textPrimary(context),
                                title: getTranslated('return_policy', context),
                                onTap: () => RouteHelper.getReturnPolicyRoute(),
                              ),
                              Divider(
                                height: 1,
                                indent: 62,
                                color: JebnahTokens.border(context)
                                    .withValues(alpha: 0.6),
                              ),
                              _SupportChannelTile(
                                icon: JebnahIcons.boxLine,
                                iconBg: JebnahTokens.surface(context),
                                iconColor: JebnahTokens.textPrimary(context),
                                title: getTranslated(
                                  'terms_and_condition',
                                  context,
                                ),
                                onTap: () => RouteHelper.getTermsRoute(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (isDesktop)
              const FooterWebWidget(footerType: FooterType.sliver),
          ],
        ),
      ),
    );
  }
}

class _SupportChannelTile extends StatelessWidget {
  final String icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool showArrow;

  const _SupportChannelTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.onTap,
    this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: JebnahIcon(icon, size: 20, color: iconColor),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: poppinsSemiBold.copyWith(
                      fontSize: 13.5,
                      color: JebnahTokens.textPrimary(context),
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: poppinsRegular.copyWith(
                        fontSize: 12,
                        color: JebnahTokens.textMuted(context),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (showArrow && onTap != null)
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: JebnahTokens.textMuted(context),
              ),
          ],
        ),
      ),
    );
  }
}
