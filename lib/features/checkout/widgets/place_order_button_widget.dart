import 'dart:convert' as convert;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../common/models/cart_model.dart';
import '../../../common/models/place_order_model.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/providers/currency_provider.dart';
import '../../../common/widgets/custom_button_widget.dart';
import '../../../common/widgets/custom_directionality_widget.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../common/widgets/custom_shadow_widget.dart';
import '../../../features/address/providers/location_provider.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/checkout/domain/models/check_out_model.dart';
import '../../../features/checkout/widgets/add_address_dialog.dart';
import '../../../features/checkout/widgets/amount_widget.dart';
import '../../../features/checkout/widgets/payment_method_bottom_sheet_widget.dart';
import '../../../features/checkout/widgets/offline_payment_widget.dart';
import '../../../features/checkout/widgets/total_amount_widget.dart';
import '../../../features/checkout/widgets/upside_expansion_widget.dart';
import '../../../features/coupon/providers/coupon_provider.dart';
import '../../../features/order/enums/delivery_charge_type.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/cart_helper.dart';
import '../../../helper/checkout_helper.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../main.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/app_constants.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';
import 'package:provider/provider.dart';
import 'package:universal_html/html.dart' as html;

class PlaceOrderButtonWidget extends StatelessWidget {
  final bool fromOfflinePayment;
  final double? discount;
  final double? couponDiscount;
  final double? tax;
  final double? weight;
  final ScrollController? scrollController;
  final GlobalKey? dropdownKey;
  final String? orderId;
  final TextEditingController? noteController;
  const PlaceOrderButtonWidget({
    super.key,
    this.fromOfflinePayment = false,
    this.discount,
    this.couponDiscount,
    this.tax,
    this.scrollController,
    this.dropdownKey,
    this.weight,
    this.orderId,
    this.noteController,
  });

