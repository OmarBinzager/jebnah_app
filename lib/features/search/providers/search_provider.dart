import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:image_picker/image_picker.dart';

import '../../../common/models/api_response_model.dart';
import '../../../common/models/product_model.dart';
import '../../../helper/api_checker_helper.dart';
import '../domain/reposotories/search_repo.dart';

class SearchProvider with ChangeNotifier {
  final SearchRepo? searchRepo;

  SearchProvider({required this.searchRepo});

  String? _selectedFilter;
  double? _lowerValue;
  double? _upperValue;
  List<String?> _historyList = [];

  String? get selectedFilter => _selectedFilter;
  double? get lowerValue => _lowerValue;
  double? get upperValue => _upperValue;

  bool _isClear = true;
  String _searchText = '';
  bool _isSearch = true;

  bool get isClear => _isClear;
  bool get isSearch => _isSearch;

  String get searchText => _searchText;
  List<String?> get historyList => _historyList;

  final List<Product> _categoryProductList = [];
  List<Product> get categoryProductList => _categoryProductList;

  List<String?> _allSortBy = [];
  List<String?> get allSortBy => _allSortBy;

  TextEditingController _searchController = TextEditingController();
  TextEditingController get searchController => _searchController;
  int _searchLength = 0;
  int get searchLength => _searchLength;

  // ========== الفلاتر ==========
  List<String> _selectedColors = [];
  List<String> _selectedModels = [];
  List<String> _selectedCountries = [];
  List<String> _selectedCapacities = [];
  List<String> _selectedBrands = [];
  List<String> _selectedCategories = [];
  List<String> _selectedSellers = []; // إضافة البائعين
  bool _inStockOnly = false;
  bool _discountOnly = false;
  int? _minRating;
  final Map<String, List<String>> _selectedAttributes = {};

  List<String> get selectedColors => _selectedColors;
  List<String> get selectedModels => _selectedModels;
  List<String> get selectedCountries => _selectedCountries;
  List<String> get selectedCapacities => _selectedCapacities;
  List<String> get selectedBrands => _selectedBrands;
  List<String> get selectedCategories => _selectedCategories;
  List<String> get selectedSellers => _selectedSellers; // إضافة
  bool get inStockOnly => _inStockOnly;
  bool get discountOnly => _discountOnly;
  int? get minRating => _minRating;
  Map<String, List<String>> get selectedAttributes => _selectedAttributes;

  // الفلاتر المتاحة من الـ API
  Map<String, dynamic> _availableFilters = {};
  Map<String, dynamic> get availableFilters => _availableFilters;

  // عدد الفلاتر النشطة
  int get activeFiltersCount {
    int count = 0;
    if (_selectedColors.isNotEmpty) count++;
    if (_selectedModels.isNotEmpty) count++;
    if (_selectedCountries.isNotEmpty) count++;
    if (_selectedCapacities.isNotEmpty) count++;
    if (_selectedBrands.isNotEmpty) count++;
    if (_selectedCategories.isNotEmpty) count++;
    if (_selectedSellers.isNotEmpty) count++; // إضافة
    if (_lowerValue != null && _lowerValue! > 0) count++;
    if (_upperValue != null && _upperValue! > 0) count++;
    if (_selectedFilter != null && _selectedFilter!.isNotEmpty) count++;
    if (_inStockOnly) count++;
    if (_discountOnly) count++;
    if (_minRating != null) count++;
    if (_selectedAttributes.values.any((list) => list.isNotEmpty)) count++;
    return count;
  }

  void toggleCountry(String country) {
    if (_selectedCountries.contains(country)) {
      _selectedCountries.remove(country);
    } else {
      _selectedCountries.add(country);
    }
    notifyListeners();
  }

  void toggleAttributeOption(String attrTitle, String option) {
    final list = _selectedAttributes.putIfAbsent(attrTitle, () => []);
    if (list.contains(option)) {
      list.remove(option);
      if (list.isEmpty) _selectedAttributes.remove(attrTitle);
    } else {
      list.add(option);
    }
    notifyListeners();
  }

  void setInStockOnly(bool value, {bool notify = true}) {
    _inStockOnly = value;
    if (notify) notifyListeners();
  }

  void setDiscountOnly(bool value, {bool notify = true}) {
    _discountOnly = value;
    if (notify) notifyListeners();
  }

  void setMinRating(int? rating, {bool notify = true}) {
    _minRating = rating;
    if (notify) notifyListeners();
  }

  void onChangeSearchStatus() {
    _isSearch = !_isSearch;
    notifyListeners();
  }

  void setSearchValue(String searchText) {
    _searchController = TextEditingController(text: searchText);
    _searchLength = searchText.length;
    notifyListeners();
  }

