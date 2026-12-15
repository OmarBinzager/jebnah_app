import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/models/config_model.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../features/order/domain/models/order_details_model.dart';
import '../../../features/order/domain/models/order_model.dart';
import '../../../features/order/widgets/ordered_product_variation_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/date_converter_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/order_constants.dart';
import '../../../utill/styles.dart';

/// Shared colored status pill used in Orders list, Order Details, and Order Tracking.
class OrderStatusBadge extends StatelessWidget {
  final String? status;

  const OrderStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final bool isDelivered = status == OrderConstants.delivered;
    final bool isCanceled =
        status == OrderConstants.canceled ||
        status == OrderConstants.failed ||
        status == OrderConstants.returned;

    final Color bgColor;
    final Color fgColor;
    final IconData? icon;

    if (isDelivered) {
      bgColor = JebnahTokens.greenTint(context);
      fgColor = JebnahTokens.green;
      icon = Icons.check_rounded;
    } else if (isCanceled) {
      bgColor = JebnahTokens.rose.withValues(alpha: 0.12);
      fgColor = JebnahTokens.rose;
      icon = Icons.close_rounded;
    } else {
      bgColor = JebnahTokens.isDark(context)
          ? JebnahTokens.amberDarkTint
          : JebnahTokens.amberTint;
      fgColor = JebnahTokens.amber;
      icon = null;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Icon(icon, size: 14, color: fgColor)
          else
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: fgColor, shape: BoxShape.circle),
            ),
          const SizedBox(width: 5),
          Text(
            getTranslated(status ?? 'pending', context),
            style: poppinsSemiBold.copyWith(
              fontSize: Dimensions.fontSizeExtraSmall,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared Navy radial gradient hero banner for Live Order Tracking & Order Details.
class OrderHeroBannerCard extends StatelessWidget {
  final OrderModel track;
  final ConfigModel? config;

  const OrderHeroBannerCard({
    super.key,
    required this.track,
    this.config,
  });

  @override
  Widget build(BuildContext context) {
    final String? deliveryDate = track.deliveryDate ?? track.date;
    final String? address = track.deliveryAddress?.address;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: JebnahTokens.brandRadialGradient,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: JebnahTokens.green,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    getTranslated('track_order_hero_title', context),
                    style: poppinsBold.copyWith(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              if (deliveryDate != null && deliveryDate.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: JebnahTokens.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    DateConverterHelper.isoStringToLocalDateOnly(deliveryDate),
                    style: poppinsSemiBold.copyWith(
                      fontSize: Dimensions.fontSizeExtraSmall,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            getTranslated('track_order_hero_sub', context),
            style: poppinsRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            getTranslated('live_tracking', context),
            style: poppinsBold.copyWith(
              fontSize: 22,
              color: JebnahTokens.green,
            ),
          ),
          if (address != null && address.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.pin_drop_outlined,
                    size: 16,
                    color: JebnahTokens.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      address,
                      style: poppinsRegular.copyWith(
                        fontSize: Dimensions.fontSizeExtraSmall,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Shared vertical Shipment Status & Timeline Card reused between Track Order & Order Details.
class OrderStatusTimelineCard extends StatelessWidget {
  final OrderModel track;
  final int activeStep;
  final bool isOrderFailed;

  const OrderStatusTimelineCard({
    super.key,
    required this.track,
    required this.activeStep,
    required this.isOrderFailed,
  });

  static int stepIndexForStatus(String? status) {
    switch (status) {
      case OrderConstants.pending:
        return 0;
      case OrderConstants.confirmed:
      case OrderConstants.processing:
        return 1;
      case OrderConstants.outForDelivery:
        return 2;
      case OrderConstants.delivered:
        return 3;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<_TimelineStepData> steps = [
      _TimelineStepData(
        title: getTranslated('order_placed', context),
        subtitle: track.createdAt != null
            ? DateConverterHelper.isoStringToLocalDateOnly(track.createdAt!)
            : null,
        icon: Icons.check_rounded,
      ),
      _TimelineStepData(
        title: getTranslated('preparing_your_order', context),
        subtitle: getTranslated('order_confirmed', context),
        icon: Icons.inventory_2_outlined,
      ),
      _TimelineStepData(
        title: getTranslated('out_for_delivery', context),
        subtitle: null,
        icon: Icons.local_shipping_outlined,
      ),
      _TimelineStepData(
        title: getTranslated('delivered', context),
        subtitle: null,
        icon: Icons.home_outlined,
      ),
    ];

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
            getTranslated('shipment_status_timeline', context),
            style: poppinsBold.copyWith(
              fontSize: Dimensions.fontSizeLarge,
              color: JebnahTokens.textPrimary(context),
            ),
          ),
          const SizedBox(height: 16),

          if (isOrderFailed)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: JebnahTokens.rose.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.cancel_rounded,
                    color: JebnahTokens.rose,
                    size: 26,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      getTranslated(track.orderStatus ?? 'canceled', context),
                      style: poppinsBold.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: JebnahTokens.rose,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Column(
              children: List.generate(steps.length, (i) {
                final step = steps[i];
                final bool isCompleted = i < activeStep || activeStep == 3;
                final bool isCurrent = i == activeStep && activeStep < 3;
                final bool isLast = i == steps.length - 1;

                final Color circleColor = isCompleted
                    ? JebnahTokens.green
                    : isCurrent
                    ? (JebnahTokens.isDark(context)
                          ? JebnahTokens.green
                          : JebnahTokens.navyDark)
                    : JebnahTokens.surfaceMuted(context);
                final Color iconColor = (isCompleted || isCurrent)
                    ? Colors.white
                    : JebnahTokens.textMuted(context);

                final String badgeText = isCompleted
                    ? getTranslated('completed', context)
                    : isCurrent
                    ? getTranslated('in_execution', context)
                    : getTranslated('coming_soon', context);

                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: circleColor,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isCompleted ? Icons.check_rounded : step.icon,
                              size: 18,
                              color: iconColor,
                            ),
                          ),
                          if (!isLast)
                            Expanded(
                              child: Container(
                                width: 2,
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                color: isCompleted
                                    ? JebnahTokens.green
                                    : JebnahTokens.border(context),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      step.title,
                                      style: poppinsSemiBold.copyWith(
                                        fontSize: Dimensions.fontSizeDefault,
                                        color: (isCompleted || isCurrent)
                                            ? JebnahTokens.textPrimary(context)
                                            : JebnahTokens.textMuted(context),
                                      ),
                                    ),
                                    if (step.subtitle != null) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        step.subtitle!,
                                        style: poppinsRegular.copyWith(
                                          fontSize:
                                              Dimensions.fontSizeExtraSmall,
                                          color: JebnahTokens.textMuted(
                                            context,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isCompleted
                                      ? JebnahTokens.greenTint(context)
                                      : isCurrent
                                      ? JebnahTokens.surfaceMuted(context)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(14),
                                  border: (!isCompleted && !isCurrent)
                                      ? Border.all(
                                          color: JebnahTokens.border(context),
                                        )
                                      : null,
                                ),
                                child: Text(
                                  badgeText,
                                  style: poppinsSemiBold.copyWith(
                                    fontSize: 11,
                                    color: isCompleted
                                        ? JebnahTokens.green
                                        : isCurrent
                                        ? JebnahTokens.textPrimary(context)
                                        : JebnahTokens.textMuted(context),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}

/// Shared Order Items + Cost Breakdown Card reused between Track Order & Order Details.
class OrderItemsAndSummaryCard extends StatelessWidget {
  final List<OrderDetailsModel> items;
  final double itemsPrice;
  final double deliveryCharge;
  final double tax;
  final double discount;
  final double couponDiscount;
  final double extraDiscount;
  final double weightChargeAmount;
  final double total;
  final List<OrderPartialPayment> paymentList;

  const OrderItemsAndSummaryCard({
    super.key,
    required this.items,
    required this.itemsPrice,
    required this.deliveryCharge,
    required this.tax,
    required this.total,
    this.discount = 0,
    this.couponDiscount = 0,
    this.extraDiscount = 0,
    this.weightChargeAmount = 0,
    this.paymentList = const [],
  });

  @override
  Widget build(BuildContext context) {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );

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
            '${getTranslated('products_label', context)} (${items.length})',
            style: poppinsBold.copyWith(
              fontSize: Dimensions.fontSizeLarge,
              color: JebnahTokens.textPrimary(context),
            ),
          ),
          const SizedBox(height: 12),

          ...items.map((item) {
            final String img = item.resolvedImage ?? '';
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CustomImageWidget(
                      placeholder: Images.placeHolder,
                      image:
                          '${splashProvider.baseUrls?.productImageUrl}/$img',
                      width: 54,
                      height: 54,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.productDetails?.name ?? '',
                          style: poppinsSemiBold.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            color: JebnahTokens.textPrimary(context),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            OrderedProductVariationWidget(
                              orderDetailsModel: item,
                            ),
                            Text(
                              '${getTranslated('qty', context)}: ${item.quantity ?? 1}',
                              style: poppinsRegular.copyWith(
                                fontSize: Dimensions.fontSizeExtraSmall,
                                color: JebnahTokens.textMuted(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    PriceConverterHelper.convertPrice(
                      context,
                      (item.price ?? 0) * (item.quantity ?? 1),
                    ),
                    style: poppinsBold.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: JebnahTokens.textPrimary(context),
                    ),
                  ),
                ],
              ),
            );
          }),

          Divider(height: 20, color: JebnahTokens.border(context)),

          _SummaryRow(
            label: getTranslated('subtotal', context),
            value: PriceConverterHelper.convertPrice(context, itemsPrice),
          ),
          if (discount > 0) ...[
            const SizedBox(height: 6),
            _SummaryRow(
              label: getTranslated('discount', context),
              value:
                  '- ${PriceConverterHelper.convertPrice(context, discount)}',
              isHighlight: true,
            ),
          ],
          if (couponDiscount > 0) ...[
            const SizedBox(height: 6),
            _SummaryRow(
              label: getTranslated('coupon_discount', context),
              value:
                  '- ${PriceConverterHelper.convertPrice(context, couponDiscount)}',
              isHighlight: true,
            ),
          ],
          if (extraDiscount > 0) ...[
            const SizedBox(height: 6),
            _SummaryRow(
              label: getTranslated('extra_discount', context),
              value:
                  '- ${PriceConverterHelper.convertPrice(context, extraDiscount)}',
              isHighlight: true,
            ),
          ],
          const SizedBox(height: 6),
          _SummaryRow(
            label: getTranslated('delivery_fee', context),
            value: deliveryCharge == 0
                ? getTranslated('free', context)
                : PriceConverterHelper.convertPrice(context, deliveryCharge),
            isHighlight: deliveryCharge == 0,
          ),
          if (weightChargeAmount > 0) ...[
            const SizedBox(height: 6),
            _SummaryRow(
              label: getTranslated('extra_weight_charge', context),
              value: PriceConverterHelper.convertPrice(
                context,
                weightChargeAmount,
              ),
            ),
          ],
          if (tax > 0) ...[
            const SizedBox(height: 6),
            _SummaryRow(
              label: getTranslated('tax', context),
              value: PriceConverterHelper.convertPrice(context, tax),
            ),
          ],

          if (paymentList.isNotEmpty) ...[
            Divider(height: 20, color: JebnahTokens.border(context)),
            ...paymentList.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _SummaryRow(
                  label: getTranslated(p.paidWith ?? 'wallet', context),
                  value: PriceConverterHelper.convertPrice(
                    context,
                    p.paidAmount ?? 0,
                  ),
                ),
              ),
            ),
          ],

          Divider(height: 20, color: JebnahTokens.border(context)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                getTranslated('total_amount', context),
                style: poppinsBold.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
              Text(
                PriceConverterHelper.convertPrice(context, total),
                style: poppinsBold.copyWith(
                  fontSize: 17,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shared Customer Support Contact Card reused between Track Order & Order Details.
class OrderSupportBannerCard extends StatelessWidget {
  final String orderId;

  const OrderSupportBannerCard({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        RouteHelper.getChatRoute(
          orderId: orderId,
          profileImage: '',
          userName: '',
          senderType: 'admin',
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: JebnahTokens.card(context),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: JebnahTokens.border(context)),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: JebnahTokens.surfaceMuted(context),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: JebnahIcon(
                  JebnahIcons.headsetLine,
                  size: 20,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    getTranslated('having_issue_shipment', context),
                    style: poppinsRegular.copyWith(
                      fontSize: Dimensions.fontSizeExtraSmall,
                      color: JebnahTokens.textMuted(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    getTranslated('contact_customer_service', context),
                    style: poppinsBold.copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                      color: JebnahTokens.textPrimary(context),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: JebnahTokens.textMuted(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineStepData {
  final String title;
  final String? subtitle;
  final IconData icon;

  const _TimelineStepData({
    required this.title,
    this.subtitle,
    required this.icon,
  });
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlight;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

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
            color: isHighlight
                ? JebnahTokens.green
                : JebnahTokens.textPrimary(context),
          ),
        ),
      ],
    );
  }
}
