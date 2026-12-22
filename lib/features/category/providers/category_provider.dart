import 'package:flutter/material.dart';
import '../../../common/enums/data_source_enum.dart';
import '../../../common/models/api_response_model.dart';
import '../../../common/models/product_model.dart';
import '../../../common/reposotories/product_repo.dart';
import '../../../data/datasource/local/cache_response.dart';
import '../../../features/category/domain/models/category_model.dart';
import '../../../features/category/domain/models/category_product_model.dart';
import '../../../features/category/domain/reposotories/category_repo.dart';
import '../../../features/search/domain/reposotories/search_repo.dart';
import '../../../helper/api_checker_helper.dart';
import '../../../helper/data_sync_helper.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryRepo categoryRepo;
  final ProductRepo productRepo;
  final SearchRepo searchRepo;

  CategoryProvider({
    required this.categoryRepo,
    required this.productRepo,
    required this.searchRepo,
  });

  int _selectedCategoryIndex = -1;
  int _categoryIndex = 0;
  List<CategoryModel>? _categoryList;
  List<CategoryModel>? _subCategoryList;
  String? _subCategoryParentId;
  CategoryProductModel? _categoryProductList;
  final List<Product> _categoryAllProductList = [];
  CategoryModel? _categoryModel;
  int _selectCategory = -1;

  int get categoryIndex => _categoryIndex;
  int get selectedCategoryIndex => _selectedCategoryIndex;
  List<CategoryModel>? get categoryList => _categoryList;
  List<CategoryModel>? get subCategoryList => _subCategoryList;
  String? get subCategoryParentId => _subCategoryParentId;
  CategoryProductModel? get categoryProductList => _categoryProductList;
  CategoryModel? get categoryModel => _categoryModel;
  int get selectCategory => _selectCategory;

  Future<List<CategoryModel>?> getCategoryList(
    BuildContext context,
    bool reload, {
    DataSourceEnum source = DataSourceEnum.local,
  }) async {
    if (_categoryList == null || reload) {
      DataSyncHelper.fetchAndSyncData(
        fetchFromLocal: () => categoryRepo.getCategoryList<CacheResponseData>(
          source: DataSourceEnum.local,
        ),
        fetchFromClient: () =>
            categoryRepo.getCategoryList(source: DataSourceEnum.client),
        onResponse: (data, source) {
          _categoryList = [];
          data.forEach(
            (category) => _categoryList!.add(CategoryModel.fromJson(category)),
          );
          _selectedCategoryIndex = -1;
          _categoryIndex = 0;
          notifyListeners();
        },
      );
    }

    return _categoryList;
  }

  void getCategory(int? id, BuildContext context) async {
    if (_categoryList == null) {
      await getCategoryList(context, true);
      _categoryModel = _categoryList!.firstWhere(
        (category) => category.id == id,
      );
      notifyListeners();
    } else {
      try {
        _categoryModel = _categoryList!.firstWhere(
          (category) => category.id == id,
        );
      } catch (e) {
        debugPrint('error : $e');
      }
    }
  }

  void getSubCategoryList(BuildContext context, String categoryID) async {
    _subCategoryParentId = categoryID;
    _subCategoryList = null;
    Future.microtask(() => notifyListeners());

    ApiResponseModel apiResponse = await categoryRepo.getSubCategoryList(
      categoryID,
    );
    if (_subCategoryParentId != categoryID) {
      return;
    }
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _subCategoryList = [];
      apiResponse.response!.data.forEach(
        (category) => _subCategoryList!.add(CategoryModel.fromJson(category)),
      );
    } else {
      _subCategoryList = [];
      ApiCheckerHelper.checkApi(apiResponse);
    }
    notifyListeners();
  }

  void clearSubCategoryList() {
    _subCategoryList = null;
    _subCategoryParentId = null;
    notifyListeners();
  }

  void getCategoryProductList(String categoryID, int offset) async {
    ApiResponseModel apiResponse = await categoryRepo.getCategoryProductList(
      categoryID,
      offset,
    );
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      _categoryProductList = CategoryProductModel.fromJson(
        apiResponse.response!.data,
      );
      _categoryAllProductList.addAll(_categoryProductList?.products ?? []);
    } else {
      ApiCheckerHelper.checkApi(apiResponse);
    }
    notifyListeners();
  }

  void updateSelectCategory(int index) {
    _selectCategory = index;
    notifyListeners();
  }

  void onChangeSelectIndex(int selectedIndex, {bool notify = true}) {
    _selectedCategoryIndex = selectedIndex;
    if (notify) {
      notifyListeners();
    }
  }

  void onChangeCategoryIndex(int selectedIndex, {bool notify = true}) {
    _categoryIndex = selectedIndex;
    if (notify) {
      notifyListeners();
    }
  }

  CategoryProductModel? _subCategoryProductList;
  bool? _hasData;
  double _maxValue = 0;
  double get maxValue => _maxValue;
  CategoryProductModel? get subCategoryProductList => _subCategoryProductList;
  List<String?> _allSortBy = [];
  List<String?> get allSortBy => _allSortBy;
  bool? get hasData => _hasData;
  String? _activeCategoryProductId;
  String? get activeCategoryProductId => _activeCategoryProductId;
  bool _isLoadingAllCategoryProducts = false;
  bool get isLoadingAllCategoryProducts => _isLoadingAllCategoryProducts;

  bool get hasMoreCategoryProducts {
    final int total = _subCategoryProductList?.totalSize ?? 0;
    final int loaded = _subCategoryProductList?.products?.length ?? 0;
    return loaded < total;
  }

  void initCategoryProductList(String id, int offset) async {
    _activeCategoryProductId = id;
    _hasData = true;
    if (offset == 1) {
      _subCategoryProductList = null;
      Future.microtask(() => notifyListeners());
    }
    ApiResponseModel apiResponse = await productRepo
        .getBrandOrCategoryProductList(id, offset);

    if (_activeCategoryProductId != id) {
      return;
    }

    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      if (offset == 1) {
        _subCategoryProductList = CategoryProductModel.fromJson(
          apiResponse.response!.data,
        );
      } else {
        final newModel = CategoryProductModel.fromJson(
          apiResponse.response!.data,
        );
        final newProducts = newModel.products ?? [];
        final existingIds = _subCategoryProductList?.products?.map((p) => p.id).toSet() ?? {};
        for (var product in newProducts) {
          if (!existingIds.contains(product.id)) {
            _subCategoryProductList?.products?.add(product);
            existingIds.add(product.id);
          }
        }
        _subCategoryProductList?.offset = newModel.offset;
        _subCategoryProductList?.totalSize = newModel.totalSize;
      }

      _hasData = (_subCategoryProductList?.products?.length ?? 0) > 0;
      List<Product> products = [];
      products.addAll(_subCategoryProductList?.products ?? []);
      List<double> prices = [];
      for (var product in products) {
        if (product.price != null) {
          prices.add(double.tryParse(product.price.toString()) ?? 0);
        }
      }
      prices.sort();
      if (prices.isNotEmpty) {
        _maxValue = prices[prices.length - 1];
      }
    } else {
      _hasData = false;
      _subCategoryProductList ??= CategoryProductModel(products: [], totalSize: 0, offset: 1);
      ApiCheckerHelper.checkApi(apiResponse);
    }
    notifyListeners();
  }

  Future<void> ensureAllCategoryProductsLoaded(String id) async {
    if (_isLoadingAllCategoryProducts || _activeCategoryProductId != id) {
      return;
    }
    if (!hasMoreCategoryProducts) return;

    _isLoadingAllCategoryProducts = true;
    notifyListeners();

    try {
      int nextOffset = (_subCategoryProductList?.offset ?? 1) + 1;
      while (_activeCategoryProductId == id && hasMoreCategoryProducts) {
        final ApiResponseModel apiResponse = await productRepo
            .getBrandOrCategoryProductList(id, nextOffset);

        if (_activeCategoryProductId != id) break;

        if (apiResponse.response != null &&
            apiResponse.response!.statusCode == 200) {
          final newModel = CategoryProductModel.fromJson(
            apiResponse.response!.data,
          );
          final newProducts = newModel.products ?? [];
          if (newProducts.isEmpty) break;

          final existingIds =
              _subCategoryProductList?.products?.map((p) => p.id).toSet() ?? {};
          int addedCount = 0;
          for (final product in newProducts) {
            if (!existingIds.contains(product.id)) {
              _subCategoryProductList?.products?.add(product);
              existingIds.add(product.id);
              addedCount++;
            }
          }
          _subCategoryProductList?.offset = newModel.offset ?? nextOffset;
          _subCategoryProductList?.totalSize = newModel.totalSize;

          if (addedCount == 0) break;
          nextOffset++;
          notifyListeners();
        } else {
          break;
        }
      }
    } finally {
      _isLoadingAllCategoryProducts = false;
      notifyListeners();
    }
  }

  void sortCategoryProduct(int filterIndex) {
    if (filterIndex == 0) {
      _subCategoryProductList?.products?.sort(
        (product1, product2) => product1.price!.compareTo(product2.price!),
      );
    } else if (filterIndex == 1) {
      _subCategoryProductList?.products?.sort(
        (product1, product2) => product1.price!.compareTo(product2.price!),
      );
      Iterable iterable = (_subCategoryProductList?.products ?? []).reversed;
      _subCategoryProductList?.products = iterable.toList() as List<Product>;
    } else if (filterIndex == 2) {
      _subCategoryProductList?.products?.sort(
        (product1, product2) => product1.name!.toLowerCase().compareTo(
          product2.name!.toLowerCase(),
        ),
      );
    } else if (filterIndex == 3) {
      _subCategoryProductList?.products?.sort(
        (product1, product2) => product1.name!.toLowerCase().compareTo(
          product2.name!.toLowerCase(),
        ),
      );
      Iterable iterable = (_subCategoryProductList?.products ?? []).reversed;
      _subCategoryProductList?.products = iterable.toList() as List<Product>;
    }
    notifyListeners();
  }

  void initializeAllSortBy(BuildContext context) {
    if (_allSortBy.isEmpty) {
      _allSortBy = [];
      _allSortBy = searchRepo.getAllSortByList();
    }
  }
}
