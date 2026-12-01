import '../common/models/cart_model.dart';
import '../common/models/place_order_model.dart';
import '../common/models/product_model.dart';
import '../helper/price_converter_helper.dart';

class CartHelper {
  static CartModel? getCartModel(
    Product product, {
    List<int>? variationIndexList,
    String? selectedColorCode,
    int? quantity,
  }) {
    CartModel? cartModel;
    Variations? variation;

    final List<ColorImageModel> colorVariants = product.resolvedColorVariants;
    String? resolvedColorCode = Product.normalizeHexColor(selectedColorCode);
    if (resolvedColorCode == null && colorVariants.isNotEmpty) {
      resolvedColorCode = colorVariants.first.code;
    }
    String? resolvedColorName;
    for (final cv in colorVariants) {
      if (cv.code == resolvedColorCode) {
        resolvedColorName = cv.name;
        break;
      }
    }

    final bool hasVariations = product.variations?.isNotEmpty ?? false;
    int? stock = hasVariations ? 0 : (product.totalStock ?? 0);
    double? price = product.price;
    double? priceWithDiscount;

    final List<String> variationList = [];
    for (int index = 0; index < (product.choiceOptions?.length ?? 0); index++) {
      final options = product.choiceOptions?[index].options;
      if (options != null && options.isNotEmpty) {
        if (variationIndexList != null &&
            variationIndexList.length > index &&
            variationIndexList[index] >= 0 &&
            variationIndexList[index] < options.length) {
          variationList.add(
            options[variationIndexList[index]].replaceAll(' ', ''),
          );
        } else {
          variationList.add(
            options[0].replaceAll(' ', ''),
          );
        }
      }
    }

    final String variationType = variationList.join('-');

    if (hasVariations) {
      variation = product.findMatchingVariation(
        colorCode: resolvedColorCode,
        variationIndexList: variationIndexList,
        fallbackType: variationType,
      );

      if (variation != null) {
        price = (variation.price != null && variation.price! > 0)
            ? variation.price
            : product.price;
        stock = variation.stock ?? 0;
        resolvedColorCode ??= variation.colorCode;
        resolvedColorName ??= variation.colorName;
      }
    }

    if (price == null || price <= 0) {
      price = product.price ?? 0.0;
    }

    String cartImage = '';
    if (variation?.image != null && variation!.image!.trim().isNotEmpty) {
      cartImage = variation.image!.trim();
    } else {
      cartImage = product.getPrimaryImageForColor(resolvedColorCode);
    }

    priceWithDiscount = PriceConverterHelper.convertProductDiscount(
      price: price,
      discount: product.discount,
      discountType: product.discountType,
      categoryDiscount: product.categoryDiscount,
    ).discount;

    final double safeDiscounted = priceWithDiscount ?? price;
    final double taxAmount = safeDiscounted -
        (PriceConverterHelper.convertWithDiscount(
              safeDiscounted,
              product.tax,
              product.taxType,
            ) ??
            safeDiscounted);

    cartModel = CartModel(
      product.id,
      cartImage,
      product.name,
      price,
      safeDiscounted,
      quantity,
      variation,
      (price - safeDiscounted),
      taxAmount,
      product.capacity,
      product.unit,
      stock,
      product,
      colorCode: resolvedColorCode,
      colorName: resolvedColorName,
    );

    return cartModel;
  }

  static Cart toPlaceOrderCart(CartModel item) {
    final String variantStr = item.variation?.type?.trim() ?? '';
    final bool hasVariant = variantStr.isNotEmpty;
    final bool hasColor = (item.colorCode?.trim().isNotEmpty ?? false);
    return Cart(
      productId: item.id,
      price: item.price,
      discountAmount: item.discountedPrice,
      quantity: item.quantity,
      taxAmount: item.tax,
      variant: variantStr,
      variation: (hasVariant || hasColor)
          ? [
              Variation(
                type: hasVariant ? variantStr : null,
                colorCode: item.colorCode,
                colorName: item.colorName,
              ),
            ]
          : [],
    );
  }

  static double weightCalculation(List<CartModel> cartList) {
    double sum = 0.0;
    for (CartModel item in cartList) {
      sum +=
          (item.product?.weight?.toDouble() ?? 0.0) *
          (item.quantity?.toInt() ?? 1.0);
    }
    return sum;
  }
}
