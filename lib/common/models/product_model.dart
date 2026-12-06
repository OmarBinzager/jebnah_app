import 'dart:convert';

import 'package:flutter/material.dart';

enum DiscountType { productDiscount, categoryDiscount }

class ProductModel {
  int? totalSize;
  int? limit;
  int? offset;
  FlashDeal? flashDeal;
  List<Product>? products;
  double? minPrice;
  double? maxPrice;

  ProductModel({
    this.totalSize,
    this.limit,
    this.offset,
    this.products,
    this.maxPrice,
    this.minPrice,
  });

  ProductModel.fromJson(Map<String, dynamic> json) {
    totalSize = int.tryParse('${json['total_size']}');
    limit = int.tryParse('${json['limit']}');
    offset = int.tryParse('${json['offset']}');
    minPrice = double.tryParse('${json['lowest_price']}') ?? 0;
    maxPrice = double.tryParse('${json['highest_price']}') ?? 0;

    flashDeal = json['flash_deal'] != null
        ? FlashDeal.fromJson(json['flash_deal'])
        : null;

    if (json['products'] != null) {
      products = [];
      json['products'].forEach((v) {
        products!.add(Product.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total_size'] = totalSize;
    data['limit'] = totalSize;
    data['offset'] = offset;
    if (products != null) {
      data['products'] = products!.map((v) => v.toJson()).toList();
    }
    data['highest_price'] = maxPrice;
    data['lowest_price'] = minPrice;

    return data;
  }
}

class Product {
  int? _id;
  String? _name;
  String? _description;
  List<String>? _image;
  double? _price;
  List<Variations>? _variations;
  double? _tax;
  int? _status;
  String? _createdAt;
  String? _updatedAt;
  List<String>? _attributes;
  List<CategoryIds>? _categoryIds;
  List<ChoiceOptions>? _choiceOptions;
  double? _discount;
  double? _weight;
  String? _discountType;
  String? _taxType;
  String? _unit;
  double? _capacity;
  int? _totalStock;
  List<Rating>? _rating;
  List<ActiveReview>? _activeReviews;
  int? _maximumOrderQuantity;
  CategoryDiscount? _categoryDiscount;

  // أضف هذين الحقلين
  int? _brandId;
  int? _sellerId;
  int? _warrantyYears;
  Brand? _brand;
  Seller? _seller;
  List<String>? _colors;
  List<ColorImageModel>? _colorImages;
  String? _matchedColorCode;
  String? _matchedColorName;
  String? _matchedImage;

  Product({
    int? id,
    String? name,
    String? description,
    List<String>? image,
    double? price,
    List<Variations>? variations,
    double? tax,
    int? status,
    String? createdAt,
    String? updatedAt,
    List<String>? attributes,
    List<CategoryIds>? categoryIds,
    List<ChoiceOptions>? choiceOptions,
    double? discount,
    double? weight,
    String? discountType,
    String? taxType,
    String? unit,
    double? capacity,
    int? totalStock,
    List<void>? rating,
    int? maximumOrderQuantity,
    CategoryDiscount? categoryDiscount,
    int? brandId,
    int? sellerId,
    int? warrantyYears,
    List<String>? colors,
    List<ColorImageModel>? colorImages,
    String? matchedColorCode,
    String? matchedColorName,
    String? matchedImage,
  }) {
    _id = id;
    _name = name;
    _description = description;
    _image = image;
    _price = price;
    _variations = variations;
    _tax = tax;
    _status = status;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _attributes = attributes;
    _categoryIds = categoryIds;
    _choiceOptions = choiceOptions;
    _discount = discount;
    _weight = weight;
    _discountType = discountType;
    _taxType = taxType;
    _unit = unit;
    _capacity = capacity;
    _totalStock = totalStock;
    _rating = rating as List<Rating>?;
    _maximumOrderQuantity = maximumOrderQuantity;
    _categoryDiscount = categoryDiscount;
    _brandId = brandId;
    _sellerId = sellerId;
    _warrantyYears = warrantyYears;
    _colors = colors;
    _colorImages = colorImages;
    _matchedColorCode = normalizeHexColor(matchedColorCode);
    _matchedColorName = matchedColorName;
    _matchedImage = matchedImage;
  }

  int? get id => _id;
  String? get name => _name;
  String? get description => _description;
  List<String>? get image => _image;
  double? get price => _price;
  List<Variations>? get variations => _variations;
  double? get tax => _tax;
  int? get status => _status;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  List<String>? get attributes => _attributes;
  List<CategoryIds>? get categoryIds => _categoryIds;
  List<ChoiceOptions>? get choiceOptions => _choiceOptions;
  double? get discount => _discount;
  double? get weight => _weight;
  String? get discountType => _discountType;
  String? get taxType => _taxType;
  String? get unit => _unit;
  double? get capacity => _capacity;
  int? get totalStock => _totalStock;
  List<Rating>? get rating => _rating;
  List<ActiveReview>? get activeReviews => _activeReviews;
  int? get maximumOrderQuantity => _maximumOrderQuantity;
  CategoryDiscount? get categoryDiscount => _categoryDiscount;

  // أضف هذين الـ getters
  Brand? get brand => _brand;
  Seller? get seller => _seller;
  List<String>? get colors => _colors;
  List<ColorImageModel>? get colorImages => _colorImages;
  String? get matchedColorCode => _matchedColorCode;
  String? get matchedColorName => _matchedColorName;
  String? get matchedImage => _matchedImage;

  static String? normalizeHexColor(String? code) {
    if (code == null) return null;
    final trimmed = code.trim().toUpperCase();
    if (trimmed.isEmpty || trimmed == 'NULL') return null;
    return trimmed.startsWith('#') ? trimmed : '#$trimmed';
  }

  static String normalizeVariantKey(String? value) {
    if (value == null) return '';
    return value.trim().replaceAll(RegExp(r'\s+'), '').toLowerCase();
  }

  static List<String> parseColorsList(dynamic rawColors) {
    dynamic data = rawColors;
    if (data is String && data.trim().isNotEmpty) {
      try {
        data = jsonDecode(data);
      } catch (_) {}
    }
    if (data is! List) return [];
    final Set<String> seen = {};
    final List<String> result = [];
    for (final item in data) {
      final norm = normalizeHexColor(item?.toString());
      if (norm != null && seen.add(norm)) {
        result.add(norm);
      }
    }
    return result;
  }

  static List<ColorImageModel> parseColorImagesList(dynamic rawColorImages) {
    dynamic data = rawColorImages;
    if (data is String && data.trim().isNotEmpty) {
      try {
        data = jsonDecode(data);
      } catch (_) {}
    }
    if (data is! List) return [];
    final List<ColorImageModel> list = [];
    for (final item in data) {
      if (item is Map) {
        try {
          list.add(ColorImageModel.fromJson(Map<String, dynamic>.from(item)));
        } catch (_) {}
      }
    }
    return list;
  }

  List<ColorImageModel> get resolvedColorVariants {
    final List<ColorImageModel> list = [];
    final Set<String> seen = {};

    for (final entry in (_colorImages ?? [])) {
      final code = normalizeHexColor(entry.code);
      if (code != null && seen.add(code)) {
        list.add(ColorImageModel(
          colorId: entry.colorId,
          code: code,
          name: entry.name ?? code,
          images: entry.images ?? [],
        ));
      }
    }

    for (final code in (_colors ?? [])) {
      final norm = normalizeHexColor(code);
      if (norm != null && seen.add(norm)) {
        list.add(ColorImageModel(
          colorId: null,
          code: norm,
          name: norm,
          images: [],
        ));
      }
    }

    return list;
  }

  List<String> imagesForColor(String? colorCode) {
    final norm = normalizeHexColor(colorCode);
    if (norm != null) {
      for (final cv in resolvedColorVariants) {
        if (cv.code == norm && (cv.images?.isNotEmpty ?? false)) {
          return List<String>.from(cv.images!);
        }
      }
    }
    return List<String>.from(_image ?? []);
  }

  List<String> get allGalleryImages {
    final Set<String> seen = {};
    final List<String> all = [];
    for (final cv in resolvedColorVariants) {
      for (final img in (cv.images ?? [])) {
        if (img.isNotEmpty && seen.add(img)) {
          all.add(img);
        }
      }
    }
    for (final img in (_image ?? [])) {
      if (img.isNotEmpty && seen.add(img)) {
        all.add(img);
      }
    }
    return all;
  }

  String getPrimaryImageForColor(String? colorCode) {
    final imgs = imagesForColor(colorCode);
    if (imgs.isNotEmpty) return imgs.first;
    if (_image != null && _image!.isNotEmpty) return _image!.first;
    return '';
  }

  bool variationMatchesColor(Variations v, String? colorCode, {String? colorName}) {
    final normCode = normalizeHexColor(colorCode);
    final vColor = normalizeHexColor(v.colorCode);
    if (normCode != null && vColor != null) {
      return vColor == normCode;
    }
    String? resolvedName = colorName;
    if (resolvedName == null && normCode != null) {
      for (final c in resolvedColorVariants) {
        if (c.code == normCode) {
          resolvedName = c.name;
          break;
        }
      }
    }
    if (resolvedName != null && resolvedName.isNotEmpty && resolvedName != normCode) {
      final nameKey = normalizeVariantKey(resolvedName);
      if (normalizeVariantKey(v.colorName) == nameKey) return true;
      final parts = (v.type ?? '').split('-').map(normalizeVariantKey).toList();
      if (parts.contains(nameKey)) return true;
    }
    return false;
  }

  bool isColorInStock(String? colorCode) {
    final vars = _variations ?? [];
    if (vars.isEmpty) {
      return (_totalStock ?? 0) > 0;
    }
    final normCode = normalizeHexColor(colorCode);
    if (normCode == null) {
      return vars.any((v) => (v.stock ?? 0) > 0);
    }
    final matching = vars.where((v) => variationMatchesColor(v, normCode)).toList();
    if (matching.isEmpty) {
      return (_totalStock ?? 0) > 0;
    }
    return matching.any((v) => (v.stock ?? 0) > 0);
  }

  bool get hasColorScopedVariations {
    final vars = _variations ?? [];
    for (final v in vars) {
      if (normalizeHexColor(v.colorCode) != null) {
        return true;
      }
    }
    return false;
  }

  bool _variationMatchesChoiceValue(
    Variations v,
    String choiceName,
    String optionValue,
  ) {
    final optKey = normalizeVariantKey(optionValue);
    final opts = v.options;
    if (opts != null && opts.containsKey(choiceName)) {
      return normalizeVariantKey(opts[choiceName]) == optKey;
    }
    final parts = (v.type ?? '').split('-').map(normalizeVariantKey).toList();
    return parts.contains(optKey);
  }

  List<Variations> _variationsForColor(String? colorCode) {
    final vars = _variations ?? [];
    final normColor = normalizeHexColor(colorCode);
    if (normColor == null) return vars;
    return vars.where((v) => variationMatchesColor(v, normColor)).toList();
  }

  bool hasAttributeOptionForColor(
    String choiceName,
    String optionValue, {
    String? colorCode,
    Map<String, String>? priorOptions,
  }) {
    final vars = _variations ?? [];
    if (vars.isEmpty) return true;

    final normColor = normalizeHexColor(colorCode);
    var colorVars = _variationsForColor(normColor);
    if (normColor != null && colorVars.isEmpty && !hasColorScopedVariations) {
      // Legacy product whose variations don't encode color metadata
      final bool anyColorNameMatch = resolvedColorVariants.any(
        (cv) => vars.any((v) => variationMatchesColor(v, cv.code, colorName: cv.name)),
      );
      if (!anyColorNameMatch) {
        colorVars = vars;
      }
    }

    if (colorVars.isEmpty) return false;

    Iterable<Variations> candidates = colorVars;
    if (priorOptions != null && priorOptions.isNotEmpty) {
      final filtered = colorVars.where(
        (v) => priorOptions.entries.every(
          (e) => _variationMatchesChoiceValue(v, e.key, e.value),
        ),
      );
      if (filtered.isNotEmpty) {
        candidates = filtered;
      }
    }

    return candidates.any(
      (v) => _variationMatchesChoiceValue(v, choiceName, optionValue),
    );
  }

  List<int> validOptionIndicesForChoice(
    int attrIdx, {
    String? colorCode,
    Map<String, String>? priorOptions,
  }) {
    if (_choiceOptions == null || attrIdx < 0 || attrIdx >= _choiceOptions!.length) {
      return const [];
    }
    final choice = _choiceOptions![attrIdx];
    final opts = choice.options ?? const [];
    final choiceName = choice.name ?? '';
    final List<int> indices = [];
    for (int idx = 0; idx < opts.length; idx++) {
      if (hasAttributeOptionForColor(
        choiceName,
        opts[idx].trim(),
        colorCode: colorCode,
        priorOptions: priorOptions,
      )) {
        indices.add(idx);
      }
    }
    return indices;
  }

  bool hasAttributeValueInStock(
    String choiceName,
    String optionValue, {
    String? colorCode,
    Map<String, String>? priorOptions,
  }) {
    final vars = _variations ?? [];
    if (vars.isEmpty) {
      return (_totalStock ?? 0) > 0;
    }
    final normColor = normalizeHexColor(colorCode);
    var candidates = vars.where((v) {
      if ((v.stock ?? 0) <= 0) return false;
      if (normColor != null && !variationMatchesColor(v, normColor)) return false;
      return _variationMatchesChoiceValue(v, choiceName, optionValue);
    }).toList();

    if (priorOptions != null && priorOptions.isNotEmpty) {
      final exact = candidates.where(
        (v) => priorOptions.entries.every(
          (e) => _variationMatchesChoiceValue(v, e.key, e.value),
        ),
      );
      if (exact.isNotEmpty) return true;
      // Only fall back when priorOptions match at least one variation of this color
      final anyPriorMatches = vars.any(
        (v) =>
            (normColor == null || variationMatchesColor(v, normColor)) &&
            priorOptions.entries.every(
              (e) => _variationMatchesChoiceValue(v, e.key, e.value),
            ),
      );
      if (anyPriorMatches) return false;
    }

    return candidates.isNotEmpty;
  }

  Variations? findMatchingVariation({
    String? colorCode,
    List<int>? variationIndexList,
    String? fallbackType,
  }) {
    final vars = _variations ?? [];
    if (vars.isEmpty) return null;

    final normColor = normalizeHexColor(colorCode);
    final Map<String, String> selectedOptions = {};
    final List<String> selectedSegments = [];

    if (_choiceOptions != null && variationIndexList != null) {
      for (int i = 0; i < _choiceOptions!.length; i++) {
        final opts = _choiceOptions![i].options ?? [];
        if (i < variationIndexList.length && opts.isNotEmpty) {
          final safeIdx = variationIndexList[i].clamp(0, opts.length - 1);
          final chosenVal = opts[safeIdx].trim();
          selectedSegments.add(chosenVal);
          if (_choiceOptions![i].name != null) {
            selectedOptions[_choiceOptions![i].name!] = chosenVal;
          }
        }
      }
    }

    for (final v in vars) {
      if (normColor != null && !variationMatchesColor(v, normColor)) {
        continue;
      }
      if (selectedOptions.isNotEmpty) {
        if (v.options != null && v.options!.isNotEmpty) {
          final bool allMatch = selectedOptions.entries.every(
            (e) => normalizeVariantKey(v.options![e.key]) == normalizeVariantKey(e.value),
          );
          if (allMatch) return v;
        }
        final vParts = (v.type ?? '').split('-').map(normalizeVariantKey).toList();
        final bool segMatch = selectedSegments.every(
          (seg) => vParts.contains(normalizeVariantKey(seg)),
        );
        if (segMatch) return v;
      } else if (normColor != null) {
        return v;
      }
    }

    if (fallbackType != null && fallbackType.isNotEmpty) {
      final key = normalizeVariantKey(fallbackType);
      final colorScoped = hasColorScopedVariations;
      for (final v in vars) {
        if (normColor != null && colorScoped && !variationMatchesColor(v, normColor)) {
          continue;
        }
        if (normalizeVariantKey(v.type) == key) return v;
      }
    }

    return null;
  }

  // 🔴 هذ هما التعديل المهم 🔴
  int? get sellerId => _sellerId;
  int? get brandId => _brandId;
  int? get warrantyYears => _warrantyYears;
  String? get addedBy => _seller != null ? 'seller' : 'admin';

  Product.fromJson(Map<String, dynamic> json) {
    try {
      _id = json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '');
      _name = json['name']?.toString();
      _description = json['description']?.toString();
      if (json['image'] is List) {
        _image = (json['image'] as List).map((e) => e.toString()).toList();
      } else if (json['image'] is String) {
        String imgStr = json['image'].toString().trim();
        if (imgStr.startsWith('[') && imgStr.endsWith(']')) {
          try {
            dynamic decoded = jsonDecode(imgStr);
            if (decoded is List) {
              _image = decoded.map((e) => e.toString()).toList();
            } else {
              _image = [imgStr];
            }
          } catch (_) {
            _image = [imgStr];
          }
        } else if (imgStr.isNotEmpty && imgStr != 'null') {
          _image = [imgStr];
        } else {
          _image = [];
        }
      } else {
        _image = [];
      }
      _price = double.tryParse(json['price']?.toString() ?? '0') ?? 0.0;

      // Variations
      _variations = [];
      dynamic variationData = json['variations'];
      if (variationData is String && variationData.trim().isNotEmpty) {
        try {
          variationData = jsonDecode(variationData);
        } catch (_) {}
      }
      if (variationData is List) {
        for (var v in variationData) {
          if (v != null) {
            try {
              _variations!.add(Variations.fromJson(v is Map<String, dynamic> ? v : Map<String, dynamic>.from(v)));
            } catch (_) {}
          }
        }
      }

      _tax = double.tryParse(json['tax']?.toString() ?? '0') ?? 0.0;
      _status = json['status'] is int ? json['status'] : int.tryParse(json['status']?.toString() ?? '1');
      _createdAt = json['created_at']?.toString();
      _updatedAt = json['updated_at']?.toString();

      // Attributes
      _attributes = [];
      dynamic attrData = json['attributes'];
      if (attrData is String && attrData.trim().isNotEmpty) {
        try {
          attrData = jsonDecode(attrData);
        } catch (_) {}
      }
      if (attrData is List) {
        _attributes = attrData.map((e) => e.toString()).toList();
      }

      // Category IDs
      _categoryIds = [];
      dynamic catData = json['category_ids'];
      if (catData is String && catData.trim().isNotEmpty) {
        try {
          catData = jsonDecode(catData);
        } catch (_) {}
      }
      if (catData is List) {
        for (var v in catData) {
          if (v != null) {
            try {
              _categoryIds!.add(CategoryIds.fromJson(v is Map<String, dynamic> ? v : Map<String, dynamic>.from(v)));
            } catch (_) {}
          }
        }
      }

      // Choice Options
      _choiceOptions = [];
      dynamic choiceData = json['choice_options'];
      if (choiceData is String && choiceData.trim().isNotEmpty) {
        try {
          choiceData = jsonDecode(choiceData);
        } catch (_) {}
      }
      if (choiceData is List) {
        for (var v in choiceData) {
          if (v != null) {
            try {
              _choiceOptions!.add(ChoiceOptions.fromJson(v is Map<String, dynamic> ? v : Map<String, dynamic>.from(v)));
            } catch (_) {}
          }
        }
      }

      _discount = double.tryParse(json['discount']?.toString() ?? '0') ?? 0.0;
      _weight = double.tryParse(json['weight']?.toString() ?? '0') ?? 0.0;
      _discountType = json['discount_type']?.toString();
      _taxType = json['tax_type']?.toString();
      _unit = json['unit']?.toString();
      _capacity = double.tryParse(json['capacity']?.toString() ?? '0') ?? 0.0;
      _totalStock = json['total_stock'] is int
          ? json['total_stock']
          : int.tryParse((json['total_stock'] ?? json['stock'] ?? '0').toString()) ?? 0;

      // Rating
      _rating = [];
      dynamic ratingData = json['rating'];
      if (ratingData is String && ratingData.trim().isNotEmpty) {
        try {
          ratingData = jsonDecode(ratingData);
        } catch (_) {}
      }
      if (ratingData is List) {
        for (var v in ratingData) {
          if (v != null) {
            try {
              _rating!.add(Rating.fromJson(v is Map<String, dynamic> ? v : Map<String, dynamic>.from(v)));
            } catch (_) {}
          }
        }
      }

      // Active Reviews
      _activeReviews = [];
      dynamic reviewData = json['active_reviews'];
      if (reviewData is String && reviewData.trim().isNotEmpty) {
        try {
          reviewData = jsonDecode(reviewData);
        } catch (_) {}
      }
      if (reviewData is List) {
        for (var v in reviewData) {
          if (v != null) {
            try {
              _activeReviews!.add(ActiveReview.fromJson(v is Map<String, dynamic> ? v : Map<String, dynamic>.from(v)));
            } catch (_) {}
          }
        }
      }

      _maximumOrderQuantity =
          int.tryParse(json['maximum_order_quantity']?.toString() ?? '1') ?? 1;

      // Category Discount
      dynamic catDiscountData = json['category_discount'];
      if (catDiscountData is String && catDiscountData.trim().isNotEmpty) {
        try {
          catDiscountData = jsonDecode(catDiscountData);
        } catch (_) {}
      }
      if (catDiscountData is Map) {
        try {
          _categoryDiscount = CategoryDiscount.fromJson(Map<String, dynamic>.from(catDiscountData));
        } catch (_) {
          _categoryDiscount = null;
        }
      } else {
        _categoryDiscount = null;
      }

      // Brand & Seller IDs
      _brandId = json['brand_id'] is int
          ? json['brand_id']
          : int.tryParse(json['brand_id']?.toString() ?? '');

      _sellerId = json['seller_id'] is int
          ? json['seller_id']
          : int.tryParse(json['seller_id']?.toString() ?? '');

      _warrantyYears = json['warranty_years'] is int
          ? json['warranty_years']
          : int.tryParse(json['warranty_years']?.toString() ?? '');

      // Brand
      dynamic brandData = json['brand'];
      if (brandData is String && brandData.trim().isNotEmpty) {
        try {
          brandData = jsonDecode(brandData);
        } catch (_) {}
      }
      if (brandData is Map) {
        try {
          _brand = Brand.fromJson(Map<String, dynamic>.from(brandData));
        } catch (_) {
          _brand = null;
        }
      } else {
        _brand = null;
      }

      // Seller
      dynamic sellerData = json['seller'];
      if (sellerData is String && sellerData.trim().isNotEmpty) {
        try {
          sellerData = jsonDecode(sellerData);
        } catch (_) {}
      }
      if (sellerData is Map) {
        try {
          _seller = Seller.fromJson(Map<String, dynamic>.from(sellerData));
        } catch (_) {
          _seller = null;
        }
      } else {
        _seller = null;
      }

      _colors = Product.parseColorsList(json['colors']);
      _colorImages = Product.parseColorImagesList(json['color_images']);
      _matchedColorCode = Product.normalizeHexColor(
        json['matched_color_code']?.toString(),
      );
      _matchedColorName = json['matched_color_name']?.toString();
      _matchedImage = json['matched_image']?.toString();
    } catch (e) {
      debugPrint('❌ Error parsing product: $e');
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = _id;
    data['name'] = _name;
    data['description'] = _description;
    data['image'] = _image;
    data['price'] = _price;

    if (_variations != null) {
      data['variations'] = _variations!.map((v) => v.toJson()).toList();
    }

    data['tax'] = _tax;
    data['status'] = _status;
    data['created_at'] = _createdAt;
    data['updated_at'] = _updatedAt;
    data['attributes'] = _attributes;

    if (_categoryIds != null) {
      data['category_ids'] = _categoryIds!.map((v) => v.toJson()).toList();
    }

    if (_choiceOptions != null) {
      data['choice_options'] = _choiceOptions!.map((v) => v.toJson()).toList();
    }

    data['discount'] = _discount;
    data['weight'] = _weight;
    data['discount_type'] = _discountType;
    data['tax_type'] = _taxType;
    data['unit'] = _unit;
    data['capacity'] = _capacity;
    data['total_stock'] = _totalStock;

    if (_rating != null) {
      data['rating'] = _rating!.map((v) => v.toJson()).toList();
    }

    data['maximum_order_quantity'] = _maximumOrderQuantity;

    if (_categoryDiscount != null) {
      data['category_discount'] = _categoryDiscount!.toJson();
    }

    data['brand_id'] = _brandId;
    data['seller_id'] = _sellerId;
    data['warranty_years'] = _warrantyYears;
    if (_brand != null) {
      data['brand'] = _brand!.toJson();
    }
    if (_seller != null) {
      data['seller'] = _seller!.toJson();
    }
    if (_colors != null) {
      data['colors'] = _colors;
    }
    if (_colorImages != null) {
      data['color_images'] = _colorImages!.map((e) => e.toJson()).toList();
    }
    if (_matchedColorCode != null) {
      data['matched_color_code'] = _matchedColorCode;
    }
    if (_matchedColorName != null) {
      data['matched_color_name'] = _matchedColorName;
    }
    if (_matchedImage != null) {
      data['matched_image'] = _matchedImage;
    }

    return data;
  }
}

class ColorImageModel {
  int? _colorId;
  String? _code;
  String? _name;
  List<String>? _images;

  ColorImageModel({
    int? colorId,
    String? code,
    String? name,
    List<String>? images,
  }) {
    _colorId = colorId;
    _code = code;
    _name = name;
    _images = images;
  }

  int? get colorId => _colorId;
  String? get code => _code;
  String? get name => _name;
  List<String>? get images => _images;

  ColorImageModel.fromJson(Map<String, dynamic> json) {
    _colorId = json['color_id'] is int
        ? json['color_id']
        : int.tryParse(json['color_id']?.toString() ?? '');
    _code = Product.normalizeHexColor(
      (json['code'] ?? json['color_code'])?.toString(),
    );
    _name = json['name']?.toString();
    final dynamic rawImgs = json['images'];
    if (rawImgs is List) {
      _images = rawImgs
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty && e != 'null')
          .toList();
    } else if (rawImgs is String && rawImgs.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawImgs);
        if (decoded is List) {
          _images = decoded
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty && e != 'null')
              .toList();
        } else {
          _images = [rawImgs.trim()];
        }
      } catch (_) {
        _images = [rawImgs.trim()];
      }
    } else {
      _images = [];
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'color_id': _colorId,
      'code': _code,
      'name': _name,
      'images': _images ?? [],
    };
  }
}

