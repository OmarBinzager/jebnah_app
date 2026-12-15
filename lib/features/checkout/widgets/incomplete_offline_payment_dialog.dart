import 'package:flutter/material.dart';
import '../../../common/models/config_model.dart';
import '../../../common/widgets/custom_button_widget.dart';
import '../../../features/checkout/widgets/payment_method_bottom_sheet_widget.dart';
import '../../../features/order/domain/models/order_model.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/order/widgets/order_cancel_widget.dart';
import '../../../features/order/widgets/switch_payment_confirmation_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../localization/app_localization.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';
import 'package:provider/provider.dart';

class IncompleteOfflinePaymentDialog extends StatefulWidget {
  final OrderModel? order;
  const IncompleteOfflinePaymentDialog({super.key, this.order});

  @override
  State<IncompleteOfflinePaymentDialog> createState() =>
      _IncompleteOfflinePaymentDialogState();
}

class _IncompleteOfflinePaymentDialogState
    extends State<IncompleteOfflinePaymentDialog> {
  @override
  void initState() {
    super.initState();
    Provider.of<OrderProvider>(
      context,
      listen: false,
    ).setLastIncompleteOfflineBookingId(widget.order?.id ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final ConfigModel? configModel = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel;
    double? bookingAmount = widget.order?.orderAmount;
    double? dueAmount;
    bool isPartialPayment =
        widget.order?.orderPartialPayments != null &&
        (widget.order?.orderPartialPayments?.isNotEmpty ?? false);

    if (isPartialPayment) {
      widget.order?.orderPartialPayments?.forEach((element) {
        if (element.paidWith == "wallet_payment") {
          dueAmount = element.dueAmount ?? 0;
        }
      });
    }

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: BoxDecoration(
          color: JebnahTokens.card(context),
          borderRadius: ResponsiveHelper.isDesktop(context)
              ? BorderRadius.circular(20)
              : const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(
            top: BorderSide(color: JebnahTokens.border(context)),
          ),
        ),
        child: Consumer<OrderProvider>(
          builder: (ctx, orderProvider, _) {
            return SizedBox(
              width: Dimensions.webScreenWidth / 2.5,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!ResponsiveHelper.isDesktop(context)) ...[
                    Container(
                      height: 4,
                      width: 42,
                      decoration: BoxDecoration(
                        color: JebnahTokens.border(context),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: JebnahTokens.surfaceMuted(context),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: JebnahTokens.textPrimary(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: JebnahTokens.rose.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      size: 28,
                      color: JebnahTokens.rose,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    getTranslated("your_payment_was_incomplete", context),
                    textAlign: TextAlign.center,
                    style: poppinsBold.copyWith(
                      fontSize: 17,
                      color: JebnahTokens.textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: JebnahTokens.surfaceMuted(context),
                      border: Border.all(color: JebnahTokens.border(context)),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 14,
                    ),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              getTranslated('order_id', context),
                              style: poppinsRegular.copyWith(
                                fontSize: Dimensions.fontSizeExtraSmall,
                                color: JebnahTokens.textMuted(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '#${widget.order?.id ?? ""}',
                              style: poppinsBold.copyWith(
                                color: JebnahTokens.textPrimary(context),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: isPartialPayment
                                ? CrossAxisAlignment.center
                                : CrossAxisAlignment.end,
                            children: [
                              Text(
                                getTranslated('amount', context),
                                style: poppinsRegular.copyWith(
                                  fontSize: Dimensions.fontSizeExtraSmall,
                                  color: JebnahTokens.textMuted(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  PriceConverterHelper.convertPrice(
                                    context,
                                    bookingAmount ?? 0,
                                  ),
                                  style: poppinsBold.copyWith(
                                    color: JebnahTokens.green,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isPartialPayment) ...[
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                getTranslated('due_amount', context),
                                style: poppinsRegular.copyWith(
                                  fontSize: Dimensions.fontSizeExtraSmall,
                                  color: JebnahTokens.textMuted(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                PriceConverterHelper.convertPrice(
                                  context,
                                  dueAmount ?? 0,
                                ),
                                style: poppinsBold.copyWith(
                                  color: JebnahTokens.textPrimary(context),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    getTranslated(
                      "your_payment_was_incomplete_please_pay",
                      context,
                    ),
                    style: poppinsRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: JebnahTokens.textMuted(context),
                      height: 1.45,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  CustomButtonWidget(
                    backgroundColor: JebnahTokens.green,
                    borderRadius: 14,
                    height: 48,
                    buttonText: getTranslated("confirm_payment_now", context),
                    onPressed: () {
                      Navigator.of(context).pop();
                      ResponsiveHelper().showDialogOrBottomSheet(
                        context,
                        PaymentMethodBottomSheetWidget(
                          totalPrice:
                              dueAmount ?? widget.order?.orderAmount ?? 0,
                          orderId: widget.order?.id.toString(),
                          isAlreadyPartialApplied: isPartialPayment,
                        ),
                        isScrollControlled: true,
                      );
                    },
                  ),
                  if (configModel?.cashOnDelivery != false) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () async {
                          Navigator.of(context).pop();
                          ResponsiveHelper().showDialogOrBottomSheet(
                            context,
                            SwitchPaymentConfirmationWidget(
                              orderID: widget.order?.id.toString() ?? "",
                              paymentMethod: "cash_on_delivery",
                              callback: (
                                String message,
                                bool isSuccess,
                                String orderID,
                              ) {
                                if (isSuccess) {
                                  showCustomSnackBarHelper(
                                    '$message ${'order_id'.tr}: $orderID',
                                    isError: false,
                                  );
                                } else {
                                  showCustomSnackBarHelper(message);
                                }
                              },
                            ),
                            isDismissible: false,
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          side: const BorderSide(color: JebnahTokens.green),
                        ),
                        child: Text(
                          getTranslated('switch_to_cas', context),
                          textAlign: TextAlign.center,
                          style: poppinsSemiBold.copyWith(
                            color: JebnahTokens.green,
                            fontSize: Dimensions.fontSizeDefault,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: TextButton(
                      onPressed: () async {
                        Navigator.of(context).pop();
                        ResponsiveHelper().showDialogOrBottomSheet(
                          context,
                          OrderCancelWidget(
                            orderID: widget.order?.id.toString() ?? "",
                            fromOrder: false,
                            callback: (
                              String message,
                              bool isSuccess,
                              String orderID,
                            ) {},
                          ),
                          isDismissible: false,
                        );
                      },
                      style: TextButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        getTranslated('cancel_order', context),
                        textAlign: TextAlign.center,
                        style: poppinsSemiBold.copyWith(
                          color: JebnahTokens.rose,
                          fontSize: Dimensions.fontSizeDefault,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
