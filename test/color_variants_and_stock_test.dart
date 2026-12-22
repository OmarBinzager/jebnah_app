import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jebnah/common/models/cart_model.dart';
import 'package:jebnah/common/models/place_order_model.dart' as po;
import 'package:jebnah/common/models/product_model.dart';
import 'package:jebnah/common/providers/cart_provider.dart';
import 'package:jebnah/common/providers/product_provider.dart';
import 'package:jebnah/common/reposotories/cart_repo.dart';
import 'package:jebnah/common/widgets/custom_image_widget.dart';
import 'package:jebnah/common/widgets/product_widget.dart';
import 'package:jebnah/features/category/domain/models/category_model.dart';
import 'package:jebnah/features/category/providers/category_provider.dart';
import 'package:jebnah/features/order/domain/models/order_details_model.dart';
import 'package:jebnah/features/product/widgets/variation_widget.dart';
import 'package:jebnah/features/splash/providers/splash_provider.dart';
import 'package:jebnah/features/wishlist/providers/wishlist_provider.dart';
import 'package:jebnah/common/models/config_model.dart';
import 'package:jebnah/helper/cart_helper.dart';
import 'package:jebnah/helper/order_helper.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProductProvider extends ChangeNotifier implements ProductProvider {
  @override
  void setImageSliderSelectedIndex(int? index) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCategoryProvider extends ChangeNotifier implements CategoryProvider {
  @override
  List<CategoryModel>? get categoryList => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSplashProvider extends ChangeNotifier implements SplashProvider {
  @override
  BaseUrls? get baseUrls => BaseUrls(
        productImageUrl: 'https://jebnah.com/storage/app/public/product',
        brandImageUrl: 'https://jebnah.com/storage/app/public/brand',
        sellerImageUrl: 'https://jebnah.com/storage/app/public/seller',
      );

  @override
  ConfigModel? get configModel => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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

    test('Sparse per-color jeans filter attribute options accurately per selected color', () async {
      final prefs = await SharedPreferences.getInstance();
      final cartProvider = CartProvider(cartRepo: CartRepo(sharedPreferences: prefs));

      final jeans = Product.fromJson({
        'id': 99,
        'name': 'Per-Color Jeans',
        'price': 150.0,
        'discount': 0.0,
        'discount_type': 'amount',
        'tax': 0.0,
        'tax_type': 'exclude',
        'capacity': 1.0,
        'unit': 'pc',
        'total_stock': 5,
        'maximum_order_quantity': 10,
        'image': ['black_jeans.jpg'],
        'colors': ['#000000', '#0000FF'],
        'color_images': [
          {'color_id': 1, 'code': '#000000', 'name': 'Black', 'images': ['black_jeans.jpg']},
          {'color_id': 2, 'code': '#0000FF', 'name': 'Blue', 'images': ['blue_jeans.jpg']},
        ],
        'choice_options': [
          {
            'name': 'choice_1',
            'title': 'المقاس',
            'options': ['36', '38'],
          },
        ],
        'variations': [
          {
            'type': 'Black-36',
            'price': 150.0,
            'stock': 5,
            'color_id': 1,
            'color_code': '#000000',
            'color_name': 'Black',
            'options': {'choice_1': '36'},
            'image': 'black_jeans.jpg',
          },
          {
            'type': 'Blue-38',
            'price': 165.0,
            'stock': 0,
            'color_id': 2,
            'color_code': '#0000FF',
            'color_name': 'Blue',
            'options': {'choice_1': '38'},
            'image': 'blue_jeans.jpg',
          },
        ],
      });

      expect(jeans.hasAttributeOptionForColor('choice_1', '36', colorCode: '#000000'), isTrue);
      expect(jeans.hasAttributeOptionForColor('choice_1', '38', colorCode: '#000000'), isFalse);
      expect(jeans.hasAttributeOptionForColor('choice_1', '36', colorCode: '#0000FF'), isFalse);
      expect(jeans.hasAttributeOptionForColor('choice_1', '38', colorCode: '#0000FF'), isTrue);

      expect(jeans.validOptionIndicesForChoice(0, colorCode: '#000000'), [0]);
      expect(jeans.validOptionIndicesForChoice(0, colorCode: '#0000FF'), [1]);

      cartProvider.initData(jeans);
      expect(cartProvider.selectedColorCode, '#000000');
      expect(cartProvider.variationIndex, [0]);

      // Even though Blue-38 is stock=0, switching to Blue must snap index from 0 ('36') -> 1 ('38')
      cartProvider.setSelectedColor('#0000FF', product: jeans);
      expect(cartProvider.selectedColorCode, '#0000FF');
      expect(cartProvider.variationIndex, [1]);

      final blueModel = CartHelper.getCartModel(
        jeans,
        selectedColorCode: cartProvider.selectedColorCode,
        variationIndexList: cartProvider.variationIndex,
        quantity: 1,
      )!;
      expect(blueModel.variation?.type, 'Blue-38');
      expect(blueModel.price, 165.0);
      expect(blueModel.stock, 0);
    });

    testWidgets('VariationWidget only displays attribute values belonging to the selected color', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final cartProvider = CartProvider(cartRepo: CartRepo(sharedPreferences: prefs));
      final fakeProductProvider = _FakeProductProvider();

      final jeans = Product.fromJson({
        'id': 100,
        'name': 'Slim Jeans',
        'price': 150.0,
        'total_stock': 9,
        'image': ['black_jeans.jpg'],
        'colors': ['#000000', '#0000FF'],
        'color_images': [
          {'color_id': 1, 'code': '#000000', 'name': 'Black', 'images': ['black_jeans.jpg']},
          {'color_id': 2, 'code': '#0000FF', 'name': 'Blue', 'images': ['blue_jeans.jpg']},
        ],
        'choice_options': [
          {
            'name': 'choice_1',
            'title': 'Size',
            'options': ['36', '38'],
          },
        ],
        'variations': [
          {
            'type': 'Black-36',
            'price': 150.0,
            'stock': 5,
            'color_id': 1,
            'color_code': '#000000',
            'color_name': 'Black',
            'options': {'choice_1': '36'},
          },
          {
            'type': 'Blue-38',
            'price': 160.0,
            'stock': 4,
            'color_id': 2,
            'color_code': '#0000FF',
            'color_name': 'Blue',
            'options': {'choice_1': '38'},
          },
        ],
      });

      cartProvider.initData(jeans);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<CartProvider>.value(value: cartProvider),
            ChangeNotifierProvider<ProductProvider>.value(value: fakeProductProvider),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: VariationWidget(product: jeans),
            ),
          ),
        ),
      );

      // Black is initially active -> only size '36' renders
      expect(find.text('36'), findsOneWidget);
      expect(find.text('38'), findsNothing);

      // Tap Blue swatch -> size '38' renders and '36' disappears
      await tester.tap(find.byTooltip('Blue'));
      await tester.pumpAndSettle();

      expect(cartProvider.selectedColorCode, '#0000FF');
      expect(cartProvider.variationIndex, [1]);
      expect(find.text('38'), findsOneWidget);
      expect(find.text('36'), findsNothing);
    });

    testWidgets('ProductWidget switches card thumbnail to matchedColorCode from visual/color search', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final cartProvider = CartProvider(cartRepo: CartRepo(sharedPreferences: prefs));
      final fakeSplash = _FakeSplashProvider();

      final babyCarrier = Product.fromJson({
        'id': 202,
        'name': 'Baby Carrier',
        'price': 199.0,
        'discount': 0.0,
        'discount_type': 'amount',
        'tax': 0.0,
        'tax_type': 'exclude',
        'total_stock': 10,
        'image': ['black_carrier.jpg'],
        'colors': ['#000000', '#DC2626'],
        'color_images': [
          {'color_id': 1, 'code': '#000000', 'name': 'Black', 'images': ['black_carrier.jpg']},
          {'color_id': 2, 'code': '#DC2626', 'name': 'Red', 'images': ['red_carrier.jpg']},
        ],
        'variations': [
          {'type': 'Black', 'price': 199.0, 'stock': 5, 'color_id': 1, 'color_code': '#000000', 'color_name': 'Black', 'image': 'black_carrier.jpg'},
          {'type': 'Red', 'price': 199.0, 'stock': 5, 'color_id': 2, 'color_code': '#DC2626', 'color_name': 'Red', 'image': 'red_carrier.jpg'},
        ],
        'matched_color_code': '#dc2626',
        'matched_color_name': 'Red',
        'matched_image': 'red_carrier.jpg',
      });

      expect(babyCarrier.matchedColorCode, '#DC2626');
      expect(babyCarrier.matchedImage, 'red_carrier.jpg');

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<CartProvider>.value(value: cartProvider),
            ChangeNotifierProvider<CategoryProvider>(create: (_) => _FakeCategoryProvider()),
            ChangeNotifierProvider<SplashProvider>.value(value: fakeSplash),
            ChangeNotifierProvider<WishListProvider>(
              create: (_) => WishListProvider(wishListRepo: null),
            ),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 240,
                height: 360,
                child: ProductWidget(product: babyCarrier, isGrid: true),
              ),
            ),
          ),
        ),
      );

      final imgFinder = find.byType(CustomImageWidget);
      expect(imgFinder, findsWidgets);
      final CustomImageWidget firstImg = tester.widget<CustomImageWidget>(imgFinder.first);
      expect(firstImg.image, contains('red_carrier.jpg'));
      expect(firstImg.image, isNot(contains('black_carrier.jpg')));
    });
  });
}
