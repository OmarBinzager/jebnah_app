import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../common/models/cart_model.dart';
import '../../../../common/models/product_model.dart';
import '../../../../common/providers/cart_provider.dart';
import '../../../../common/widgets/custom_directionality_widget.dart';
import '../../../../common/widgets/custom_image_widget.dart';
import '../../../../common/widgets/jebnah_icon.dart';
import '../../../../common/widgets/on_hover_widget.dart';
import '../../../../features/category/providers/category_provider.dart';
import '../../../../features/product/widgets/variation_widget.dart';
import '../../../../features/splash/providers/splash_provider.dart';
import '../../../../helper/custom_snackbar_helper.dart';
import '../../../../helper/price_converter_helper.dart';
import '../../../../helper/route_helper.dart';
import '../../../../localization/app_localization.dart';
import '../../../../localization/language_constraints.dart';
import '../../../../theme/jebnah_design_tokens.dart';
import '../../../../utill/product_type.dart';
import '../../../../utill/styles.dart';
import 'wish_button_widget.dart';

class ProductWidget extends StatefulWidget {
  final Product product;
  final String productType;
  final bool isGrid;
  final bool isCenter;

  const ProductWidget({
    super.key,
    required this.product,
    this.productType = ProductType.dailyItem,
    this.isGrid = false,
    this.isCenter = false,
  });

  static String getBrandImageUrl(BuildContext context, Product product) {
    final brandImage = product.brand?.image;
    if (brandImage != null &&
        brandImage.trim().isNotEmpty &&
        brandImage.trim().toLowerCase() != 'null') {
      if (brandImage.startsWith('http://') || brandImage.startsWith('https://')) {
        return brandImage;
      }
      final baseUrl = Provider.of<SplashProvider>(context, listen: false)
          .baseUrls
          ?.brandImageUrl;
      return (baseUrl != null && baseUrl.isNotEmpty)
          ? '$baseUrl/$brandImage'
          : brandImage;
    }
    return '';
  }

  static String getBrandOrSellerImageUrl(BuildContext context, Product product) {
    final brandImage = product.brand?.image;
    if (brandImage != null && brandImage.trim().isNotEmpty) {
      if (brandImage.startsWith('http://') || brandImage.startsWith('https://')) {
        return brandImage;
      }
      final baseUrl = Provider.of<SplashProvider>(context, listen: false)
          .baseUrls
          ?.brandImageUrl;
      return (baseUrl != null && baseUrl.isNotEmpty)
          ? '$baseUrl/$brandImage'
          : brandImage;
    }

    final sellerImage = (product.seller?.image != null &&
            product.seller!.image!.trim().isNotEmpty)
        ? product.seller!.image
        : product.seller?.logo;
    if (sellerImage != null && sellerImage.trim().isNotEmpty) {
      if (sellerImage.startsWith('http://') || sellerImage.startsWith('https://')) {
        return sellerImage;
      }
      final baseUrl = Provider.of<SplashProvider>(context, listen: false)
          .baseUrls
          ?.sellerImageUrl;
      return (baseUrl != null && baseUrl.isNotEmpty)
          ? '$baseUrl/$sellerImage'
          : sellerImage;
    }

    return '';
  }

  static Widget buildCompactColorSwatches(
    BuildContext context, {
    required Product product,
    required String? selectedColorCode,
    required ValueChanged<String?> onSelectColor,
  }) {
    final List<ColorImageModel> variants = product.resolvedColorVariants;
    if (variants.isEmpty) return const SizedBox.shrink();

    final bool isDark = JebnahTokens.isDark(context);
    const int maxShown = 4;
    final List<ColorImageModel> visible = variants.take(maxShown).toList();
    final int remaining = variants.length - visible.length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...visible.map((cv) {
            final bool isSelected =
                Product.normalizeHexColor(cv.code) ==
                Product.normalizeHexColor(selectedColorCode);
            final bool inStock = product.isColorInStock(cv.code);
            final Color fill = VariationWidget.parseHexColor(cv.code) ??
                JebnahTokens.navyMid;

            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 5),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelectColor(cv.code),
                child: Tooltip(
                  message: cv.name ?? cv.code ?? '',
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 15,
                    height: 15,
                    padding: const EdgeInsets.all(1.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? (isDark ? Colors.white : JebnahTokens.textLight)
                            : JebnahTokens.border(context),
                        width: isSelected ? 1.5 : 0.8,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: inStock ? fill : fill.withValues(alpha: 0.35),
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.12),
                          width: 0.4,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
          if (remaining > 0)
            Text(
              '+$remaining',
              style: poppinsSemiBold.copyWith(
                fontSize: 10,
                color: JebnahTokens.textMuted(context),
              ),
            ),
        ],
      ),
    );
  }

  @override
  State<ProductWidget> createState() => _ProductWidgetState();
}

