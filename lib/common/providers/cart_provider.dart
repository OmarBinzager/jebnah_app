import 'package:flutter/material.dart';
import '../../../../common/models/cart_model.dart';
import '../../../../common/models/product_model.dart';
import '../../../../common/reposotories/cart_repo.dart';
import '../../../../localization/app_localization.dart';
import '../../../../helper/custom_snackbar_helper.dart';

class CartProvider extends ChangeNotifier {
  final CartRepo? cartRepo;
  CartProvider({required this.cartRepo});

  int _productSelect = 0;
  List<CartModel> _cartList = [];
  final List<CartModel> _pendingCartList = [];
  List<CartModel> get updatedCartList =>
      _pendingCartList.isEmpty ? _cartList : _pendingCartList;
  double _amount = 0.0;
  int? _cartIndex;
  int _quantity = 1;
  List<int>? _variationIndex;
  String? _selectedColorCode;
  String? _galleryColorCode;

  int get productSelect => _productSelect;
  List<CartModel> get cartList => _cartList;
  List<CartModel> get pendingCartList => _pendingCartList;
  double get amount => _amount;
  int? get cartIndex => _cartIndex;
  int get quantity => _quantity;
  List<int>? get variationIndex => _variationIndex;
  String? get selectedColorCode => _selectedColorCode;
  String? get galleryColorCode => _galleryColorCode;

  void getCartData({bool isUpdate = false}) {
    _cartList = [];
    _pendingCartList.clear();
    _amount = 0.0;
    _cartList.addAll(cartRepo!.getCartList());
    for (var cart in _cartList) {
      _amount = _amount + (cart.discountedPrice! * cart.quantity!);
    }
    if (isUpdate) {
      notifyListeners();
    }
  }

  void onSelectProductStatus(int select, bool isNotify) {
    _productSelect = select;
    if (isNotify) {
      notifyListeners();
    }
  }

  void addToCart(CartModel cartModel) {
    int? existIndex = isExistInCart(cartModel);
    if (existIndex != null) {
      _cartList[existIndex].quantity = (_cartList[existIndex].quantity ?? 0) + (cartModel.quantity ?? 1);
    } else {
      _cartList.add(cartModel);
    }
    cartRepo?.addToCartList(_cartList);
    _amount = _amount + (cartModel.discountedPrice! * (cartModel.quantity ?? 1));
    notifyListeners();
  }

  void setCartQuantity(
    bool isIncrement,
    int? index, {
    bool showMessage = false,
    BuildContext? context,
  }) {
    if (isIncrement) {
      _cartList[index!].quantity = _cartList[index].quantity! + 1;
      _amount = _amount + _cartList[index].discountedPrice!;
      if (showMessage) {
        showCustomSnackBarHelper(
          'quantity_increase_from_cart'.tr,
          isError: false,
        );
      }
    } else {
      _cartList[index!].quantity = _cartList[index].quantity! - 1;
      _amount = _amount - _cartList[index].discountedPrice!;
      if (showMessage) {
        showCustomSnackBarHelper('quantity_decreased_from_cart'.tr);
      }
    }
    cartRepo!.addToCartList(_cartList);

    notifyListeners();
  }

  void initialUpdateCartQuantity(
    bool isIncrement,
    int? index, {
    bool showMessage = false,
    BuildContext? context,
  }) {
    if (_pendingCartList.isEmpty) {
      _pendingCartList.addAll(
        _cartList.map((item) => item.copyWith()).toList(),
      );
    }

    if (isIncrement) {
      _pendingCartList[index!].quantity = _pendingCartList[index].quantity! + 1;
      _amount = _amount + _pendingCartList[index].discountedPrice!;
      if (showMessage) {
        showCustomSnackBarHelper(
          'quantity_increase_from_details'.tr,
          isError: false,
        );
      }
    } else {
      _pendingCartList[index!].quantity = _pendingCartList[index].quantity! - 1;
      _amount = _amount - _pendingCartList[index].discountedPrice!;
      if (showMessage) {
        showCustomSnackBarHelper(
          'quantity_decreased_from_details'.tr,
          isError: false,
        );
      }
    }

    notifyListeners();
  }

  void updateCart() {
    _cartList = _pendingCartList.map((item) => item.copyWith()).toList();
    _pendingCartList.clear();
    cartRepo!.addToCartList(_cartList);

    notifyListeners();
  }

