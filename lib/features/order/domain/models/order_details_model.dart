import 'dart:convert';
import '../../../../common/models/product_model.dart';

class OrderDetailsModel {
  int? id;
  int? productId;
  int? orderId;
  double? price;
  ProductDetails? productDetails;
  double? discountOnProduct;
  String? discountType;
  int? quantity;
  double? taxAmount;
  String? createdAt;
  String? updatedAt;
  String? variant;
  String? colorCode;
  String? variantImage;
  int? timeSlotId;
  // String? variation;
  bool? isVatInclude;
  Map<String, dynamic>? formattedVariation;
  Seller? seller;

  Seller? get actualSeller => seller ?? productDetails?.seller;

  String? get resolvedImage {
    if (variantImage != null && variantImage!.trim().isNotEmpty && variantImage != 'null') {
      return variantImage!.trim();
    }
    if (productDetails != null) {
      final variants = productDetails!.colorImages ?? [];
      if (colorCode != null && colorCode!.isNotEmpty) {
        final codeNorm = Product.normalizeHexColor(colorCode);
        for (final c in variants) {
          if (Product.normalizeHexColor(c.code) == codeNorm &&
              (c.images?.isNotEmpty ?? false)) {
            return c.images!.first;
          }
        }
      }
      if (variant != null && variant!.isNotEmpty && variant != 'null') {
        final vNorm = Product.normalizeVariantKey(variant);
        for (final v in (productDetails!.variations ?? [])) {
          if (Product.normalizeVariantKey(v.type) == vNorm) {
            if (v.image != null && v.image!.trim().isNotEmpty) {
              return v.image!.trim();
            }
            if (v.colorCode != null && v.colorCode!.isNotEmpty) {
              final cNorm = Product.normalizeHexColor(v.colorCode);
              for (final c in variants) {
                if (Product.normalizeHexColor(c.code) == cNorm &&
                    (c.images?.isNotEmpty ?? false)) {
                  return c.images!.first;
                }
              }
            }
          }
        }
      }
      if (productDetails!.image?.isNotEmpty ?? false) {
        return productDetails!.image!.first?.toString();
      }
    }
    return null;
  }

  OrderDetailsModel(
      {this.id,
      this.productId,
      this.orderId,
      this.price,
      this.productDetails,
      this.discountOnProduct,
      this.discountType,
      this.quantity,
      this.taxAmount,
      this.createdAt,
      this.updatedAt,
      this.variant,
      this.colorCode,
      this.variantImage,
        this.timeSlotId,
        // this.variation,
        this.isVatInclude,
        this.formattedVariation,
        this.seller,
      });

  OrderDetailsModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] != null ? int.tryParse('${json['id']}') : null;
    productId = json['product_id'] != null ? int.tryParse('${json['product_id']}') : null;
    orderId = json['order_id'] != null ? int.tryParse('${json['order_id']}') : null;
    price = double.tryParse('${json['price']}') ?? 0.0;
    productDetails = json['product_details'] != null && json['product_details'] != "" ? ProductDetails.fromJson(json['product_details']) : null;
    // variation = json['variation'];
    discountOnProduct = double.tryParse('${json['discount_on_product']}') ?? 0.0;
    discountType = json['discount_type'];
    quantity = json['quantity'] != null ? int.tryParse('${json['quantity']}') : null;
    taxAmount = double.tryParse('${json['tax_amount']}') ?? 0.0;
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    isVatInclude = '${json['vat_status']}' == 'included';
    if(json['variant'] != null){
      variant = json['variant'];
    }
    if (json['color_code'] != null) {
      colorCode = Product.normalizeHexColor(json['color_code']?.toString());
    }
    if (json['variant_image'] != null) {
      variantImage = json['variant_image']?.toString();
    }
    timeSlotId = json['time_slot_id'] != null ? int.tryParse('${json['time_slot_id']}') : null;
    formattedVariation = json['formatted_variation'];
    if (json['seller'] != null && json['seller'] is Map<String, dynamic>) {
      seller = Seller.fromJson(json['seller']);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['product_id'] = productId;
    data['order_id'] = orderId;
    data['price'] = price;
    if (productDetails != null) {
      data['product_details'] = productDetails!.toJson();
    }
    data['discount_on_product'] = discountOnProduct;
    data['discount_type'] = discountType;
    data['quantity'] = quantity;
    data['tax_amount'] = taxAmount;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['variant'] = variant;
    data['color_code'] = colorCode;
    data['variant_image'] = variantImage;
    data['time_slot_id'] = timeSlotId;
    // data['variation'] = variation;
    data['formatted_variation'] = formattedVariation;
    if (seller != null) {
      data['seller'] = seller!.toJson();
    }

    return data;
  }
}

