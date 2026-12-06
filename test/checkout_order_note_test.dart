import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jebnah/common/models/place_order_model.dart';
import 'package:jebnah/features/checkout/domain/models/check_out_model.dart';

void main() {
  test('CheckOutModel.copyWith updates orderNote in place when controller changes', () {
    final checkOutData = CheckOutModel(
      orderType: 'delivery',
      freeDeliveryType: null,
      amount: 1000,
      deliveryCharge: 300,
      weightCharge: 0,
      placeOrderDiscount: 0,
      couponCode: null,
      orderNote: null,
    );

    final controller = TextEditingController();
    controller.addListener(() {
      checkOutData.copyWith(orderNote: controller.text);
    });

    controller.text = 'الاتصال قبل الوصول';
    expect(checkOutData.orderNote, 'الاتصال قبل الوصول');

    controller.text = '';
    expect(checkOutData.orderNote, '');

    controller.dispose();
  });

  test('PlaceOrderModel serializes trimmed order_note accurately', () {
    final modelWithNote = PlaceOrderModel(
      orderType: 'delivery',
      paymentMethod: 'cash_on_delivery',
      branchId: 1,
      orderAmount: 1300,
      orderNote: 'يرجى ترك الطلب عند الباب',
    );
    expect(modelWithNote.toJson()['order_note'], 'يرجى ترك الطلب عند الباب');

    final modelWithoutNote = PlaceOrderModel(
      orderType: 'delivery',
      paymentMethod: 'cash_on_delivery',
      branchId: 1,
      orderAmount: 1300,
      orderNote: null,
    );
    expect(modelWithoutNote.toJson()['order_note'], isNull);
  });
}
