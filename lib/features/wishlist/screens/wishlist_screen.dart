import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../common/enums/footer_type_enum.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/jebnah_search_top_bar.dart';
import '../../../common/widgets/not_login_widget.dart';
import '../../../common/widgets/product_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../common/widgets/web_product_shimmer_widget.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/home/providers/banner_provider.dart';
import '../../../features/home/widgets/dynamic_banner_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../features/wishlist/providers/wishlist_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../localization/app_localization.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class WishListScreen extends StatefulWidget {
  const WishListScreen({super.key});

  @override
  State<WishListScreen> createState() => _WishListScreenState();
}

class _WishListScreenState extends State<WishListScreen> {
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _isLoggedIn = Provider.of<AuthProvider>(
      context,
      listen: false,
    ).isLoggedIn();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bannerProvider = Provider.of<BannerProvider>(
        context,
        listen: false,
      );
      if (bannerProvider.bannerList == null) {
        bannerProvider.getBannerList(context, false);
      }
      final wishProvider = Provider.of<WishListProvider>(
        context,
        listen: false,
      );
      if (_isLoggedIn && wishProvider.wishList == null) {
        wishProvider.getWishListProduct();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: (isDesktop || kIsWeb)
            ? const PreferredSize(
                preferredSize: Size.fromHeight(130),
                child: WebAppBarWidget(),
              )
            : null,
        body: Column(
          children: [
            if (!isDesktop && !kIsWeb) const JebnahSearchTopBar(),
            Expanded(
              child: !_isLoggedIn
                  ? const NotLoggedInWidget()
                  : Consumer<WishListProvider>(
                      builder: (context, wishlistProvider, child) {
                        if (wishlistProvider.isLoading &&
                            wishlistProvider.wishList == null) {
                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: isDesktop ? 5 : 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 14,
                              childAspectRatio: 0.58,
                            ),
                            itemCount: 4,
                            itemBuilder: (_, _) =>
                                const WebProductShimmerWidget(isEnabled: true),
                          );
                        }

                        final wishList = wishlistProvider.wishList;
                        if (wishList == null || wishList.isEmpty) {
                          return _buildEmptyState(context);
                        }

                        return RefreshIndicator(
                          onRefresh: () async {
                            await Provider.of<WishListProvider>(
                              context,
                              listen: false,
                            ).getWishListProduct();
                          },
                          color: Colors.white,
                          backgroundColor: JebnahTokens.navyMid,
                          child: CustomScrollView(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            slivers: [
                              SliverToBoxAdapter(
                                child: Center(
                                  child: SizedBox(
                                    width: isDesktop
                                        ? Dimensions.webScreenWidth
                                        : double.infinity,
                                    child: Column(
                                      children: [
                                        if (isDesktop)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 20,
                                              bottom: 16,
                                            ),
                                            child: Text(
                                              'favourite_list'.tr,
                                              style: poppinsBold.copyWith(
                                                fontSize:
                                                    Dimensions.fontSizeLarge,
                                                color:
                                                    JebnahTokens.textPrimary(
                                                  context,
                                                ),
                                              ),
                                            ),
                                          ),

                                        // Optional Wishlist Banner ('wishlist_page')
                                        const Padding(
                                          padding: EdgeInsets.fromLTRB(
                                            16,
                                            12,
                                            16,
                                            0,
                                          ),
                                          child: DynamicBannerWidget(
                                            section: 'wishlist_page',
                                            padding: EdgeInsets.only(
                                              bottom: 12,
                                            ),
                                          ),
                                        ),

                                        GridView.builder(
                                          gridDelegate:
                                              SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisSpacing:
                                                isDesktop ? 16 : 12,
                                            mainAxisSpacing:
                                                isDesktop ? 18 : 16,
                                            childAspectRatio:
                                                isDesktop ? 0.66 : 0.58,
                                            crossAxisCount: isDesktop ? 5 : 2,
                                          ),
                                          itemCount: wishList.length,
                                          padding: const EdgeInsets.fromLTRB(
                                            16,
                                            8,
                                            16,
                                            100,
                                          ),
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          shrinkWrap: true,
                                          itemBuilder: (
                                            BuildContext context,
                                            int index,
                                          ) {
                                            return ProductWidget(
                                              product: wishList[index],
                                              isGrid: true,
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              if (ResponsiveHelper.isWeb())
                                const FooterWebWidget(
                                  footerType: FooterType.sliver,
                                ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 100),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/image/empty_wishlist.png',
              width: 118,
              height: 118,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 18),
            Text(
              getTranslated('empty_wishlist_title', context),
              textAlign: TextAlign.center,
              style: poppinsBold.copyWith(
                fontSize: 17,
                color: JebnahTokens.textPrimary(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              getTranslated('empty_wishlist_sub', context),
              textAlign: TextAlign.center,
              style: poppinsRegular.copyWith(
                fontSize: 13,
                color: JebnahTokens.textMuted(context),
                height: 1.55,
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: () {
                Provider.of<SplashProvider>(
                  context,
                  listen: false,
                ).setPageIndex(0);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isDark ? JebnahTokens.green : JebnahTokens.navyMid,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              child: Text(
                getTranslated('explore_products', context),
                style: poppinsBold.copyWith(
                  fontSize: 13.5,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
