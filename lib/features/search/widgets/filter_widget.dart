import 'package:flutter/material.dart';
import 'package:flutter_xlider/flutter_xlider.dart';
import 'package:provider/provider.dart';
import '../../../common/models/product_model.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/styles.dart';
import '../providers/search_provider.dart';

class FilterWidget extends StatefulWidget {
  final String? query;
  final List<Product>? sourceProducts;
  final bool isLocalFilterOnly;
  final VoidCallback? onApplied;

  const FilterWidget({
    super.key,
    this.query,
    this.sourceProducts,
    this.isLocalFilterOnly = false,
    this.onApplied,
  });

  @override
  State<FilterWidget> createState() => _FilterWidgetState();
}

class _FilterWidgetState extends State<FilterWidget> {
  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);
    final Color accentColor =
        isDark ? JebnahTokens.green : JebnahTokens.navyMid;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
      ),
      decoration: BoxDecoration(
        color: isDark ? JebnahTokens.navyCardDark : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Consumer<SearchProvider>(
        builder: (context, searchProvider, child) {
          final List<Product> productsForExtraction = widget.sourceProducts ??
              searchProvider.searchProductModel?.products ??
              const [];

          // Compute price bounds from API or extracted products
          double minServer = searchProvider.searchProductModel?.minPrice ?? 0;
          double maxServer = searchProvider.searchProductModel?.maxPrice ?? 0;
          if (widget.isLocalFilterOnly || maxServer <= minServer) {
            final prices = productsForExtraction
                .map((p) => p.price ?? 0)
                .where((p) => p > 0)
                .toList()
              ..sort();
            if (prices.isNotEmpty) {
              minServer = prices.first;
              maxServer = prices.last;
            }
          }
          final double effectiveMax =
              maxServer > minServer ? maxServer : minServer + 100;
          final double currentLower =
              (searchProvider.lowerValue ?? minServer).clamp(
            minServer,
            effectiveMax,
          );
          final double currentUpper =
              (searchProvider.upperValue ?? effectiveMax).clamp(
            currentLower,
            effectiveMax,
          );

          final filters = searchProvider.availableFilters;

          // Extract Colors (merge API + products, preserving color name + hex)
          final List<dynamic> apiColors =
              (filters['colors'] as List<dynamic>?) ?? const [];
          final Map<String, String> colorMap = {};
          for (final c in apiColors) {
            final String rawCode = c is Map
                ? '${c['code'] ?? c['color_code'] ?? c['hex'] ?? c['color'] ?? ''}'
                : '$c';
            final String rawName = c is Map
                ? '${c['name'] ?? c['color_name'] ?? c['title'] ?? ''}'.trim()
                : '';
            final String key = rawCode.trim().isNotEmpty
                ? (Product.normalizeHexColor(rawCode) ?? rawCode.trim())
                : rawName;
            if (key.isNotEmpty) {
              colorMap.putIfAbsent(
                key,
                () => rawName.isNotEmpty ? rawName : key,
              );
            }
          }
          for (final p in productsForExtraction) {
            for (final cv in p.resolvedColorVariants) {
              final norm = Product.normalizeHexColor(cv.code);
              if (norm != null) {
                final cvName = (cv.name ?? '').trim();
                if (!colorMap.containsKey(norm) ||
                    (colorMap[norm] == norm && cvName.isNotEmpty)) {
                  colorMap[norm] = cvName.isNotEmpty ? cvName : norm;
                }
              }
            }
          }
          final List<MapEntry<String, String>> colorEntries =
              colorMap.entries.toList();

          // Extract Brands (merge API + products)
          final List<Map<String, String>> brandItems = [];
          final seenBrandIds = <String>{};
          final List<dynamic> apiBrands =
              (filters['brands'] as List<dynamic>?) ?? const [];
          for (final b in apiBrands) {
            final id = '${b['id']}';
            final name = '${b['name'] ?? ''}';
            if (name.isNotEmpty && seenBrandIds.add(id)) {
              brandItems.add({'id': id, 'name': name});
            }
          }
          for (final p in productsForExtraction) {
            final b = p.brand;
            if (b?.id != null &&
                (b?.name?.isNotEmpty ?? false) &&
                seenBrandIds.add('${b!.id}')) {
              brandItems.add({'id': '${b.id}', 'name': b.name!});
            }
          }

          // Extract Dynamic Attributes (ChoiceOptions) from products
          final Map<String, Set<String>> attributeMap = {};
          for (final p in productsForExtraction) {
            for (final choice in (p.choiceOptions ?? const <ChoiceOptions>[])) {
              final title = (choice.title ?? choice.name ?? '').trim();
              if (title.isEmpty) continue;
              final opts = choice.options ?? const <String>[];
              if (opts.isEmpty) continue;
              attributeMap.putIfAbsent(title, () => <String>{}).addAll(opts);
            }
          }

          final List<dynamic> categoriesList =
              (filters['categories'] as List<dynamic>?) ?? const [];
          final List<dynamic> modelsList =
              (filters['models'] as List<dynamic>?) ?? const [];
          final List<dynamic> countriesList =
              (filters['countries'] as List<dynamic>?) ?? const [];
          final List<dynamic> capacitiesList =
              (filters['capacities'] as List<dynamic>?) ?? const [];
          final List<dynamic> sellersList =
              (filters['sellers'] as List<dynamic>?) ?? const [];

          final List<String> sortKeys = widget.isLocalFilterOnly
              ? const [
                  'best_selling',
                  'rating_desc',
                  'price_asc',
                  'price_desc',
                  'highest_discount',
                ]
              : (searchProvider.allSortBy
                      .whereType<String>()
                      .where((s) => s.isNotEmpty)
                      .toList()
                    ..addAll(const ['rating_desc']));

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle & Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: JebnahTokens.border(context),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              getTranslated('filter', context),
                              style: poppinsBold.copyWith(
                                fontSize: 17,
                                color: JebnahTokens.textPrimary(context),
                              ),
                            ),
                            if (searchProvider.activeFiltersCount > 0) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: JebnahTokens.greenTint(context),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  '${searchProvider.activeFiltersCount}',
                                  style: poppinsBold.copyWith(
                                    fontSize: 12,
                                    color: JebnahTokens.green,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (searchProvider.activeFiltersCount > 0)
                              TextButton(
                                onPressed: () {
                                  searchProvider.resetAllFilters();
                                },
                                child: Text(
                                  getTranslated('reset', context),
                                  style: poppinsSemiBold.copyWith(
                                    fontSize: 12.5,
                                    color: JebnahTokens.rose,
                                  ),
                                ),
                              ),
                            IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: Icon(
                                Icons.close_rounded,
                                size: 22,
                                color: JebnahTokens.textMuted(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Divider(
                height: 1,
                color: JebnahTokens.border(context).withValues(alpha: 0.7),
              ),

              // Scrollable Filter Sections
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Sort By (Matching Web SortOption)
                      if (sortKeys.isNotEmpty) ...[
                        _SectionTitle(
                          title: getTranslated('sort_by', context),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: sortKeys.toSet().map((sortKey) {
                            final bool isSelected =
                                searchProvider.selectedFilter == sortKey;
                            final String label = sortKey == 'price_asc'
                                ? getTranslated('price_low_to_high', context)
                                : sortKey == 'price_desc'
                                    ? getTranslated(
                                        'price_high_to_low',
                                        context,
                                      )
                                    : sortKey == 'rating_desc'
                                        ? getTranslated('most_rated', context)
                                        : sortKey == 'best_selling'
                                            ? getTranslated(
                                                'best_selling',
                                                context,
                                              )
                                            : sortKey == 'highest_discount'
                                                ? getTranslated(
                                                    'highest_discount',
                                                    context,
                                                  )
                                                : getTranslated(
                                                    sortKey,
                                                    context,
                                                  );
                            return _FilterChip(
                              label: label,
                              isSelected: isSelected,
                              onTap: () {
                                searchProvider.setFilterValue(
                                  isSelected ? null : sortKey,
                                );
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // 2. Quick Toggles (In Stock Only & Discount Only - Web parity)
                      _SectionTitle(
                        title: getTranslated('deals_and_offers', context),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _ToggleTile(
                              label: getTranslated('in_stock_only', context),
                              isSelected: searchProvider.inStockOnly,
                              onTap: () => searchProvider.setInStockOnly(
                                !searchProvider.inStockOnly,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ToggleTile(
                              label: getTranslated('discount_only', context),
                              isSelected: searchProvider.discountOnly,
                              onTap: () => searchProvider.setDiscountOnly(
                                !searchProvider.discountOnly,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // 3. Star Rating Filter (5★, 4★+, 3★+, 2★+, 1★+ - Web parity)
                      _SectionTitle(
                        title: getTranslated('rating_filter', context),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [5, 4, 3, 2, 1].map((stars) {
                          final bool isSelected =
                              searchProvider.minRating == stars;
                          return InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              searchProvider.setMinRating(
                                isSelected ? null : stars,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? JebnahTokens.greenTint(context)
                                    : JebnahTokens.surfaceMuted(context),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? JebnahTokens.green
                                      : JebnahTokens.border(context),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const JebnahIcon(
                                    JebnahIcons.starFill,
                                    size: 14,
                                    color: JebnahTokens.amber,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    stars == 5
                                        ? '5'
                                        : '$stars ${getTranslated('and_above', context)}',
                                    style: poppinsSemiBold.copyWith(
                                      fontSize: 12,
                                      color: isSelected
                                          ? JebnahTokens.green
                                          : JebnahTokens.textPrimary(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // 4. Price Range Slider
                      if (effectiveMax > minServer) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _SectionTitle(
                              title: getTranslated('price', context),
                            ),
                            Text(
                              '${PriceConverterHelper.convertPrice(context, currentLower)} - ${PriceConverterHelper.convertPrice(context, currentUpper)}',
                              style: poppinsBold.copyWith(
                                fontSize: 12.5,
                                color: JebnahTokens.green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        FlutterSlider(
                          values: [currentLower, currentUpper],
                          rangeSlider: true,
                          min: minServer,
                          max: effectiveMax,
                          handlerHeight: 22,
                          handlerWidth: 22,
                          trackBar: FlutterSliderTrackBar(
                            inactiveTrackBar: BoxDecoration(
                              color: JebnahTokens.border(context),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            activeTrackBar: BoxDecoration(
                              color: JebnahTokens.green,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            activeTrackBarHeight: 5,
                            inactiveTrackBarHeight: 5,
                          ),
                          handler: FlutterSliderHandler(
                            decoration: BoxDecoration(
                              color: accentColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: const SizedBox(),
                          ),
                          rightHandler: FlutterSliderHandler(
                            decoration: BoxDecoration(
                              color: accentColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: const SizedBox(),
                          ),
                          onDragging: (handlerIndex, lowerValue, upperValue) {
                            searchProvider.setLowerAndUpperValue(
                              (lowerValue as num).toDouble(),
                              (upperValue as num).toDouble(),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                      ],

                      // 5. Categories
                      if (categoriesList.isNotEmpty) ...[
                        _SectionTitle(
                          title: getTranslated('categories', context),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: categoriesList.map((cat) {
                            final id = '${cat['id']}';
                            final name = '${cat['name'] ?? ''}';
                            return _FilterChip(
                              label: name,
                              isSelected: searchProvider.selectedCategories
                                  .contains(id),
                              onTap: () => searchProvider.toggleCategory(id),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // 6. Brands
                      if (brandItems.isNotEmpty) ...[
                        _SectionTitle(
                          title: getTranslated('brands', context),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: brandItems.map((brand) {
                            final id = brand['id'] ?? '';
                            final name = brand['name'] ?? '';
                            return _FilterChip(
                              label: name,
                              isSelected:
                                  searchProvider.selectedBrands.contains(id),
                              onTap: () => searchProvider.toggleBrand(id),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // 7. Colors (Color swatch + Color name pill)
                      if (colorEntries.isNotEmpty) ...[
                        _SectionTitle(
                          title: getTranslated('color', context),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: colorEntries.map((entry) {
                            final String code = entry.key;
                            final String colorName = entry.value;
                            final bool selected =
                                searchProvider.selectedColors.contains(code);
                            final Color? parsed =
                                _tryParseColor(code) ?? _tryParseColor(colorName);
                            return InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => searchProvider.toggleColor(code),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? JebnahTokens.greenTint(context)
                                      : JebnahTokens.surfaceMuted(context),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? JebnahTokens.green
                                        : JebnahTokens.border(context),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: parsed ?? JebnahTokens.navyMid,
                                        border: Border.all(
                                          color: Colors.black.withValues(
                                            alpha: 0.18,
                                          ),
                                          width: 0.8,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Text(
                                      colorName,
                                      style: (selected
                                              ? poppinsBold
                                              : poppinsMedium)
                                          .copyWith(
                                        fontSize: 12.5,
                                        color: selected
                                            ? JebnahTokens.green
                                            : JebnahTokens.textPrimary(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // 7b. Dynamic Product Attributes / Choice Options (Size, Material, Color, etc.)
                      for (final entry in attributeMap.entries) ...[
                        _SectionTitle(title: entry.key),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: entry.value.map((opt) {
                            final selectedOpts = searchProvider
                                    .selectedAttributes[entry.key] ??
                                const <String>[];
                            final bool selected = selectedOpts.contains(opt);
                            final Color? attrColor = _isColorAttribute(entry.key)
                                ? _tryParseColor(opt)
                                : null;
                            if (attrColor != null) {
                              return InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => searchProvider.toggleAttributeOption(
                                  entry.key,
                                  opt,
                                ),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? JebnahTokens.greenTint(context)
                                        : JebnahTokens.surfaceMuted(context),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected
                                          ? JebnahTokens.green
                                          : JebnahTokens.border(context),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 16,
                                        height: 16,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: attrColor,
                                          border: Border.all(
                                            color: Colors.black.withValues(
                                              alpha: 0.18,
                                            ),
                                            width: 0.8,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      Text(
                                        opt,
                                        style: (selected
                                                ? poppinsBold
                                                : poppinsMedium)
                                            .copyWith(
                                          fontSize: 12.5,
                                          color: selected
                                              ? JebnahTokens.green
                                              : JebnahTokens.textPrimary(
                                                  context,
                                                ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                            return _FilterChip(
                              label: opt,
                              isSelected: selected,
                              onTap: () => searchProvider.toggleAttributeOption(
                                entry.key,
                                opt,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // 8. Countries of Origin
                      if (countriesList.isNotEmpty) ...[
                        _SectionTitle(
                          title: getTranslated(
                            'manufacturing_country',
                            context,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: countriesList.map((c) {
                            final val = '$c';
                            return _FilterChip(
                              label: val,
                              isSelected:
                                  searchProvider.selectedCountries.contains(val),
                              onTap: () => searchProvider.toggleCountry(val),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // 8. Models
                      if (modelsList.isNotEmpty) ...[
                        _SectionTitle(title: 'الموديل'),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: modelsList.map((m) {
                            final val = '$m';
                            return _FilterChip(
                              label: val,
                              isSelected:
                                  searchProvider.selectedModels.contains(val),
                              onTap: () => searchProvider.toggleModel(val),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // 9. Capacities / Sizes
                      if (capacitiesList.isNotEmpty) ...[
                        _SectionTitle(title: 'السعة / المقاس'),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: capacitiesList.map((cap) {
                            final val = '$cap';
                            return _FilterChip(
                              label: val,
                              isSelected: searchProvider.selectedCapacities
                                  .contains(val),
                              onTap: () => searchProvider.toggleCapacity(val),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // 10. Sellers
                      if (sellersList.isNotEmpty) ...[
                        _SectionTitle(title: getTranslated('seller', context)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: sellersList.map((s) {
                            final id = '${s['id']}';
                            final name = '${s['name'] ?? ''}';
                            return _FilterChip(
                              label: name,
                              isSelected:
                                  searchProvider.selectedSellers.contains(id),
                              onTap: () => searchProvider.toggleSeller(id),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Sticky Bottom Action Bar
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                decoration: BoxDecoration(
                  color: isDark ? JebnahTokens.navySurfaceDark : Colors.white,
                  border: Border(
                    top: BorderSide(
                      color: JebnahTokens.border(context),
                      width: 0.8,
                    ),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: OutlinedButton(
                          onPressed: () {
                            searchProvider.resetAllFilters();
                            if (!widget.isLocalFilterOnly) {
                              searchProvider.searchWithCurrentFilters(
                                offset: 1,
                                query: widget.query ?? '',
                                isUpdate: true,
                              );
                            }
                            widget.onApplied?.call();
                            Navigator.of(context).pop();
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: JebnahTokens.textPrimary(context),
                            side: BorderSide(
                              color: JebnahTokens.border(context),
                            ),
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            getTranslated('reset', context),
                            style: poppinsSemiBold.copyWith(fontSize: 13.5),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 6,
                        child: ElevatedButton(
                          onPressed: () {
                            if (!widget.isLocalFilterOnly) {
                              searchProvider.searchWithCurrentFilters(
                                offset: 1,
                                query: widget.query ?? '',
                                isUpdate: true,
                              );
                            }
                            widget.onApplied?.call();
                            Navigator.of(context).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: JebnahTokens.green,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            getTranslated('apply_filters', context),
                            style: poppinsBold.copyWith(
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  bool _isColorAttribute(String title) {
    final t = title.trim().toLowerCase();
    return t.contains('لون') || t.contains('color') || t.contains('colour');
  }

  Color? _tryParseColor(String raw) {
    final cleaned = raw.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final val = int.tryParse('FF$cleaned', radix: 16);
      if (val != null) return Color(val);
    } else if (cleaned.length == 3) {
      final expanded = cleaned.split('').map((c) => '$c$c').join();
      final val = int.tryParse('FF$expanded', radix: 16);
      if (val != null) return Color(val);
    } else if (cleaned.length == 8) {
      final val = int.tryParse(cleaned, radix: 16);
      if (val != null) return Color(val);
    }

    final key = cleaned.toLowerCase();
    const Map<String, Color> namedColors = {
      'أحمر': Color(0xFFEF4444),
      'احمر': Color(0xFFEF4444),
      'red': Color(0xFFEF4444),
      'أسود': Color(0xFF111827),
      'اسود': Color(0xFF111827),
      'black': Color(0xFF111827),
      'أبيض': Color(0xFFFFFFFF),
      'ابيض': Color(0xFFFFFFFF),
      'white': Color(0xFFFFFFFF),
      'أزرق': Color(0xFF2563EB),
      'ازرق': Color(0xFF2563EB),
      'blue': Color(0xFF2563EB),
      'كحلي': Color(0xFF0B1E48),
      'navy': Color(0xFF0B1E48),
      'سماوي': Color(0xFF38BDF8),
      'sky': Color(0xFF38BDF8),
      'أخضر': Color(0xFF16A34A),
      'اخضر': Color(0xFF16A34A),
      'green': Color(0xFF16A34A),
      'زيتوني': Color(0xFF65A30D),
      'olive': Color(0xFF65A30D),
      'أصفر': Color(0xFFEAB308),
      'اصفر': Color(0xFFEAB308),
      'yellow': Color(0xFFEAB308),
      'برتقالي': Color(0xFFF97316),
      'orange': Color(0xFFF97316),
      'وردي': Color(0xFFEC4899),
      'زهري': Color(0xFFEC4899),
      'pink': Color(0xFFEC4899),
      'بنفسجي': Color(0xFF9333EA),
      'purple': Color(0xFF9333EA),
      'بني': Color(0xFF78350F),
      'brown': Color(0xFF78350F),
      'رمادي': Color(0xFF6B7280),
      'رصاصي': Color(0xFF6B7280),
      'gray': Color(0xFF6B7280),
      'grey': Color(0xFF6B7280),
      'بيج': Color(0xFFD6C5A9),
      'beige': Color(0xFFD6C5A9),
      'كريمي': Color(0xFFF5F0E1),
      'cream': Color(0xFFF5F0E1),
      'ذهبي': Color(0xFFD4AF37),
      'gold': Color(0xFFD4AF37),
      'فضي': Color(0xFFC0C0C0),
      'silver': Color(0xFFC0C0C0),
      'عنابي': Color(0xFF881337),
      'maroon': Color(0xFF881337),
      'burgundy': Color(0xFF881337),
      'تركواز': Color(0xFF14B8A6),
      'turquoise': Color(0xFF14B8A6),
    };
    return namedColors[key];
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: poppinsBold.copyWith(
        fontSize: 14,
        color: JebnahTokens.textPrimary(context),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? JebnahTokens.greenTint(context)
              : JebnahTokens.surfaceMuted(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isSelected ? JebnahTokens.green : JebnahTokens.border(context),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: (isSelected ? poppinsBold : poppinsMedium).copyWith(
            fontSize: 12.5,
            color: isSelected
                ? JebnahTokens.green
                : JebnahTokens.textPrimary(context),
          ),
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected
              ? JebnahTokens.greenTint(context)
              : JebnahTokens.surfaceMuted(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color:
                isSelected ? JebnahTokens.green : JebnahTokens.border(context),
            width: 1.1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (isSelected ? poppinsBold : poppinsMedium).copyWith(
                  fontSize: 12,
                  color: isSelected
                      ? JebnahTokens.green
                      : JebnahTokens.textPrimary(context),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 18,
              color: isSelected
                  ? JebnahTokens.green
                  : JebnahTokens.textMuted(context),
            ),
          ],
        ),
      ),
    );
  }
}
