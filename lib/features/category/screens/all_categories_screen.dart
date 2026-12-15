import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import '../../../common/models/product_model.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/jebnah_search_top_bar.dart';
import '../../../common/widgets/main_app_bar_widget.dart';
import '../../../common/widgets/product_widget.dart';
import '../../../common/widgets/web_product_shimmer_widget.dart';
import '../../../features/category/domain/models/category_model.dart';
import '../../../features/category/providers/category_provider.dart';
import '../../../features/home/providers/banner_provider.dart';
import '../../../features/home/widgets/dynamic_banner_widget.dart';
import '../../../features/search/providers/search_provider.dart';
import '../../../features/search/widgets/filter_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';

class AllCategoriesScreen extends StatefulWidget {
  final bool showAppBar;
  const AllCategoriesScreen({super.key, this.showAppBar = false});

  @override
  State<AllCategoriesScreen> createState() => _AllCategoriesScreenState();
}

class _AllCategoriesScreenState extends State<AllCategoriesScreen> {
  final ScrollController _contentScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bannerProvider = Provider.of<BannerProvider>(
        context,
        listen: false,
      );
      if (bannerProvider.bannerList == null) {
        bannerProvider.getBannerList(context, false);
      }
      final categoryProvider = Provider.of<CategoryProvider>(
        context,
        listen: false,
      );
      if (categoryProvider.categoryList != null &&
          categoryProvider.categoryList!.isNotEmpty) {
        _loadSelectedCategory();
      } else {
        categoryProvider.getCategoryList(context, true).then((list) {
          if (list != null && mounted) {
            _loadSelectedCategory();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _contentScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadSelectedCategory({bool forceReload = false}) async {
    final categoryProvider = Provider.of<CategoryProvider>(
      context,
      listen: false,
    );
    final searchProvider = Provider.of<SearchProvider>(
      context,
      listen: false,
    );
    final categories = categoryProvider.categoryList;
    if (categories == null || categories.isEmpty) return;

    int currentIndex = categoryProvider.categoryIndex;
    if (currentIndex < 0 || currentIndex >= categories.length) {
      currentIndex = 0;
      categoryProvider.onChangeCategoryIndex(0, notify: false);
    }
    final currentCategoryId = categories[currentIndex].id.toString();

    if (forceReload ||
        categoryProvider.subCategoryParentId != currentCategoryId ||
        categoryProvider.subCategoryList == null) {
      categoryProvider.getSubCategoryList(context, currentCategoryId);
    }

    if (forceReload ||
        categoryProvider.activeCategoryProductId != currentCategoryId ||
        categoryProvider.subCategoryProductList == null) {
      categoryProvider.initCategoryProductList(currentCategoryId, 1);
      searchProvider.loadAvailableFilters(categoryId: currentCategoryId);
    }
  }

  void _selectMainCategory(CategoryProvider provider, int index) {
    final categories = provider.categoryList;
    if (categories == null || index < 0 || index >= categories.length) return;
    final categoryId = categories[index].id.toString();
    final searchProvider = Provider.of<SearchProvider>(context, listen: false);
    searchProvider.resetAllFilters();
    provider.onChangeCategoryIndex(index);
    provider.getSubCategoryList(context, categoryId);
    provider.initCategoryProductList(categoryId, 1);
    searchProvider.loadAvailableFilters(categoryId: categoryId);
    if (_contentScrollController.hasClients) {
      _contentScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  void _openFilterSheet(BuildContext context, List<Product> rawProducts) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FilterWidget(
        sourceProducts: rawProducts,
        isLocalFilterOnly: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool isDark = JebnahTokens.isDark(context);

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: (isDesktop || kIsWeb) ? const MainAppBarWidget() : null,
        body: Column(
          children: [
            // Custom Search + Bag + Bell Top Bar on Mobile
            if (!isDesktop && !kIsWeb)
              JebnahSearchTopBar(
                showBackButton: widget.showAppBar,
              ),

            Expanded(
              child: Center(
                child: SizedBox(
                  width: isDesktop ? Dimensions.webScreenWidth : double.infinity,
                  child: Consumer2<CategoryProvider, SearchProvider>(
                    builder: (context, categoryProvider, searchProvider, child) {
                      if (categoryProvider.categoryList == null) {
                        return Center(
                          child: CustomLoaderWidget(
                            color: Theme.of(context).primaryColor,
                          ),
                        );
                      }

                      final categories = categoryProvider.categoryList ?? [];
                      if (categories.isEmpty) {
                        return _buildEmptyState(context);
                      }

                      final int selectedIndex =
                          (categoryProvider.categoryIndex >= 0 &&
                                  categoryProvider.categoryIndex <
                                      categories.length)
                              ? categoryProvider.categoryIndex
                              : 0;
                      final CategoryModel currentCategory =
                          categories[selectedIndex];
                      final String currentCategoryId =
                          currentCategory.id.toString();

                      final bool isSubsReady =
                          categoryProvider.subCategoryList != null &&
                          categoryProvider.subCategoryParentId ==
                              currentCategoryId;
                      final List<CategoryModel> subCategories =
                          isSubsReady
                              ? (categoryProvider.subCategoryList ?? [])
                              : [];

                      final bool isProductsLoading =
                          categoryProvider.subCategoryProductList == null ||
                          categoryProvider.activeCategoryProductId !=
                              currentCategoryId;
                      final List<Product> rawProducts = isProductsLoading
                          ? const []
                          : (categoryProvider
                                  .subCategoryProductList?.products ??
                              const []);
                      final List<Product> products = isProductsLoading
                          ? const []
                          : searchProvider.applyLocalFilters(
                              rawProducts,
                              includeLocalCatalogFilters: true,
                            );
                      final int totalProductsCount =
                          categoryProvider.subCategoryProductList?.totalSize ??
                          products.length;

                      final bool showFullEmpty =
                          !isProductsLoading &&
                          products.isEmpty &&
                          isSubsReady &&
                          subCategories.isEmpty;

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Sidebar (Main Categories List)
                          Container(
                            width: isDesktop ? 130 : 88,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? JebnahTokens.navySurfaceDark
                                  : JebnahTokens.surfaceLight,
                              border: BorderDirectional(
                                end: BorderSide(
                                  color: JebnahTokens.border(context),
                                  width: 0.8,
                                ),
                              ),
                            ),
                            child: ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.only(
                                top: 10,
                                bottom: 100,
                              ),
                              itemCount: categories.length,
                              itemBuilder: (context, index) {
                                final cat = categories[index];
                                final bool isSelected = index == selectedIndex;
                                return _SidebarCategoryItem(
                                  category: cat,
                                  isSelected: isSelected,
                                  onTap: () => _selectMainCategory(
                                    categoryProvider,
                                    index,
                                  ),
                                );
                              },
                            ),
                          ),

                          // 2. Main Content (Banner + Subcategories + Products)
                          Expanded(
                            child: showFullEmpty
                                ? _buildEmptyState(context)
                                : RefreshIndicator(
                                    onRefresh: () => _loadSelectedCategory(
                                      forceReload: true,
                                    ),
                                    color: Colors.white,
                                    backgroundColor: JebnahTokens.navyMid,
                                    child: SingleChildScrollView(
                                      controller: _contentScrollController,
                                      physics:
                                          const AlwaysScrollableScrollPhysics(
                                        parent: BouncingScrollPhysics(),
                                      ),
                                      padding: const EdgeInsets.fromLTRB(
                                        12,
                                        10,
                                        12,
                                        100,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Category Banner from Control Panel ('category_page')
                                          const DynamicBannerWidget(
                                            section: 'category_page',
                                            padding: EdgeInsets.only(
                                              bottom: 12,
                                            ),
                                          ),

                                          // Subcategories ("تصفح حسب القسم" + "عرض الكل (N)")
                                          if (!isSubsReady ||
                                              subCategories.isNotEmpty) ...[
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    getTranslated(
                                                      'browse_by_section',
                                                      context,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style:
                                                        poppinsBold.copyWith(
                                                      fontSize: 14.5,
                                                      color: JebnahTokens
                                                          .textPrimary(context),
                                                    ),
                                                  ),
                                                ),
                                                InkWell(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  onTap: () {
                                                    RouteHelper
                                                        .getCategoryProductsRoute(
                                                      categoryId:
                                                          currentCategoryId,
                                                      categoryName:
                                                          currentCategory.name ??
                                                              '',
                                                    );
                                                  },
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 4,
                                                      vertical: 2,
                                                    ),
                                                    child: Text(
                                                      totalProductsCount > 0
                                                          ? '${getTranslated('view_all', context)} ($totalProductsCount)'
                                                          : getTranslated(
                                                              'view_all',
                                                              context,
                                                            ),
                                                      style: poppinsSemiBold
                                                          .copyWith(
                                                        fontSize: 12,
                                                        color:
                                                            JebnahTokens.green,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            if (!isSubsReady)
                                              _buildSubCategoriesShimmer(
                                                context,
                                              )
                                            else
                                              _buildSubCategoriesGrid(
                                                context,
                                                subCategories,
                                              ),
                                            const SizedBox(height: 18),
                                          ],

                                          // Products Header ("الأكثر طلباً في ..." + "تصفية ⇅")
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  '${getTranslated('most_requested_in', context)} ${currentCategory.name ?? ''}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: poppinsBold.copyWith(
                                                    fontSize: 14.5,
                                                    color: JebnahTokens
                                                        .textPrimary(context),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              InkWell(
                                                borderRadius:
                                                    BorderRadius.circular(99),
                                                onTap: () => _openFilterSheet(
                                                  context,
                                                  rawProducts,
                                                ),
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 12,
                                                    vertical: 6,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: searchProvider
                                                                .activeFiltersCount >
                                                            0
                                                        ? JebnahTokens.greenTint(
                                                            context,
                                                          )
                                                        : JebnahTokens.card(
                                                            context,
                                                          ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      99,
                                                    ),
                                                    border: Border.all(
                                                      color: searchProvider
                                                                  .activeFiltersCount >
                                                              0
                                                          ? JebnahTokens.green
                                                          : JebnahTokens.border(
                                                              context,
                                                            ),
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      JebnahIcon(
                                                        JebnahIcons.filter,
                                                        size: 15,
                                                        color: searchProvider
                                                                    .activeFiltersCount >
                                                                0
                                                            ? JebnahTokens.green
                                                            : JebnahTokens
                                                                .textPrimary(
                                                                context,
                                                              ),
                                                      ),
                                                      const SizedBox(width: 5),
                                                      Text(
                                                        getTranslated(
                                                          'filter',
                                                          context,
                                                        ),
                                                        style: poppinsSemiBold
                                                            .copyWith(
                                                          fontSize: 12,
                                                          color: searchProvider
                                                                      .activeFiltersCount >
                                                                  0
                                                              ? JebnahTokens
                                                                  .green
                                                              : JebnahTokens
                                                                  .textPrimary(
                                                                  context,
                                                                ),
                                                        ),
                                                      ),
                                                      if (searchProvider
                                                              .activeFiltersCount >
                                                          0) ...[
                                                        const SizedBox(
                                                          width: 5,
                                                        ),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 5,
                                                            vertical: 1,
                                                          ),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: JebnahTokens
                                                                .green,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                              99,
                                                            ),
                                                          ),
                                                          child: Text(
                                                            '${searchProvider.activeFiltersCount}',
                                                            style: poppinsBold
                                                                .copyWith(
                                                              fontSize: 10,
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),

                                          // Direct Products Grid
                                          if (isProductsLoading)
                                            GridView.builder(
                                              shrinkWrap: true,
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              padding: EdgeInsets.zero,
                                              gridDelegate:
                                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 2,
                                                crossAxisSpacing: 10,
                                                mainAxisSpacing: 14,
                                                childAspectRatio: 0.58,
                                              ),
                                              itemCount: 4,
                                              itemBuilder: (_, _) =>
                                                  const WebProductShimmerWidget(
                                                isEnabled: true,
                                              ),
                                            )
                                          else if (products.isEmpty)
                                            _buildEmptyState(context)
                                          else
                                            GridView.builder(
                                              shrinkWrap: true,
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              padding: EdgeInsets.zero,
                                              gridDelegate:
                                                  SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount:
                                                    isDesktop ? 4 : 2,
                                                crossAxisSpacing: 10,
                                                mainAxisSpacing: 14,
                                                childAspectRatio: 0.56,
                                              ),
                                              itemCount: products.length,
                                              itemBuilder: (context, index) {
                                                return ProductWidget(
                                                  product: products[index],
                                                  isGrid: true,
                                                );
                                              },
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubCategoriesGrid(
    BuildContext context,
    List<CategoryModel> subCategories,
  ) {
    final bool isDark = JebnahTokens.isDark(context);
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: subCategories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final sub = subCategories[index];
          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              RouteHelper.getCategoryProductsRoute(
                categoryId: '${sub.id}',
                categoryName: '${sub.name}',
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: isDark
                    ? JebnahTokens.navyCardDark
                    : JebnahTokens.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: JebnahTokens.border(context),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    sub.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: poppinsSemiBold.copyWith(
                      fontSize: 12.5,
                      color: JebnahTokens.textPrimary(context),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    isRtl
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    size: 16,
                    color: JebnahTokens.green,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSubCategoriesShimmer(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, idx) => Shimmer(
          duration: const Duration(seconds: 2),
          enabled: true,
          child: Container(
            width: idx.isEven ? 96 : 114,
            height: 44,
            decoration: BoxDecoration(
              color: JebnahTokens.surfaceMuted(context),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/image/empty_category.png',
              width: 112,
              height: 112,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
            Text(
              getTranslated('no_products_in_section', context),
              textAlign: TextAlign.center,
              style: poppinsBold.copyWith(
                fontSize: 16,
                color: JebnahTokens.textPrimary(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              getTranslated('no_products_in_section_sub', context),
              textAlign: TextAlign.center,
              style: poppinsRegular.copyWith(
                fontSize: 12.5,
                color: JebnahTokens.textMuted(context),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () {
                if (widget.showAppBar && Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Provider.of<SplashProvider>(
                    context,
                    listen: false,
                  ).setPageIndex(0);
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: isDark
                    ? JebnahTokens.green
                    : JebnahTokens.navyMid,
                side: BorderSide(
                  color: isDark ? JebnahTokens.green : JebnahTokens.navyMid,
                  width: 1.2,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              child: Text(
                getTranslated('browse_new_arrivals', context),
                style: poppinsBold.copyWith(
                  fontSize: 13,
                  color: isDark ? JebnahTokens.green : JebnahTokens.navyMid,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class _SidebarCategoryItem extends StatelessWidget {
  final CategoryModel category;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarCategoryItem({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);
    final String baseUrl =
        Provider.of<SplashProvider>(context, listen: false)
                .baseUrls
                ?.categoryImageUrl ??
            '';
    final String imgUrl = (category.image ?? '').startsWith('http')
        ? category.image!
        : '$baseUrl/${category.image}';

    final Color activeIndicator =
        isDark ? JebnahTokens.green : JebnahTokens.navyMid;

    return InkWell(
      onTap: onTap,
      child: Container(
        color: isSelected
            ? (isDark ? JebnahTokens.bgDark : Colors.white)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Active vertical pill on start edge
            if (isSelected)
              PositionedDirectional(
                start: 0,
                top: 8,
                bottom: 8,
                child: Container(
                  width: 3.5,
                  decoration: BoxDecoration(
                    color: activeIndicator,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: JebnahTokens.navyMid,
                    border: isSelected
                        ? Border.all(
                            color: activeIndicator,
                            width: 1.6,
                          )
                        : null,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.5),
                    child: CustomImageWidget(
                      image: imgUrl,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      placeholder: Images.placeHolder,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  category.name ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: (isSelected ? poppinsBold : poppinsMedium).copyWith(
                    fontSize: 11,
                    color: isSelected
                        ? activeIndicator
                        : JebnahTokens.textPrimary(context),
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
