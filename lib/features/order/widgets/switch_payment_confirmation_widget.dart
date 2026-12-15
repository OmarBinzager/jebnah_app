import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/custom_alert_dialog_widget.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';

class SwitchPaymentConfirmationWidget extends StatelessWidget {
  final String orderID;
  final Function callback;
  final String paymentMethod;
  const SwitchPaymentConfirmationWidget({
    super.key,
    required this.orderID,
    required this.callback,
    required this.paymentMethod,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, order, child) => CustomAlertDialogWidget(
        icon: Icons.swap_horiz_rounded,
        iconColor: JebnahTokens.green,
        buttonColor: JebnahTokens.green,
        title: getTranslated('switch_to_COD', context),
        subTitle: getTranslated(
          'are_you_sure_to_switch_payment_method',
          context,
        ),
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
        onPressRight: () async {
          await order.switchPaymentMethod(
            orderId: orderID,
            paymentMethod: paymentMethod,
          );
        },
      ),
    );
  }
}
