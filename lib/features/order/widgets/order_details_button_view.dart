import 'package:flutter/material.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../features/order/domain/models/order_details_model.dart';
import '../../../features/order/domain/models/order_model.dart';
import '../../../features/order/widgets/order_cancel_widget.dart';
import '../../../helper/order_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/app_localization.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../common/providers/product_provider.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';
import '../../../common/widgets/custom_button_widget.dart';
import '../../../features/review/screens/rate_review_screen.dart';
import 'package:provider/provider.dart';

class OrderDetailsButtonView extends StatelessWidget {
  final OrderModel? orderModel;
  final String? phoneNumber;
  const OrderDetailsButtonView({
    super.key,
    required this.orderModel,
    required this.phoneNumber,
  });

  @override
  Widget build(BuildContext context) {
    final ProductProvider productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );

    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        List<OrderDetailsModel> orderDetailsList =
            OrderHelper.getOrderDetailsList(
              orderList: orderProvider.orderDetails,
            );

        return Column(
          children: [
            !orderProvider.showCancelled
                ? Center(
                    child: SizedBox(
                      width: Dimensions.webScreenWidth,
                      child: Row(
                        children: [
                          orderProvider.trackModel!.orderStatus == 'pending'
                              ? Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      Dimensions.paddingSizeSmall,
                                    ),
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        minimumSize: const Size(1, 48),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          side: BorderSide(
                                            width: 1.5,
                                            color: JebnahTokens.rose.withValues(
                                              alpha: 0.4,
                                            ),
                                          ),
                                        ),
                                      ),
                                      onPressed: () {
                                        ResponsiveHelper()
                                            .showDialogOrBottomSheet(
                                              context,
                                              OrderCancelWidget(
                                                orderID: orderProvider
                                                    .trackModel!
                                                    .id
                                                    .toString(),
                                                fromOrder: orderModel != null,
                                                callback:
                                                    (
                                                      String message,
                                                      bool isSuccess,
                                                      String orderID,
                                                    ) {
                                                      if (isSuccess) {
                                                        productProvider
                                                            .getAllProductList(
                                                              1,
                                                              true,
                                                            );
                                                      }
                                                    },
                                              ),
                                              isDismissible: false,
                                            );
                                      },
                                      child: Text(
                                        'cancel_order'.tr,
                                        style: poppinsSemiBold.copyWith(
                                          color: JebnahTokens.rose,
                                          fontSize: Dimensions.fontSizeDefault,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : const SizedBox(),
                        ],
                      ),
                    ),
                  )
                : Container(
                    width: Dimensions.webScreenWidth,
                    height: 50,
                    margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(
                        width: 1.5,
                        color: JebnahTokens.rose,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'order_cancelled'.tr,
                      style: poppinsSemiBold.copyWith(
                        color: JebnahTokens.rose,
                      ),
                    ),
                  ),

            (orderProvider.trackModel!.orderStatus == 'confirmed' ||
                    orderProvider.trackModel!.orderStatus == 'processing' ||
                    orderProvider.trackModel!.orderStatus == 'out_for_delivery')
                ? Padding(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: CustomButtonWidget(
                      buttonText: 'order_track'.tr,
                      backgroundColor: JebnahTokens.isDark(context)
                          ? JebnahTokens.green
                          : JebnahTokens.navyDark,
                      borderRadius: 14,
                      height: 48,
                      onPressed: () {
                        RouteHelper.getOrderTrackingRoute(
                          orderProvider.trackModel!.id,
                          phoneNumber,
                        );
                      },
                    ),
                  )
                : const SizedBox(),

            orderProvider.orderDetails != null &&
                    orderDetailsList.isNotEmpty &&
                    orderProvider.trackModel!.orderStatus == 'delivered'
                ? Padding(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: CustomButtonWidget(
                      buttonText: 'review'.tr,
                      backgroundColor: JebnahTokens.green,
                      borderRadius: 14,
                      height: 48,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => RateReviewScreen(
                              orderDetailsList: orderDetailsList,
                              deliveryMan:
                                  orderProvider.trackModel!.deliveryMan,
                            ),
                          ),
                        );
                      },
                    ),
                  )
                : const SizedBox(),

            if (orderProvider.trackModel!.deliveryMan != null &&
                (orderProvider.trackModel!.orderStatus == 'processing' ||
                    orderProvider.trackModel!.orderStatus ==
                        'out_for_delivery'))
              Center(
                child: Container(
                  width: Dimensions.webScreenWidth,
                  padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  child: CustomButtonWidget(
                    buttonText: 'chat_with_delivery_man'.tr,
                    backgroundColor: JebnahTokens.green,
                    borderRadius: 14,
                    height: 48,
                    onPressed: () {
                      RouteHelper.getChatRoute(
                        orderId: "${orderProvider.trackModel?.id}",
                        profileImage:
                            orderProvider.trackModel?.deliveryMan?.image ?? "",
                        userName:
                            "${orderProvider.trackModel?.deliveryMan?.fName ?? ""} ${orderProvider.trackModel?.deliveryMan?.lName ?? ""}",
                        senderType: "deliveryman",
                      );
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