  void removeItemFromCart(int index, BuildContext context) {
    _amount =
        _amount -
        (cartList[index].discountedPrice! * cartList[index].quantity!);
    showCustomSnackBarHelper('remove_from_cart'.tr);
    _cartList.removeAt(index);
    cartRepo!.addToCartList(_cartList);
    _quantity = 1;
    notifyListeners();
  }

  void clearCartList() {
    _cartList = [];
    _pendingCartList.clear();
    _amount = 0;
    _cartIndex = null;
    cartRepo?.addToCartList(_cartList);
    notifyListeners();
  }

  int? isExistInCart(CartModel? cartModel) {
    if (cartModel == null) return null;
    final String incomingVar = Product.normalizeVariantKey(cartModel.variation?.type);
    final String incomingColor = Product.normalizeHexColor(cartModel.colorCode) ?? '';

    for (int index = 0; index < _cartList.length; index++) {
      final existing = _cartList[index];
      if (existing.id != cartModel.id) continue;

      final String existingVar = Product.normalizeVariantKey(existing.variation?.type);
      final String existingColor = Product.normalizeHexColor(existing.colorCode) ?? '';

      if (existingVar != incomingVar) continue;
      if (existingColor != incomingColor) continue;
      return index;
    }
    return null;
  }

  void setExistData(int? cartIndex) {
    _cartIndex = cartIndex;
  }

  void _applyVariationIndicesFromVariation(Product product, Variations targetVar) {
    if (product.choiceOptions == null || _variationIndex == null) return;
    for (int i = 0; i < product.choiceOptions!.length && i < _variationIndex!.length; i++) {
      final choice = product.choiceOptions![i];
      final opts = choice.options ?? [];
      if (opts.isEmpty) continue;
      int pickedIdx = -1;
      final String? choiceName = choice.name;
      final String? targetVal =
          (choiceName != null && targetVar.options != null)
              ? targetVar.options![choiceName]
              : null;
      if (targetVal != null) {
        pickedIdx = opts.indexWhere(
          (o) => Product.normalizeVariantKey(o) == Product.normalizeVariantKey(targetVal),
        );
      }
      if (pickedIdx < 0) {
        final parts = (targetVar.type ?? '')
            .split('-')
            .map(Product.normalizeVariantKey)
            .toList();
        pickedIdx = opts.indexWhere(
          (o) => parts.contains(Product.normalizeVariantKey(o)),
        );
      }
      if (pickedIdx >= 0) {
        _variationIndex![i] = pickedIdx;
      }
    }
  }

  void initData(Product product, {String? initialColorCode}) {
    _variationIndex = [];
    _cartIndex = null;
    _quantity = 1;
    _productSelect = 0;
    _pendingCartList.clear();

    if (product.choiceOptions != null) {
      for (int i = 0; i < product.choiceOptions!.length; i++) {
        _variationIndex!.add(0);
      }
    }

    final colorVariants = product.resolvedColorVariants;
    String? chosenColor = Product.normalizeHexColor(initialColorCode);
    if (chosenColor != null && !colorVariants.any((c) => c.code == chosenColor)) {
      chosenColor = null;
    }

    final vars = product.variations ?? [];
    Variations? firstInStock;
    for (final v in vars) {
      if ((v.stock ?? 0) > 0) {
        firstInStock = v;
        break;
      }
    }

    if (chosenColor == null && colorVariants.isNotEmpty) {
      if (firstInStock != null) {
        for (final cv in colorVariants) {
          if (product.variationMatchesColor(firstInStock, cv.code, colorName: cv.name)) {
            chosenColor = cv.code;
            break;
          }
        }
      }
      if (chosenColor == null) {
        for (final cv in colorVariants) {
          if (product.isColorInStock(cv.code)) {
            chosenColor = cv.code;
            break;
          }
        }
      }
      chosenColor ??= colorVariants.first.code;
    }
    _selectedColorCode = chosenColor;
    // Show main gallery images by default unless an explicit initialColorCode was requested.
    _galleryColorCode = (initialColorCode != null && chosenColor != null)
        ? chosenColor
        : null;

    Variations? targetVar;
    if (vars.isNotEmpty) {
      if (chosenColor != null) {
        for (final v in vars) {
          if ((v.stock ?? 0) > 0 && product.variationMatchesColor(v, chosenColor)) {
            targetVar = v;
            break;
          }
        }
        if (targetVar == null) {
          for (final v in vars) {
            if (product.variationMatchesColor(v, chosenColor)) {
              targetVar = v;
              break;
            }
          }
        }
      }
      targetVar ??= firstInStock;
    }

    if (targetVar != null) {
      _applyVariationIndicesFromVariation(product, targetVar);
    }
  }

