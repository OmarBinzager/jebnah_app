import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../common/enums/footer_type_enum.dart';
import '../../../common/models/config_model.dart';
import '../../../common/models/payment_response_model.dart';
import '../../../common/widgets/custom_alert_dialog_widget.dart';
import '../../../common/widgets/custom_app_bar_widget.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/no_data_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../features/checkout/widgets/offline_payment_widget.dart';
import '../../../features/order/domain/models/order_details_model.dart';
import '../../../features/order/domain/models/order_model.dart';
import '../../../features/order/domain/models/timeslote_model.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/order/widgets/delivery_man_widget.dart';
import '../../../features/order/widgets/order_amount_widget.dart';
import '../../../features/order/widgets/order_details_button_view.dart';
import '../../../features/order/widgets/order_info_widget.dart';
import '../../../features/order/widgets/order_shared_cards.dart';
import '../../../features/order/widgets/payment_info_widget.dart';
import '../../../features/order/widgets/switch_payment_confirmation_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/date_converter_helper.dart';
import '../../../helper/order_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../helper/string_parser.dart';
import '../../../localization/app_localization.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';

class OrderDetailsScreen extends StatefulWidget {
  final OrderModel? orderModel;
  final int? orderId;
  final String? phoneNumber;
  final String? token;
  final String? flag;

