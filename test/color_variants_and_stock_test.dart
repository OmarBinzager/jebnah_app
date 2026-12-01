import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:jebnah/common/models/cart_model.dart';
import 'package:jebnah/common/models/place_order_model.dart' as po;
import 'package:jebnah/common/models/product_model.dart';
import 'package:jebnah/common/providers/cart_provider.dart';
import 'package:jebnah/common/reposotories/cart_repo.dart';
import 'package:jebnah/features/order/domain/models/order_details_model.dart';
import 'package:jebnah/helper/cart_helper.dart';
import 'package:jebnah/helper/order_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Product buildColorVariantProduct({
    int redLargeStock = 5,
    int blueLargeStock = 0,
    int totalStock = 5,
  }) {
    return Product.fromJson({
      'id': 42,
      'name': 'Classic T-Shirt',
      'price': 100.0,
      'discount': 0.0,
      'discount_type': 'amount',
      'tax': 0.0,
      'tax_type': 'exclude',
      'capacity': 1.0,
      'unit': 'pc',
      'total_stock': totalStock,
      'maximum_order_quantity': 10,
      'image': ['main_fallback.jpg'],
      'colors': ['#FF0000', '#0000FF'],
      'color_images': [
        {
          'color_id': 1,
          'code': '#FF0000',
          'name': 'Red',
          'images': ['red_1.jpg', 'red_2.jpg'],
        },
        {
          'color_id': 2,
          'code': '#0000FF',
          'name': 'Blue',
          'images': ['blue_1.jpg'],
        },
      ],
      'choice_options': [
        {
          'name': 'choice_1',
          'title': 'Size',
          'options': ['L', 'XL'],
        },
      ],
      'variations': [
        {
          'type': 'Red-L',
          'price': 110.0,
          'stock': redLargeStock,
          'color_id': 1,
          'color_code': '#FF0000',
          'color_name': 'Red',
          'options': {'choice_1': 'L'},
          'image': 'red_1.jpg',
          'sku': 'TS-RED-L',
        },
        {
          'type': 'Blue-L',
          'price': 125.0,
          'stock': blueLargeStock,
          'color_id': 2,
          'color_code': '#0000FF',
          'color_name': 'Blue',
          'options': {'choice_1': 'L'},
          'image': 'blue_1.jpg',
          'sku': 'TS-BLU-L',
        },
      ],
    });
  }

  group('Product color variants & strict stock helpers', () {
    test('parses color_images, variations, and resolves per-color gallery images', () {
      final product = buildColorVariantProduct();

      expect(product.resolvedColorVariants.length, 2);
      expect(product.imagesForColor('#ff0000'), ['red_1.jpg', 'red_2.jpg']);
      expect(product.imagesForColor('#0000ff'), ['blue_1.jpg']);
      expect(product.getPrimaryImageForColor('#0000ff'), 'blue_1.jpg');
      expect(product.imagesForColor('#123456'), ['main_fallback.jpg']);
      expect(product.isColorInStock('#FF0000'), isTrue);
      expect(product.isColorInStock('#0000FF'), isFalse);
    });

    test('CartHelper enforces zero stock without falling back to totalStock', () {
      final product = buildColorVariantProduct(redLargeStock: 5, blueLargeStock: 0, totalStock: 5);

      final redCart = CartHelper.getCartModel(
        product,
        selectedColorCode: '#FF0000',
        variationIndexList: [0],
        quantity: 1,
      );
      expect(redCart, isNotNull);
      expect(redCart!.stock, 5);
      expect(redCart.price, 110.0);
      expect(redCart.image, 'red_1.jpg');
      expect(redCart.colorCode, '#FF0000');

      final blueCart = CartHelper.getCartModel(
        product,
        selectedColorCode: '#0000FF',
        variationIndexList: [0],
        quantity: 1,
      );
      expect(blueCart, isNotNull);
      expect(blueCart!.stock, 0);
      expect(blueCart.price, 125.0);
      expect(blueCart.image, 'blue_1.jpg');
      expect(blueCart.colorCode, '#0000FF');
    });

    test('CartProvider separates colors and does not match null variation with variant items', () async {
      final prefs = await SharedPreferences.getInstance();
      final cartProvider = CartProvider(cartRepo: CartRepo(sharedPreferences: prefs));
      final product = buildColorVariantProduct(redLargeStock: 4, blueLargeStock: 3, totalStock: 7);

      final redItem = CartHelper.getCartModel(
        product,
        selectedColorCode: '#FF0000',
        variationIndexList: [0],
        quantity: 1,
      )!;
      final blueItem = CartHelper.getCartModel(
        product,
        selectedColorCode: '#0000FF',
        variationIndexList: [0],
        quantity: 1,
      )!;
      final plainSameId = CartModel(
        product.id,
        'main_fallback.jpg',
        product.name,
        100.0,
        100.0,
        1,
        null,
        0.0,
        0.0,
        1.0,
        'pc',
        7,
        product,
      );

      cartProvider.addToCart(plainSameId);
      expect(cartProvider.isExistInCart(redItem), isNull);

      cartProvider.addToCart(redItem);
      expect(cartProvider.isExistInCart(redItem), 1);
      expect(cartProvider.isExistInCart(blueItem), isNull);

      cartProvider.addToCart(blueItem);
      expect(cartProvider.cartList.length, 3);
    });

    test('CartProvider initData & setSelectedColor pick first in-stock color and switch indices', () async {
      final prefs = await SharedPreferences.getInstance();
      final cartProvider = CartProvider(cartRepo: CartRepo(sharedPreferences: prefs));
      final product = buildColorVariantProduct(redLargeStock: 0, blueLargeStock: 3, totalStock: 3);

      cartProvider.initData(product);
      expect(cartProvider.selectedColorCode, '#0000FF');

      cartProvider.setSelectedColor('#FF0000', product: product);
      expect(cartProvider.selectedColorCode, '#FF0000');
    });

    test('CartHelper.toPlaceOrderCart preserves variant and color metadata cleanly', () {
      final product = buildColorVariantProduct(redLargeStock: 5, blueLargeStock: 2, totalStock: 7);
      final cartItem = CartHelper.getCartModel(
        product,
        selectedColorCode: '#FF0000',
        variationIndexList: [0],
        quantity: 2,
      )!;

      final po.Cart poCart = CartHelper.toPlaceOrderCart(cartItem);
      final serialized = poCart.toJson();
      expect(serialized['variant'], 'Red-L');
      expect(serialized['variation'], [
        {
          'type': 'Red-L',
          'color_code': '#FF0000',
          'color_name': 'Red',
        }
      ]);
    });

    test('OrderDetailsModel.resolvedImage & OrderHelper reorder use variant price and color image', () {
      final product = buildColorVariantProduct(redLargeStock: 5, blueLargeStock: 2, totalStock: 7);
      final detail = OrderDetailsModel.fromJson({
        'id': 1,
        'product_id': 42,
        'order_id': 10,
        'price': 125.0,
        'quantity': 1,
        'variant': 'Blue-L',
        'color_code': '#0000ff',
        'variant_image': 'blue_1.jpg',
        'product_details': jsonDecode(jsonEncode(product.toJson())),
      });

      expect(detail.resolvedImage, 'blue_1.jpg');

      final reorderCart = OrderHelper.getReorderCartData(
        product: product,
        selectVariationType: 'Blue-L',
        orderDetailsModel: detail,
      );
      expect(reorderCart, isNotNull);
      expect(reorderCart!.price, 125.0);
      expect(reorderCart.stock, 2);
      expect(reorderCart.image, 'blue_1.jpg');
      expect(reorderCart.colorCode, '#0000FF');
    });
  });
}
