import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import '../../../common/enums/footer_type_enum.dart';
import '../../../common/models/product_model.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/paginated_list_widget.dart';
import '../../../common/widgets/product_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../common/widgets/web_product_shimmer_widget.dart';
import '../../../features/category/providers/category_provider.dart';
import '../../../features/notification/providers/notification_provider.dart';
import '../../../features/search/providers/search_provider.dart';
import '../../../features/search/widgets/filter_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class CategoryProductScreen extends StatefulWidget {
  final String categoryId;
  final String? categoryName;
  const CategoryProductScreen({
    super.key,
    required this.categoryId,
    this.categoryName,
  });

  @override
  State<CategoryProductScreen> createState() => _CategoryProductScreenState();
}

class _CategoryProductScreenState extends State<CategoryProductScreen> {
  final ScrollController scrollController = ScrollController();
  CategoryProvider? _categoryProvider;
  SearchProvider? _searchProvider;

  String _getActiveCategoryId(CategoryProvider categoryProvider) {
    if (categoryProvider.subCategoryParentId == widget.categoryId &&
        categoryProvider.selectedCategoryIndex != -1 &&
        categoryProvider.subCategoryList != null &&
        categoryProvider.subCategoryList!.isNotEmpty &&
        categoryProvider.selectedCategoryIndex <
            categoryProvider.subCategoryList!.length) {
      return '${categoryProvider.subCategoryList![categoryProvider.selectedCategoryIndex].id}';
    }
    return widget.categoryId;
  }

  void _loadData(BuildContext context) {
    final CategoryProvider categoryProvider = Provider.of<CategoryProvider>(
      context,
      listen: false,
    );

    categoryProvider.getCategory(int.tryParse(widget.categoryId), context);

    if (categoryProvider.subCategoryParentId != widget.categoryId ||
        categoryProvider.subCategoryList == null) {
      categoryProvider.onChangeSelectIndex(-1, notify: false);
      categoryProvider.getSubCategoryList(context, widget.categoryId);
    }

    final String activeId = _getActiveCategoryId(categoryProvider);
    categoryProvider.initCategoryProductList(activeId, 1);
    Provider.of<SearchProvider>(
      context,
      listen: false,
    ).loadAvailableFilters(categoryId: activeId);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
    _searchProvider = Provider.of<SearchProvider>(context, listen: false);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<SearchProvider>(context, listen: false).resetAllFilters();
        _loadData(context);
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    _categoryProvider?.onChangeSelectIndex(-1, notify: false);
    _searchProvider?.resetAllFilters(notify: false);
    super.dispose();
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
    final String titleText =
        (widget.categoryName != null && widget.categoryName != 'null')
            ? widget.categoryName!
            : getTranslated('categories', context);

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: isDesktop
            ? const PreferredSize(
                preferredSize: Size.fromHeight(120),
                child: WebAppBarWidget(),
              )
            : null,
        body: SafeArea(
          child: Consumer2<CategoryProvider, SearchProvider>(
            builder: (context, categoryProvider, searchProvider, child) {
              final bool isSubsReady =
                  categoryProvider.subCategoryList != null &&
                  categoryProvider.subCategoryParentId == widget.categoryId;
              final subCategories = categoryProvider.subCategoryList ?? [];

              final String activeCategoryId =
                  _getActiveCategoryId(categoryProvider);
              final bool isLoading =
                  categoryProvider.subCategoryProductList == null ||
                  categoryProvider.activeCategoryProductId != activeCategoryId;

              final List<Product> rawProducts = isLoading
                  ? const []
                  : (categoryProvider.subCategoryProductList?.products ??
                      const []);
              final List<Product> filteredProducts = isLoading
                  ? const []
                  : searchProvider.applyLocalFilters(
                      rawProducts,
                      includeLocalCatalogFilters: true,
                    );

              if (!isLoading &&
                  searchProvider.activeFiltersCount > 0 &&
                  categoryProvider.hasMoreCategoryProducts &&
                  !categoryProvider.isLoadingAllCategoryProducts) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    categoryProvider.ensureAllCategoryProductsLoaded(
                      activeCategoryId,
                    );
                  }
                });
              }