class Variations {
  String? _type;
  double? _price;
  int? _stock;
  int? _colorId;
  String? _colorCode;
  String? _colorName;
  Map<String, String>? _options;
  String? _image;
  String? _sku;

  Variations({
    String? type,
    double? price,
    int? stock,
    int? colorId,
    String? colorCode,
    String? colorName,
    Map<String, String>? options,
    String? image,
    String? sku,
  }) {
    _type = type;
    _price = price;
    _stock = stock;
    _colorId = colorId;
    _colorCode = colorCode;
    _colorName = colorName;
    _options = options;
    _image = image;
    _sku = sku;
  }

  String? get type => _type;
  double? get price => _price;
  int? get stock => _stock;
  int? get colorId => _colorId;
  String? get colorCode => _colorCode;
  String? get colorName => _colorName;
  Map<String, String>? get options => _options;
  String? get image => _image;
  String? get sku => _sku;

  Variations.fromJson(Map<String, dynamic> json) {
    _type = json['type']?.toString();
    _price = double.tryParse(json['price']?.toString() ?? '0') ?? 0.0;
    _stock = json['stock'] is int
        ? json['stock']
        : int.tryParse(json['stock']?.toString() ?? '0') ?? 0;
    _colorId = json['color_id'] is int
        ? json['color_id']
        : int.tryParse(json['color_id']?.toString() ?? '');
    _colorCode = Product.normalizeHexColor(json['color_code']?.toString());
    _colorName = json['color_name']?.toString();
    if (json['options'] is Map) {
      _options = {};
      (json['options'] as Map).forEach((k, v) {
        if (k != null && v != null) {
          _options![k.toString()] = v.toString();
        }
      });
    }
    _image = json['image']?.toString();
    _sku = json['sku']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['type'] = _type;
    data['price'] = _price;
    data['stock'] = _stock;
    if (_colorId != null) data['color_id'] = _colorId;
    if (_colorCode != null) data['color_code'] = _colorCode;
    if (_colorName != null) data['color_name'] = _colorName;
    if (_options != null) data['options'] = _options;
    if (_image != null) data['image'] = _image;
    if (_sku != null) data['sku'] = _sku;
    return data;
  }
}

