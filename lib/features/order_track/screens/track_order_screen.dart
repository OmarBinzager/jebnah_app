import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../common/enums/footer_type_enum.dart';
import '../../../common/models/config_model.dart';
import '../../../common/widgets/custom_app_bar_widget.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/no_data_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../features/address/providers/location_provider.dart';
import '../../../features/order/domain/models/order_details_model.dart';
import '../../../features/order/domain/models/order_model.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/order/widgets/delivery_man_widget.dart';
import '../../../features/order/widgets/order_shared_cards.dart';
import '../../../features/order/widgets/track_order_shimmer_widget.dart';
import '../../../features/order/widgets/track_order_web_widget.dart';
import '../../../features/order_track/widgets/track_map_button_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/order_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/order_constants.dart';
import '../../../utill/styles.dart';

class TrackOrderScreen extends StatefulWidget {
  final String? orderID;
  final bool isBackButton;
  final OrderModel? orderModel;
  final String? phone;

  const TrackOrderScreen({
    super.key,
    required this.orderID,
    this.isBackButton = false,
    this.orderModel,
    this.phone,
  });

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  @override
  void initState() {
    super.initState();
    final OrderProvider orderProvider = Provider.of<OrderProvider>(
      context,
      listen: false,
    );
    Provider.of<LocationProvider>(context, listen: false).initAddressList();

    if (widget.orderID != null) {
      orderProvider.getOrderDetails(
        orderID: widget.orderID!,
        phoneNumber: widget.phone,
      );
    }

    orderProvider
        .trackOrder(
          widget.orderID,
          widget.orderModel,
          context,
          true,
          isUpdate: false,
          phoneNumber: widget.phone,
        )
        .whenComplete(() {
          if (orderProvider.trackModel?.deliveryMan != null && mounted) {
            orderProvider.getDeliveryManData(
              context,
              orderId: widget.orderID,
              deliverymanId:
                  orderProvider.trackModel?.deliveryMan?.id.toString() ?? '',
            );
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );
    final ConfigModel? config = splashProvider.configModel;

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: (isDesktop
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(120),
                    child: WebAppBarWidget(),
                  )
                : CustomAppBarWidget(
                    title: getTranslated('order_track', context),
                    isCenter: false,
                    subTitle: widget.orderID != null
                        ? InkWell(
                            onTap: () {
                              Clipboard.setData(
                                ClipboardData(text: '#${widget.orderID}'),
                              );
                              showCustomSnackBarHelper(
                                getTranslated('copied_to_clipboard', context),
                                isError: false,
                              );
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '#${widget.orderID}',
                                  style: poppinsMedium.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                    color: JebnahTokens.textMuted(context),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.copy_rounded,
                                  size: 13,
                                  color: JebnahTokens.textMuted(context),
                                ),
                              ],
                            ),
                          )
                        : null,
                  ))
            as PreferredSizeWidget?,
        body: SafeArea(
          bottom: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Center(
                  child: Consumer<OrderProvider>(
                    builder: (context, orderProvider, child) {
                      final OrderModel? track = orderProvider.trackModel;
                      final String? status = track?.orderStatus;
                      final bool isOrderFailed =
                          status == OrderConstants.failed ||
                          status == OrderConstants.returned ||
                          status == OrderConstants.canceled;

                      if (orderProvider.isLoading && track == null) {
                        return const TrackOrderShimmerWidget();
                      }

                      if (track == null || track.id == null) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 60),
                          child: NoDataWidget(
                            title: getTranslated('order_not_found', context),
                          ),
                        );
                      }

                      if (isDesktop) {
                        return Container(
                          width: Dimensions.webScreenWidth,
                          margin: const EdgeInsets.symmetric(vertical: 24),
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: JebnahTokens.card(context),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: JebnahTokens.border(context),
                            ),
                          ),
                          child: const TrackOrderWebWidget(phoneNumber: null),
                        );
                      }

                      final int activeStep =
                          OrderStatusTimelineCard.stepIndexForStatus(status);
                      final List<OrderDetailsModel> items =
                          orderProvider.orderDetails ?? [];
                      final double itemsPrice = OrderHelper.getOrderDetailsValue(
                        orderDetailsList: orderProvider.orderDetails,
                        type: OrderValue.itemPrice,
                      );
                      final double deliveryCharge =
                          OrderHelper.getDeliveryCharge(orderModel: track);
                      final double tax = OrderHelper.getOrderDetailsValue(
                        orderDetailsList: orderProvider.orderDetails,
                        type: OrderValue.tax,
                      );
                      final double total =
                          track.orderAmount ??
                          (itemsPrice + deliveryCharge + tax);

                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            OrderHeroBannerCard(track: track, config: config),
                            const SizedBox(height: 16),

                            if (track.deliveryMan != null) ...[
                              DeliveryManWidget(deliveryMan: track.deliveryMan),
                              const SizedBox(height: 12),
                              TrackMapButtonWidget(orderProvider: orderProvider),
                              const SizedBox(height: 16),
                            ],

                            OrderStatusTimelineCard(
                              track: track,
                              activeStep: activeStep,
                              isOrderFailed: isOrderFailed,
                            ),
                            const SizedBox(height: 16),

                            if (items.isNotEmpty) ...[
                              OrderItemsAndSummaryCard(
                                items: items,
                                itemsPrice: itemsPrice,
                                deliveryCharge: deliveryCharge,
                                tax: tax,
                                total: total,
                              ),
                              const SizedBox(height: 16),
                            ],

                            OrderSupportBannerCard(
                              orderId: track.id.toString(),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (isDesktop)
                const FooterWebWidget(footerType: FooterType.sliver),
            ],
          ),
        ),
      ),
    );
  }
}