  void setFilterValue(String? value, {bool isUpdate = true}) {
    _selectedFilter = value;
    if (isUpdate) {
      notifyListeners();
    }
  }

  void initializeAllSortBy({bool notify = true}) {
    if (_allSortBy.isEmpty) {
      _allSortBy = [];
      _allSortBy = searchRepo!.getAllSortByList();
    }
    _selectedFilter = null;
    if (notify) {
      notifyListeners();
    }
  }

  void setLowerAndUpperValue(
    double? lower,
    double? upper, {
    bool isUpdate = true,
  }) {
    _lowerValue = lower;
    _upperValue = upper;
    if (isUpdate) {
      notifyListeners();
    }
  }

  void setSearchText(String text) {
    _searchText = text;
    notifyListeners();
  }

  void cleanSearchProduct() {
    _isClear = true;
    _searchText = '';
    notifyListeners();
  }

  // ========== دوال التحكم في الفلاتر ==========

  void toggleColor(String color) {
    if (_selectedColors.contains(color)) {
      _selectedColors.remove(color);
    } else {
      _selectedColors.add(color);
    }
    notifyListeners();
  }

  void toggleModel(String model) {
    if (_selectedModels.contains(model)) {
      _selectedModels.remove(model);
    } else {
      _selectedModels.add(model);
    }
    notifyListeners();
  }

  void toggleCapacity(String capacity) {
    if (_selectedCapacities.contains(capacity)) {
      _selectedCapacities.remove(capacity);
    } else {
      _selectedCapacities.add(capacity);
    }
    notifyListeners();
  }

  void toggleBrand(String brandId) {
    if (_selectedBrands.contains(brandId)) {
      _selectedBrands.remove(brandId);
    } else {
      _selectedBrands.add(brandId);
    }
    notifyListeners();
  }

  void toggleCategory(String categoryId) {
    if (_selectedCategories.contains(categoryId)) {
      _selectedCategories.remove(categoryId);
    } else {
      _selectedCategories.add(categoryId);
    }
    notifyListeners();
  }

  // إضافة دالة للبائعين
  void toggleSeller(String sellerId) {
    if (_selectedSellers.contains(sellerId)) {
      _selectedSellers.remove(sellerId);
    } else {
      _selectedSellers.add(sellerId);
    }
    notifyListeners();
  }