              final bool showLoadingGrid = isLoading ||
                  (filteredProducts.isEmpty &&
                      categoryProvider.isLoadingAllCategoryProducts);

              final bool isAllQuick = !searchProvider.discountOnly &&
                  !searchProvider.inStockOnly &&
                  searchProvider.minRating == null;

              return CustomScrollView(
                controller: scrollController,
                physics: const BouncingScrollPhysics(),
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
                            // 1. Modern Mobile App Bar (Title + Search + Bag + Bell)
                            if (!isDesktop)
                              Container(
                                padding: const EdgeInsets.fromLTRB(
                                  10,
                                  8,
                                  12,
                                  8,
                                ),
                                decoration: BoxDecoration(
                                  color: JebnahTokens.card(context),
                                  border: Border(
                                    bottom: BorderSide(
                                      color: JebnahTokens.border(context)
                                          .withValues(alpha: 0.65),
                                      width: 0.8,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 36,
                                        minHeight: 36,
                                      ),
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                      icon: Icon(
                                        Icons.arrow_back_ios_new_rounded,
                                        size: 19,
                                        color:
                                            JebnahTokens.textPrimary(context),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        titleText,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: poppinsBold.copyWith(
                                          fontSize: 16.5,
                                          color:
                                              JebnahTokens.textPrimary(context),
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () =>
                                          RouteHelper.getSearchProduct(),
                                      icon: JebnahIcon(
                                        JebnahIcons.search,
                                        size: 21,
                                        color:
                                            JebnahTokens.textPrimary(context),
                                      ),
                                    ),
                                    Consumer<CartProvider>(
                                      builder: (context, cartProvider, _) {
                                        final int qty =
                                            cartProvider.getTotalCartQuantity();
                                        return IconButton(
                                          onPressed: () {
                                            Provider.of<SplashProvider>(
                                              context,
                                              listen: false,
                                            ).setPageIndex(2);
                                            RouteHelper.getMainRoute(
                                              action:
                                                  RouteAction.pushReplacement,
                                            );
                                          },
                                          icon: Stack(
                                            clipBehavior: Clip.none,
                                            children: [
                                              JebnahIcon(
                                                JebnahIcons.bagLine,
                                                size: 21,
                                                color: JebnahTokens.textPrimary(
                                                  context,
                                                ),
                                              ),
                                              if (qty > 0)
                                                PositionedDirectional(
                                                  top: -4,
                                                  end: -5,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(3),
                                                    constraints:
                                                        const BoxConstraints(
                                                      minWidth: 16,
                                                      minHeight: 16,
                                                    ),
                                                    decoration:
                                                        const BoxDecoration(
                                                      color: JebnahTokens.rose,
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Center(
                                                      child: Text(
                                                        qty > 99
                                                            ? '99+'
                                                            : '$qty',
                                                        style: poppinsBold
                                                            .copyWith(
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
                                    Consumer<NotificationProvider>(
                                      builder: (context, notifProvider, _) {
                                        final bool hasNotif = notifProvider
                                            .hasUnreadNotifications;
                                        return IconButton(
                                          onPressed: () => RouteHelper
                                              .getNotificationScreen(),
                                          icon: Stack(
                                            clipBehavior: Clip.none,
                                            children: [
                                              JebnahIcon(
                                                JebnahIcons.bellLine,
                                                size: 21,
                                                color: JebnahTokens.textPrimary(
                                                  context,
                                                ),
                                              ),
                                              if (hasNotif)
                                                PositionedDirectional(
                                                  top: -1,
                                                  end: -1,
                                                  child: Container(
                                                    width: 7.5,
                                                    height: 7.5,
                                                    decoration:
                                                        const BoxDecoration(
                                                      color: JebnahTokens.rose,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),

                            // 2. Horizontal Subcategory Pills (if any)
                            if (!isSubsReady)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  12,
                                  16,
                                  4,
                                ),
                                child: SizedBox(
                                  height: 38,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: 4,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(width: 8),
                                    itemBuilder: (_, _) => Shimmer(
                                      duration: const Duration(seconds: 2),
                                      enabled: true,
                                      child: Container(
                                        width: 86,
                                        decoration: BoxDecoration(
                                          color: JebnahTokens.surfaceMuted(
                                            context,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            else if (subCategories.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 38,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  itemCount: subCategories.length + 1,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: 8),
                                  itemBuilder: (context, idx) {
                                    if (idx == 0) {
                                      final bool selected = categoryProvider
                                              .selectedCategoryIndex ==
                                          -1;
                                      return _SubCatPill(
                                        label: getTranslated(
                                          'all_subcategories',
                                          context,
                                        ),
                                        isSelected: selected,
                                        onTap: () {
                                          categoryProvider
                                              .onChangeSelectIndex(-1);
                                          categoryProvider
                                              .initCategoryProductList(
                                            widget.categoryId,
                                            1,
                                          );
                                          searchProvider.loadAvailableFilters(
                                            categoryId: widget.categoryId,
                                          );
                                        },
                                      );
                                    }
                                    final subIndex = idx - 1;
                                    final sub = subCategories[subIndex];
                                    final bool selected = categoryProvider
                                            .selectedCategoryIndex ==
                                        subIndex;
                                    return _SubCatPill(
                                      label: sub.name ?? '',
                                      isSelected: selected,
                                      onTap: () {
                                        categoryProvider
                                            .onChangeSelectIndex(subIndex);
                                        categoryProvider
                                            .initCategoryProductList(
                                          '${sub.id}',
                                          1,
                                        );
                                        searchProvider.loadAvailableFilters(
                                          categoryId: '${sub.id}',
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ],

                            const SizedBox(height: 10),

                            // 3. Quick Filter Pills Bar (Web Parity)
                            SizedBox(
                              height: 38,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                children: [
                                  _SubCatPill(
                                    label: getTranslated(
                                      'all_results',
                                      context,
                                    ),
                                    isSelected: isAllQuick,
                                    useGreenActive: false,
                                    onTap: () {
                                      searchProvider.setDiscountOnly(
                                        false,
                                        notify: false,
                                      );
                                      searchProvider.setInStockOnly(
                                        false,
                                        notify: false,
                                      );
                                      searchProvider.setMinRating(null);
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  _SubCatPill(
                                    label: getTranslated(
                                      'deals_and_offers',
                                      context,
                                    ),
                                    isSelected: searchProvider.discountOnly,
                                    useGreenActive: true,
                                    onTap: () => searchProvider.setDiscountOnly(
                                      !searchProvider.discountOnly,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _SubCatPill(
                                    label: getTranslated(
                                      'available_now',
                                      context,
                                    ),
                                    isSelected: searchProvider.inStockOnly,
                                    useGreenActive: true,
                                    onTap: () => searchProvider.setInStockOnly(
                                      !searchProvider.inStockOnly,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _SubCatPill(
                                    label: getTranslated(
                                      'top_rated_4_plus',
                                      context,
                                    ),
                                    isSelected: searchProvider.minRating == 4,
                                    useGreenActive: true,
                                    onTap: () => searchProvider.setMinRating(
                                      searchProvider.minRating == 4 ? null : 4,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),

                            // 4. Count + Filter Sheet Trigger Row
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${filteredProducts.length} ${getTranslated('items_found', context)}',
                                    style: poppinsSemiBold.copyWith(
                                      fontSize: 13,
                                      color: JebnahTokens.textMuted(context),
                                    ),
                                  ),
                                  if (!isLoading)
                                    InkWell(
                                      borderRadius: BorderRadius.circular(99),
                                      onTap: () => _openFilterSheet(
                                        context,
                                        rawProducts,
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 13,
                                          vertical: 7,
                                        ),
                                        decoration: BoxDecoration(
                                          color: searchProvider
                                                      .activeFiltersCount >
                                                  0
                                              ? JebnahTokens.greenTint(context)
                                              : JebnahTokens.card(context),
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          border: Border.all(
                                            color: searchProvider
                                                        .activeFiltersCount >
                                                    0
                                                ? JebnahTokens.green
                                                : JebnahTokens.border(context),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            JebnahIcon(
                                              JebnahIcons.filter,
                                              size: 16,
                                              color: searchProvider
                                                          .activeFiltersCount >
                                                      0
                                                  ? JebnahTokens.green
                                                  : JebnahTokens.textPrimary(
                                                      context,
                                                    ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              getTranslated('filter', context),
                                              style: poppinsSemiBold.copyWith(
                                                fontSize: 12.5,
                                                color: searchProvider
                                                            .activeFiltersCount >
                                                        0
                                                    ? JebnahTokens.green
                                                    : JebnahTokens.textPrimary(
                                                        context,
                                                      ),
                                              ),
                                            ),
                                            if (searchProvider
                                                    .activeFiltersCount >
                                                0) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 1,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: JebnahTokens.green,
                                                  borderRadius:
                                                      BorderRadius.circular(99),
                                                ),
                                                child: Text(
                                                  '${searchProvider.activeFiltersCount}',
                                                  style: poppinsBold.copyWith(
                                                    fontSize: 10.5,
                                                    color: Colors.white,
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
                            ),

                            const SizedBox(height: 12),

                            // 5. Products Grid / Shimmer / Empty State
                            if (showLoadingGrid)
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: isDesktop ? 5 : 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 0.60,
                                ),
                                itemCount: 6,
                                itemBuilder: (_, _) =>
                                    const WebProductShimmerWidget(
                                  isEnabled: true,
                                ),
                              )
                            else if (filteredProducts.isEmpty)
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 48,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.asset(
                                        'assets/image/empty_category.png',
                                        width: 112,
                                        height: 112,
                                        fit: BoxFit.contain,
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        getTranslated(
                                          'no_product_found',
                                          context,
                                        ),
                                        textAlign: TextAlign.center,
                                        style: poppinsBold.copyWith(
                                          fontSize: 15.5,
                                          color: JebnahTokens.textPrimary(
                                            context,
                                          ),
                                        ),
                                      ),
                                      if (searchProvider.activeFiltersCount >
                                          0) ...[
                                        const SizedBox(height: 14),
                                        OutlinedButton(
                                          onPressed: () {
                                            searchProvider.resetAllFilters();
                                          },
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: isDark
                                                ? JebnahTokens.green
                                                : JebnahTokens.navyMid,
                                            side: BorderSide(
                                              color: isDark
                                                  ? JebnahTokens.green
                                                  : JebnahTokens.navyMid,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(99),
                                            ),
                                          ),
                                          child: Text(
                                            getTranslated('reset', context),
                                            style: poppinsBold.copyWith(
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              )
                            else
                              PaginatedListWidget(
                                scrollController: scrollController,
                                onPaginate: (int? offset) async {
                                  categoryProvider.initCategoryProductList(
                                    activeCategoryId,
                                    offset!,
                                  );
                                },
                                totalSize: categoryProvider
                                    .subCategoryProductList?.totalSize,
                                offset: categoryProvider
                                    .subCategoryProductList?.offset,
                                itemView: GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    28,
                                  ),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: isDesktop
                                        ? 5
                                        : ResponsiveHelper.isTab(context)
                                            ? 3
                                            : 2,
                                    crossAxisSpacing: isDesktop ? 16 : 12,
                                    mainAxisSpacing: isDesktop ? 18 : 16,
                                    childAspectRatio: isDesktop ? 0.66 : 0.60,
                                  ),
                                  itemCount: filteredProducts.length,
                                  itemBuilder: (context, index) =>
                                      ProductWidget(
                                    product: filteredProducts[index],
                                    isGrid: true,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (ResponsiveHelper.isWeb())
                    const FooterWebWidget(footerType: FooterType.sliver),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SubCatPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool useGreenActive;

  const _SubCatPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.useGreenActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);
    final Color activeBg = useGreenActive
        ? JebnahTokens.green
        : (isDark ? JebnahTokens.green : JebnahTokens.navyMid);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : JebnahTokens.surfaceMuted(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? activeBg : JebnahTokens.border(context),
            width: 0.9,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: (isSelected ? poppinsBold : poppinsMedium).copyWith(
              fontSize: 12,
              color: isSelected
                  ? Colors.white
                  : JebnahTokens.textPrimary(context),
            ),
          ),
        ),
      ),
    );
  }
}