  void setSelectedColor(String? colorCode, {Product? product}) {
    _selectedColorCode = Product.normalizeHexColor(colorCode);
    _galleryColorCode = _selectedColorCode;
    _productSelect = 0;
    _quantity = 1;
    _cartIndex = null;
    _pendingCartList.clear();

    if (product != null &&
        (product.choiceOptions?.isNotEmpty ?? false) &&
        (_variationIndex != null && _variationIndex!.isNotEmpty)) {
      final currentMatch = product.findMatchingVariation(
        colorCode: _selectedColorCode,
        variationIndexList: _variationIndex,
      );
      if (currentMatch == null || (currentMatch.stock ?? 0) <= 0) {
        Variations? fallbackForColor;
        for (final v in (product.variations ?? [])) {
          if (product.variationMatchesColor(v, _selectedColorCode)) {
            fallbackForColor ??= v;
            if ((v.stock ?? 0) > 0) {
              fallbackForColor = v;
              break;
            }
          }
        }
        if (fallbackForColor != null &&
            (currentMatch == null || (fallbackForColor.stock ?? 0) > 0)) {
          _applyVariationIndicesFromVariation(product, fallbackForColor);
        }
      }
    }
    notifyListeners();
  }

  void setQuantity(bool isIncrement) {
    if (isIncrement) {
      _quantity = _quantity + 1;
    } else {
      _quantity = _quantity - 1;
    }
    notifyListeners();
  }

  void setCartVariationIndex(int index, int i, {Product? product}) {
    if (_variationIndex != null && index >= 0 && index < _variationIndex!.length) {
      _variationIndex![index] = i;

      if (product != null &&
          (product.variations?.isNotEmpty ?? false) &&
          product.choiceOptions != null &&
          index < product.choiceOptions!.length) {
        final currentMatch = product.findMatchingVariation(
          colorCode: _selectedColorCode,
          variationIndexList: _variationIndex,
        );
        if (currentMatch == null) {
          final targetChoice = product.choiceOptions![index];
          final targetOpts = targetChoice.options ?? const [];
          if (i >= 0 && i < targetOpts.length) {
            final chosenValue = targetOpts[i].trim();
            final targetKey = targetChoice.name ?? '';
            Variations? candidate;
            for (final v in product.variations!) {
              if (_selectedColorCode != null &&
                  !product.variationMatchesColor(v, _selectedColorCode)) {
                continue;
              }
              final bool matchesChosen = (v.options != null && v.options!.containsKey(targetKey))
                  ? Product.normalizeVariantKey(v.options![targetKey]) ==
                      Product.normalizeVariantKey(chosenValue)
                  : (v.type ?? '')
                      .split('-')
                      .map(Product.normalizeVariantKey)
                      .contains(Product.normalizeVariantKey(chosenValue));
              if (!matchesChosen) continue;
              candidate ??= v;
              if ((v.stock ?? 0) > 0) {
                candidate = v;
                break;
              }
            }
            if (candidate != null) {
              _applyVariationIndicesFromVariation(product, candidate);
            }
          }
        }
      }
    }
    _pendingCartList.clear();
    _quantity = 1;
    notifyListeners();
  }

  int getExistingCartQuantity(int? productId, {Variations? variation, String? colorCode}) {
    if (productId == null) return 0;
    final normColor = Product.normalizeHexColor(colorCode ?? variation?.colorCode) ?? '';
    final varKey = Product.normalizeVariantKey(variation?.type);
    int total = 0;
    for (final cart in _cartList) {
      if (cart.id != productId) continue;
      final cartVarKey = Product.normalizeVariantKey(cart.variation?.type);
      final cartColor = Product.normalizeHexColor(cart.colorCode) ?? '';
      if (cartVarKey == varKey && cartColor == normColor) {
        total += cart.quantity ?? 0;
      }
    }
    return total;
  }

  int getTotalCartQuantity() {
    int total = 0;
    for (CartModel cart in _cartList) {
      total += cart.quantity!;
    }
    return total;
  }

  int getCartQuantityByProductId(int productId) {
    int total = 0;
    for (CartModel cart in _cartList) {
      if (cart.id == productId) {
        total += cart.quantity!;
      }
    }
    return total;
  }
}