  void _openDropdown() {
    final dropdownContext = dropdownKey?.currentContext;

    if (dropdownContext != null) {
      GestureDetector? detector;
      void searchGestureDetector(BuildContext context) {
        context.visitChildElements((element) {
          if (element.widget is GestureDetector) {
            detector = element.widget as GestureDetector?;
          } else {
            searchGestureDetector(element);
          }
        });
      }

      searchGestureDetector(dropdownContext);

      detector?.onTap?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final configModel = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel;
    final bool isMobileCheckoutBar =
        !ResponsiveHelper.isDesktop(context) && !fromOfflinePayment;

    return CustomShadowWidget(
      isActive: !fromOfflinePayment && !isMobileCheckoutBar,
      padding: isMobileCheckoutBar
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeDefault,
              vertical: Dimensions.paddingSizeDefault,
            ),
      borderRadius: ResponsiveHelper.isDesktop(context)
          ? Dimensions.radiusSizeDefault
          : Dimensions.radiusSizeLarge,
      child: Consumer<OrderProvider>(
        builder: (context, orderProvider, _) {
          CheckOutModel? checkOutData = orderProvider.getCheckOutData;

          final bool isSelfPickup = CheckOutHelper.isSelfPickup(
            orderType: checkOutData?.orderType,
          );
          final bool isKmWiseCharge = CheckOutHelper.isKmWiseCharge(
            configModel: configModel,
          );
          final double deliveryCharge = orderProvider.deliveryCharge ?? 0;
          final double amount = checkOutData?.amount ?? 0;
          final double liveCouponDiscount =
              Provider.of<CouponProvider>(context).discount ?? 0;
          final double effectiveCouponDiscount = liveCouponDiscount > 0
              ? liveCouponDiscount
              : (couponDiscount ?? 0);
          final double total =
              (deliveryCharge + amount - (liveCouponDiscount > 0 && (couponDiscount ?? 0) == 0 ? liveCouponDiscount : 0))
                  .clamp(0.0, double.infinity);

          Future<void> onPlaceOrderTap() async {
                          try {
                            final AuthProvider authProvider =
                                Provider.of<AuthProvider>(context, listen: false);
                            final ProfileProvider profileProvider =
                                Provider.of<ProfileProvider>(
                                  context,
                                  listen: false,
                                );

                            final bool isInlineOffline =
                                !fromOfflinePayment &&
                                orderProvider.selectedPaymentMethod?.getWay ==
                                    'offline_payment';
                            if ((fromOfflinePayment || isInlineOffline) &&
                                orderProvider.formKey.currentState != null) {
                              orderProvider.getOfflinePaymentData();
                            }

                            final bool hasValidOffline =
                                orderProvider.selectedOfflineValue != null &&
                                    orderProvider.selectedOfflineValue!.isNotEmpty;
                            final bool hasValidMethod =
                                orderProvider.selectedPaymentMethod != null &&
                                    orderProvider.selectedPaymentMethod!.getWay != null &&
                                    orderProvider.selectedPaymentMethod!.getWay!.isNotEmpty;

                            if ((fromOfflinePayment || isInlineOffline) &&
                                !hasValidOffline) {
                              showCustomSnackBarHelper(
                                getTranslated(
                                  'input_your_data_properly',
                                  context,
                                ),
                                isError: true,
                              );
                            } else if (orderProvider.addressIndex == -1) {
                              showDialog(
                                context: context,
                                builder: (_) => const AddAddressDialogWidget(),
                              );
                            } else if ((CheckOutHelper.getDeliveryChargeType() ==
                                    DeliveryChargeType.area.name) &&
                                (orderProvider.selectedAreaID == null) &&
                                !isSelfPickup) {
                              await scrollController?.animateTo(
                                0,
                                duration: const Duration(milliseconds: 100),
                                curve: Curves.ease,
                              );
                              _openDropdown();
                            } else if (!hasValidMethod && !hasValidOffline) {
                              ResponsiveHelper().showDialogOrBottomSheet(
                                context,
                                PaymentMethodBottomSheetWidget(
                                  totalPrice: total + (weight ?? 0),
                                ),
                                isScrollControlled: true,
                              );
                            } else if (!isSelfPickup &&
                                isKmWiseCharge &&
                                orderProvider.distance == -1) {
                              showCustomSnackBarHelper(
                                getTranslated(
                                  'delivery_fee_not_set_yet',
                                  context,
                                ),
                                isError: true,
                              );
                            } else {
                              String callBackUrl = '${AppConstants.baseUrl}${RouteHelper.orderSuccessful}';
                              if (ResponsiveHelper.isWeb()) {
                                try {
                                  String? hostname = html.window.location.hostname;
                                  String protocol = html.window.location.protocol;
                                  String port = html.window.location.port;
                                  callBackUrl = '$protocol//$hostname${kDebugMode ? ':$port' : ''}${RouteHelper.orderWebPayment}';
                                } catch (e) {
                                  debugPrint('Web callback url error: $e');
                                }
                              }

                              List<CartModel> cartList =
                                  Provider.of<CartProvider>(
                                    context,
                                    listen: false,
                                  ).cartList;
                              List<Cart> carts = [];

                              for (
                                int index = 0;
                                index < cartList.length;
                                index++
                              ) {
                                carts.add(
                                  CartHelper.toPlaceOrderCart(cartList[index]),
                                );
                              }

                              int? branchId;
                              if (configModel?.branches != null && configModel!.branches!.isNotEmpty) {
                                if (orderProvider.branchIndex >= 0 &&
                                    orderProvider.branchIndex < configModel.branches!.length) {
                                  branchId = configModel.branches![orderProvider.branchIndex].id;
                                } else {
                                  branchId = configModel.branches![0].id;
                                }
                              }

                              final dateList = orderProvider.getDateList();
                              final deliveryDate = (dateList.isNotEmpty &&
                                      orderProvider.selectDateSlot >= 0 &&
                                      orderProvider.selectDateSlot < dateList.length)
                                  ? dateList[orderProvider.selectDateSlot]
                                  : (dateList.isNotEmpty ? dateList[0] : '');

                              final CheckOutModel? latestCheckOutData =
                                  orderProvider.getCheckOutData ?? checkOutData;
                              final String rawOrderNote =
                                  (noteController?.text ??
                                          latestCheckOutData?.orderNote ??
                                          '')
                                      .trim();
                              final String? effectiveOrderNote =
                                  rawOrderNote.isNotEmpty ? rawOrderNote : null;
                              latestCheckOutData?.copyWith(
                                orderNote: rawOrderNote,
                              );

                              final String selectedPaymentMethodStr = hasValidOffline
                                  ? 'offline_payment'
                                  : (orderProvider.selectedPaymentMethod?.getWay ?? 'cash_on_delivery');

                              PlaceOrderModel placeOrderBody = PlaceOrderModel(
                                cart: carts,
                                orderType: latestCheckOutData?.orderType,
                                couponCode: latestCheckOutData?.couponCode,
                                orderNote: effectiveOrderNote,
                                branchId: branchId,
                                deliveryAddressId: (orderProvider.addressIndex != -1 &&
                                        Provider.of<LocationProvider>(
                                              context,
                                              listen: false,
                                            ).addressList !=
                                            null &&
                                        orderProvider.addressIndex <
                                            Provider.of<LocationProvider>(
                                              context,
                                              listen: false,
                                            ).addressList!.length)
                                    ? Provider.of<LocationProvider>(
                                            context,
                                            listen: false,
                                          )
                                          .addressList![orderProvider
                                              .addressIndex]
                                          .id
                                    : null,
                                distance: orderProvider.distance == -1
                                    ? 0
                                    : orderProvider.distance,
                                couponDiscountAmount: Provider.of<CouponProvider>(
                                  context,
                                  listen: false,
                                ).discount,
                                timeSlotId: (orderProvider.timeSlots != null &&
                                        orderProvider.timeSlots!.isNotEmpty &&
                                        orderProvider.selectTimeSlot >= 0 &&
                                        orderProvider.selectTimeSlot <
                                            orderProvider.timeSlots!.length)
                                    ? orderProvider
                                        .timeSlots![orderProvider.selectTimeSlot]
                                        .id
                                    : null,
                                paymentMethod: selectedPaymentMethodStr,
                                deliveryDate: deliveryDate,
                                couponDiscountTitle: '',
                                orderAmount:
                                    (checkOutData?.amount ?? 0) +
                                    (orderProvider.deliveryCharge ?? 0) +
                                    (weight ?? 0),
                                selectedDeliveryArea:
                                    orderProvider.selectedAreaID,

                                isPartial: (selectedPaymentMethodStr == 'wallet_payment' || orderProvider.partialAmount == null)
                                    ? '0'
                                    : '1',
                                bringChangeAmount:
                                    orderProvider.bringChangeAmount,
                                isGuest: authProvider.isLoggedIn() ? "0" : "1",
                                customerId: authProvider.isLoggedIn()
                                    ? profileProvider.userInfoModel?.id?.toString() ?? ''
                                    : '',
                                paymentPlatform: kIsWeb ? 'web' : 'app',
                                currencyCode: Provider.of<CurrencyProvider>(context, listen: false).selectedCurrency?.currencyCode,
                                callBack: callBackUrl,
                              );

                              if (placeOrderBody.paymentMethod ==
                                      'wallet_payment' ||
                                  placeOrderBody.paymentMethod ==
                                      'cash_on_delivery') {
                                orderProvider.placeOrder(
                                  placeOrderBody,
                                  _callback,
                                  context: context,
                                );
                              } else if (placeOrderBody.paymentMethod ==
                                  'offline_payment') {
                                if (isInlineOffline &&
                                    orderProvider.selectedOfflineMethod !=
                                        null) {
                                  final offlineMethod =
                                      orderProvider.selectedOfflineMethod!;
                                  final offlineInfoList =
                                      orderProvider.selectedOfflineValue ?? [];
                                  String? senderName;
                                  String? txRef;
                                  for (final map in offlineInfoList) {
                                    map.forEach((k, v) {
                                      if (senderName == null &&
                                          (k.contains('مرسل') ||
                                              k.contains('اسم') ||
                                              k.contains('مودع') ||
                                              k.contains('name') ||
                                              k.contains('sender'))) {
                                        senderName = v;
                                      }
                                      if (txRef == null &&
                                          (k.contains('اشعار') ||
                                              k.contains('إشعار') ||
                                              k.contains('سند') ||
                                              k.contains('حوالة') ||
                                              k.contains('عملية') ||
                                              k.contains('ref') ||
                                              k.contains('number') ||
                                              k.contains('trans'))) {
                                        txRef = v;
                                      }
                                    });
                                  }

                                  final offlinePaymentInfo = OfflinePaymentInfo(
                                    methodFields:
                                        CheckOutHelper.getOfflineMethodJson(
                                      offlineMethod.methodFields,
                                    ),
                                    methodInformation: offlineInfoList,
                                    paymentName: offlineMethod.methodName,
                                    paymentNote: offlineMethod.paymentNote,
                                    customerReceiptBase64:
                                        orderProvider.receiptBase64,
                                  );

                                  final offlineOrderBody = PlaceOrderModel(
                                    cart: placeOrderBody.cart,
                                    orderType: placeOrderBody.orderType,
                                    couponCode: placeOrderBody.couponCode,
                                    orderNote: placeOrderBody.orderNote,
                                    branchId: placeOrderBody.branchId,
                                    deliveryAddressId:
                                        placeOrderBody.deliveryAddressId,
                                    distance: placeOrderBody.distance,
                                    couponDiscountAmount:
                                        placeOrderBody.couponDiscountAmount,
                                    timeSlotId: placeOrderBody.timeSlotId,
                                    paymentMethod: 'offline_payment',
                                    paymentBy: senderName ??
                                        offlineMethod.methodName ??
                                        'العميل',
                                    transactionReference:
                                        txRef ?? 'سند تحويل',
                                    paymentNote: offlineMethod.paymentNote,
                                    paymentInfo: offlinePaymentInfo,
                                    deliveryDate: placeOrderBody.deliveryDate,
                                    couponDiscountTitle:
                                        placeOrderBody.couponDiscountTitle,
                                    orderAmount: placeOrderBody.orderAmount,
                                    selectedDeliveryArea:
                                        placeOrderBody.selectedDeliveryArea,
                                    isPartial: placeOrderBody.isPartial,
                                    bringChangeAmount:
                                        placeOrderBody.bringChangeAmount,
                                    isGuest: placeOrderBody.isGuest,
                                    customerId: placeOrderBody.customerId,
                                    paymentPlatform:
                                        placeOrderBody.paymentPlatform,
                                    currencyCode: placeOrderBody.currencyCode,
                                    callBack: placeOrderBody.callBack,
                                  );

                                  orderProvider.placeOrder(
                                    offlineOrderBody,
                                    _callback,
                                    context: context,
                                  );
                                } else {
                                  ResponsiveHelper().showDialogOrBottomSheet(
                                    context,
                                    isScrollControlled: true,
                                    OfflinePaymentWidget(
                                      totalAmount: total,
                                      selectedOfflineMethod:
                                          orderProvider.selectedOfflineMethod,
                                      partialAmount: (orderProvider.partialAmount != null &&
                                              orderProvider.partialAmount! > 0 &&
                                              (total - orderProvider.partialAmount!) > 0.01)
                                          ? (total - orderProvider.partialAmount!)
                                          : null,
                                      orderId: null,
                                      fromCheckout: true,
                                    ),
                                  );
                                }
                              } else {
                                final String placeOrder = convert.base64Url
                                    .encode(
                                      convert.utf8.encode(
                                        convert.jsonEncode(
                                          placeOrderBody.toJson(),
                                        ),
                                      ),
                                    );

                                final paymentUrl = await orderProvider
                                    .placeDigitalOrder(context, placeOrderBody);

                                if (paymentUrl != null && paymentUrl.isNotEmpty) {
                                  orderProvider.clearPlaceOrder().then(
                                    (_) => orderProvider
                                        .setPlaceOrder(placeOrder)
                                        .then((value) {
                                          if (ResponsiveHelper.isWeb()) {
                                            html.window.open(paymentUrl, "_self");
                                          } else {
                                            RouteHelper.getPaymentRoute(
                                              url: paymentUrl,
                                              action: RouteAction
                                                  .pushNamedAndRemoveUntil,
                                            );
                                          }
                                        }),
                                  );
                                } else {
                                  showCustomSnackBarHelper(
                                    getTranslated('something_went_wrong', Get.context ?? context),
                                    isError: true,
                                  );
                                }
                              }
                            }
                          } catch (e, stack) {
                            debugPrint('Place order button error: $e\n$stack');
                            showCustomSnackBarHelper(
                              getTranslated('something_went_wrong', Get.context ?? context),
                              isError: true,
                            );
                          }
                        }

          if (isMobileCheckoutBar) {
            final bool isDark = JebnahTokens.isDark(context);
            return Container(
              decoration: BoxDecoration(
                color: isDark ? JebnahTokens.navySurfaceDark : Colors.white,
                border: Border(
                  top: BorderSide(
                    color: JebnahTokens.border(context).withValues(alpha: 0.65),
                    width: 0.8,
                  ),
                ),
                boxShadow: JebnahTokens.bottomNavShadow(context),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    textDirection: TextDirection.rtl,
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed:
                                orderProvider.isLoading ? null : onPlaceOrderTap,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark
                                  ? JebnahTokens.green
                                  : JebnahTokens.navyMid,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                            ),
                            child: orderProvider.isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    getTranslated('confirm_payment', context),
                                    style: poppinsBold.copyWith(
                                      fontSize: 15,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 18),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: JebnahTokens.card(context),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                            ),
                            builder: (_) => Padding(
                              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                              child: TotalAmountWidget(
                                amount: checkOutData?.amount ?? 0,
                                freeDelivery: CheckOutHelper.isFreeDeliveryCharge(
                                  type: checkOutData?.freeDeliveryType,
                                ),
                                deliveryCharge:
                                    orderProvider.deliveryCharge ?? 0,
                                discount: discount,
                                couponDiscount: effectiveCouponDiscount,
                                tax: tax,
                                weight: weight,
                              ),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  getTranslated('total', context),
                                  style: poppinsRegular.copyWith(
                                    fontSize: 12,
                                    color: JebnahTokens.textMuted(context),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.keyboard_arrow_up_rounded,
                                  size: 16,
                                  color: JebnahTokens.textMuted(context),
                                ),
                              ],
                            ),
                            Builder(
                              builder: (_) {
                                final double fullTotal = total + (weight ?? 0);
                                final double walletDeducted =
                                    orderProvider.selectedPaymentMethod?.getWay ==
                                            'wallet_payment'
                                        ? fullTotal
                                        : ((orderProvider.partialAmount ?? 0) > 0
                                            ? (orderProvider.partialAmount! >
                                                    fullTotal
                                                ? fullTotal
                                                : orderProvider.partialAmount!)
                                            : 0.0);
                                final double payableTotal =
                                    (fullTotal - walletDeducted)
                                        .clamp(0.0, fullTotal);

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CustomDirectionalityWidget(
                                      child: Text(
                                        PriceConverterHelper.convertPrice(
                                          context,
                                          payableTotal,
                                        ),
                                        style: poppinsExtraBold.copyWith(
                                          fontSize: 18,
                                          color:
                                              JebnahTokens.textPrimary(context),
                                        ),
                                      ),
                                    ),
                                    if (walletDeducted > 0)
                                      CustomDirectionalityWidget(
                                        child: Text(
                                          PriceConverterHelper.convertPrice(
                                            context,
                                            fullTotal,
                                          ),
                                          style: poppinsMedium.copyWith(
                                            fontSize: 12,
                                            decoration:
                                                TextDecoration.lineThrough,
                                            color:
                                                JebnahTokens.textMuted(context),
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return orderProvider.isLoading && !ResponsiveHelper.isDesktop(context)
              ? Center(
                  child: CustomLoaderWidget(
                    color: Theme.of(context).primaryColor,
                  ),
                )
              : SizedBox(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!fromOfflinePayment)
                        ResponsiveHelper.isDesktop(context)
                            ? AmountWidget(total: total, weight: weight)
                            : UpsideExpansionWidget(
                                title: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      getTranslated('total_amount', context),
                                      style: poppinsSemiBold.copyWith(
                                        fontSize: Dimensions.fontSizeLarge,
                                        color: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium?.color,
                                      ),
                                    ),
                                    CustomDirectionalityWidget(
                                      child: Text(
                                        PriceConverterHelper.convertPrice(
                                          context,
                                          total + (weight ?? 0),
                                        ),
                                        style: poppinsSemiBold.copyWith(
                                          fontSize:
                                              Dimensions.fontSizeExtraLarge,
                                          color: Theme.of(
                                            context,
                                          ).textTheme.bodyMedium?.color,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                children: [
                                  TotalAmountWidget(
                                    amount: checkOutData?.amount ?? 0,
                                    freeDelivery:
                                        CheckOutHelper.isFreeDeliveryCharge(
                                          type: checkOutData?.freeDeliveryType,
                                        ),
                                    deliveryCharge:
                                        orderProvider.deliveryCharge ?? 0,
                                    discount: discount,
                                    couponDiscount: effectiveCouponDiscount,
                                    tax: tax,
                                    weight: weight,
                                  ),
                                ],
                              ),
                      SizedBox(
                        height: ResponsiveHelper.isDesktop(context)
                            ? Dimensions.paddingSizeSmall
                            : 0,
                      ),
                      CustomButtonWidget(
                        isLoading: orderProvider.isLoading,
                        borderRadius: fromOfflinePayment
                            ? Dimensions.radiusSizeLarge
                            : Dimensions.radiusSizeDefault,
                        buttonText: getTranslated(
                          fromOfflinePayment
                              ? 'confirm_payment'
                              : 'place_order',
                          context,
                        ),
                        onPressed: onPlaceOrderTap,
                      ),
                    ],
                  ),
                );
        },
      ),
    );
  }

  void _callback(bool isSuccess, String message, String orderID) async {
    try {
      final navContext = Get.context;
      if (navContext != null) {
        try {
          Provider.of<OrderProvider>(navContext, listen: false).stopLoader();
        } catch (_) {}
      }
      if (isSuccess) {
        if (navContext != null) {
          try {
            Provider.of<CartProvider>(navContext, listen: false).clearCartList();
          } catch (_) {}
        }
        RouteHelper.getOrderSuccessRoute(
          orderID,
          'success',
          action: RouteAction.pushReplacement,
        );
      } else {
        showCustomSnackBarHelper(message, isError: true);
      }
    } catch (e) {
      debugPrint('Error in place order callback: $e');
    }
  }
}