class CategoryIds {
  String? _id;

  CategoryIds({String? id}) {
    _id = id;
  }

  String? get id => _id;

  CategoryIds.fromJson(Map<String, dynamic> json) {
    _id = json['id'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = _id;
    return data;
  }
}

class ChoiceOptions {
  String? _name;
  String? _title;
  List<String>? _options;

  ChoiceOptions({String? name, String? title, List<String>? options}) {
    _name = name;
    _title = title;
    _options = options;
  }

  String? get name => _name;
  String? get title => _title;
  List<String>? get options => _options;

  ChoiceOptions.fromJson(Map<String, dynamic> json) {
    _name = json['name']?.toString();
    _title = json['title']?.toString();
    final rawOptions = json['options'];
    if (rawOptions is List) {
      _options = rawOptions
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    } else if (rawOptions is String && rawOptions.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawOptions);
        if (decoded is List) {
          _options = decoded
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList();
        } else {
          _options = [rawOptions.trim()];
        }
      } catch (_) {
        _options = rawOptions
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } else {
      _options = [];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = _name;
    data['title'] = _title;
    data['options'] = _options;
    return data;
  }
}

class Rating {
  double? _average;

  Rating({double? average}) {
    _average = average;
  }

  double? get average => _average;

  Rating.fromJson(Map<String, dynamic> json) {
    _average = double.tryParse(json['average'].toString());
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['average'] = _average;
    return data;
  }
}

class ActiveReview {
  ActiveReview({
    this.id,
    this.productId,
    this.userId,
    this.comment,
    this.attachment,
    this.rating,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.orderId,
    this.customer,
  });

