import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';
import '../../category/providers/category_provider.dart';
import '../../splash/providers/splash_provider.dart';
import '../providers/search_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final searchProvider = Provider.of<SearchProvider>(context, listen: false);
    searchProvider.initHistoryList();
    searchProvider.initializeAllSortBy(notify: false);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch(SearchProvider searchProvider, String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    searchProvider.saveSearchAddress(trimmed);
    RouteHelper.getSearchResultRoute(trimmed);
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
          child: Center(
            child: SizedBox(
              width: isDesktop ? Dimensions.webScreenWidth : double.infinity,
              child: Consumer<SearchProvider>(
                builder: (context, searchProvider, child) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Modern Top Search Bar
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        child: Row(
                          children: [
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              onPressed: () => Navigator.of(context).pop(),
                              icon: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: JebnahTokens.textPrimary(context),
                                size: 19,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Container(
                                height: 46,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? JebnahTokens.navyInputDark
                                      : JebnahTokens.surfaceMutedLight,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: JebnahTokens.border(context)
                                        .withValues(alpha: 0.7),
                                    width: 0.9,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const SizedBox(width: 12),
                                    JebnahIcon(
                                      JebnahIcons.search,
                                      size: 20,
                                      color: JebnahTokens.textMuted(context),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextField(
                                        controller: _searchController,
                                        autofocus: true,
                                        textInputAction: TextInputAction.search,
                                        style: poppinsMedium.copyWith(
                                          fontSize: 13.5,
                                          color:
                                              JebnahTokens.textPrimary(context),
                                        ),
                                        decoration: InputDecoration(
                                          hintText: getTranslated(
                                            'type_to_search',
                                            context,
                                          ),
                                          hintStyle: poppinsRegular.copyWith(
                                            fontSize: 13,
                                            color:
                                                JebnahTokens.textMuted(context),
                                          ),
                                          border: InputBorder.none,
                                          isDense: true,
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                        onChanged: (_) => setState(() {}),
                                        onSubmitted: (value) =>
                                            _submitSearch(searchProvider, value),
                                      ),
                                    ),
                                    if (_searchController.text.isNotEmpty)
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 32,
                                          minHeight: 32,
                                        ),
                                        icon: Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                          color:
                                              JebnahTokens.textMuted(context),
                                        ),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {});
                                        },
                                      ),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () => _pickAndSearchByImage(
                                        context,
                                        searchProvider,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                        child: JebnahIcon(
                                          JebnahIcons.camera,
                                          size: 20,
                                          color: JebnahTokens.green,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Consumer<CartProvider>(
                              builder: (context, cartProvider, _) {
                                final int qty =
                                    cartProvider.getTotalCartQuantity();
                                return InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () {
                                    Provider.of<SplashProvider>(
                                      context,
                                      listen: false,
                                    ).setPageIndex(2);
                                    RouteHelper.getMainRoute(
                                      action: RouteAction.pushReplacement,
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        JebnahIcon(
                                          JebnahIcons.bagLine,
                                          size: 23,
                                          color:
                                              JebnahTokens.textPrimary(context),
                                        ),
                                        if (qty > 0)
                                          PositionedDirectional(
                                            top: -4,
                                            end: -4,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.all(3.5),
                                              constraints: const BoxConstraints(
                                                minWidth: 16,
                                                minHeight: 16,
                                              ),
                                              decoration: const BoxDecoration(
                                                color: JebnahTokens.rose,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Center(
                                                child: Text(
                                                  qty > 99 ? '99+' : '$qty',
                                                  style: poppinsBold.copyWith(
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
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      Divider(
                        height: 1,
                        color: JebnahTokens.border(context)
                            .withValues(alpha: 0.65),
                      ),

                      // 2. Scrollable Body: Visual Search Card + Recent Searches + Popular Categories
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Visual Search Promo Card
                              InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => _pickAndSearchByImage(
                                  context,
                                  searchProvider,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: JebnahTokens.greenTint(context),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: JebnahTokens.green
                                          .withValues(alpha: 0.35),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: JebnahTokens.green,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Center(
                                          child: JebnahIcon(
                                            JebnahIcons.camera,
                                            size: 20,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              getTranslated(
                                                'visual_search',
                                                context,
                                              ),
                                              style: poppinsBold.copyWith(
                                                fontSize: 13.5,
                                                color: JebnahTokens.textPrimary(
                                                  context,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              getTranslated(
                                                'visual_search_subtitle',
                                                context,
                                              ),
                                              style: poppinsRegular.copyWith(
                                                fontSize: 11.5,
                                                color: JebnahTokens.textMuted(
                                                  context,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Directionality.of(context) ==
                                                TextDirection.rtl
                                            ? Icons.chevron_left_rounded
                                            : Icons.chevron_right_rounded,
                                        color: JebnahTokens.green,
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Recent Searches
                              if (searchProvider.historyList.isNotEmpty) ...[
                                const SizedBox(height: 22),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      getTranslated('recent_search', context),
                                      style: poppinsBold.copyWith(
                                        fontSize: 15,
                                        color:
                                            JebnahTokens.textPrimary(context),
                                      ),
                                    ),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(8),
                                      onTap: searchProvider.clearSearchAddress,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 2,
                                        ),
                                        child: Text(
                                          getTranslated('clear_all', context),
                                          style: poppinsSemiBold.copyWith(
                                            color: JebnahTokens.rose,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: searchProvider.historyList
                                      .whereType<String>()
                                      .where((item) => item.isNotEmpty)
                                      .map((term) {
                                    return InkWell(
                                      borderRadius: BorderRadius.circular(99),
                                      onTap: () =>
                                          _submitSearch(searchProvider, term),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 7,
                                        ),
                                        decoration: BoxDecoration(
                                          color: JebnahTokens.surfaceMuted(
                                            context,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          border: Border.all(
                                            color: JebnahTokens.border(context),
                                            width: 0.8,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.history_rounded,
                                              size: 15,
                                              color: JebnahTokens.textMuted(
                                                context,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              term,
                                              style: poppinsMedium.copyWith(
                                                fontSize: 12.5,
                                                color:
                                                    JebnahTokens.textPrimary(
                                                  context,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],

                              // Popular Categories
                              Consumer<CategoryProvider>(
                                builder: (context, catProvider, _) {
                                  final cats = catProvider.categoryList ?? [];
                                  if (cats.isEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 24),
                                      Text(
                                        getTranslated(
                                          'popular_categories',
                                          context,
                                        ),
                                        style: poppinsBold.copyWith(
                                          fontSize: 15,
                                          color: JebnahTokens.textPrimary(
                                            context,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: cats.map((categoryData) {
                                          return InkWell(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            onTap: () => RouteHelper
                                                .getCategoryProductsRoute(
                                              categoryId: '${categoryData.id}',
                                              categoryName:
                                                  '${categoryData.name}',
                                            ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 8,
                                                horizontal: 13,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    JebnahTokens.card(context),
                                                border: Border.all(
                                                  color: JebnahTokens.border(
                                                    context,
                                                  ),
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                categoryData.name ?? '',
                                                style: poppinsMedium.copyWith(
                                                  fontSize: 12.5,
                                                  color:
                                                      JebnahTokens.textPrimary(
                                                    context,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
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
      ),
    );
  }

  Future<void> _pickAndSearchByImage(
    BuildContext context,
    SearchProvider searchProvider,
  ) async {
    final bool isDark = JebnahTokens.isDark(context);
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: isDark ? JebnahTokens.navyCardDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: JebnahTokens.border(context),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: const Icon(
                  Icons.camera_alt_rounded,
                  color: JebnahTokens.green,
                ),
                title: Text(
                  'التقاط صورة بالكاميرا',
                  style: poppinsSemiBold.copyWith(
                    color: JebnahTokens.textPrimary(context),
                  ),
                ),
                onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
              ),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: Icon(
                  Icons.photo_library_rounded,
                  color: isDark ? JebnahTokens.green : JebnahTokens.navyMid,
                ),
                title: Text(
                  'اختيار صورة من المعرض',
                  style: poppinsSemiBold.copyWith(
                    color: JebnahTokens.textPrimary(context),
                  ),
                ),
                onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;

    final XFile? picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1024,
    );

    if (picked == null) return;

    searchProvider.setVisualSearchImage(picked);
    RouteHelper.getSearchResultRoute(SearchProvider.visualSearchToken);
  }
}
