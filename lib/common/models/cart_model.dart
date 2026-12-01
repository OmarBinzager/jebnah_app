import '../../../../common/models/product_model.dart';

class CartModel {
  int? _id;
  String? _image;
  String? _name;
  double? _price;
  double? _discountedPrice;
  int? _quantity;
  Variations? _variation;
  double? _discount;
  double? _tax;
  double? _capacity;
  String? _unit;
  int? _stock;
  Product? _product;
  String? _colorCode;
  String? _colorName;


  CartModel(this._id, this._image, this._name, this._price, this._discountedPrice, this._quantity, this._variation, this._discount,
       this._tax, this._capacity, this._unit, this._stock, this._product, {String? colorCode, String? colorName}) {
    _colorCode = colorCode ?? _variation?.colorCode;
    _colorName = colorName ?? _variation?.colorName;
  }

  CartModel copyWith({int? quantity, String? colorCode, String? colorName, String? image}) {
    return CartModel(
      _id,
      image ?? _image,
      _name,
      _price,
      _discountedPrice,
      quantity ?? _quantity,
      _variation != null ? Variations.fromJson(_variation!.toJson()) : null,
      _discount,
      _tax,
      _capacity,
      _unit,
      _stock,
      _product != null ? Product.fromJson(_product!.toJson()) : null,
      colorCode: colorCode ?? _colorCode,
      colorName: colorName ?? _colorName,
    );
  }



  Variations? get variation => _variation;
  // ignore: unnecessary_getters_setters
  int? get quantity => _quantity;
  // ignore: unnecessary_getters_setters
  set quantity(int? value) {
    _quantity = value;
  }
  double? get price => _price;
  double? get capacity => _capacity;
  String? get unit => _unit;
  double? get discountedPrice => _discountedPrice;
  String? get name => _name;
  String? get image => _image;
  int? get id => _id;
  double? get discount => _discount;
  double? get tax => _tax;
  int? get stock => _stock;
  Product? get product =>_product;
  String? get colorCode => _colorCode ?? _variation?.colorCode;
  String? get colorName => _colorName ?? _variation?.colorName;


  CartModel.fromJson(Map<String, dynamic> json) {
    _id = json['id'] is int ? json['id'] : int.tryParse('${json['id']}');
    _name = json['name']?.toString();
    _image = json['image']?.toString();
    _price = json['price'] is double
        ? json['price']
        : double.tryParse('${json['price']}');
    _discountedPrice = json['discounted_price'] is double
        ? json['discounted_price']
        : double.tryParse('${json['discounted_price']}');
    _quantity = json['quantity'] is int
        ? json['quantity']
        : int.tryParse('${json['quantity']}');
    _variation = json['variations'] != null ? Variations.fromJson(Map<String, dynamic>.from(json['variations'])) : null;
    _discount = json['discount'] is double
        ? json['discount']
        : double.tryParse('${json['discount']}');
    _tax = json['tax'] is double
        ? json['tax']
        : double.tryParse('${json['tax']}');
    _capacity = json['capacity'] is double
        ? json['capacity']
        : double.tryParse('${json['capacity']}');
    _unit = json['unit']?.toString();
    _stock = json['stock'] is int
        ? json['stock']
        : int.tryParse('${json['stock']}');
    _product = json['product'] != null ? Product.fromJson(Map<String, dynamic>.from(json['product'])) : null;
    _colorCode = Product.normalizeHexColor((json['color_code'] ?? _variation?.colorCode)?.toString());
    _colorName = (json['color_name'] ?? _variation?.colorName)?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = _id;
    data['name'] = _name;
    data['image'] = _image;
    data['price'] = _price;
    data['discounted_price'] = _discountedPrice;
    data['quantity'] = _quantity;
    if (_variation != null) {
      data['variations'] = _variation!.toJson();
    }
    data['discount'] = _discount;
    data['tax'] = _tax;
    data['capacity'] = _capacity;
    data['unit'] = _unit;
    data['stock'] = _stock;
    if (_product != null) {
      data['product'] = _product!.toJson();
    }
    if (_colorCode != null) {
      data['color_code'] = _colorCode;
    }
    if (_colorName != null) {
      data['color_name'] = _colorName;
    }
    return data;
  }
}
