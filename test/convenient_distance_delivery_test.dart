import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jebnah/common/models/config_model.dart';
import 'package:jebnah/common/models/delivery_info_model.dart';
import 'package:jebnah/features/address/domain/models/address_model.dart';
import 'package:jebnah/features/address/providers/location_provider.dart';
import 'package:jebnah/features/cart/widgets/cart_details_widget.dart';
import 'package:jebnah/features/cart/widgets/delivery_option_widget.dart';
import 'package:jebnah/features/checkout/domain/models/check_out_model.dart';
import 'package:jebnah/features/checkout/widgets/jebnah_delivery_options_widget.dart';
import 'package:jebnah/features/coupon/domain/models/coupon_model.dart';
import 'package:jebnah/features/coupon/providers/coupon_provider.dart';
import 'package:jebnah/features/order/domain/models/order_model.dart';
import 'package:jebnah/features/order/providers/order_provider.dart';
import 'package:jebnah/features/splash/providers/splash_provider.dart';
import 'package:jebnah/helper/checkout_helper.dart';
import 'package:jebnah/helper/order_helper.dart';
import 'package:jebnah/utill/order_constants.dart';
import 'package:provider/provider.dart';

class _FakeSplashProvider extends ChangeNotifier implements SplashProvider {
  _FakeSplashProvider({
    required ConfigModel? configModel,
    required List<DeliveryInfoModel>? deliveryInfoModelList,
  })  : _configModel = configModel,
        _deliveryInfoModelList = deliveryInfoModelList;

  final ConfigModel? _configModel;
  final List<DeliveryInfoModel>? _deliveryInfoModelList;

  @override
  ConfigModel? get configModel => _configModel;