class _ProductWidgetState extends State<ProductWidget> {
  String? _selectedColorCode;

  @override
  void initState() {
    super.initState();
    _initSelectedColor();
  }

  @override
  void didUpdateWidget(covariant ProductWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id ||
        oldWidget.product.matchedColorCode != widget.product.matchedColorCode ||
        oldWidget.product.matchedImage != widget.product.matchedImage) {
      _initSelectedColor();
    }
  }

  void _initSelectedColor() {
    final variants = widget.product.resolvedColorVariants;
    final matchedCode = Product.normalizeHexColor(widget.product.matchedColorCode);
    if (matchedCode != null) {
      for (final cv in variants) {
        if (Product.normalizeHexColor(cv.code) == matchedCode) {
          _selectedColorCode = cv.code;
          return;
        }
      }
      if (variants.isEmpty) {
        _selectedColorCode = matchedCode;
        return;
      }
    }
    _selectedColorCode = null;
  }

  String _resolveCategoryName(BuildContext context, Product product) {
    final catProvider = Provider.of<CategoryProvider>(context, listen: false);
    final categories = catProvider.categoryList;
    if (categories != null &&
        categories.isNotEmpty &&
        product.categoryIds != null &&
        product.categoryIds!.isNotEmpty) {
      for (final cid in product.categoryIds!) {
        final match = categories.where((c) => '${c.id}' == '${cid.id}');
        if (match.isNotEmpty && (match.first.name?.isNotEmpty ?? false)) {
          return match.first.name!;
        }
      }
    }
    return product.brand?.name ?? '';
  }

  String _resolveRating(Product product) {
    if (product.rating != null && product.rating!.isNotEmpty) {
      final avg = double.tryParse('${product.rating!.first.average ?? ''}');
      if (avg != null && avg > 0) {
        return avg.toStringAsFixed(1);
      }
    }
    return '';
  }

  int _calcDiscountPercent(double basePrice, double finalPrice) {
    if (basePrice <= 0 || basePrice <= finalPrice) return 0;
    return (((basePrice - finalPrice) / basePrice) * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    final Product product = widget.product;
    final String productType = widget.productType;

    // 1. Compute base starting price from variations or product price
    double? startingPrice;
    if (product.variations?.isNotEmpty ?? false) {
      final List<double> priceList = [];
      for (final variation in product.variations!) {
        if (variation.price != null && variation.price! > 0) {
          priceList.add(variation.price!);
        }
      }
      if (priceList.isNotEmpty) {
        priceList.sort((a, b) => a.compareTo(b));
        startingPrice = priceList.first;
      } else {
        startingPrice = product.price;
      }
    } else {
      startingPrice = product.price;
    }
    final double basePrice = startingPrice ?? product.price ?? 0;

    // 2. Compute discounted price
    final discountValue = PriceConverterHelper.convertProductDiscount(
      price: basePrice,
      discount: product.discount,
      discountType: product.discountType,
      categoryDiscount: product.categoryDiscount,
    );
    final double finalPrice = discountValue.discount ?? basePrice;
    final bool hasDiscount = basePrice > finalPrice && finalPrice > 0;
    final int discountPercent = _calcDiscountPercent(basePrice, finalPrice);

    // 3. Resolve image for active color swatch
    final String? matchedColor = Product.normalizeHexColor(product.matchedColorCode);
    final String? currentColor = Product.normalizeHexColor(_selectedColorCode);
    final bool usingMatchedColor =
        matchedColor != null && currentColor == matchedColor;
    final String displayImage = (usingMatchedColor &&
            (product.matchedImage?.trim().isNotEmpty ?? false))
        ? product.matchedImage!.trim()
        : product.getPrimaryImageForColor(_selectedColorCode);

    final String baseImageUrl =
        Provider.of<SplashProvider>(context, listen: false)
                .baseUrls
                ?.productImageUrl ??
            '';
    final String fullImageUrl = displayImage.startsWith('http')
        ? displayImage
        : '$baseImageUrl/$displayImage';

    final String categoryName = _resolveCategoryName(context, product);
    final String ratingStr = _resolveRating(product);
    final String brandImageUrl =
        ProductWidget.getBrandImageUrl(context, product);

    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        double price = 0;
        int stock = 0;
        bool isExistInCart = false;
        CartModel? cartModel;

        final bool hasVariations = product.variations?.isNotEmpty ?? false;

        if (hasVariations) {
          for (int i = 0; i < product.variations!.length; i++) {
            price = product.variations![i].price ?? 0;
            if (price <= 0) price = basePrice;
            stock = product.variations![i].stock ?? 0;
            final double? variationDiscounted =
                PriceConverterHelper.convertProductDiscount(
              price: price,
              discount: product.discount,
              discountType: product.discountType,
              categoryDiscount: product.categoryDiscount,
            ).discount;

            cartModel = CartModel(
              product.id,
              displayImage,
              product.name,
              price,
              variationDiscounted,
              1,
              product.variations![i],
              (price - (variationDiscounted ?? 0)),
              ((variationDiscounted ?? 0) -
                  (PriceConverterHelper.convertWithDiscount(
                        variationDiscounted,
                        product.tax,
                        product.taxType,
                      ) ??
                      (variationDiscounted ?? 0))),
              product.capacity,
              product.unit,
              stock,
              product,
              colorCode: _selectedColorCode ?? product.variations![i].colorCode,
              colorName: product.variations![i].colorName,
            );
            isExistInCart = cartProvider.isExistInCart(cartModel) != null;
            if (isExistInCart) break;
          }
          stock = product.variations!
              .fold<int>(0, (sum, v) => sum + (v.stock ?? 0));
        } else {
          price = basePrice;
          stock = product.totalStock ?? 0;
          cartModel = CartModel(
            product.id,
            displayImage,
            product.name,
            price,
            finalPrice,
            1,
            null,
            (price - finalPrice),
            (finalPrice -
                (PriceConverterHelper.convertWithDiscount(
                      finalPrice,
                      product.tax,
                      product.taxType,
                    ) ??
                    finalPrice)),
            product.capacity,
            product.unit,
            stock,
            product,
            colorCode: _selectedColorCode,
          );
          isExistInCart = cartProvider.isExistInCart(cartModel) != null;
        }

        final bool isOutOfStock = stock <= 0;

        void openProductDetails() {
          RouteHelper.getProductDetailsRoute(
            productId: product.id,
            formSearch: productType == ProductType.searchItem,
            initialColorCode: _selectedColorCode,
          );
        }

        void handleQuickAdd() {
          if (isOutOfStock) {
            showCustomSnackBarHelper(
              getTranslated('there_is_nt_enough_quantity_on_stock', context),
              snackBarStatus: SnackBarStatus.info,
            );
            return;
          }
          if (hasVariations) {
            openProductDetails();
            return;
          }
          if (isExistInCart) {
            showCustomSnackBarHelper('already_added'.tr);
            return;
          }
          if (cartModel != null) {
            cartProvider.addToCart(cartModel);
            showCustomSnackBarHelper('added_to_cart'.tr, isError: false);
          }
        }

        final bool isDark = JebnahTokens.isDark(context);

        return OnHoverWidget(
          isItem: true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final Widget imageBox = Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: JebnahTokens.surfaceMuted(context),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark
                        ? JebnahTokens.borderDark
                        : JebnahTokens.borderLight.withValues(alpha: 0.7),
                    width: 1,
                  ),
                  boxShadow: JebnahTokens.productImageShadow(context),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomImageWidget(
                        image: fullImageUrl,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      ),

                      // Top-Start Discount Badge (-20%)
                      if (hasDiscount && discountPercent > 0)
                        PositionedDirectional(
                          top: 8,
                          start: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: JebnahTokens.rose,
                              borderRadius: BorderRadius.circular(
                                JebnahTokens.radiusFull,
                              ),
                            ),
                            child: Text(
                              '-$discountPercent%',
                              style: poppinsBold.copyWith(
                                fontSize: 10.5,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),

                      // Top-End Circular Wishlist Button
                      PositionedDirectional(
                        top: 8,
                        end: 8,
                        child: WishButtonWidget(
                          product: product,
                          size: 30,
                        ),
                      ),

                      // Bottom-End Navy Squircle Quick-Add-to-Cart Button
                      PositionedDirectional(
                        bottom: 8,
                        end: 8,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(11),
                            onTap: handleQuickAdd,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: isOutOfStock
                                    ? JebnahTokens.mutedLight
                                    : isExistInCart
                                        ? JebnahTokens.green
                                        : JebnahTokens.navyMid,
                                borderRadius: BorderRadius.circular(11),
                                boxShadow: [
                                  BoxShadow(
                                    color: JebnahTokens.navyDark
                                        .withValues(alpha: 0.28),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: JebnahIcon(
                                  isExistInCart
                                      ? JebnahIcons.checkCircleFill
                                      : JebnahIcons.cartFill,
                                  size: 17,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );

              return InkWell(
                hoverColor: Colors.transparent,
                borderRadius: BorderRadius.circular(JebnahTokens.radiusLg),
                onTap: openProductDetails,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: constraints.hasBoundedHeight
                      ? MainAxisSize.max
                      : MainAxisSize.min,
                  children: [
                    // 1. Rounded Image Card
                    if (constraints.hasBoundedHeight)
                      Expanded(child: imageBox)
                    else
                      AspectRatio(aspectRatio: 0.88, child: imageBox),

                // 2. Clean Borderless Product Info Block (Exact Web & Mobile Figma Hierarchy)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 2, right: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Brand Logo Image above Product Name (clean free image)
                      if (brandImageUrl.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: CustomImageWidget(
                            image: brandImageUrl,
                            height: 18,
                            width: 48,
                            fit: BoxFit.contain,
                          ),
                        ),

                      // Product Name
                      Text(
                        product.name ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: poppinsBold.copyWith(
                          fontSize: 13,
                          color: JebnahTokens.textPrimary(context),
                          height: 1.3,
                        ),
                      ),

                      const SizedBox(height: 2),

                      // Category + Rating Row
                      if (categoryName.isNotEmpty || ratingStr.isNotEmpty)
                        Row(
                          children: [
                            if (categoryName.isNotEmpty)
                              Flexible(
                                child: Text(
                                  categoryName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: poppinsRegular.copyWith(
                                    fontSize: 11,
                                    color: JebnahTokens.textMuted(context),
                                  ),
                                ),
                              ),
                            if (categoryName.isNotEmpty && ratingStr.isNotEmpty)
                              const SizedBox(width: 6),
                            if (ratingStr.isNotEmpty)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const JebnahIcon(
                                    JebnahIcons.starFill,
                                    size: 13,
                                    color: JebnahTokens.amber,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    ratingStr,
                                    style: poppinsBold.copyWith(
                                      fontSize: 11,
                                      color: JebnahTokens.textPrimary(context),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),

                      // Color Swatches below Rating & above Price
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: ProductWidget.buildCompactColorSwatches(
                          context,
                          product: product,
                          selectedColorCode: _selectedColorCode,
                          onSelectColor: (code) {
                            setState(() {
                              _selectedColorCode = code;
                            });
                          },
                        ),
                      ),

                      const SizedBox(height: 2),

                      // Price Row (Darker Brand Green + Strikethrough Old Price)
                      Row(
                        children: [
                          Flexible(
                            child: CustomDirectionalityWidget(
                              child: Text(
                                PriceConverterHelper.convertPrice(
                                  context,
                                  finalPrice,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: poppinsExtraBold.copyWith(
                                  fontSize: 14,
                                  color: isDark
                                      ? JebnahTokens.green
                                      : const Color(0xFF4B7F1E),
                                ),
                              ),
                            ),
                          ),
                          if (hasDiscount) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: CustomDirectionalityWidget(
                                child: Text(
                                  PriceConverterHelper.convertPrice(
                                    context,
                                    basePrice,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: poppinsMedium.copyWith(
                                    fontSize: 11,
                                    color: JebnahTokens.textMuted(context),
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor:
                                        JebnahTokens.textMuted(context),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
            },
          ),
        );
      },
    );
  }
}
