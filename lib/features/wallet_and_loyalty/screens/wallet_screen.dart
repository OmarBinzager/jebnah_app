import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/enums/footer_type_enum.dart';
import '../../../common/models/config_model.dart';
import '../../../common/widgets/custom_app_bar_widget.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/no_data_widget.dart';
import '../../../common/widgets/not_login_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/menu/screens/main_screen.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../features/wallet_and_loyalty/providers/wallet_provider.dart';
import '../../../features/wallet_and_loyalty/widgets/bonus_slider_widget.dart';
import '../../../features/wallet_and_loyalty/widgets/wallet_card_widget.dart';
import '../../../features/wallet_and_loyalty/widgets/wallet_history_list_widget.dart';
import '../../../features/wallet_and_loyalty/widgets/wallet_uses_manual_widget.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../helper/wallet_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../main.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class WalletScreen extends StatefulWidget {
  final String? token;
  final String? status;
  const WalletScreen({super.key, this.token, this.status});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final ScrollController scrollController = ScrollController();
  final bool _isLoggedIn = Provider.of<AuthProvider>(
    Get.context!,
    listen: false,
  ).isLoggedIn();
  List<PopupMenuEntry> entryList = [];

  @override
  void initState() {
    super.initState();
    final walletProvide = Provider.of<WalletAndLoyaltyProvider>(
      context,
      listen: false,
    );

    walletProvide.setCurrentTabButton(0, isUpdate: false);
    walletProvide.insertFilterList();
    walletProvide.setWalletFilerType('all', isUpdate: false);

    Future.delayed(const Duration(milliseconds: 500)).then((value) {
      if (widget.status != null && widget.status!.contains('success')) {
        if (!kIsWeb ||
            (kIsWeb &&
                widget.token != null &&
                walletProvide.checkToken(widget.token!))) {
          showCustomSnackBarHelper(
            getTranslated('add_fund_successful', Get.context!),
            isError: false,
          );
        }
      } else if (widget.status != null && widget.status!.contains('fail')) {
        showCustomSnackBarHelper(
          getTranslated('add_fund_failed', Get.context!),
        );
      }
    });

    if (_isLoggedIn) {
      walletProvide.getWalletBonusList(false);
      Provider.of<ProfileProvider>(
        Get.context!,
        listen: false,
      ).getUserInfo(true);
      walletProvide.getLoyaltyTransactionList(
        '1',
        false,
        true,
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
              true,
              isEarning: walletProvide.selectedTabButtonIndex == 1,
            );
          }
        }
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ConfigModel? configModel = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel;
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool isInsideMainScreen =
        context.findAncestorWidgetOfExactType<MainScreen>() != null;

    return PopScope(
      canPop: ResponsiveHelper.isWeb() ? true : false,
      onPopInvokedWithResult: (bool didPop, _) {
        if (didPop) return;

        if (Navigator.canPop(context) && !isDesktop) {
          Navigator.pop(context);
          return;
        } else if (!didPop && !Navigator.canPop(context)) {
          RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
          splashProvider.setPageIndex(0);
          return;
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: JebnahTokens.background(context),
        appBar: (isDesktop || kIsWeb)
            ? const PreferredSize(
                preferredSize: Size.fromHeight(100),
                child: WebAppBarWidget(),
              )
            : (isInsideMainScreen
                ? null
                : CustomAppBarWidget(
                    title: getTranslated('wallet', context),
                    isCenter: false,
                  )),
        body: Consumer<WalletAndLoyaltyProvider>(
          builder: (context, walletProvider, _) {
            entryList = WalletHelper.getPopupMenuList(
              walletFilterList: walletProvider.walletFilterList,
              type: walletProvider.type,
            );

            return RefreshIndicator(
              color: JebnahTokens.green,
              onRefresh: () async {
                walletProvider.getLoyaltyTransactionList('1', true, true);
                Provider.of<ProfileProvider>(
                  context,
                  listen: false,
                ).getUserInfo(true);
              },
              child: _isLoggedIn
                  ? configModel != null && (configModel.walletStatus ?? false)
                      ? CustomScrollView(
                          controller: scrollController,
                          physics: const BouncingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics(),
                          ),
                          slivers: [
                            if (!isDesktop) ...[
                              const SliverToBoxAdapter(
                                child: Padding(
                                  padding: EdgeInsets.only(top: 14, bottom: 16),
                                  child: WalletCardWidget(),
                                ),
                              ),
                              SliverToBoxAdapter(
                                child: Consumer<ProfileProvider>(
                                  builder: (context, profileProvider, _) {
                                    if (profileProvider.userInfoModel == null) {
                                      return const Padding(
                                        padding: EdgeInsets.all(32),
                                        child: Center(
                                          child: CustomLoaderWidget(
                                            color: JebnahTokens.green,
                                          ),
                                        ),
                                      );
                                    }
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const BonusSliderWidget(),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                          child: _WalletTitleView(
                                            entryList: entryList,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        const WalletHistoryListWidget(),
                                        SizedBox(
                                          height: isInsideMainScreen
                                              ? (MediaQuery.paddingOf(
                                                          context,
                                                        ).bottom +
                                                        28)
                                                    .clamp(100.0, 200.0)
                                              : 28,
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],

                            if (isDesktop) ...[
                              SliverToBoxAdapter(
                                child: Center(
                                  child: Container(
                                    width: Dimensions.webScreenWidth,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 24,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          flex: 1,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16,
                                            ),
                                            decoration: BoxDecoration(
                                              color: JebnahTokens.card(context),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(
                                                color: JebnahTokens.border(
                                                  context,
                                                ),
                                              ),
                                            ),
                                            child: const Column(
                                              children: [
                                                WalletCardWidget(),
                                                SizedBox(height: 16),
                                                WalletUsesManualWidget(),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 20),
                                        Expanded(
                                          flex: 2,
                                          child: Container(
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: JebnahTokens.card(context),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(
                                                color: JebnahTokens.border(
                                                  context,
                                                ),
                                              ),
                                            ),
                                            child: Column(
                                              children: [
                                                const WebBonusView(),
                                                _WalletTitleView(
                                                  entryList: entryList,
                                                ),
                                                const SizedBox(height: 12),
                                                const WalletHistoryListWidget(),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const FooterWebWidget(
                                footerType: FooterType.sliver,
                              ),
                            ],
                          ],
                        )
                      : NoDataWidget(
                          title: getTranslated('not_found', context),
                        )
                  : const NotLoggedInWidget(),
            );
          },
        ),
      ),
    );
  }
}

class _WalletTitleView extends StatelessWidget {
  const _WalletTitleView({required this.entryList});

  final List<PopupMenuEntry> entryList;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            getTranslated('wallet_history', context),
            style: poppinsBold.copyWith(
              fontSize: Dimensions.fontSizeLarge,
              color: JebnahTokens.textPrimary(context),
            ),
          ),
          Consumer<WalletAndLoyaltyProvider>(
            builder: (context, walletProvider, _) {
              return PopupMenuButton<dynamic>(
                offset: const Offset(-20, 36),
                color: JebnahTokens.card(context),
                itemBuilder: (BuildContext context) => entryList,
                onSelected: (dynamic value) {
                  walletProvider.setWalletFilerType(
                    walletProvider.walletFilterList[value].value!,
                  );
                  walletProvider.getLoyaltyTransactionList('1', false, true);
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: JebnahTokens.border(context)),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: JebnahTokens.card(context),
                    border: Border.all(color: JebnahTokens.border(context)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.tune_rounded,
                        size: 18,
                        color: JebnahTokens.textPrimary(context),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: JebnahTokens.textMuted(context),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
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