class ProductDetails {
  int? id;
  String? name;
  String? description;
  List<dynamic>? image;
  double? price;
  List<CategoryIds>? categoryIds;
  double? capacity;
  String? unit;
  double? tax;
  int? status;
  String? createdAt;
  String? updatedAt;
  double? discount;
  String? discountType;
  String? taxType;
  List<String>? colors;
  List<ColorImageModel>? colorImages;
  List<Variations>? variations;
  Seller? seller;

  ProductDetails(
      {this.id,
      this.name,
      this.description,
      this.image,
      this.price,
      this.categoryIds,
      this.capacity,
      this.unit,
      this.tax,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.discount,
      this.discountType,
      this.taxType,
      this.colors,
      this.colorImages,
      this.variations,
      this.seller});

  ProductDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'] != null ? int.tryParse('${json['id']}') : null;
    name = json['name'];
    description = json['description'];
    image = json['image'];
    price = double.tryParse('${json['price']}') ?? 0.0;
    if (json['category_ids'] != null) {
      categoryIds = [];
      json['category_ids'].forEach((v) {
        categoryIds!.add(CategoryIds.fromJson(v));
      });
    }
    capacity = double.tryParse('${json['capacity']}') ?? 0.0;
    unit = json['unit'];
    tax = double.tryParse('${json['tax']}') ?? 0.0;
    status = json['status'] != null ? int.tryParse('${json['status']}') : null;
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    discount = double.tryParse('${json['discount']}') ?? 0.0;
    discountType = json['discount_type'];
    taxType = json['tax_type'];
    colors = Product.parseColorsList(json['colors']);
    colorImages = Product.parseColorImagesList(json['color_images']);
    dynamic varData = json['variations'];
    if (varData is String && varData.trim().isNotEmpty) {
      try {
        varData = jsonDecode(varData);
      } catch (_) {}
    }
    if (varData is List) {
      variations = [];
      for (final v in varData) {
        if (v is Map) {
          try {
            variations!.add(Variations.fromJson(Map<String, dynamic>.from(v)));
          } catch (_) {}
        }
      }
    }
    if (json['seller'] != null && json['seller'] is Map<String, dynamic>) {
      seller = Seller.fromJson(json['seller']);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['description'] = description;
    data['image'] = image;
    data['price'] = price;
    if (categoryIds != null) {
      data['category_ids'] = categoryIds!.map((v) => v.toJson()).toList();
    }
    data['capacity'] = capacity;
    data['unit'] = unit;
    data['tax'] = tax;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['discount'] = discount;
    data['discount_type'] = discountType;
    data['tax_type'] = taxType;
    if (colors != null) {
      data['colors'] = colors;
    }
    if (colorImages != null) {
      data['color_images'] = colorImages!.map((e) => e.toJson()).toList();
    }
    if (variations != null) {
      data['variations'] = variations!.map((e) => e.toJson()).toList();
    }
    if (seller != null) {
      data['seller'] = seller!.toJson();
    }
    return data;
  }
}

class CategoryIds {
  String? id;

  CategoryIds({this.id});

  CategoryIds.fromJson(Map<String, dynamic> json) {
    id = json['id'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    return data;
  }
}