  int? id;
  int? productId;
  int? userId;
  String? comment;
  String? attachment;
  int? rating;
  int? isActive;
  String? createdAt;
  String? updatedAt;
  int? orderId;
  Customer? customer;

  factory ActiveReview.fromRawJson(String str) =>
      ActiveReview.fromJson(json.decode(str));

  factory ActiveReview.fromJson(Map<String, dynamic> json) => ActiveReview(
    id: json["id"],
    productId: json["product_id"],
    userId: json["user_id"],
    comment: json["comment"],
    attachment: json["attachment"],
    rating: json["rating"],
    isActive: json["is_active"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    orderId: json["order_id"],
    customer: json['customer'] != null
        ? Customer.fromJson(json['customer'])
        : null,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "product_id": productId,
    "user_id": userId,
    "comment": comment,
    "attachment": attachment,
    "rating": rating,
    "is_active": isActive,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "order_id": orderId,
    "customer": customer,
  };
}

class Customer {
  String? fName;
  String? lName;
  String? email;
  String? image;

  Customer({this.fName, this.lName, this.email, this.image});

  Customer.fromJson(Map<String, dynamic> json) {
    fName = json['f_name'];
    lName = json['l_name'];
    email = json['email'];
    image = json['image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};

    data['f_name'] = fName;
    data['l_name'] = lName;
    data['email'] = email;
    data['image'] = image;
    return data;
  }
}

class CategoryDiscount {
  String? id;
  String? categoryId;
  String? discountType;
  double? discountAmount;
  double? maximumAmount;

