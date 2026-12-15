import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

import '../../../common/enums/footer_type_enum.dart';
import '../../../common/models/config_model.dart';
import '../../../common/widgets/custom_app_bar_widget.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/custom_directionality_widget.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/no_data_widget.dart';
import '../../../common/widgets/not_login_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/menu/screens/main_screen.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../features/wallet_and_loyalty/providers/wallet_provider.dart';
import '../../../features/wallet_and_loyalty/widgets/convert_money_widget.dart';
import '../../../features/wallet_and_loyalty/widgets/history_widget.dart';
import '../../../features/wallet_and_loyalty/widgets/tab_button_widget.dart';
import '../../../helper/responsive_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../main.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class LoyaltyScreen extends StatefulWidget {
  const LoyaltyScreen({super.key});

  @override
  State<LoyaltyScreen> createState() => _LoyaltyScreenState();
}

class _LoyaltyScreenState extends State<LoyaltyScreen> {
  final ScrollController scrollController = ScrollController();
  final bool _isLoggedIn = Provider.of<AuthProvider>(
    Get.context!,
    listen: false,
  ).isLoggedIn();

  @override
  void initState() {
    super.initState();
    final walletProvide = Provider.of<WalletAndLoyaltyProvider>(
      context,
      listen: false,
    );

    walletProvide.setCurrentTabButton(0, isUpdate: false);

    if (_isLoggedIn) {
      Provider.of<ProfileProvider>(
        Get.context!,
        listen: false,
      ).getUserInfo(true, isUpdate: true);
      walletProvide.getLoyaltyTransactionList(
        '1',
        false,
        false,
        isEarning: walletProvide.selectedTabButtonIndex == 1,
      );

      scrollController.addListener(() {
        if (scrollController.position.pixels ==
                scrollController.position.maxScrollExtent &&
            walletProvide.transactionList != null &&
            !walletProvide.isLoading) {
          int pageSize = (walletProvide.popularPageSize! / 10).ceil();
          if (walletProvide.offset < pageSize) {
            walletProvide.setOffset = walletProvide.offset + 1;
            walletProvide.updatePagination(true);

            walletProvide.getLoyaltyTransactionList(
              walletProvide.offset.toString(),
              false,
              false,
              isEarning: walletProvide.selectedTabButtonIndex == 1,
            );
          }
        }
      });
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ConfigModel configModel = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel!;
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool isInsideMainScreen =
        context.findAncestorWidgetOfExactType<MainScreen>() != null;

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: JebnahTokens.background(context),
        appBar: isDesktop
            ? const PreferredSize(
                preferredSize: Size.fromHeight(100),
                child: WebAppBarWidget(),
              )
            : (isInsideMainScreen
                ? null
                : CustomAppBarWidget(
                    title: getTranslated('loyalty_point', context),
                    isCenter: false,
                  )),
        body: Consumer<ProfileProvider>(
          builder: (context, profileProvider, _) {
            if (!(configModel.loyaltyPointStatus ?? false)) {
              return NoDataWidget(
                title: getTranslated('no_result_found', context),
              );
            }
            if (!_isLoggedIn) {
              return const NotLoggedInWidget();
            }
            if (profileProvider.userInfoModel == null) {
              return const Center(
                child: CustomLoaderWidget(color: JebnahTokens.green),
              );
            }

            return SafeArea(
              bottom: false,
              child: Consumer<WalletAndLoyaltyProvider>(
                builder: (context, walletProvider, _) {
                  return RefreshIndicator(
                    color: JebnahTokens.green,
                    onRefresh: () async {
                      walletProvider.getLoyaltyTransactionList(
                        '1',
                        true,
                        false,
                        isEarning: walletProvider.selectedTabButtonIndex == 1,
                      );
                      profileProvider.getUserInfo(true);
                    },
                    child: CustomScrollView(
                      controller: scrollController,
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
                                  0,
                                ),
                                child: Column(
                                  children: [
                                    // Hero Points Banner Card
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(22),
                                      decoration: BoxDecoration(
                                        gradient: JebnahTokens.brandRadialGradient,
                                        borderRadius: BorderRadius.circular(22),
                                        boxShadow: [
                                          BoxShadow(
                                            color: JebnahTokens.navyDark
                                                .withValues(alpha: 0.25),
                                            blurRadius: 18,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        children: [
                                          Container(
                                            width: 52,
                                            height: 52,
                                            decoration: BoxDecoration(
                                              color: JebnahTokens.green
                                                  .withValues(alpha: 0.2),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Center(
                                              child: JebnahIcon(
                                                JebnahIcons.awardLine,
                                                size: 26,
                                                color: JebnahTokens.green,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          CustomDirectionalityWidget(
                                            child: Text(
                                              '${(profileProvider.userInfoModel?.point ?? 0).toInt()}',
                                              style: poppinsBold.copyWith(
                                                fontSize: 34,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            getTranslated(
                                              'withdrawable_point',
                                              context,
                                            ),
                                            style: poppinsMedium.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeDefault,
                                              color: Colors.white.withValues(
                                                alpha: 0.8,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    // Tabs
                                    SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: tabButtonList
                                            .map(
                                              (tabButtonModel) =>
                                                  TabButtonWidget(
                                                    tabButtonModel:
                                                        tabButtonModel,
                                                  ),
                                            )
                                            .toList(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        SliverToBoxAdapter(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: Dimensions.webScreenWidth,
                              ),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  16,
                                  12,
                                  16,
                                  isDesktop
                                      ? 32
                                      : (isInsideMainScreen
                                            ? (MediaQuery.paddingOf(
                                                        context,
                                                      ).bottom +
                                                      64)
                                                  .clamp(140.0, 240.0)
                                            : 28),
                                ),
                                child: walletProvider.selectedTabButtonIndex == 0
                                    ? const ConvertMoneyWidget()
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8,
                                              bottom: 12,
                                            ),
                                            child: Text(
                                              getTranslated(
                                                walletProvider
                                                            .selectedTabButtonIndex ==
                                                        1
                                                    ? 'point_earning_history'
                                                    : 'point_converted_history',
                                                context,
                                              ),
                                              style: poppinsBold.copyWith(
                                                fontSize:
                                                    Dimensions.fontSizeLarge,
                                                color: JebnahTokens.textPrimary(
                                                  context,
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (walletProvider.transactionList ==
                                              null)
                                            WalletShimmer(
                                              walletProvider: walletProvider,
                                            )
                                          else if (walletProvider
                                              .transactionList!
                                              .isEmpty)
                                            NoDataWidget(
                                              isFooter: false,
                                              icon: JebnahIcons.awardLine,
                                              title: getTranslated(
                                                'no_result_found',
                                                context,
                                              ),
                                            )
                                          else
                                            isDesktop
                                                ? GridView.builder(
                                                    key: UniqueKey(),
                                                    gridDelegate:
                                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                                          crossAxisSpacing: 16,
                                                          mainAxisSpacing: 12,
                                                          mainAxisExtent: 74,
                                                          crossAxisCount: 2,
                                                        ),
                                                    physics:
                                                        const NeverScrollableScrollPhysics(),
                                                    shrinkWrap: true,
                                                    itemCount: walletProvider
                                                        .transactionList!
                                                        .length,
                                                    itemBuilder: (context, index) {
                                                      return HistoryWidget(
                                                        index: index,
                                                        formEarning:
                                                            walletProvider
                                                                .selectedTabButtonIndex ==
                                                            1,
                                                        data: walletProvider
                                                            .transactionList,
                                                      );
                                                    },
                                                  )
                                                : ListView.builder(
                                                    key: UniqueKey(),
                                                    physics:
                                                        const NeverScrollableScrollPhysics(),
                                                    shrinkWrap: true,
                                                    itemCount: walletProvider
                                                        .transactionList!
                                                        .length,
                                                    itemBuilder: (context, index) {
                                                      return HistoryWidget(
                                                        index: index,
                                                        formEarning:
                                                            walletProvider
                                                                .selectedTabButtonIndex ==
                                                            1,
                                                        data: walletProvider
                                                            .transactionList,
                                                      );
                                                    },
                                                  ),

                                          if (walletProvider.paginationLoader)
                                            const Center(
                                              child: Padding(
                                                padding: EdgeInsets.all(12),
                                                child: CustomLoaderWidget(
                                                  color: JebnahTokens.green,
                                                ),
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
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class TabButtonModel {
  final String? buttonText;
  final String buttonIcon;
  final Function onTap;

  TabButtonModel(this.buttonText, this.buttonIcon, this.onTap);
}

class WalletShimmer extends StatelessWidget {
  final WalletAndLoyaltyProvider walletProvider;
  const WalletShimmer({super.key, required this.walletProvider});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          height: 70,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: JebnahTokens.card(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: JebnahTokens.border(context)),
          ),
          child: Shimmer(
            duration: const Duration(milliseconds: 1600),
            enabled: walletProvider.transactionList == null,
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: JebnahTokens.surfaceMuted(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 12,
                        width: 120,
                        decoration: BoxDecoration(
                          color: JebnahTokens.surfaceMuted(context),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 10,
                        width: 80,
                        decoration: BoxDecoration(
                          color: JebnahTokens.surfaceMuted(context),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 14,
                  width: 50,
                  decoration: BoxDecoration(
                    color: JebnahTokens.surfaceMuted(context),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
