import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../common/enums/footer_type_enum.dart';
import '../../../common/widgets/custom_directionality_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../common/providers/theme_provider.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';
import '../../../common/widgets/custom_button_widget.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import 'package:provider/provider.dart';

class OrderSuccessScreen extends StatefulWidget {
  final String? orderID;
  final int? status;

  const OrderSuccessScreen({super.key, required this.orderID, this.status});

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen> {
  // bool _isReload = true;
  @override
  void initState() {
    if (widget.status == 0 &&
        widget.orderID != null &&
        widget.orderID!.isNotEmpty &&
        widget.orderID != 'null') {
      try {
        Provider.of<OrderProvider>(
          context,
          listen: false,
        ).trackOrder(widget.orderID, null, context, false, isUpdate: false);
      } catch (e) {
        debugPrint('OrderSuccessScreen trackOrder error: $e');
      }
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, _) {
        if (didPop) return;
        splashProvider.setPageIndex(0);
        RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
      },
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: ResponsiveHelper.isDesktop(context)
            ? const PreferredSize(
                preferredSize: Size.fromHeight(120),
                child: WebAppBarWidget(),
              )
            : null,
        body: Consumer<OrderProvider>(
          builder: (context, orderProvider, _) {
            double total = 0;
            bool success = true;

            if (orderProvider.trackModel != null &&
                splashProvider.configModel?.loyaltyPointItemPurchasePoint !=
                    null) {
              total =
                  (((orderProvider.trackModel?.orderAmount ?? 0) / 100) *
                  (splashProvider.configModel?.loyaltyPointItemPurchasePoint ??
                      0));
            }

            return orderProvider.isLoading
                ? CustomLoaderWidget(color: Theme.of(context).primaryColor)
                : (!ResponsiveHelper.isDesktop(context)
                    ? _buildMobileOrderSuccess(
                        context,
                        orderProvider,
                        splashProvider,
                        total,
                      )
                    : CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Center(
                          child: SizedBox(
                            height: ResponsiveHelper.isDesktop(context)
                                ? null
                                : MediaQuery.sizeOf(context).height,
                            width: ResponsiveHelper.isDesktop(context)
                                ? MediaQuery.of(context).size.width * 0.3
                                : Dimensions.webScreenWidth,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (ResponsiveHelper.isDesktop(context))
                                  const SizedBox(
                                    height: Dimensions.paddingSizeExtraLarge,
                                  ),

                                widget.status == 0
                                    ? Image.asset(
                                        Images.orderPlaced,
                                        width: 150,
                                        height: 150,
                                        color: Theme.of(context).primaryColor,
                                      )
                                    : const Icon(
                                        Icons.sms_failed_outlined,
                                        size: 150,
                                      ),

                                const SizedBox(
                                  height: Dimensions.paddingSizeLarge,
                                ),

                                Text(
                                  getTranslated(
                                    widget.status == 0
                                        ? 'order_placed_successfully'
                                        : widget.status == 1
                                        ? 'payment_failed'
                                        : 'payment_cancelled',
                                    context,
                                  ),
                                  style: poppinsMedium.copyWith(
                                    fontSize: Dimensions.fontSizeLarge,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(
                                  height: Dimensions.paddingSizeSmall,
                                ),

                                if (widget.status == 0 &&
                                    widget.orderID != 'null')
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${getTranslated('order_id', context)}:  #${widget.orderID}',
                                        style: poppinsRegular.copyWith(
                                          fontSize: Dimensions.fontSizeLarge,
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.color
                                              ?.withValues(alpha: 0.6),
                                        ),
                                      ),
                                    ],
                                  ),
                                const SizedBox(height: 30),

                                (success &&
                                        Provider.of<AuthProvider>(
                                          context,
                                          listen: false,
                                        ).isLoggedIn() &&
                                        (Provider.of<SplashProvider>(
                                          context,
                                          listen: false,
                                        ).configModel?.loyaltyPointStatus ?? false) &&
                                        !total.isNaN &&
                                        !total.isInfinite &&
                                        total > 0)
                                    ? Column(
                                        children: [
                                          Image.asset(
                                            Provider.of<ThemeProvider>(
                                                  context,
                                                  listen: false,
                                                ).darkTheme
                                                ? Images.gifBoxDark
                                                : Images.gifBox,
                                            width: 150,
                                            height: 150,
                                          ),

                                          Text(
                                            getTranslated(
                                              'congratulations',
                                              context,
                                            ),
                                            style: poppinsMedium.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeLarge,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: Dimensions.paddingSizeSmall,
                                          ),

                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal:
                                                  Dimensions.paddingSizeLarge,
                                            ),
                                            child: Text(
                                              '${getTranslated('you_have_earned', context)} ${total.floor().toString()} ${getTranslated('points_it_will_add_to', context)}',
                                              style: poppinsRegular.copyWith(
                                                fontSize:
                                                    Dimensions.fontSizeLarge,
                                                color: Theme.of(
                                                  context,
                                                ).disabledColor,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ],
                                      )
                                    : const SizedBox.shrink(),
                                const SizedBox(
                                  height: Dimensions.paddingSizeDefault,
                                ),

                                if (widget.status == 0)
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width,
                                    child: Padding(
                                      padding: const EdgeInsets.all(
                                        Dimensions.paddingSizeLarge,
                                      ),
                                      child: CustomButtonWidget(
                                        buttonText: getTranslated(
                                          'order_track',
                                          context,
                                        ),
                                        onPressed: () {
                                          final int? parsedId = int.tryParse(widget.orderID ?? '');
                                          if (parsedId != null) {
                                            RouteHelper.getOrderTrackingRoute(
                                              parsedId,
                                              null,
                                              action: RouteAction
                                                  .pushNamedAndRemoveUntil,
                                            );
                                          } else {
                                            splashProvider.setPageIndex(0);
                                            RouteHelper.getMainRoute(
                                              action: RouteAction
                                                  .pushNamedAndRemoveUntil,
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                  ),

                                SizedBox(
                                  width: MediaQuery.of(context).size.width,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: Dimensions.paddingSizeLarge,
                                    ),
                                    child: CustomButtonWidget(
                                      buttonText: getTranslated(
                                        'back_home',
                                        context,
                                      ),
                                      onPressed: () {
                                        splashProvider.setPageIndex(0);
                                        RouteHelper.getMainRoute(
                                          action: RouteAction
                                              .pushNamedAndRemoveUntil,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  height: Dimensions.paddingSizeDefault,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const FooterWebWidget(footerType: FooterType.sliver),
                    ],
                  ));
          },
        ),
      ),
    );
  }

  Widget _buildMobileOrderSuccess(
    BuildContext context,
    OrderProvider orderProvider,
    SplashProvider splashProvider,
    double loyaltyPoints,
  ) {
    final bool isDark = JebnahTokens.isDark(context);
    final bool isSuccess = widget.status == 0;
    final track = orderProvider.trackModel;
    final String orderIdStr = widget.orderID ?? '';
    final String? addressStr = track?.deliveryAddress?.address;
    final String paymentStr = track?.paymentMethod != null
        ? getTranslated(track!.paymentMethod!, context)
        : getTranslated('cash_on_delivery', context);
    final double paidAmount = track?.orderAmount ?? 0.0;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [
            const SizedBox(height: 16),

            // Animated-style Success Badge with decorative dots
            SizedBox(
              width: 132,
              height: 132,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 108,
                    height: 108,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSuccess
                          ? (isDark
                              ? JebnahTokens.greenDarkTint
                              : JebnahTokens.greenLight)
                          : JebnahTokens.rose.withValues(alpha: 0.12),
                    ),
                  ),
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSuccess ? JebnahTokens.green : JebnahTokens.rose,
                    ),
                    child: Icon(
                      isSuccess ? Icons.check_rounded : Icons.close_rounded,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  if (isSuccess) ...[
                    Positioned(
                      top: 10,
                      right: 22,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: JebnahTokens.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 22,
                      left: 14,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white70 : JebnahTokens.navyMid,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 14,
                      left: 24,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: JebnahTokens.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 24,
                      right: 12,
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white60 : JebnahTokens.navyMid,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),

            Text(
              getTranslated(
                isSuccess
                    ? 'order_received_success'
                    : (widget.status == 1 ? 'payment_failed' : 'payment_cancelled'),
                context,
              ),
              textAlign: TextAlign.center,
              style: poppinsExtraBold.copyWith(
                fontSize: 22,
                color: JebnahTokens.textPrimary(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              getTranslated('order_received_subtitle', context),
              textAlign: TextAlign.center,
              style: poppinsRegular.copyWith(
                fontSize: 13.5,
                height: 1.5,
                color: JebnahTokens.textMuted(context),
              ),
            ),
            const SizedBox(height: 24),

            if (isSuccess) ...[
              // Order Summary Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: JebnahTokens.card(context),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: JebnahTokens.border(context),
                  ),
                ),
                child: Column(
                  children: [
                    if (orderIdStr.isNotEmpty && orderIdStr != 'null')
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            getTranslated('order_id', context),
                            style: poppinsRegular.copyWith(
                              fontSize: 13.5,
                              color: JebnahTokens.textMuted(context),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: orderIdStr));
                              showCustomSnackBarHelper(
                                getTranslated('copied_to_clipboard', context),
                                isError: false,
                              );
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '#$orderIdStr',
                                  style: poppinsBold.copyWith(
                                    fontSize: 14,
                                    color: JebnahTokens.textPrimary(context),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                JebnahIcon(
                                  JebnahIcons.copyLine,
                                  size: 16,
                                  color: JebnahTokens.textMuted(context),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          getTranslated('payment_method', context),
                          style: poppinsRegular.copyWith(
                            fontSize: 13.5,
                            color: JebnahTokens.textMuted(context),
                          ),
                        ),
                        Text(
                          paymentStr,
                          style: poppinsSemiBold.copyWith(
                            fontSize: 13.5,
                            color: JebnahTokens.textPrimary(context),
                          ),
                        ),
                      ],
                    ),
                    if (paidAmount > 0) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Divider(
                          height: 1,
                          color: JebnahTokens.border(context),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            getTranslated('total_amount', context),
                            style: poppinsBold.copyWith(
                              fontSize: 14.5,
                              color: JebnahTokens.textPrimary(context),
                            ),
                          ),
                          CustomDirectionalityWidget(
                            child: Text(
                              PriceConverterHelper.convertPrice(
                                context,
                                paidAmount,
                              ),
                              style: poppinsExtraBold.copyWith(
                                fontSize: 17,
                                color: JebnahTokens.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              if (addressStr != null && addressStr.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? JebnahTokens.navyCardDark
                        : JebnahTokens.surface(context),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      JebnahIcon(
                        JebnahIcons.locationLine,
                        size: 18,
                        color: JebnahTokens.textMuted(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${getTranslated('delivered_to', context)} $addressStr',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: poppinsRegular.copyWith(
                            fontSize: 12.5,
                            color: JebnahTokens.textPrimary(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],

            if (isSuccess &&
                Provider.of<AuthProvider>(context, listen: false).isLoggedIn() &&
                (splashProvider.configModel?.loyaltyPointStatus ?? false) &&
                !loyaltyPoints.isNaN &&
                !loyaltyPoints.isInfinite &&
                loyaltyPoints > 0) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? JebnahTokens.greenDarkTint
                      : JebnahTokens.greenLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${getTranslated('congratulations', context)}! ${getTranslated('you_have_earned', context)} ${loyaltyPoints.floor()} ${getTranslated('points_it_will_add_to', context)}',
                  textAlign: TextAlign.center,
                  style: poppinsSemiBold.copyWith(
                    fontSize: 13,
                    color: JebnahTokens.green,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 28),

            if (isSuccess) ...[
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final int? parsedId = int.tryParse(orderIdStr);
                    if (parsedId != null) {
                      RouteHelper.getOrderTrackingRoute(
                        parsedId,
                        null,
                        action: RouteAction.pushNamedAndRemoveUntil,
                      );
                    } else {
                      splashProvider.setPageIndex(0);
                      RouteHelper.getMainRoute(
                        action: RouteAction.pushNamedAndRemoveUntil,
                      );
                    }
                  },
                  icon: const JebnahIcon(
                    JebnahIcons.truckLine,
                    size: 18,
                    color: Colors.white,
                  ),
                  label: Text(
                    getTranslated('track_order_status', context),
                    style: poppinsBold.copyWith(
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isDark ? JebnahTokens.green : JebnahTokens.navyMid,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () {
                  splashProvider.setPageIndex(0);
                  RouteHelper.getMainRoute(
                    action: RouteAction.pushNamedAndRemoveUntil,
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: JebnahTokens.border(context),
                    width: 1.3,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: Text(
                  getTranslated('back_home', context),
                  style: poppinsBold.copyWith(
                    fontSize: 15,
                    color: JebnahTokens.textPrimary(context),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