  const OrderDetailsScreen({
    super.key,
    this.orderModel,
    this.orderId,
    this.phoneNumber,
    this.token,
    this.flag,
  });

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  void _loadData() async {
    final splashProvider = Provider.of<SplashProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    if (widget.orderModel == null) {
      await splashProvider.initConfig(context);
      if (!mounted) return;
    }
    splashProvider.getOfflinePaymentMethod(true);
    await orderProvider.initializeTimeSlot();
    if (!mounted) return;

    if (widget.orderId != null) {
      orderProvider.getOrderDetails(
        orderID: widget.orderId.toString(),
        phoneNumber: widget.phoneNumber,
      );
      orderProvider.trackOrder(
        widget.orderId.toString(),
        null,
        context,
        false,
        phoneNumber: widget.phoneNumber,
        isUpdate: false,
      );
    } else if (_isValidToken(widget.token)) {
      String transactionId = _extractTransactionId(widget.token!);
      PaymentResponseModel? paymentResponse = await Provider.of<OrderProvider>(
        context,
        listen: false,
      ).getDigitalPaymentResponse(transactionId: transactionId);
      if (!mounted) return;
      if (paymentResponse?.orderId != null) {
        orderProvider.getOrderDetails(
          orderID: paymentResponse!.orderId!,
          phoneNumber: widget.phoneNumber,
        );
        orderProvider.trackOrder(
          paymentResponse.orderId!,
          null,
          context,
          false,
          phoneNumber: widget.phoneNumber,
          isUpdate: false,
        );

        Future.delayed(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          if (widget.flag == "success") {
            showCustomSnackBarHelper(
              getTranslated('your_payment_confirm_successfully', context),
              isError: false,
            );
          } else {
            showCustomSnackBarHelper(
              getTranslated('payment_failed', context),
            );
          }
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  bool _isValidToken(String? token) {
    if (token == null || token == "null" || token.isEmpty) return false;
    String transactionReference = StringParser.parseString(
      utf8.decode(base64Url.decode(token)),
      "transaction_reference",
    );
    return transactionReference.isNotEmpty;
  }

  String _extractTransactionId(String token) {
    String raw = utf8.decode(base64Url.decode(token));
    return StringParser.parseString(raw, "transaction_reference");
  }

  @override
  Widget build(BuildContext context) {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );
    final ConfigModel? configModel = splashProvider.configModel;
    final bool isDesktop = ResponsiveHelper.isDesktop(context);

    return PopScope(
      canPop: ResponsiveHelper.isWeb() ? true : false,
      onPopInvokedWithResult: (bool didPop, _) {
        if (didPop) return;

        if (Navigator.canPop(context) && !isDesktop) {
          Navigator.pop(context);
          return;
        } else if (!didPop && !Navigator.canPop(context)) {
          RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
          splashProvider.setPageIndex(0);
          return;
        }
      },
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: (isDesktop
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(120),
                    child: WebAppBarWidget(),
                  )
                : CustomAppBarWidget(
                    title: 'order_details'.tr,
                    isCenter: false,
                    onBackPressed: () {
                      if (!Navigator.canPop(context)) {
                        RouteHelper.getMainRoute(
                          action: RouteAction.pushNamedAndRemoveUntil,
                        );
                        splashProvider.setPageIndex(0);
                      } else {
                        Navigator.pop(context);
                      }
                    },
                  ))
            as PreferredSizeWidget?,
        body: Consumer<OrderProvider>(
          builder: (context, orderProvider, _) {
            final OrderModel? track = orderProvider.trackModel;
            final double deliveryCharge = OrderHelper.getDeliveryCharge(
              orderModel: track,
            );
            final double itemsPrice = OrderHelper.getOrderDetailsValue(
              orderDetailsList: orderProvider.orderDetails,
              type: OrderValue.itemPrice,
            );
            final double discount = OrderHelper.getOrderDetailsValue(
              orderDetailsList: orderProvider.orderDetails,
              type: OrderValue.discount,
            );
            final double extraDiscount = OrderHelper.getExtraDiscount(
              trackOrder: track,
            );
            final double tax = OrderHelper.getOrderDetailsValue(
              orderDetailsList: orderProvider.orderDetails,
              type: OrderValue.tax,
            );
            final bool isVatInclude = OrderHelper.isVatTaxInclude(
              orderDetailsList: orderProvider.orderDetails,
            );
            final TimeSlotModel? timeSlot = OrderHelper.getTimeSlot(
              timeSlotList: orderProvider.allTimeSlots,
              timeSlotId: track?.timeSlotId,
            );

            final double subTotal = OrderHelper.getSubTotalAmount(
              itemsPrice: itemsPrice,
              tax: tax,
              isVatInclude: isVatInclude,
            );

            final double total = OrderHelper.getTotalOrderAmount(
              subTotal: subTotal,
              discount: discount,
              extraDiscount: extraDiscount,
              deliveryCharge: deliveryCharge,
              couponDiscount: track?.couponDiscountAmount,
            );

            if (orderProvider.orderDetails == null || track == null) {
              return const Center(
                child: CustomLoaderWidget(color: JebnahTokens.green),
              );
            }

            if (orderProvider.orderDetails!.isEmpty) {
              return NoDataWidget(
                isShowButton: true,
                image: Images.box,
                title: 'order_not_found'.tr,
              );
            }

            final List<OrderDetailsModel> items = orderProvider.orderDetails!;
            final List<OrderPartialPayment> paymentList =
                OrderHelper.getPaymentList(track);

            return Column(
              children: [
                Expanded(
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      if (isDesktop)
                        SliverToBoxAdapter(
                          child: Center(
                            child: Container(
                              width: Dimensions.webScreenWidth,
                              padding: const EdgeInsets.symmetric(
                                vertical: Dimensions.paddingSizeLarge,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 6,
                                    child: OrderInfoWidget(
                                      orderModel: widget.orderModel,
                                      timeSlot: timeSlot,
                                    ),
                                  ),
                                  const SizedBox(
                                    width: Dimensions.paddingSizeLarge,
                                  ),
                                  Expanded(
                                    flex: 4,
                                    child: OrderAmountWidget(
                                      extraDiscount: extraDiscount,
                                      itemsPrice: itemsPrice,
                                      tax: tax,
                                      subTotal: subTotal,
                                      discount: discount,
                                      couponDiscount:
                                          track.couponDiscountAmount ?? 0,
                                      deliveryCharge: deliveryCharge,
                                      total: total,
                                      isVatInclude: isVatInclude,
                                      paymentList: paymentList,
                                      orderModel: widget.orderModel,
                                      phoneNumber: widget.phoneNumber,
                                      weightChargeAmount:
                                          track.weightChargeAmount,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                      if (!isDesktop)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Order Summary & Payment Header Card
                                _OrderSummaryHeaderCard(
                                  track: track,
                                  timeSlot: timeSlot,
                                ),
                                const SizedBox(height: 14),

                                // Denied offline payment note if rejected
                                if (track.offlinePayment != null &&
                                    track.offlinePayment?.status == 2 &&
                                    track.paymentMethod ==
                                        'offline_payment') ...[
                                  _OfflinePaymentDeniedNoteCard(
                                    deniedNote:
                                        track.offlinePayment?.deniedNote ?? '',
                                  ),
                                  const SizedBox(height: 14),
                                ],

                                // Switch to COD / Update offline payment if applicable
                                if (track.paymentStatus == 'unpaid' &&
                                    track.paymentMethod == 'offline_payment' &&
                                    track.orderStatus != 'canceled' &&
                                    track.orderStatus != 'delivered') ...[
                                  _OfflinePaymentActionsCard(
                                    orderModel: track,
                                    configModel: configModel,
                                    total: total,
                                  ),
                                  const SizedBox(height: 14),
                                ],

                                // Delivery Address Card
                                if (track.deliveryAddress != null) ...[
                                  _DeliveryAddressCard(
                                    address: track.deliveryAddress!,
                                  ),
                                  const SizedBox(height: 14),
                                ],

                                // Order Note
                                if (track.orderNote != null &&
                                    track.orderNote!.isNotEmpty) ...[
                                  _OrderNoteCard(note: track.orderNote!),
                                  const SizedBox(height: 14),
                                ],

                                // Delivery Man
                                if (track.deliveryMan != null) ...[
                                  DeliveryManWidget(
                                    deliveryMan: track.deliveryMan,
                                  ),
                                  const SizedBox(height: 14),
                                ],

                                // Shared Items & Cost Breakdown Card
                                OrderItemsAndSummaryCard(
                                  items: items,
                                  itemsPrice: itemsPrice,
                                  deliveryCharge: deliveryCharge,
                                  tax: tax,
                                  discount: discount,
                                  couponDiscount:
                                      track.couponDiscountAmount ?? 0,
                                  extraDiscount: extraDiscount,
                                  weightChargeAmount:
                                      track.weightChargeAmount ?? 0,
                                  total: total,
                                  paymentList: paymentList,
                                ),
                                const SizedBox(height: 14),

                                // Shared Support Card
                                OrderSupportBannerCard(
                                  orderId: track.id.toString(),
                                ),
                              ],
                            ),
                          ),
                        ),

                      if (isDesktop)
                        const FooterWebWidget(footerType: FooterType.sliver),
                    ],
                  ),
                ),

                if (!isDesktop)
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    decoration: BoxDecoration(
                      color: JebnahTokens.card(context),
                      border: Border(
                        top: BorderSide(color: JebnahTokens.border(context)),
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: OrderDetailsButtonView(
                        orderModel: widget.orderModel ?? track,
                        phoneNumber: widget.phoneNumber,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OrderSummaryHeaderCard extends StatelessWidget {
  final OrderModel track;
  final TimeSlotModel? timeSlot;

  const _OrderSummaryHeaderCard({required this.track, this.timeSlot});

  @override
  Widget build(BuildContext context) {
    final bool isPaid = track.paymentStatus == 'paid';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: JebnahTokens.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: JebnahTokens.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: '#${track.id}'));
                  showCustomSnackBarHelper(
                    getTranslated('copied_to_clipboard', context),
                    isError: false,
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${getTranslated('order_id', context)} #${track.id}',
                      style: poppinsBold.copyWith(
                        fontSize: 16,
                        color: JebnahTokens.textPrimary(context),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.copy_rounded,
                      size: 15,
                      color: JebnahTokens.textMuted(context),
                    ),
                  ],
                ),
              ),
              OrderStatusBadge(status: track.orderStatus),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: JebnahTokens.border(context)),
          const SizedBox(height: 12),

          if (track.createdAt != null)
            _InfoRow(
              label: getTranslated('order_date', context),
              value: DateConverterHelper.isoStringToLocalDateOnly(
                track.createdAt!,
              ),
            ),

          if (track.paymentMethod != null) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  getTranslated('payment_method', context),
                  style: poppinsRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: JebnahTokens.textMuted(context),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      getTranslated(track.paymentMethod!, context),
                      style: poppinsSemiBold.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: JebnahTokens.textPrimary(context),
                      ),
                    ),
                    if (track.paymentMethod == 'offline_payment' &&
                        track.offlinePaymentInformation != null) ...[
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          ResponsiveHelper().showDialogOrBottomSheet(
                            context,
                            CustomAlertDialogWidget(
                              child: PaymentInfoWidget(
                                deliveryAddress: track.deliveryAddress,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: JebnahTokens.greenTint(context),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            getTranslated('see_details', context),
                            style: poppinsSemiBold.copyWith(
                              fontSize: Dimensions.fontSizeExtraSmall,
                              color: JebnahTokens.green,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],

          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                getTranslated('payment_status', context),
                style: poppinsRegular.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: JebnahTokens.textMuted(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: isPaid
                      ? JebnahTokens.greenTint(context)
                      : JebnahTokens.rose.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  getTranslated(isPaid ? 'paid' : 'unpaid', context),
                  style: poppinsSemiBold.copyWith(
                    fontSize: Dimensions.fontSizeExtraSmall,
                    color: isPaid ? JebnahTokens.green : JebnahTokens.rose,
                  ),
                ),
              ),
            ],
          ),

          if (timeSlot != null) ...[
            const SizedBox(height: 8),
            _InfoRow(
              label: getTranslated('delivery_time', context),
              value:
                  '${timeSlot!.startTime ?? ''} - ${timeSlot!.endTime ?? ''}',
            ),
          ],
        ],
      ),
    );
  }
}

class _DeliveryAddressCard extends StatelessWidget {
  final DeliveryAddress address;

  const _DeliveryAddressCard({required this.address});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: JebnahTokens.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: JebnahTokens.border(context)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: JebnahTokens.greenTint(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: JebnahIcon(
                JebnahIcons.locationLine,
                size: 20,
                color: JebnahTokens.green,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getTranslated('delivery_address', context),
                  style: poppinsBold.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: JebnahTokens.textPrimary(context),
                  ),
                ),
                if (address.address != null && address.address!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    address.address!,
                    style: poppinsRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: JebnahTokens.textMuted(context),
                      height: 1.4,
                    ),
                  ),
                ],
                if (address.contactPersonName != null &&
                    address.contactPersonName!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${address.contactPersonName} • ${address.contactPersonNumber ?? ''}',
                    style: poppinsMedium.copyWith(
                      fontSize: Dimensions.fontSizeExtraSmall,
                      color: JebnahTokens.textPrimary(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderNoteCard extends StatelessWidget {
  final String note;

  const _OrderNoteCard({required this.note});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: JebnahTokens.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: JebnahTokens.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            getTranslated('order_note', context),
            style: poppinsBold.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: JebnahTokens.textPrimary(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            note,
            style: poppinsRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: JebnahTokens.textMuted(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfflinePaymentDeniedNoteCard extends StatelessWidget {
  final String deniedNote;

  const _OfflinePaymentDeniedNoteCard({required this.deniedNote});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: JebnahTokens.rose.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: JebnahTokens.rose.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: JebnahTokens.rose.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              size: 18,
              color: JebnahTokens.rose,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getTranslated('denied_note', context),
                  style: poppinsBold.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: JebnahTokens.rose,
                  ),
                ),
                if (deniedNote.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    deniedNote,
                    style: poppinsRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: JebnahTokens.textPrimary(context),
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OfflinePaymentActionsCard extends StatelessWidget {
  final OrderModel orderModel;
  final ConfigModel? configModel;
  final double total;

  const _OfflinePaymentActionsCard({
    required this.orderModel,
    required this.configModel,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              if (configModel?.cashOnDelivery ?? false) {
                ResponsiveHelper().showDialogOrBottomSheet(
                  context,
                  SwitchPaymentConfirmationWidget(
                    orderID: orderModel.id.toString(),
                    paymentMethod: 'cash_on_delivery',
                    callback: (String message, bool isSuccess, String orderID) {
                      showCustomSnackBarHelper(
                        isSuccess
                            ? '$message ${'order_id'.tr}: $orderID'
                            : message,
                        isError: !isSuccess,
                      );
                    },
                  ),
                  isDismissible: false,
                );
              } else {
                showCustomSnackBarHelper(
                  getTranslated(
                    'payment_method_unavailable_talk_to_admin',
                    context,
                  ),
                );
              }
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              side: const BorderSide(color: JebnahTokens.green),
            ),
            child: Text(
              'switch_to_COD'.tr,
              style: poppinsSemiBold.copyWith(
                color: JebnahTokens.green,
                fontSize: Dimensions.fontSizeSmall,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              ResponsiveHelper().showDialogOrBottomSheet(
                context,
                isScrollControlled: true,
                OfflinePaymentWidget(
                  totalAmount: total,
                  orderOfflineData: orderModel.offlinePaymentInformation,
                  partialAmount: null,
                  orderId: orderModel.id.toString(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: JebnahTokens.green,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'update_payment_info'.tr,
              style: poppinsBold.copyWith(
                color: Colors.white,
                fontSize: Dimensions.fontSizeSmall,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: poppinsRegular.copyWith(
            fontSize: Dimensions.fontSizeSmall,
            color: JebnahTokens.textMuted(context),
          ),
        ),
        Text(
          value,
          style: poppinsSemiBold.copyWith(
            fontSize: Dimensions.fontSizeSmall,
            color: JebnahTokens.textPrimary(context),
          ),
        ),
      ],
    );
  }
}
