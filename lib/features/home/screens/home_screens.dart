import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jebnah/features/brand/providers/brand_provider.dart';
import 'package:provider/provider.dart';
import '../../../common/enums/data_source_enum.dart';
import '../../../common/enums/footer_type_enum.dart';
import '../../../common/models/config_model.dart';
import '../../../common/providers/localization_provider.dart';
import '../../../common/providers/product_provider.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/title_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/category/providers/category_provider.dart';
import '../../../features/coupon/providers/coupon_provider.dart';
import '../../../features/home/providers/flash_deal_provider.dart';
import '../../../features/home/widgets/all_product_list_widget.dart';
import '../../../features/home/widgets/brand_carousel_widget.dart';
import '../../../features/home/widgets/category_web_widget.dart';
import '../../../features/home/widgets/dynamic_banner_widget.dart';
import '../../../features/home/widgets/flash_deal_home_card_widget.dart';
import '../../../features/home/widgets/home_coupons_section_widget.dart';
import '../../../features/home/widgets/home_hero_header_widget.dart';
import '../../../features/home/widgets/home_item_widget.dart';
import '../../../features/notification/providers/notification_provider.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../features/wishlist/providers/wishlist_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../main.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/product_type.dart';
import '../providers/banner_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();

  static Future<void> loadData(
    bool reload,
    BuildContext context, {
    bool fromLanguage = false,
  }) async {
    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );
    final flashDealProvider = Provider.of<FlashDealProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final wishListProvider = Provider.of<WishListProvider>(
      context,
      listen: false,
    );
    final localizationProvider = Provider.of<LocalizationProvider>(
      context,
      listen: false,
    );
    final couponProvider = Provider.of<CouponProvider>(context, listen: false);
    final notificationProvider = Provider.of<NotificationProvider>(
      context,
      listen: false,
    );

    ConfigModel? config = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel;

    if (reload) {
      Provider.of<SplashProvider>(
        context,
        listen: false,
      ).initConfig(context, source: DataSourceEnum.client);
      Provider.of<SplashProvider>(context, listen: false).getDeliveryInfo();
    }
    if (fromLanguage &&
        (authProvider.isLoggedIn() || (config?.isGuestCheckout ?? false))) {
      localizationProvider.changeLanguage();
    }

    Provider.of<CategoryProvider>(
      context,
      listen: false,
    ).getCategoryList(context, reload);

    Provider.of<BannerProvider>(
      context,
      listen: false,
    ).getBannerList(context, reload);

    Provider.of<BrandProvider>(
      context,
      listen: false,
    ).getBrandList(context, reload);

    if (couponProvider.couponList == null || reload) {
      couponProvider.getCouponList(context);
    }

    if (notificationProvider.notificationList == null || reload) {
      notificationProvider.getNotificationList(isUpdate: false);
    }

    if (productProvider.dailyProductModel == null || reload) {
      productProvider.getItemList(
        1,
        isUpdate: false,
        productType: ProductType.dailyItem,
      );
    }

    if (productProvider.mostViewedProductModel == null || reload) {
      productProvider.getItemList(
        1,
        isUpdate: false,
        productType: ProductType.mostReviewed,
      );
    }

    productProvider.getAllProductList(1, reload, isUpdate: false);

    if (authProvider.isLoggedIn()) {
      wishListProvider.getWishListProduct();
    }

    if (flashDealProvider.flashDealModel == null || reload) {
      flashDealProvider.getFlashDealProducts(1, isUpdate: false);
    }
  }
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Provider.of<OrderProvider>(context, listen: false).manageDialog();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool isDark = JebnahTokens.isDark(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: RefreshIndicator(
        onRefresh: () async {
          await HomeScreen.loadData(true, context);
          Provider.of<OrderProvider>(Get.context!, listen: false).manageDialog();
        },
        color: Colors.white,
        backgroundColor: JebnahTokens.navyMid,
        child: Scaffold(
          backgroundColor: JebnahTokens.background(context),
          appBar: (isDesktop || kIsWeb)
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(130),
                  child: WebAppBarWidget(),
                )
              : null,
          body: Stack(
            children: [
              CustomScrollView(
                controller: scrollController,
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Navy Radial Hero Header + Search + Overlapping Banner
                            if (!isDesktop && !kIsWeb)
                              const HomeHeroHeaderWidget()
                            else
                              const DynamicBannerWidget(section: 'home_top'),

                            // 2. 2×5 Circular Categories Grid + "المزيد"
                            const CategoryWidget(),

                            // 2b. Remaining home_top banners (or grid_2x2 if first) below Categories
                            if (!isDesktop && !kIsWeb)
                              const DynamicBannerWidget(
                                section: 'home_top',
                                skipFirstHeroGroup: true,
                              ),

                            // 3. Exclusive Ticket Coupons ("كوبونات وخصومات حصرية")
                            const HomeCouponsSectionWidget(),

                            // 4. Exclusive Deals + Red Countdown Timer ("عروض جبنّاه الحصرية")
                            const FlashDealHomeCardWidget(),

                            // 5. Top Brands Pills ("أشهر علاماتنا التجارية")
                            const BrandCarouselWidget(),

                            // 6. Mid Promo Banner (below Brands)
                            const DynamicBannerWidget(section: 'home_middle'),

                            // 7. Top Rated ("الأكثر تقييماً") & Best Selling ("الأكثر مبيعاً")
                            Consumer<ProductProvider>(
                              builder: (context, productProvider, _) {
                                final bool hasMostReviewed = productProvider
                                            .mostViewedProductModel ==
                                        null ||
                                    (productProvider.mostViewedProductModel
                                            ?.products?.isNotEmpty ??
                                        false);
                                final bool hasDaily =
                                    productProvider.dailyProductModel == null ||
                                        (productProvider.dailyProductModel
                                                ?.products?.isNotEmpty ??
                                            false);

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (hasMostReviewed)
                                      Selector<SplashProvider, ConfigModel?>(
                                        selector: (_, sp) => sp.configModel,
                                        builder: (context, configModel, _) {
                                          if (!(configModel
                                                  ?.mostReviewedProductStatus ??
                                              false)) {
                                            return const SizedBox.shrink();
                                          }
                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              TitleWidget(
                                                title: getTranslated(
                                                  'most_rated',
                                                  context,
                                                ),
                                                badgeText: getTranslated(
                                                  'badge_rated',
                                                  context,
                                                ),
                                                badgeBackgroundColor: isDark
                                                    ? JebnahTokens.amberDarkTint
                                                    : JebnahTokens.amberTint,
                                                badgeTextColor:
                                                    JebnahTokens.amber,
                                                onTap: () =>
                                                    RouteHelper.getHomeItemRoute(
                                                  ProductType.mostReviewed,
                                                ),
                                              ),
                                              HomeItemWidget(
                                                productList: productProvider
                                                    .mostViewedProductModel
                                                    ?.products,
                                                isGridLayout: true,
                                                maxGridItems: 4,
                                              ),
                                              const SizedBox(height: 14),
                                            ],
                                          );
                                        },
                                      ),
                                    if (hasDaily) ...[
                                      TitleWidget(
                                        title: getTranslated(
                                          'best_selling',
                                          context,
                                        ),
                                        badgeText: getTranslated(
                                          'badge_most_requested',
                                          context,
                                        ),
                                        badgeBackgroundColor: isDark
                                            ? JebnahTokens.orangeDarkTint
                                            : JebnahTokens.orangeTint,
                                        badgeTextColor: JebnahTokens.orange,
                                        onTap: () =>
                                            RouteHelper.getHomeItemRoute(
                                          ProductType.dailyItem,
                                        ),
                                      ),
                                      HomeItemWidget(
                                        productList: productProvider
                                            .dailyProductModel?.products,
                                        isGridLayout: true,
                                        maxGridItems: 4,
                                      ),
                                      const SizedBox(height: 14),
                                    ],
                                  ],
                                );
                              },
                            ),

                            // 8. Bottom Promo Banners (below Best Selling)
                            const DynamicBannerWidget(section: 'home_bottom'),

                            // 9. New Arrivals ("وصل حديثاً" + green "الجديد" badge + paginated 2-col grid)
                            AllProductListWidget(
                              scrollController: scrollController,
                            ),

                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (ResponsiveHelper.isWeb()) ...[
                    const FooterWebWidget(footerType: FooterType.sliver),
                  ],
                ],
              ),

              // Floating Green Chat Support Button (Bottom-End / Bottom-Left in RTL)
              if (!isDesktop && !kIsWeb)
                PositionedDirectional(
                  bottom: MediaQuery.paddingOf(context).bottom + 12,
                  end: 16,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        RouteHelper.getChatRoute(
                          orderId: '',
                          userName: '',
                          profileImage: '',
                          senderType: 'admin',
                        );
                      },
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: JebnahTokens.green,
                          boxShadow: [
                            BoxShadow(
                              color: JebnahTokens.green.withValues(alpha: 0.40),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: JebnahIcon(
                            JebnahIcons.chatFill,
                            size: 25,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
