import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/custom_alert_dialog_widget.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../localization/app_localization.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';

class OrderCancelWidget extends StatelessWidget {
  final String orderID;
  final Function callback;
  final bool fromOrder;
  const OrderCancelWidget({
    super.key,
    required this.orderID,
    required this.callback,
    required this.fromOrder,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, order, child) => CustomAlertDialogWidget(
        icon: Icons.cancel_outlined,
        iconColor: JebnahTokens.rose,
        buttonColor: JebnahTokens.rose,
        title: getTranslated('cancel_order', context),
        subTitle: getTranslated('are_you_sure_to_cancel', context),
        leftButtonText: getTranslated('no', context),
        rightButtonText: getTranslated('yes', context),
        isLoading: order.isLoading,
        onPressLeft: () {
          Navigator.pop(context);
          Provider.of<OrderProvider>(
            context,
            listen: false,
          ).setLastIncompleteOfflineBookingId(0);
        },
        onPressRight: () {
          order.cancelOrder(orderID, fromOrder, (
            String message,
            bool isSuccess,
            String orderID,
          ) {
            Navigator.of(context).pop();
            callback(message, isSuccess, orderID);

            if (isSuccess) {
              showCustomSnackBarHelper(
                '$message ${'order_id'.tr}: $orderID',
                isError: false,
              );
            } else {
              showCustomSnackBarHelper(message);
            }
          });
        },
      ),
    );
  }
}