  CategoryDiscount({
    this.id,
    this.categoryId,
    this.discountType,
    this.discountAmount,
    this.maximumAmount,
  });

  CategoryDiscount.fromJson(Map<String, dynamic> json) {
    id = json['id'].toString();
    categoryId = json['category_id'].toString();
    discountType = json['discount_type'].toString();
    discountAmount = double.tryParse('${json['discount_amount']}');
    maximumAmount = double.tryParse('${json['maximum_amount']}');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['category_id'] = categoryId;
    data['discount_type'] = discountType;
    data['discount_amount'] = discountAmount;
    data['maximum_amount'] = maximumAmount;
    return data;
  }
}

class FlashDeal {
  int? _id;
  String? _title;
  String? _startDate;
  String? _endDate;
  int? _status;
  int? _featured;
  String? _backgroundColor;
  String? _textColor;
  String? _banner;
  String? _slug;
  String? _createdAt;
  String? _updatedAt;
  int? _productId;
  String? _dealType;

  FlashDeal({
    int? id,
    String? title,
    String? startDate,
    String? endDate,
    int? status,
    int? featured,
    String? backgroundColor,
    String? textColor,
    String? banner,
    String? slug,
    String? createdAt,
    String? updatedAt,
    int? productId,
    String? dealType,
  }) {
    _id = id;
    _title = title;
    _startDate = startDate;
    _endDate = endDate;
    _status = status;
    _featured = featured;
    _backgroundColor = backgroundColor;
    _textColor = textColor;
    _banner = banner;
    _slug = slug;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _productId = productId;
    _dealType = dealType;
  }