  @override
  List<DeliveryInfoModel>? get deliveryInfoModelList => _deliveryInfoModelList;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeOrderProvider extends ChangeNotifier implements OrderProvider {
  String? _orderType = OrderConstants.deliveryType;
  double _distance = 5.0;
  double? _deliveryCharge;
  final CheckOutModel _checkOutData = CheckOutModel(
    orderType: OrderConstants.deliveryType,
    freeDeliveryType: '',
    amount: 1000,
    deliveryCharge: 0,
    weightCharge: 0,
    placeOrderDiscount: 0,
    couponCode: '',
    orderNote: '',
  );

  @override
  String? get orderType => _orderType;

  @override
  int get branchIndex => 0;

  @override
  int get addressIndex => 0;

  @override
  double get distance => _distance;

  @override
  double? get deliveryCharge => _deliveryCharge;

  @override
  CheckOutModel? get getCheckOutData => _checkOutData;

  @override
  void setOrderType(String? type, {bool notify = true}) {
    _orderType = type;
    if (notify) notifyListeners();
  }

  @override
  void setDistance(double distance, {bool notify = true}) {
    _distance = distance;
    if (notify) notifyListeners();
  }

  @override
  void setDeliveryCharge(double? charge, {bool notify = true}) {
    _deliveryCharge = charge;
    if (notify) notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeLocationProvider extends ChangeNotifier implements LocationProvider {
  @override
  List<AddressModel>? get addressList => [
        AddressModel(
          id: 1,
          latitude: '15.3694',
          longitude: '44.1910',
          address: 'Sanaa',
        ),
      ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCouponProvider extends ChangeNotifier implements CouponProvider {
  @override
  double? get discount => 0.0;

  @override
  CouponModel? get coupon => null;

  @override
  bool get isLoading => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('Convenient Distance Delivery & Non-self_pickup Mapping', () {
    test('DeliveryChargeSetup parses and serializes convenient KM fields', () {
      final setup = DeliveryChargeSetup.fromJson({
        'id': 1,
        'branch_id': 1,
        'delivery_charge_type': 'distance',
        'delivery_charge_per_kilometer': 200,
        'convenient_delivery_per_kilometer': 100,
        'minimum_delivery_charge': 300,
        'convenient_minimum_delivery_charge': 150,
        'minimum_distance_for_free_delivery': 2,
        'fixed_delivery_charge': 0,
        'convenient_delivery_charge': 500,
        'fast_delivery_charge': 1500,
      });

      expect(setup.deliveryChargePerKilometer, 200.0);
      expect(setup.convenientDeliveryPerKilometer, 100.0);
      expect(setup.minimumDeliveryCharge, 300.0);
      expect(setup.convenientMinimumDeliveryCharge, 150.0);

      final map = setup.toJson();
      expect(map['convenient_delivery_per_kilometer'], 100.0);
      expect(map['convenient_minimum_delivery_charge'], 150.0);

      final unconfigured = DeliveryChargeSetup.fromJson({
        'id': 2,
        'branch_id': 1,
        'delivery_charge_type': 'distance',
        'delivery_charge_per_kilometer': 200,
        'minimum_delivery_charge': 300,
        'convenient_delivery_per_kilometer': null,
        'convenient_minimum_delivery_charge': null,
      });
      expect(unconfigured.convenientDeliveryPerKilometer, isNull);
      expect(unconfigured.convenientMinimumDeliveryCharge, isNull);
    });

    test('convenient_delivery is never treated as self_pickup', () {
      expect(CheckOutHelper.isSelfPickup(orderType: OrderConstants.convenientDelivery), isFalse);
      expect(CheckOutHelper.isSelfPickup(orderType: OrderConstants.deliveryType), isFalse);
      expect(CheckOutHelper.isSelfPickup(orderType: OrderConstants.selfPickUp), isTrue);

      expect(CheckOutHelper.isConvenientDelivery(OrderConstants.convenientDelivery), isTrue);
      expect(CheckOutHelper.isConvenientDelivery(OrderConstants.deliveryType), isFalse);

      expect(CheckOutHelper.isDeliveryOrder(OrderConstants.convenientDelivery), isTrue);
      expect(CheckOutHelper.isDeliveryOrder(OrderConstants.fastDelivery), isTrue);
      expect(CheckOutHelper.isDeliveryOrder(OrderConstants.deliveryType), isTrue);
      expect(CheckOutHelper.isDeliveryOrder('take_away'), isFalse);
      expect(CheckOutHelper.isDeliveryOrder(OrderConstants.posType), isFalse);
    });

    test('resolveSetupDeliveryCharge computes independent distance rates for fast and convenient', () {
      final deliveryInfo = DeliveryInfoModel(
        deliveryChargeSetup: DeliveryChargeSetup(
          deliveryChargeType: 'distance',
          deliveryChargePerKilometer: 200,
          minimumDeliveryCharge: 300,
          convenientDeliveryPerKilometer: 100,
          convenientMinimumDeliveryCharge: 150,
          minimumDistanceForFreeDelivery: 2,
          convenientDeliveryCharge: 500, // fixed fee must not override distance mode
          fastDeliveryCharge: 1500,
        ),
      );
      final config = ConfigModel(deliveryCharge: 999);

      // 5 km -> Fast: 1000, Convenient: 500
      expect(
        CheckOutHelper.resolveSetupDeliveryCharge(
          deliveryInfo: deliveryInfo,
          configModel: config,
          orderType: OrderConstants.deliveryType,
          distance: 5,
        ),
        1000.0,
      );
      expect(
        CheckOutHelper.resolveSetupDeliveryCharge(
          deliveryInfo: deliveryInfo,
          configModel: config,
          orderType: OrderConstants.convenientDelivery,
          distance: 5,
        ),
        500.0,
      );

      // 1 km (< free distance 2 km) -> Free for both
      expect(
        CheckOutHelper.resolveSetupDeliveryCharge(
          deliveryInfo: deliveryInfo,
          configModel: config,
          orderType: OrderConstants.convenientDelivery,
          distance: 1,
        ),
        0.0,
      );

      // Unknown distance (-1) -> each tier's minimum
      expect(
        CheckOutHelper.resolveSetupDeliveryCharge(
          deliveryInfo: deliveryInfo,
          configModel: config,
          orderType: OrderConstants.deliveryType,
          distance: -1,
        ),
        300.0,
      );
      expect(
        CheckOutHelper.resolveSetupDeliveryCharge(
          deliveryInfo: deliveryInfo,
          configModel: config,
          orderType: OrderConstants.convenientDelivery,
          distance: -1,
        ),
        150.0,
      );

      // Null convenient KM fields fall back to shared KM rate rather than fixed 500
      deliveryInfo.deliveryChargeSetup!.convenientDeliveryPerKilometer = null;
      deliveryInfo.deliveryChargeSetup!.convenientMinimumDeliveryCharge = null;
      expect(
        CheckOutHelper.resolveSetupDeliveryCharge(
          deliveryInfo: deliveryInfo,
          configModel: config,
          orderType: OrderConstants.convenientDelivery,
          distance: 5,
        ),
        1000.0,
      );

      // Explicit 0 per-km respects convenientMinimumDeliveryCharge
      deliveryInfo.deliveryChargeSetup!.convenientDeliveryPerKilometer = 0;
      deliveryInfo.deliveryChargeSetup!.convenientMinimumDeliveryCharge = 250;
      expect(
        CheckOutHelper.resolveSetupDeliveryCharge(
          deliveryInfo: deliveryInfo,
          configModel: config,
          orderType: OrderConstants.convenientDelivery,
          distance: 8,
        ),
        250.0,
      );

      // Fixed mode continues to return fastDeliveryCharge and convenientDeliveryCharge
      deliveryInfo.deliveryChargeSetup!.deliveryChargeType = 'fixed';
      expect(
        CheckOutHelper.resolveSetupDeliveryCharge(
          deliveryInfo: deliveryInfo,
          configModel: config,
          orderType: OrderConstants.deliveryType,
          distance: 8,
        ),
        1500.0,
      );
      expect(
        CheckOutHelper.resolveSetupDeliveryCharge(
          deliveryInfo: deliveryInfo,
          configModel: config,
          orderType: OrderConstants.convenientDelivery,
          distance: 8,
        ),
        500.0,
      );
    });

    test('OrderHelper.isShowDeliveryAddress works for convenient_delivery and fast_delivery', () {
      final address = DeliveryAddress(address: 'Main St');
      expect(OrderHelper.isShowDeliveryAddress(OrderModel(orderType: 'convenient_delivery', deliveryAddress: address)), isTrue);
      expect(OrderHelper.isShowDeliveryAddress(OrderModel(orderType: 'fast_delivery', deliveryAddress: address)), isTrue);
      expect(OrderHelper.isShowDeliveryAddress(OrderModel(orderType: 'delivery', deliveryAddress: address)), isTrue);
      expect(OrderHelper.isShowDeliveryAddress(OrderModel(orderType: 'take_away', deliveryAddress: address)), isFalse);
      expect(OrderHelper.isShowDeliveryAddress(OrderModel(orderType: 'pos', deliveryAddress: address)), isFalse);
    });

    testWidgets('CartDetailsWidget uses convenient_delivery (not self_pickup) with distance pricing', (tester) async {
      final orderProvider = _FakeOrderProvider();
      final splashProvider = _FakeSplashProvider(
        configModel: ConfigModel(
          currencySymbol: 'SAR',
          currencySymbolPosition: 'right',
          decimalPointSettings: 2,
          isVatTexInclude: true,
          deliveryCharge: 999,
          branches: [Branches(id: 1, name: 'Main', latitude: '15.36', longitude: '44.19')],
        ),
        deliveryInfoModelList: [
          DeliveryInfoModel(
            deliveryChargeSetup: DeliveryChargeSetup(
              deliveryChargeType: 'distance',
              deliveryChargePerKilometer: 200,
              minimumDeliveryCharge: 300,
              convenientDeliveryPerKilometer: 100,
              convenientMinimumDeliveryCharge: 150,
              minimumDistanceForFreeDelivery: 0,
              convenientDeliveryCharge: 500,
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<SplashProvider>.value(value: splashProvider),
            ChangeNotifierProvider<OrderProvider>.value(value: orderProvider),
            ChangeNotifierProvider<LocationProvider>.value(value: _FakeLocationProvider()),
            ChangeNotifierProvider<CouponProvider>.value(value: _FakeCouponProvider()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: CartDetailsWidget(
                  couponController: TextEditingController(),
                  total: 2500,
                  isFreeDelivery: false,
                  itemPrice: 2500,
                  tax: 0,
                  discount: 0,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final options = tester.widgetList<DeliveryOptionWidget>(find.byType(DeliveryOptionWidget)).toList();
      expect(options.length, 2);
      expect(options.map((o) => o.value).toList(), [OrderConstants.deliveryType, OrderConstants.convenientDelivery]);
      expect(options.any((o) => o.value == OrderConstants.selfPickUp), isFalse);

      // Fast: 5 * 200 = 1,000.00 ; Convenient: 5 * 100 = 500.00
      expect(find.text('1,000.00 SAR'), findsOneWidget);
      expect(find.text('500.00 SAR'), findsOneWidget);

      // Selecting Convenient Delivery updates orderType to convenient_delivery and delivery fee summary
      await tester.tap(find.byWidget(options[1]));
      await tester.pumpAndSettle();

      expect(orderProvider.orderType, OrderConstants.convenientDelivery);
      expect(find.text('+ 500.00 SAR'), findsOneWidget);
    });

    testWidgets('JebnahDeliveryOptionsWidget selects convenient_delivery (not self_pickup) with distance rate', (tester) async {
      final orderProvider = _FakeOrderProvider();
      final splashProvider = _FakeSplashProvider(
        configModel: ConfigModel(
          currencySymbol: 'SAR',
          currencySymbolPosition: 'right',
          decimalPointSettings: 2,
          isVatTexInclude: true,
          deliveryCharge: 999,
          branches: [Branches(id: 1, name: 'Main', latitude: '15.36', longitude: '44.19')],
        ),
        deliveryInfoModelList: [
          DeliveryInfoModel(
            deliveryChargeSetup: DeliveryChargeSetup(
              deliveryChargeType: 'distance',
              deliveryChargePerKilometer: 200,
              minimumDeliveryCharge: 300,
              convenientDeliveryPerKilometer: 100,
              convenientMinimumDeliveryCharge: 150,
              minimumDistanceForFreeDelivery: 0,
              convenientDeliveryCharge: 500,
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<SplashProvider>.value(value: splashProvider),
            ChangeNotifierProvider<OrderProvider>.value(value: orderProvider),
            ChangeNotifierProvider<LocationProvider>.value(value: _FakeLocationProvider()),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: JebnahDeliveryOptionsWidget(
                orderAmount: 1000,
                discount: 0,
                freeDeliveryType: '',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1,000.00 SAR'), findsOneWidget);
      expect(find.text('500.00 SAR'), findsOneWidget);

      await tester.tap(find.text('convenient_delivery'));
      await tester.pumpAndSettle();

      expect(orderProvider.orderType, OrderConstants.convenientDelivery);
      expect(orderProvider.getCheckOutData?.orderType, OrderConstants.convenientDelivery);
      expect(orderProvider.deliveryCharge, 500.0);
    });
  });
}
