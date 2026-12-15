import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../common/enums/footer_type_enum.dart';
import '../../../common/models/product_model.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/paginated_list_widget.dart';
import '../../../common/widgets/product_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../common/widgets/web_product_shimmer_widget.dart';
import '../../../helper/responsive_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';
import '../../splash/providers/splash_provider.dart';
import '../providers/search_provider.dart';
import '../widgets/filter_widget.dart';

class SearchResultScreen extends StatefulWidget {
  final String? searchString;

  const SearchResultScreen({super.key, this.searchString});

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final SearchProvider searchProvider = Provider.of<SearchProvider>(
      context,
      listen: false,
    );

    searchProvider.initHistoryList();
    searchProvider.initializeAllSortBy(notify: false);
    if (widget.searchString == SearchProvider.visualSearchToken) {
      searchProvider.searchProductsByImage(offset: 1, isUpdate: false);
    } else {
      searchProvider.saveSearchAddress(widget.searchString, isUpdate: false);
      searchProvider.getSearchProduct(
        offset: 1,
        query: widget.searchString ?? '',
        isUpdate: false,
      );
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  List<Product> _applyClientFilters(
    List<Product> raw,
    SearchProvider provider,
  ) {
    return provider.applyLocalFilters(raw);
  }

  void _openFilterSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FilterWidget(query: widget.searchString),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool isDark = JebnahTokens.isDark(context);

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
          child: Consumer<SearchProvider>(
            builder: (context, searchProvider, child) {
              final rawProducts = searchProvider.searchProductModel?.products;
              final List<Product>? filteredProducts = rawProducts != null
                  ? _applyClientFilters(rawProducts, searchProvider)
                  : null;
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
                            // 1. Mobile Search Header
                            if (!isDesktop)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  10,
                                  12,
                                  10,
                                ),
                                child: Row(
                                  children: [
                                    IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 36,
                                        minHeight: 36,
                                      ),
                                      onPressed: () {
                                        if (Navigator.canPop(context)) {
                                          Navigator.pop(context);
                                        } else {
                                          Provider.of<SplashProvider>(
                                            context,
                                            listen: false,
                                          ).setPageIndex(0);
                                        }
                                      },
                                      icon: Icon(
                                        Icons.arrow_back_ios_new_rounded,
                                        size: 19,
                                        color:
                                            JebnahTokens.textPrimary(context),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(14),
                                        onTap: () => Navigator.of(context).pop(),
                                        child: Container(
                                          height: 44,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? JebnahTokens.navyInputDark
                                                : JebnahTokens.surfaceMutedLight,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border.all(
                                              color:
                                                  JebnahTokens.border(context)
                                                      .withValues(alpha: 0.7),
                                              width: 0.9,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              JebnahIcon(
                                                JebnahIcons.search,
                                                size: 19,
                                                color: JebnahTokens.textMuted(
                                                  context,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  widget.searchString ==
                                                          SearchProvider
                                                              .visualSearchToken
                                                      ? getTranslated(
                                                          'visual_search',
                                                          context,
                                                        )
                                                      : (widget.searchString ??
                                                          ''),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: poppinsMedium.copyWith(
                                                    fontSize: 13.5,
                                                    color: JebnahTokens
                                                        .textPrimary(context),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            // 2. Quick Filter Pills Bar (Web Parity: All, Deals, In Stock, Top Rated 4+)
                            SizedBox(
                              height: 40,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                children: [
                                  _QuickPill(
                                    label: getTranslated(
                                      'all_results',
                                      context,
                                    ),
                                    isSelected: isAllQuick,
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
                                  _QuickPill(
                                    label: getTranslated(
                                      'deals_and_offers',
                                      context,
                                    ),
                                    isSelected: searchProvider.discountOnly,
                                    onTap: () => searchProvider.setDiscountOnly(
                                      !searchProvider.discountOnly,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _QuickPill(
                                    label: getTranslated(
                                      'available_now',
                                      context,
                                    ),
                                    isSelected: searchProvider.inStockOnly,
                                    onTap: () => searchProvider.setInStockOnly(
                                      !searchProvider.inStockOnly,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _QuickPill(
                                    label: getTranslated(
                                      'top_rated_4_plus',
                                      context,
                                    ),
                                    isSelected: searchProvider.minRating == 4,
                                    onTap: () => searchProvider.setMinRating(
                                      searchProvider.minRating == 4 ? null : 4,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),

                            // 3. Results Summary & Filter Button Row
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${filteredProducts?.length ?? 0} ${getTranslated('items_found', context)}',
                                    style: poppinsSemiBold.copyWith(
                                      fontSize: 13,
                                      color: JebnahTokens.textMuted(context),
                                    ),
                                  ),
                                  if (rawProducts != null)
                                    InkWell(
                                      borderRadius: BorderRadius.circular(99),
                                      onTap: () => _openFilterSheet(context),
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
                                          borderRadius: BorderRadius.circular(
                                            99,
                                          ),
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

                            // 4. Products Grid / Shimmer / Empty State
                            if (filteredProducts == null)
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
                                            searchProvider
                                                .searchWithCurrentFilters(
                                              offset: 1,
                                              query: widget.searchString ?? '',
                                              isUpdate: true,
                                            );
                                          },
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: JebnahTokens.green,
                                            side: const BorderSide(
                                              color: JebnahTokens.green,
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
                                  if (widget.searchString ==
                                      SearchProvider.visualSearchToken) {
                                    await searchProvider.searchProductsByImage(
                                      offset: offset!,
                                    );
                                  } else {
                                    await searchProvider
                                        .searchWithCurrentFilters(
                                      offset: offset!,
                                      query: widget.searchString ?? '',
                                    );
                                  }
                                },
                                totalSize: searchProvider
                                    .searchProductModel?.totalSize,
                                offset:
                                    searchProvider.searchProductModel?.offset,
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

class _QuickPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _QuickPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);
    final Color activeBg = isDark ? JebnahTokens.green : JebnahTokens.navyMid;

    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : JebnahTokens.surfaceMuted(context),
          borderRadius: BorderRadius.circular(99),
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