  int? get id => _id;
  String? get title => _title;
  String? get startDate => _startDate;
  String? get endDate => _endDate;
  int? get status => _status;
  int? get featured => _featured;
  String? get backgroundColor => _backgroundColor;
  String? get textColor => _textColor;
  String? get banner => _banner;
  String? get slug => _slug;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  int? get productId => _productId;
  String? get dealType => _dealType;

  FlashDeal.fromJson(Map<String, dynamic> json) {
    _id = json['id'];
    _title = json['title'];
    _startDate = json['start_date'];
    _endDate = json['end_date'];
    _status = json['status'];
    _featured = json['featured'];
    _backgroundColor = json['background_color'];
    _textColor = json['text_color'];
    _banner = json['image'];
    _slug = json['slug'];
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
    _productId = json['product_id'];
    _dealType = json['deal_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = _id;
    data['title'] = _title;
    data['start_date'] = _startDate;
    data['end_date'] = _endDate;
    data['status'] = _status;
    data['featured'] = _featured;
    data['background_color'] = _backgroundColor;
    data['text_color'] = _textColor;
    data['image'] = _banner;
    data['slug'] = _slug;
    data['created_at'] = _createdAt;
    data['updated_at'] = _updatedAt;
    data['product_id'] = _productId;
    data['deal_type'] = _dealType;
    return data;
  }
}

class Brand {
  int? id;
  String? name;
  String? image;

  Brand({this.id, this.name, this.image});

  Brand.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '');
    name = json['name']?.toString();
    image = json['image']?.toString() ?? json['image_full_path']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['image'] = image;
    return data;
  }
}

class Seller {
  int? id;
  String? name;
  String? image;
  String? logo;

  Seller({this.id, this.name, this.image, this.logo});

  Seller.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '');
    name = json['name']?.toString();
    image = json['image']?.toString() ??
        json['image_full_path']?.toString() ??
        json['logo']?.toString() ??
        json['logo_full_path']?.toString();
    logo = json['logo']?.toString() ??
        json['logo_full_path']?.toString() ??
        image;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (name != null) {
      data['name'] = name;
    }
    if (image != null) {
      data['image'] = image;
    }
    if (logo != null) {
      data['logo'] = logo;
    }
    return data;
  }
}
