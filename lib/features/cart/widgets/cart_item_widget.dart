import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../common/models/cart_model.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/providers/theme_provider.dart';
import '../../../common/widgets/custom_directionality_widget.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/custom_tooltip.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../features/cart/widgets/discounted_price_widget.dart';
import '../../../features/coupon/providers/coupon_provider.dart';
import '../../../features/product/widgets/variation_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';
import 'package:provider/provider.dart';

class CartItemWidget extends StatelessWidget {
  final ScrollController? scrollController;
  final CartModel cart;
  final int index;
  const CartItemWidget({
    super.key,
    required this.cart,
    required this.index,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final CartProvider cartProvider = Provider.of<CartProvider>(
      context,
      listen: false,
    );
    String? variationText = _getVariationValue();

    if (!ResponsiveHelper.isDesktop(context)) {
      return _buildMobileCartItem(context, cartProvider, variationText);
    }

    final GlobalKey<CustomTooltipState> tooltipKey =
        GlobalKey<CustomTooltipState>();

    return Container(
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: () {
          RouteHelper.getProductDetailsRoute(
            productId: cart.product?.id ?? cart.id,
            initialColorCode: cart.colorCode,
          );
        },
        child: Stack(
          children: [
            const Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              left: 0,
              child: Icon(Icons.delete, color: Colors.white, size: 50),
            ),
            Dismissible(
              key: UniqueKey(),
              onDismissed: (DismissDirection direction) {
                cartProvider.setExistData(null);
                Provider.of<CouponProvider>(
                  context,
                  listen: false,
                ).removeCouponData(false);
                cartProvider.removeItemFromCart(index, context);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: Dimensions.paddingSizeSmall,
                  horizontal: Dimensions.paddingSizeSmall,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.grey[Provider.of<ThemeProvider>(
                                context,
                              ).darkTheme
                              ? 900
                              : 200]!,
                      blurRadius: 5,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: ResponsiveHelper.isDesktop(context)
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  mainAxisAlignment: ResponsiveHelper.isDesktop(context)
                      ? MainAxisAlignment.spaceBetween
                      : MainAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(
                            context,
                          ).primaryColor.withValues(alpha: 0.05),
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: CustomImageWidget(
                          image:
                              '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.productImageUrl}/${cart.image}',
                          height: ResponsiveHelper.isDesktop(context)
                              ? 100
                              : 70,
                          width: ResponsiveHelper.isDesktop(context) ? 100 : 70,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),

                    !ResponsiveHelper.isDesktop(context)
                        ? Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cart.name!,
                                  style: poppinsMedium.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(
                                  height: Dimensions.paddingSizeExtraSmall,
                                ),

                                if ((variationText != null &&
                                        variationText.isNotEmpty) ||
                                    (cart.colorCode?.isNotEmpty ?? false))
                                  _buildVariationRow(context, variationText),

                                Text(
                                  '${cart.capacity} ${cart.unit}',
                                  style: poppinsMedium.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                    color: Theme.of(context).disabledColor,
                                  ),
                                ),
                                const SizedBox(
                                  height: Dimensions.paddingSizeExtraSmall,
                                ),

                                DiscountedPriceWidget(
                                  cart: cart,
                                  leadingText:
                                      '${getTranslated('unit', context)}: ',
                                ),

                                const SizedBox(
                                  height: Dimensions.paddingSizeExtraSmall,
                                ),

                                DiscountedPriceWidget(
                                  cart: cart,
                                  isUnitPrice: false,
                                  leadingText:
                                      '${getTranslated('total', context)}: ',
                                ),
                              ],
                            ),
                          )
                        : Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  flex: 6,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cart.name ?? '',
                                        style: poppinsRegular.copyWith(
                                          fontSize: Dimensions.fontSizeDefault,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(
                                        height:
                                            Dimensions.paddingSizeExtraSmall,
                                      ),

                                      if ((variationText != null &&
                                              variationText.isNotEmpty) ||
                                          (cart.colorCode?.isNotEmpty ?? false))
                                        _buildVariationRow(context, variationText),

                                      DiscountedPriceWidget(
                                        cart: cart,
                                        leadingText:
                                            '${getTranslated('unit', context)}: ',
                                      ),
                                      const SizedBox(
                                        height:
                                            Dimensions.paddingSizeExtraSmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                  width: Dimensions.paddingSizeLarge,
                                ),

                                Expanded(
                                  flex: 4,
                                  child: Row(
                                    children: [
                                      Text(
                                        '${cart.capacity} ${cart.unit}',
                                        style: poppinsMedium.copyWith(
                                          fontSize: Dimensions.fontSizeDefault,
                                          color: Theme.of(
                                            context,
                                          ).disabledColor,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: Dimensions.paddingSizeDefault,
                                      ),

                                      DiscountedPriceWidget(
                                        cart: cart,
                                        isUnitPrice: false,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                  width: Dimensions.paddingSizeSmall,
                                ),
                              ],
                            ),
                          ),

                    RotatedBox(
                      quarterTurns: ResponsiveHelper.isMobile() ? 0 : 1,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeExtraSmall,
                          vertical: Dimensions.paddingSizeExtraSmall,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).disabledColor.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomTooltip(
                              scrollController: scrollController,
                              key: tooltipKey,
                              title: getTranslated('warning', context),
                              description:
                                  (cart.product!.maximumOrderQuantity == null ||
                                      cart.quantity! >=
                                          cart.product!.maximumOrderQuantity!)
                                  ? '${getTranslated('you_cant_add_more_than', context)} ${cart.product!.maximumOrderQuantity!} '
                                        '${getTranslated(cart.product!.maximumOrderQuantity! > 1 ? 'items' : 'item', context)}'
                                  : '${getTranslated('there_is_nt_enough_quantity_on_stock', context)} ${getTranslated('only', context)} ${cart.stock} ${getTranslated('is_available', context)}',
                              toolTipGap:
                                  (cart.product!.maximumOrderQuantity == null ||
                                      cart.quantity! >=
                                          cart.product!.maximumOrderQuantity!)
                                  ? 15
                                  : 25,
                              leftOffset: -45,
                              leadingIcon: Icons.warning,
                              iconColor: Colors.orange,
                              placement: TooltipPlacement.top,
                              tailPosition: TooltipTailPosition.start,
                              backgroundColor: Colors.orange.withValues(
                                alpha: 0.08,
                              ),
                              child: InkWell(
                                onTap: () {
                                  if (cart.product!.maximumOrderQuantity ==
                                          null ||
                                      cart.quantity! <
                                          cart.product!.maximumOrderQuantity!) {
                                    if (cart.quantity! < cart.stock!) {
                                      Provider.of<CouponProvider>(
                                        context,
                                        listen: false,
                                      ).removeCouponData(false);
                                      cartProvider.setCartQuantity(
                                        true,
                                        index,
                                        showMessage: false,
                                        context: context,
                                      );
                                    } else {
                                      ResponsiveHelper.isDesktop(context)
                                          ? tooltipKey.currentState
                                                ?.showTooltip(context)
                                          : showCustomSnackBarHelper(
                                              '${getTranslated('there_is_nt_enough_quantity_on_stock', context)} ${getTranslated('only', context)} ${cart.stock} '
                                              '${getTranslated('is_available', context)}',
                                              snackBarStatus:
                                                  SnackBarStatus.info,
                                            );
                                    }
                                  } else {
                                    ResponsiveHelper.isDesktop(context)
                                        ? tooltipKey.currentState?.showTooltip(
                                            context,
                                          )
                                        : showCustomSnackBarHelper(
                                            '${getTranslated('you_cant_add_more_than', context)} ${cart.product!.maximumOrderQuantity} '
                                            '${getTranslated(cart.product!.maximumOrderQuantity! > 1 ? 'items' : 'item', context)}',
                                          );
                                  }
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: EdgeInsets.all(
                                    Dimensions.paddingSizeExtraSmall,
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    size: 12,
                                    color: Theme.of(context).cardColor,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: ResponsiveHelper.isMobile()
                                  ? Dimensions.paddingSizeExtraSmall
                                  : Dimensions.paddingSizeSmall,
                            ),

                            RotatedBox(
                              quarterTurns: ResponsiveHelper.isMobile() ? 0 : 3,
                              child: Text(
                                cart.quantity.toString(),
                                style: poppinsSemiBold.copyWith(
                                  fontSize: Dimensions.fontSizeExtraLarge,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: ResponsiveHelper.isMobile()
                                  ? Dimensions.paddingSizeExtraSmall
                                  : Dimensions.paddingSizeSmall,
                            ),

                            RotatedBox(
                              quarterTurns: ResponsiveHelper.isMobile() ? 0 : 1,
                              child:
                                  (ResponsiveHelper.isDesktop(context) &&
                                      cart.quantity == 1)
                                  ? Padding(
                                      padding: const EdgeInsets.only(
                                        left: Dimensions.paddingSizeSmall,
                                      ),
                                      child: IconButton(
                                        onPressed: () {
                                          cartProvider.removeItemFromCart(
                                            index,
                                            context,
                                          );
                                          cartProvider.setExistData(null);
                                        },
                                        icon: const RotatedBox(
                                          quarterTurns: 2,
                                          child: Icon(
                                            CupertinoIcons.delete,
                                            color: Colors.red,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    )
                                  : InkWell(
                                      onTap: () {
                                        Provider.of<CouponProvider>(
                                          context,
                                          listen: false,
                                        ).removeCouponData(false);
                                        if (cart.quantity! > 1) {
                                          cartProvider.setCartQuantity(
                                            false,
                                            index,
                                            showMessage: false,
                                            context: context,
                                          );
                                        } else if (cart.quantity == 1) {
                                          cartProvider.removeItemFromCart(
                                            index,
                                            context,
                                          );
                                          cartProvider.setExistData(null);
                                        }
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).canvasColor,
                                          shape: BoxShape.circle,
                                        ),
                                        padding: EdgeInsets.all(
                                          Dimensions.paddingSizeExtraSmall,
                                        ),
                                        child: Icon(
                                          Icons.remove,
                                          size: 12,
                                          color: Theme.of(
                                            context,
                                          ).disabledColor,
                                        ),
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVariationRow(BuildContext context, String? variationText) {
    final Color? swatchColor = VariationWidget.parseHexColor(cart.colorCode);
    final String label = variationText?.trim() ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${getTranslated('variation', context)}: ',
            style: poppinsRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
            ),
          ),
          if (swatchColor != null) ...[
            Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: swatchColor,
                border: Border.all(color: Colors.black26, width: 0.7),
              ),
            ),
            const SizedBox(width: 4),
          ],
          if (label.isNotEmpty)
            Flexible(
              child: Text(
                label,
                style: poppinsRegular.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: Theme.of(context).disabledColor,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }

  String? _getVariationValue() {
    final String varType = cart.variation?.type?.trim() ?? '';
    final String colorLabel = cart.colorName?.trim() ?? '';
    if (varType.isEmpty) {
      return colorLabel.isNotEmpty && colorLabel != cart.colorCode ? colorLabel : null;
    }

    final List<String> variationTypes = varType.split('-');
    final choices = cart.product?.choiceOptions ?? [];
    if (variationTypes.isNotEmpty && variationTypes.length == choices.length) {
      final List<String> parts = [];
      for (int i = 0; i < choices.length; i++) {
        parts.add('${choices[i].title} - ${variationTypes[i]}');
      }
      return parts.join(', ');
    }

    return varType;
  }

  Widget _buildMobileCartItem(
    BuildContext context,
    CartProvider cartProvider,
    String? variationText,
  ) {
    final bool isDark = JebnahTokens.isDark(context);
    final double unitPrice =
        (cart.discountedPrice ?? cart.price ?? 0).toDouble();
    final double totalItemPrice = unitPrice * (cart.quantity ?? 1);
    final Color? swatchColor = VariationWidget.parseHexColor(cart.colorCode);

    return Dismissible(
      key: ValueKey('cart_item_${cart.id}_${cart.variation?.type}_$index'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: AlignmentDirectional.centerEnd,
        decoration: BoxDecoration(
          color: JebnahTokens.rose.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const JebnahIcon(
          JebnahIcons.trashLine,
          color: JebnahTokens.rose,
          size: 24,
        ),
      ),
      onDismissed: (_) {
        cartProvider.setExistData(null);
        Provider.of<CouponProvider>(
          context,
          listen: false,
        ).removeCouponData(false);
        cartProvider.removeItemFromCart(index, context);
      },
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          RouteHelper.getProductDetailsRoute(
            productId: cart.product?.id ?? cart.id,
            initialColorCode: cart.colorCode,
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Product Image with floating Trash button
              SizedBox(
                width: 94,
                height: 94,
                child: Stack(
                  children: [
                    Container(
                      width: 94,
                      height: 94,
                      decoration: BoxDecoration(
                        color: isDark
                            ? JebnahTokens.navyCardDark
                            : JebnahTokens.surface(context),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: JebnahTokens.border(context)
                              .withValues(alpha: 0.55),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: CustomImageWidget(
                          image:
                              '${Provider.of<SplashProvider>(context, listen: false).baseUrls?.productImageUrl}/${cart.image}',
                          height: 94,
                          width: 94,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      bottom: 6,
                      start: 6,
                      child: InkWell(
                        onTap: () {
                          cartProvider.setExistData(null);
                          Provider.of<CouponProvider>(
                            context,
                            listen: false,
                          ).removeCouponData(false);
                          cartProvider.removeItemFromCart(index, context);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: isDark
                                ? JebnahTokens.navySurfaceDark
                                : Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.10),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: JebnahIcon(
                              JebnahIcons.trashLine,
                              size: 14,
                              color: JebnahTokens.rose,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),

              // Product Info + Price + Stepper
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cart.name ?? '',
                      style: poppinsBold.copyWith(
                        fontSize: 14,
                        height: 1.3,
                        color: JebnahTokens.textPrimary(context),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),

                    if ((variationText != null && variationText.isNotEmpty) ||
                        swatchColor != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: JebnahTokens.surface(context),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (swatchColor != null) ...[
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: swatchColor,
                                  border: Border.all(
                                    color: JebnahTokens.border(context),
                                    width: 0.8,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                            ],
                            Flexible(
                              child: Text(
                                variationText ?? '',
                                style: poppinsRegular.copyWith(
                                  fontSize: 11.5,
                                  color: JebnahTokens.textMuted(context),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            JebnahIcon(
                              JebnahIcons.editLine,
                              size: 11,
                              color: JebnahTokens.textMuted(context),
                            ),
                          ],
                        ),
                      ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomDirectionalityWidget(
                          child: Text(
                            PriceConverterHelper.convertPrice(
                              context,
                              totalItemPrice,
                            ),
                            style: poppinsExtraBold.copyWith(
                              fontSize: 15.5,
                              color: JebnahTokens.textPrimary(context),
                            ),
                          ),
                        ),

                        // Horizontal - [qty] + Stepper
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _StepperCircleButton(
                              icon: Icons.remove,
                              onTap: () {
                                Provider.of<CouponProvider>(
                                  context,
                                  listen: false,
                                ).removeCouponData(false);
                                if ((cart.quantity ?? 1) > 1) {
                                  cartProvider.setCartQuantity(
                                    false,
                                    index,
                                    showMessage: false,
                                    context: context,
                                  );
                                } else {
                                  cartProvider.removeItemFromCart(
                                    index,
                                    context,
                                  );
                                  cartProvider.setExistData(null);
                                }
                              },
                            ),
                            Container(
                              constraints: const BoxConstraints(minWidth: 32),
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: JebnahTokens.surface(context),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${cart.quantity ?? 1}',
                                textAlign: TextAlign.center,
                                style: poppinsBold.copyWith(
                                  fontSize: 13,
                                  color: JebnahTokens.textPrimary(context),
                                ),
                              ),
                            ),
                            _StepperCircleButton(
                              icon: Icons.add,
                              onTap: () {
                                final int? maxOrderQty =
                                    cart.product?.maximumOrderQuantity;
                                if (maxOrderQty == null ||
                                    (cart.quantity ?? 0) < maxOrderQty) {
                                  if ((cart.quantity ?? 0) <
                                      (cart.stock ?? 0)) {
                                    Provider.of<CouponProvider>(
                                      context,
                                      listen: false,
                                    ).removeCouponData(false);
                                    cartProvider.setCartQuantity(
                                      true,
                                      index,
                                      showMessage: false,
                                      context: context,
                                    );
                                  } else {
                                    showCustomSnackBarHelper(
                                      '${getTranslated('there_is_nt_enough_quantity_on_stock', context)} ${getTranslated('only', context)} ${cart.stock} ${getTranslated('is_available', context)}',
                                      snackBarStatus: SnackBarStatus.info,
                                    );
                                  }
                                } else {
                                  showCustomSnackBarHelper(
                                    '${getTranslated('you_cant_add_more_than', context)} $maxOrderQty ${getTranslated(maxOrderQty > 1 ? 'items' : 'item', context)}',
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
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
}

class _StepperCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepperCircleButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: JebnahTokens.textPrimary(context).withValues(alpha: 0.7),
            width: 1.3,
          ),
        ),
        child: Icon(
          icon,
          size: 15,
          color: JebnahTokens.textPrimary(context),
        ),
      ),
    );
  }
}