  void resetAllFilters({bool notify = true}) {
    _selectedColors = [];
    _selectedModels = [];
    _selectedCountries = [];
    _selectedCapacities = [];
    _selectedBrands = [];
    _selectedCategories = [];
    _selectedSellers = []; // إضافة
    _lowerValue = null;
    _upperValue = null;
    _selectedFilter = null;
    _inStockOnly = false;
    _discountOnly = false;
    _minRating = null;
    _selectedAttributes.clear();
    if (notify) {
      if (WidgetsBinding.instance.schedulerPhase ==
          SchedulerPhase.persistentCallbacks) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notifyListeners();
        });
      } else {
        notifyListeners();
      }
    }
  }

  Future<void> loadAvailableFilters({String? categoryId, String query = ''}) async {
    try {
      final ApiResponseModel apiResponse = await searchRepo!.getSearchProductList(
        offset: 1,
        query: query,
        categories: categoryId != null && categoryId.isNotEmpty
            ? [categoryId]
            : null,
      );
      if (apiResponse.response != null &&
          apiResponse.response!.statusCode == 200 &&
          apiResponse.response?.data is Map) {
        final responseData =
            Map<String, dynamic>.from(apiResponse.response!.data);
        if (responseData['available_filters'] is Map) {
          _availableFilters =
              Map<String, dynamic>.from(responseData['available_filters']);
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  bool _hasDiscount(Product p) {
    if ((p.discount ?? 0) > 0) return true;
    if ((p.categoryDiscount?.discountAmount ?? 0) > 0) return true;
    return false;
  }

  double _effectiveDiscountValue(Product p) {
    final double prodDisc = p.discount ?? 0;
    final double catDisc = p.categoryDiscount?.discountAmount ?? 0;
    return prodDisc >= catDisc ? prodDisc : catDisc;
  }

  /// Applies client-side filters (inStock, discount, rating, attributes, and optional local color/brand/price/sort)
  List<Product> applyLocalFilters(
    List<Product> raw, {
    bool includeLocalCatalogFilters = false,
  }) {
    final filtered = raw.where((p) {
      if (_inStockOnly && (p.totalStock ?? 0) <= 0) return false;
      if (_discountOnly && !_hasDiscount(p)) return false;
      if (_minRating != null) {
        final avg =
            double.tryParse('${p.rating?.firstOrNull?.average ?? 0}') ?? 0;
        if (avg < _minRating!) return false;
      }

      if (_selectedAttributes.isNotEmpty) {
        for (final entry in _selectedAttributes.entries) {
          if (entry.value.isEmpty) continue;
          final matchingChoices = (p.choiceOptions ?? const [])
              .where((c) => (c.title ?? c.name ?? '') == entry.key);
          final productOptions = matchingChoices
              .expand((c) => c.options ?? const <String>[])
              .map((o) => o.toLowerCase())
              .toSet();
          final hasAny = entry.value
              .any((selected) => productOptions.contains(selected.toLowerCase()));
          if (!hasAny) return false;
        }
      }

      if (includeLocalCatalogFilters) {
        if (_selectedCategories.isNotEmpty) {
          final prodCatIds = (p.categoryIds ?? const [])
              .map((c) => '${c.id ?? ''}')
              .toSet();
          if (!_selectedCategories.any(prodCatIds.contains)) {
            return false;
          }
        }
        if (_selectedBrands.isNotEmpty &&
            !_selectedBrands.contains('${p.brand?.id ?? ''}')) {
          return false;
        }
        if (_selectedSellers.isNotEmpty &&
            !_selectedSellers.contains('${p.seller?.id ?? ''}')) {
          return false;
        }
        if (_selectedColors.isNotEmpty) {
          final productColors = p.resolvedColorVariants
              .map((c) => Product.normalizeHexColor(c.code))
              .whereType<String>()
              .toSet();
          final hasColor = _selectedColors.any(
            (c) => productColors.contains(Product.normalizeHexColor(c)),
          );
          if (!hasColor) return false;
        }
        final double price = p.price ?? 0;
        if (_lowerValue != null && _lowerValue! > 0 && price < _lowerValue!) {
          return false;
        }
        if (_upperValue != null && _upperValue! > 0 && price > _upperValue!) {
          return false;
        }
      }

      return true;
    }).toList();

    if (includeLocalCatalogFilters && _selectedFilter != null) {
      switch (_selectedFilter) {
        case 'low-to-high':
        case 'price_asc':
          filtered.sort((a, b) => (a.price ?? 0).compareTo(b.price ?? 0));
          break;
        case 'high-to-low':
        case 'price_desc':
          filtered.sort((a, b) => (b.price ?? 0).compareTo(a.price ?? 0));
          break;
        case 'rating_desc':
          filtered.sort((a, b) {
            final rA =
                double.tryParse('${a.rating?.firstOrNull?.average ?? 0}') ?? 0;
            final rB =
                double.tryParse('${b.rating?.firstOrNull?.average ?? 0}') ?? 0;
            return rB.compareTo(rA);
          });
          break;
        case 'best_selling':
          filtered.sort(
            (a, b) => (b.rating?.length ?? 0).compareTo(a.rating?.length ?? 0),
          );
          break;
        case 'highest_discount':
          filtered.sort(
            (a, b) => _effectiveDiscountValue(b)
                .compareTo(_effectiveDiscountValue(a)),
          );
          break;
        case 'ascending':
          filtered.sort((a, b) =>
              (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()));
          break;
        case 'descending':
          filtered.sort((a, b) =>
              (b.name ?? '').toLowerCase().compareTo((a.name ?? '').toLowerCase()));
          break;
      }
    }

    return filtered;
  }

  void setFilters({
    List<String>? colors,
    List<String>? models,
    List<String>? countries,
    List<String>? capacities,
    List<String>? brands,
    List<String>? categories,
    List<String>? sellers, // إضافة
    double? priceLow,
    double? priceHigh,
    String? sortBy,
  }) {
    if (colors != null) _selectedColors = colors;
    if (models != null) _selectedModels = models;
    if (countries != null) _selectedCountries = countries;
    if (capacities != null) _selectedCapacities = capacities;
    if (brands != null) _selectedBrands = brands;
    if (categories != null) _selectedCategories = categories;
    if (sellers != null) _selectedSellers = sellers; // إضافة
    if (priceLow != null) _lowerValue = priceLow;
    if (priceHigh != null) _upperValue = priceHigh;
    if (sortBy != null) _selectedFilter = sortBy;
    notifyListeners();
  }

  ProductModel? _searchProductModel;
  ProductModel? get searchProductModel => _searchProductModel;

  Future<void> getSearchProduct({
    required int offset,
    required String query,
    double? priceLow,
    double? priceHigh,
    String? filterType,
    bool isUpdate = false,
    List<String>? colors,
    List<String>? models,
    List<String>? countries,
    List<String>? capacities,
    List<String>? brands,
    List<String>? categories,
    List<String>? sellers, // إضافة
  }) async {
    if (offset == 1) {
      _searchProductModel?.products = null;
      if (isUpdate) {
        notifyListeners();
      }
    }

    // استخدام الفلاتر المخزنة إذا لم يتم تمريرها
    colors = colors ?? _selectedColors;
    models = models ?? _selectedModels;
    countries = countries ?? _selectedCountries;
    capacities = capacities ?? _selectedCapacities;
    brands = brands ?? _selectedBrands;
    categories = categories ?? _selectedCategories;
    sellers = sellers ?? _selectedSellers; // إضافة

    priceLow = priceLow ?? _lowerValue;
    priceHigh = priceHigh ?? _upperValue;
    filterType = filterType ?? _selectedFilter;

    ApiResponseModel apiResponse = await searchRepo!.getSearchProductList(
      offset: offset,
      query: query,
      priceHigh: priceHigh,
      priceLow: priceLow,
      sortBy: filterType,
      colors: colors?.isNotEmpty == true ? colors : null,
      models: models?.isNotEmpty == true ? models : null,
      countries: countries?.isNotEmpty == true ? countries : null,
      capacities: capacities?.isNotEmpty == true ? capacities : null,
      brands: brands?.isNotEmpty == true ? brands : null,
      categories: categories?.isNotEmpty == true ? categories : null,
      sellers: sellers?.isNotEmpty == true ? sellers : null, // إضافة
    );

    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      Map<String, dynamic> responseData = apiResponse.response?.data;

      if (offset == 1) {
        _searchProductModel = ProductModel.fromJson(responseData);
      } else {
        _searchProductModel?.totalSize = ProductModel.fromJson(
          responseData,
        ).totalSize;
        _searchProductModel?.offset = ProductModel.fromJson(
          responseData,
        ).offset;
        _searchProductModel?.products?.addAll(
          ProductModel.fromJson(responseData).products ?? [],
        );
      }

      // استخراج الفلاتر المتاحة
      if (responseData['available_filters'] != null) {
        _availableFilters = Map<String, dynamic>.from(
          responseData['available_filters'],
        );
      }
    } else {
      _searchProductModel = ProductModel(products: []);
      ApiCheckerHelper.checkApi(apiResponse);
    }

    notifyListeners();
  }

  Future<void> searchWithCurrentFilters({
    required int offset,
    required String query,
    bool isUpdate = false,
  }) async {
    await getSearchProduct(
      offset: offset,
      query: query,
      priceLow: _lowerValue,
      priceHigh: _upperValue,
      filterType: _selectedFilter,
      colors: _selectedColors,
      models: _selectedModels,
      countries: _selectedCountries,
      capacities: _selectedCapacities,
      brands: _selectedBrands,
      categories: _selectedCategories,
      sellers: _selectedSellers, // إضافة
      isUpdate: isUpdate,
    );
  }

  static const String visualSearchToken = '__visual_search__';

  XFile? _visualSearchImage;
  XFile? get visualSearchImage => _visualSearchImage;

  void setVisualSearchImage(XFile? image) {
    _visualSearchImage = image;
    notifyListeners();
  }

  Future<void> searchProductsByImage({
    required int offset,
    bool isUpdate = true,
  }) async {
    if (_visualSearchImage == null) return;

    if (offset == 1) {
      _searchProductModel?.products = null;
      if (isUpdate) {
        notifyListeners();
      }
    }

    ApiResponseModel apiResponse = await searchRepo!.searchProductsByImage(
      image: _visualSearchImage!,
      offset: offset,
      priceLow: _lowerValue,
      priceHigh: _upperValue,
      sortBy: _selectedFilter,
    );

    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      Map<String, dynamic> responseData = apiResponse.response?.data;
      if (offset == 1) {
        _searchProductModel = ProductModel.fromJson(responseData);
      } else {
        _searchProductModel?.totalSize = ProductModel.fromJson(responseData).totalSize;
        _searchProductModel?.offset = ProductModel.fromJson(responseData).offset;
        _searchProductModel?.products?.addAll(
          ProductModel.fromJson(responseData).products ?? [],
        );
      }
    } else {
      _searchProductModel = ProductModel(products: []);
      ApiCheckerHelper.checkApi(apiResponse);
    }

    notifyListeners();
  }

  void initHistoryList() {
    _historyList = [];
    _historyList.addAll(searchRepo!.getSearchAddress());
  }

  void saveSearchAddress(String? searchAddress, {bool isUpdate = true}) async {
    if (searchAddress != null && !_historyList.contains(searchAddress)) {
      _historyList.add(searchAddress);
      searchRepo!.saveSearchAddress(searchAddress);
      if (isUpdate) {
        notifyListeners();
      }
    }
  }

  void clearSearchAddress() async {
    searchRepo!.clearSearchAddress();
    _historyList = [];
    notifyListeners();
  }
}
