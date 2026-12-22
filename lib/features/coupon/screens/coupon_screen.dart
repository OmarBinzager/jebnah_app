import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/enums/footer_type_enum.dart';
import '../../../common/widgets/custom_app_bar_widget.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/no_data_widget.dart';
import '../../../common/widgets/not_login_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/coupon/providers/coupon_provider.dart';
import '../../../features/coupon/widgets/coupon_bottom_sheet_widget.dart';
import '../../../features/home/widgets/home_coupons_section_widget.dart';
import '../../../features/menu/screens/main_screen.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class CouponScreen extends StatefulWidget {
  const CouponScreen({super.key});

  @override
  State<CouponScreen> createState() => _CouponScreenState();
}

class _CouponScreenState extends State<CouponScreen> {
  @override
  void initState() {
    super.initState();

    final bool isLoggedIn = Provider.of<AuthProvider>(
      context,
      listen: false,
    ).isLoggedIn();

    final bool isGuestCheckout =
        Provider.of<SplashProvider>(
          context,
          listen: false,
        ).configModel?.isGuestCheckout ??
        false;

    if (isLoggedIn || isGuestCheckout) {
      Provider.of<CouponProvider>(
        context,
        listen: false,
      ).getCouponList(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn = Provider.of<AuthProvider>(
      context,
      listen: false,
    ).isLoggedIn();
    final bool isGuestCheckout =
        Provider.of<SplashProvider>(
          context,
          listen: false,
        ).configModel?.isGuestCheckout ??
        false;
    final bool isDesktop = ResponsiveHelper.isDesktop(context);

    final bool isInsideMainScreen =
        context.findAncestorWidgetOfExactType<MainScreen>() != null;

    // On mobile when hosted inside MainScreen, MainScreen renders the top
    // AppBar so CouponScreen must not render a duplicate lower AppBar.
    final PreferredSizeWidget? appBar = (isDesktop || kIsWeb)
        ? const PreferredSize(
            preferredSize: Size.fromHeight(130),
            child: WebAppBarWidget(),
          )
        : (isInsideMainScreen
            ? null
            : CustomAppBarWidget(
                title: getTranslated('coupon', context),
                isCenter: false,
              ));

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: appBar,
        body: isLoggedIn || isGuestCheckout
            ? Consumer<CouponProvider>(
                builder: (context, couponProvider, child) {
                  if (couponProvider.couponList == null) {
                    return const Center(
                      child: CustomLoaderWidget(color: JebnahTokens.green),
                    );
                  }

                  final coupons = couponProvider.couponList!;
                  if (coupons.isEmpty) {
                    return NoDataWidget(
                      icon: JebnahIcons.ticketLine,
                      title: getTranslated('coupon_not_found', context),
                    );
                  }

                  return RefreshIndicator(
                    color: JebnahTokens.green,
                    onRefresh: () async {
                      await couponProvider.getCouponList(context);
                    },
                    child: CustomScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: Dimensions.webScreenWidth,
                              ),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  16,
                                  isDesktop ? 24 : 14,
                                  16,
                                  isDesktop
                                      ? 32
                                      : (MediaQuery.paddingOf(context).bottom +
                                            24),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (isDesktop) ...[
                                      Text(
                                        getTranslated('coupon_list', context),
                                        style: poppinsBold.copyWith(
                                          fontSize: 22,
                                          color: JebnahTokens.textPrimary(
                                            context,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                    ],

                                    if (isDesktop)
                                      GridView.builder(
                                        itemCount: coupons.length,
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 3,
                                              mainAxisSpacing: 16,
                                              crossAxisSpacing: 16,
                                              mainAxisExtent: 118,
                                            ),
                                        itemBuilder: (context, index) {
                                          return CouponTicketCard(
                                            coupon: coupons[index],
                                            isDarkVariant: index.isEven,
                                            width: double.infinity,
                                            onTap: () {
                                              ResponsiveHelper()
                                                  .showDialogOrBottomSheet(
                                                    context,
                                                    AlertDialog(
                                                      content:
                                                          CouponBottomSheetWidget(
                                                            coupon:
                                                                coupons[index],
                                                          ),
                                                      insetPadding:
                                                          EdgeInsets.zero,
                                                    ),
                                                  );
                                            },
                                          );
                                        },
                                      )
                                    else
                                      ListView.separated(
                                        itemCount: coupons.length,
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        separatorBuilder: (_, _) =>
                                            const SizedBox(height: 12),
                                        itemBuilder: (context, index) {
                                          return CouponTicketCard(
                                            coupon: coupons[index],
                                            isDarkVariant: index.isEven,
                                            width: double.infinity,
                                            onTap: () {
                                              ResponsiveHelper()
                                                  .showDialogOrBottomSheet(
                                                    context,
                                                    CouponBottomSheetWidget(
                                                      coupon: coupons[index],
                                                    ),
                                                  );
                                            },
                                          );
                                        },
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
                  );
                },
              )
            : const NotLoggedInWidget(),
      ),
    );
  }
}
