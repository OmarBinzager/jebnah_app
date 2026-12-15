import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/models/cart_model.dart';
import '../../../common/providers/product_provider.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../features/order/domain/models/order_model.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/order/widgets/order_shared_cards.dart';
import '../../../features/order/widgets/re_order_dialog_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/date_converter_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/order_constants.dart';
import '../../../utill/styles.dart';

class OrderItemWidget extends StatelessWidget {
  const OrderItemWidget({
    super.key,
    required this.orderList,
    required this.index,
  });

  final List<OrderModel>? orderList;
  final int index;

  bool _isActiveStatus(String? status) {
    return status != OrderConstants.delivered &&
        status != OrderConstants.canceled &&
        status != OrderConstants.failed &&
        status != OrderConstants.returned;
  }

  @override
  Widget build(BuildContext context) {
    final order = orderList![index];
    final bool isActive = _isActiveStatus(order.orderStatus);
    final bool isDelivered = order.orderStatus == OrderConstants.delivered;
    final bool isDesktop = ResponsiveHelper.isDesktop(context);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      hoverColor: Colors.transparent,
      onTap: () {
        RouteHelper.getOrderDetailsRoute('${order.id}', orderModel: order);
      },
      child: Container(
        padding: EdgeInsets.all(isDesktop ? 20 : 16),
        decoration: BoxDecoration(
          color: JebnahTokens.card(context),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: JebnahTokens.border(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Order ID & Status Pill
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#${order.id}',
                  style: poppinsBold.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: JebnahTokens.textPrimary(context),
                  ),
                ),
                OrderStatusBadge(status: order.orderStatus),
              ],
            ),
            const SizedBox(height: 12),

            // Middle Row: Quantity, Date & Box Thumbnail
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${order.totalQuantity ?? 1} ${getTranslated((order.totalQuantity ?? 1) == 1 ? 'item' : 'items', context)}',
                        style: poppinsSemiBold.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color: JebnahTokens.textPrimary(context),
                        ),
                      ),
                      if (order.updatedAt != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          DateConverterHelper.isoStringToLocalDateOnly(
                            order.updatedAt!,
                          ),
                          style: poppinsRegular.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            color: JebnahTokens.textMuted(context),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _StackedOrderImages(order: order),
              ],
            ),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: JebnahTokens.border(context)),
            ),

            // Bottom Row: Total Price & Action Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  PriceConverterHelper.convertPrice(
                    context,
                    order.orderAmount ?? 0,
                  ),
                  style: poppinsBold.copyWith(
                    fontSize: 16,
                    color: JebnahTokens.textPrimary(context),
                  ),
                ),
                if (order.orderType != 'pos')
                  _OrderActionButton(
                    order: order,
                    index: index,
                    isActive: isActive,
                    isDelivered: isDelivered,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderActionButton extends StatelessWidget {
  final OrderModel order;
  final int index;
  final bool isActive;
  final bool isDelivered;

  const _OrderActionButton({
    required this.order,
    required this.index,
    required this.isActive,
    required this.isDelivered,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) => Consumer<OrderProvider>(
        builder: (context, orderProvider, _) {
          final bool isReOrderAvailable =
              orderProvider.getReOrderIndex == null ||
              (orderProvider.getReOrderIndex != null &&
                  productProvider.product != null);

          if ((orderProvider.isLoading || productProvider.product == null) &&
              index == orderProvider.getReOrderIndex &&
              !isActive) {
            return const SizedBox(
              width: 24,
              height: 24,
              child: CustomLoaderWidget(color: JebnahTokens.green),
            );
          }

          if (isActive) {
            return ElevatedButton.icon(
              onPressed: () {
                RouteHelper.getOrderTrackingRoute(order.id, null);
              },
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: JebnahTokens.isDark(context)
                    ? JebnahTokens.green
                    : JebnahTokens.navyDark,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              icon: const Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: Colors.white,
              ),
              label: Text(
                getTranslated('order_track', context),
                style: poppinsSemiBold.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: Colors.white,
                ),
              ),
            );
          }

          if (isDelivered) {
            return OutlinedButton(
              onPressed: () async {
                if (!orderProvider.isLoading && isReOrderAvailable) {
                  orderProvider.setReorderIndex = index;
                  final List<CartModel>? cartList = await orderProvider
                      .reorderProduct('${order.id}');
                  if (!context.mounted) return;
                  if (cartList != null && cartList.isNotEmpty) {
                    ResponsiveHelper().showDialogOrBottomSheet(
                      context,
                      const ReOrderDialogWidget(),
                    );
                  }
                }
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                side: BorderSide(color: JebnahTokens.border(context)),
              ),
              child: Text(
                getTranslated('re_order', context),
                style: poppinsSemiBold.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
            );
          }

          return TextButton.icon(
            onPressed: () {
              RouteHelper.getOrderDetailsRoute(
                '${order.id}',
                orderModel: order,
              );
            },
            icon: Text(
              getTranslated('view_details', context),
              style: poppinsSemiBold.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: JebnahTokens.textPrimary(context),
              ),
            ),
            label: Icon(
              Icons.arrow_forward_ios_rounded,
              size: 13,
              color: JebnahTokens.textMuted(context),
            ),
          );
        },
      ),
    );
  }
}

class _StackedOrderImages extends StatefulWidget {
  final OrderModel order;
  const _StackedOrderImages({required this.order});

  @override
  State<_StackedOrderImages> createState() => _StackedOrderImagesState();
}

class _StackedOrderImagesState extends State<_StackedOrderImages> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<OrderProvider>(
          context,
          listen: false,
        ).fetchOrderImagesIfNeeded(widget.order);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final String baseUrl = Provider.of<SplashProvider>(
          context,
          listen: false,
        ).baseUrls?.productImageUrl ??
        '';

    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        final List<String> images = orderProvider.getOrderImages(widget.order);

        if (images.isEmpty) {
          return Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: JebnahTokens.surfaceMuted(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: JebnahTokens.border(context)),
            ),
            child: Center(
              child: JebnahIcon(
                JebnahIcons.boxLine,
                size: 24,
                color: JebnahTokens.textPrimary(context),
              ),
            ),
          );
        }

        final int visibleCount = images.length > 3 ? 3 : images.length;
        final int extraCount = images.length > 3 ? images.length - 2 : 0;
        const double itemSize = 46;
        const double step = 16;
        final double totalWidth = itemSize + (visibleCount - 1) * step;

        return SizedBox(
          width: totalWidth,
          height: itemSize,
          child: Stack(
            clipBehavior: Clip.none,
            children: List.generate(visibleCount, (i) {
              final int reverseIdx = visibleCount - 1 - i;
              final bool isLastVisible = reverseIdx == visibleCount - 1;
              final String img = images[reverseIdx];

              return PositionedDirectional(
                start: reverseIdx * step,
                child: Container(
                  width: itemSize,
                  height: itemSize,
                  decoration: BoxDecoration(
                    color: JebnahTokens.surfaceMuted(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: JebnahTokens.card(context),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomImageWidget(
                          image: img.startsWith('http') ? img : '$baseUrl/$img',
                          width: itemSize,
                          height: itemSize,
                          fit: BoxFit.cover,
                        ),
                        if (isLastVisible && extraCount > 0)
                          Container(
                            color: Colors.black.withValues(alpha: 0.52),
                            alignment: Alignment.center,
                            child: Text(
                              '+$extraCount',
                              style: poppinsBold.copyWith(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
