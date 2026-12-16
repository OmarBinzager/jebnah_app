import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/models/cart_model.dart';
import '../../../common/models/config_model.dart';
import '../../../common/models/product_model.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/widgets/custom_directionality_widget.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/custom_app_bar_widget.dart';
import '../../../features/address/domain/models/address_model.dart';
import '../../../features/address/providers/location_provider.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/cart/widgets/cart_product_list_widget.dart';
import '../../../features/cart/widgets/free_delivery_progressbar_widget.dart';
import '../../../features/checkout/widgets/add_address_dialog.dart';
import '../../../features/checkout/widgets/jebnah_delivery_options_widget.dart';
import '../../../features/coupon/providers/coupon_provider.dart';
import '../../../features/home/widgets/dynamic_banner_widget.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../features/wishlist/providers/wishlist_provider.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/styles.dart';

class MobileCartView extends StatelessWidget {
  final double subTotal;
  final ConfigModel? configModel;
  final double itemPrice;
  final double total;
  final bool isFreeDelivery;
  final double discount;
  final double tax;
  final double weight;

  const MobileCartView({
    super.key,
    required this.subTotal,
    required this.configModel,
    required this.itemPrice,
    required this.total,
    required this.isFreeDelivery,
    required this.discount,
    required this.tax,
    required this.weight,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);
    final CartProvider cartProvider = Provider.of<CartProvider>(context);
    final bool hasItems = cartProvider.cartList.isNotEmpty;
    final int totalQty = cartProvider.getTotalCartQuantity();

    return Container(
      color: JebnahTokens.background(context),
      child: Column(
        children: [
          // Top Header
          SizedBox(
            height: 57 + MediaQuery.paddingOf(context).top,
            child: CustomAppBarWidget(
              title: getTranslated('cart', context),
              isCenter: false,
              isBackButtonExist: Navigator.of(context).canPop(),
              titleBadge: totalQty > 0
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: const BoxDecoration(
                        color: JebnahTokens.green,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$totalQty',
                        style: poppinsBold.copyWith(
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : null,
            ),
          ),

          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
                  _DeliveryAddressCard(),
                  const SizedBox(height: 16),

                  if (!hasItems)
                    _EmptyCartSection()
                  else ...[
                    const CartProductListWidget(),
                    const SizedBox(height: 6),
                    _AddMoreProductsButton(),
                    const SizedBox(height: 16),
                    JebnahDeliveryOptionsWidget(
                      orderAmount: itemPrice,
                      discount: discount,
                      freeDeliveryType: isFreeDelivery ? 'free_delivery' : '',
                    ),
                    const SizedBox(height: 12),
                    const DynamicBannerWidget(section: 'cart_page'),
                  ],

                  // "From Your Wishlist" quick-add section
                  _WishlistQuickAddSection(),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Sticky Bottom Bar
          Container(
            decoration: BoxDecoration(
              color: isDark ? JebnahTokens.navySurfaceDark : Colors.white,
              border: Border(
                top: BorderSide(
                  color: JebnahTokens.border(context).withValues(alpha: 0.65),
                  width: 0.8,
                ),
              ),
              boxShadow: JebnahTokens.bottomNavShadow(context),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasItems)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Consumer<CouponProvider>(
                        builder: (context, couponProvider, _) {
                          return FreeDeliveryProgressBarWidget(
                            subTotal: couponProvider.coupon?.couponType ==
                                    'free_delivery'
                                ? (configModel?.freeDeliveryOverAmount ??
                                    subTotal)
                                : subTotal,
                            configModel: configModel,
                          );
                        },
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    child: Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: hasItems
                                  ? () => _proceedToCheckout(context)
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: hasItems
                                    ? (isDark
                                        ? JebnahTokens.green
                                        : JebnahTokens.navyMid)
                                    : JebnahTokens.textMuted(context)
                                        .withValues(alpha: 0.35),
                                disabledBackgroundColor:
                                    JebnahTokens.textMuted(context)
                                        .withValues(alpha: 0.35),
                                foregroundColor: Colors.white,
                                disabledForegroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                              child: Text(
                                getTranslated('proceed_to_checkout', context),
                                style: poppinsBold.copyWith(
                                  fontSize: 15,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              getTranslated('total', context),
                              style: poppinsRegular.copyWith(
                                fontSize: 12,
                                color: JebnahTokens.textMuted(context),
                              ),
                            ),
                            CustomDirectionalityWidget(
                              child: Text(
                                PriceConverterHelper.convertPrice(
                                  context,
                                  hasItems ? total : 0.0,
                                ),
                                style: poppinsExtraBold.copyWith(
                                  fontSize: 18,
                                  color: JebnahTokens.textPrimary(context),
                                ),
                              ),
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
        ],
      ),
    );
  }

  void _proceedToCheckout(BuildContext context) {
    try {
      final authProvider = Provider.of<AuthProvider>(
        context,
        listen: false,
      );
      if (!authProvider.isLoggedIn()) {
        RouteHelper.getLoginRoute();
        return;
      }

      if (itemPrice < (configModel?.minimumOrderValue ?? 0)) {
        showCustomSnackBarHelper(
          '${getTranslated('minimum_order_amount_is', context)} ${PriceConverterHelper.convertPrice(context, configModel?.minimumOrderValue)}, ${getTranslated('you_have', context)} ${PriceConverterHelper.convertPrice(context, itemPrice)} ${getTranslated('in_your_cart_please_add_more_item', context)}',
          isError: true,
        );
        return;
      }

      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final couponProvider = Provider.of<CouponProvider>(context, listen: false);
      String? orderType = orderProvider.orderType;

      RouteHelper.getCheckoutRoute(
        total,
        tax,
        discount,
        couponProvider.discount ?? 0.0,
        (orderType == null || orderType.isEmpty || orderType == 'null')
            ? 'delivery'
            : orderType,
        couponProvider.coupon?.code ?? '',
        isFreeDelivery ? 'free_delivery' : '',
        weight,
      );
    } catch (e, stack) {
      debugPrint('Proceed to checkout error: $e\n$stack');
      showCustomSnackBarHelper(
        getTranslated('something_went_wrong', context),
        isError: true,
      );
    }
  }
}

class _DeliveryAddressCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);

    return Consumer2<LocationProvider, OrderProvider>(
      builder: (context, locationProvider, orderProvider, _) {
        final List<AddressModel>? list = locationProvider.addressList;
        AddressModel? selected;
        if (list != null && list.isNotEmpty) {
          final int idx = (orderProvider.addressIndex >= 0 &&
                  orderProvider.addressIndex < list.length)
              ? orderProvider.addressIndex
              : 0;
          selected = list[idx];
        }

        final String addressText = selected?.address?.trim().isNotEmpty == true
            ? selected!.address!
            : getTranslated('no_address_selected_tap', context);

        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openAddressPicker(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isDark
                  ? JebnahTokens.navyCardDark
                  : JebnahTokens.surface(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: JebnahTokens.border(context).withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        getTranslated('delivery_address', context),
                        style: poppinsBold.copyWith(
                          fontSize: 13.5,
                          color: JebnahTokens.textPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        addressText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: poppinsRegular.copyWith(
                          fontSize: 12,
                          color: JebnahTokens.textMuted(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isDark ? JebnahTokens.green : JebnahTokens.navyMid,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: JebnahIcon(
                      JebnahIcons.editLine,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openAddressPicker(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isLoggedIn()) {
      RouteHelper.getLoginRoute();
      return;
    }
    showDialog(
      context: context,
      builder: (_) => const AddAddressDialogWidget(),
    );
  }
}

class _EmptyCartSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? JebnahTokens.navyCardDark : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  JebnahIcon(
                    JebnahIcons.bagLine,
                    size: 46,
                    color: JebnahTokens.textPrimary(context),
                  ),
                  PositionedDirectional(
                    top: 28,
                    end: 28,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: JebnahTokens.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              getTranslated('cart_empty_title', context),
              textAlign: TextAlign.center,
              style: poppinsBold.copyWith(
                fontSize: 17,
                color: JebnahTokens.textPrimary(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              getTranslated('cart_empty_subtitle', context),
              textAlign: TextAlign.center,
              style: poppinsRegular.copyWith(
                fontSize: 13,
                color: JebnahTokens.textMuted(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddMoreProductsButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Provider.of<SplashProvider>(context, listen: false).setPageIndex(0);
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: JebnahTokens.border(context),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_rounded,
              size: 18,
              color: JebnahTokens.textPrimary(context),
            ),
            const SizedBox(width: 6),
            Text(
              getTranslated('add_more_products', context),
              style: poppinsSemiBold.copyWith(
                fontSize: 13.5,
                color: JebnahTokens.textPrimary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WishlistQuickAddSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);

    return Consumer2<WishListProvider, CartProvider>(
      builder: (context, wishProvider, cartProvider, _) {
        final List<Product> allWish = wishProvider.wishList ?? [];
        if (allWish.isEmpty) return const SizedBox.shrink();

        final Set<int?> cartProductIds =
            cartProvider.cartList.map((e) => e.id).toSet();
        final List<Product> suggestions = allWish
            .where((p) => !cartProductIds.contains(p.id))
            .take(4)
            .toList();

        if (suggestions.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Divider(
              color: JebnahTokens.border(context).withValues(alpha: 0.6),
              height: 1,
            ),
            const SizedBox(height: 16),
            Text(
              getTranslated('from_your_wishlist', context),
              style: poppinsBold.copyWith(
                fontSize: 16,
                color: JebnahTokens.textPrimary(context),
              ),
            ),
            const SizedBox(height: 12),
            ...suggestions.map((product) {
              final double basePrice = (product.price ?? 0).toDouble();
              final double finalPrice =
                  PriceConverterHelper.convertWithDiscount(
                        basePrice,
                        product.discount,
                        product.discountType,
                      ) ??
                      basePrice;
              final String image =
                  (product.image != null && product.image!.isNotEmpty)
                      ? product.image!.first
                      : '';

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => RouteHelper.getProductDetailsRoute(
                    productId: product.id,
                  ),
                  child: Row(
                    children: [
                      // Product Thumbnail + Trash
                      SizedBox(
                        width: 84,
                        height: 84,
                        child: Stack(
                          children: [
                            Container(
                              width: 84,
                              height: 84,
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
                                      '${Provider.of<SplashProvider>(context, listen: false).baseUrls?.productImageUrl}/$image',
                                  width: 84,
                                  height: 84,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            PositionedDirectional(
                              bottom: 5,
                              start: 5,
                              child: InkWell(
                                onTap: () => wishProvider.removeFromWishList(
                                  product,
                                  context,
                                ),
                                child: Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? JebnahTokens.navySurfaceDark
                                        : Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.10),
                                        blurRadius: 5,
                                      ),
                                    ],
                                  ),
                                  child: const Center(
                                    child: JebnahIcon(
                                      JebnahIcons.trashLine,
                                      size: 13,
                                      color: JebnahTokens.rose,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Name & Price
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: poppinsBold.copyWith(
                                fontSize: 13.5,
                                color: JebnahTokens.textPrimary(context),
                              ),
                            ),
                            const SizedBox(height: 6),
                            CustomDirectionalityWidget(
                              child: Text(
                                PriceConverterHelper.convertPrice(
                                  context,
                                  finalPrice,
                                ),
                                style: poppinsExtraBold.copyWith(
                                  fontSize: 15,
                                  color: JebnahTokens.textPrimary(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),

                      // 1-tap Add to Cart button
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _quickAddToCart(context, product),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: isDark
                                ? JebnahTokens.greenDarkTint
                                : JebnahTokens.greenLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(
                            child: JebnahIcon(
                              JebnahIcons.bagAddLine,
                              size: 20,
                              color: JebnahTokens.green,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  void _quickAddToCart(BuildContext context, Product product) {
    final bool hasVariations =
        (product.variations != null && product.variations!.isNotEmpty) ||
            (product.choiceOptions != null &&
                product.choiceOptions!.isNotEmpty);

    if (hasVariations) {
      RouteHelper.getProductDetailsRoute(productId: product.id);
      return;
    }

    final int stock = product.totalStock ?? 0;
    if (stock <= 0) {
      showCustomSnackBarHelper(
        getTranslated('out_of_stock', context),
        isError: true,
      );
      return;
    }

    final double basePrice = (product.price ?? 0).toDouble();
    final double finalPrice = PriceConverterHelper.convertWithDiscount(
          basePrice,
          product.discount,
          product.discountType,
        ) ??
        basePrice;
    final String image =
        (product.image != null && product.image!.isNotEmpty)
            ? product.image!.first
            : '';

    final CartModel cartModel = CartModel(
      product.id,
      image,
      product.name,
      basePrice,
      finalPrice,
      1,
      null,
      basePrice - finalPrice,
      finalPrice -
          (PriceConverterHelper.convertWithDiscount(
                finalPrice,
                product.tax,
                product.taxType,
              ) ??
              finalPrice),
      product.capacity,
      product.unit,
      stock,
      product,
    );

    final CartProvider cartProvider =
        Provider.of<CartProvider>(context, listen: false);
    final int? existIndex = cartProvider.isExistInCart(cartModel);
    if (existIndex != null) {
      cartProvider.setCartQuantity(
        true,
        existIndex,
        showMessage: true,
        context: context,
      );
    } else {
      cartProvider.addToCart(cartModel);
      showCustomSnackBarHelper(
        getTranslated('added_to_cart', context),
        isError: false,
      );
    }
  }
}
