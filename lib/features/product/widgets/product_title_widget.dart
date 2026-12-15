import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../common/models/cart_model.dart';
import '../../../common/models/product_model.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/widgets/custom_directionality_widget.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/product_widget.dart';
import '../../../features/category/providers/category_provider.dart';
import '../../../helper/cart_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/styles.dart';
import '../../brand/providers/brand_provider.dart';
import '../../home/providers/seller_provider.dart';
import '../../splash/providers/splash_provider.dart';

class ProductTitleWidget extends StatelessWidget {
  final Product? product;
  final int? stock;
  final int? cartIndex;
  final CartModel? cartModel;

  const ProductTitleWidget({
    super.key,
    required this.product,
    required this.stock,
    required this.cartIndex,
    this.cartModel,
  });

  String _resolveCategoryLabel(BuildContext context) {
    final cats = Provider.of<CategoryProvider>(context, listen: false).categoryList;
    if (cats != null &&
        product?.categoryIds != null &&
        product!.categoryIds!.isNotEmpty) {
      for (final cid in product!.categoryIds!) {
        final match = cats.where((c) => '${c.id}' == '${cid.id}');
        if (match.isNotEmpty && (match.first.name?.isNotEmpty ?? false)) {
          return match.first.name!;
        }
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);

    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        final activeCartModel = (product != null
                ? CartHelper.getCartModel(
                    product!,
                    variationIndexList: cartProvider.variationIndex,
                    selectedColorCode: cartProvider.selectedColorCode,
                  )
                : null) ??
            cartModel;

        double? currentPrice;
        double? currentPriceWithDiscount;

        if (activeCartModel != null &&
            activeCartModel.price != null &&
            activeCartModel.price! > 0) {
          currentPrice = activeCartModel.price;
          currentPriceWithDiscount = PriceConverterHelper.convertProductDiscount(
            price: currentPrice,
            discount: product?.discount,
            discountType: product?.discountType,
            categoryDiscount: product?.categoryDiscount,
          ).discount;
        } else if (product?.variations?.isNotEmpty ?? false) {
          currentPrice = product!.variations!.first.price ?? product!.price ?? 0;
          currentPriceWithDiscount = PriceConverterHelper.convertProductDiscount(
            price: currentPrice,
            discount: product?.discount,
            discountType: product?.discountType,
            categoryDiscount: product?.categoryDiscount,
          ).discount;
        } else {
          currentPrice = product?.price ?? 0;
          currentPriceWithDiscount = PriceConverterHelper.convertProductDiscount(
            price: currentPrice,
            discount: product?.discount,
            discountType: product?.discountType,
            categoryDiscount: product?.categoryDiscount,
          ).discount;
        }

        final String categoryLabel = _resolveCategoryLabel(context);
        final double avgRating =
            double.tryParse('${product?.rating?.firstOrNull?.average ?? 0}') ??
                0;
        final int reviewCount = product?.activeReviews?.length ?? 0;
        final String brandBadgeImage =
            product != null ? ProductWidget.getBrandImageUrl(context, product!) : '';

        final brandCard = _buildBrandCard(context);
        final sellerCard = _buildSellerCard(context);

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Category + Rating on Start, Brand Badge on End
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (categoryLabel.isNotEmpty)
                          Text(
                            categoryLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: poppinsMedium.copyWith(
                              fontSize: 12,
                              color: JebnahTokens.textMuted(context),
                            ),
                          ),
                        if (avgRating > 0) ...[
                          const SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const JebnahIcon(
                                JebnahIcons.starFill,
                                size: 14,
                                color: JebnahTokens.amber,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${avgRating.toStringAsFixed(1)} ${getTranslated('out_of_5', context)}${reviewCount > 0 ? ' ($reviewCount ${getTranslated('reviews_count_label', context)})' : ''}',
                                style: poppinsMedium.copyWith(
                                  fontSize: 12,
                                  color: JebnahTokens.textMuted(context),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (brandBadgeImage.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white : JebnahTokens.surfaceLight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: JebnahTokens.border(context),
                          width: 0.8,
                        ),
                      ),
                      child: CustomImageWidget(
                        image: brandBadgeImage,
                        height: 20,
                        width: 46,
                        fit: BoxFit.contain,
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 10),

              // 2. Product Name
              Text(
                product?.name ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: poppinsBold.copyWith(
                  fontSize: ResponsiveHelper.isDesktop(context) ? 24 : 18.5,
                  color: JebnahTokens.textPrimary(context),
                  height: 1.35,
                ),
              ),

              const SizedBox(height: 8),

              // 3. Price Row (Main Price + Green/Muted Old Price Strikethrough)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CustomDirectionalityWidget(
                    child: Text(
                      PriceConverterHelper.convertPrice(
                        context,
                        currentPriceWithDiscount,
                      ),
                      style: poppinsExtraBold.copyWith(
                        fontSize: 20,
                        color: JebnahTokens.textPrimary(context),
                      ),
                    ),
                  ),
                  if (currentPriceWithDiscount != null &&
                      currentPrice != null &&
                      currentPriceWithDiscount < currentPrice) ...[
                    const SizedBox(width: 10),
                    CustomDirectionalityWidget(
                      child: Text(
                        PriceConverterHelper.convertPrice(
                          context,
                          currentPrice,
                        ),
                        style: poppinsSemiBold.copyWith(
                          fontSize: 14,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: JebnahTokens.green,
                          color: JebnahTokens.green,
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              // 4. 2-Column Brand & Seller Cards
              if (brandCard != null || sellerCard != null) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (brandCard != null) Expanded(child: brandCard),
                    if (brandCard != null && sellerCard != null)
                      const SizedBox(width: 10),
                    if (sellerCard != null) Expanded(child: sellerCard),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget? _buildBrandCard(BuildContext context) {
    final brandProvider = Provider.of<BrandProvider>(context, listen: false);
    final String brandName =
        product?.brand?.name ?? brandProvider.brandDetails?.name ?? '';
    String brandImage =
        product?.brand?.image ?? brandProvider.brandDetails?.imageUrl ?? '';
    if (brandImage.isNotEmpty &&
        !brandImage.startsWith('http://') &&
        !brandImage.startsWith('https://')) {
      final baseUrl = Provider.of<SplashProvider>(context, listen: false)
          .baseUrls
          ?.brandImageUrl;
      if (baseUrl != null && baseUrl.isNotEmpty) {
        brandImage = '$baseUrl/$brandImage';
      }
    }

    if (brandName.isEmpty) return null;

    return _buildInfoCard(
      context: context,
      title: getTranslated('brand', context),
      value: brandName,
      image: brandImage,
      icon: Icons.workspace_premium_outlined,
      onTap: product?.brand?.id != null
          ? () => RouteHelper.getBrandProductsRoute(
                brandId: '${product!.brand!.id}',
                brandName: brandName,
              )
          : null,
    );
  }

  Widget? _buildSellerCard(BuildContext context) {
    final sellerProvider = Provider.of<SellerProvider>(context, listen: false);
    String sellerName = '';
    String sellerImage = '';

    if (product?.seller?.name != null &&
        product!.seller!.name!.trim().isNotEmpty) {
      sellerName = product!.seller!.name!;
      sellerImage = (product?.seller?.image != null &&
              product!.seller!.image!.trim().isNotEmpty)
          ? product!.seller!.image!
          : (product?.seller?.logo != null &&
                  product!.seller!.logo!.trim().isNotEmpty)
              ? product!.seller!.logo!
              : (sellerProvider.sellerDetails?.logoUrl ?? '');
      if (sellerImage.isNotEmpty &&
          !sellerImage.startsWith('http://') &&
          !sellerImage.startsWith('https://')) {
        final baseUrl = Provider.of<SplashProvider>(context, listen: false)
            .baseUrls
            ?.sellerImageUrl;
        if (baseUrl != null && baseUrl.isNotEmpty) {
          sellerImage = '$baseUrl/$sellerImage';
        }
      }
    } else if (product?.addedBy == 'admin') {
      sellerName = getTranslated('in_house_shop', context);
    } else if (sellerProvider.sellerDetails?.name != null &&
        sellerProvider.sellerDetails!.name!.trim().isNotEmpty) {
      sellerName = sellerProvider.sellerDetails!.name!;
      sellerImage = sellerProvider.sellerDetails?.logoUrl ?? '';
    }

    if (sellerName.isEmpty) return null;

    return _buildInfoCard(
      context: context,
      title: getTranslated('seller', context),
      value: sellerName,
      image: sellerImage,
      icon: Icons.storefront_outlined,
    );
  }

  Widget _buildInfoCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    String? image,
    VoidCallback? onTap,
  }) {
    final bool isDark = JebnahTokens.isDark(context);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: JebnahTokens.card(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: JebnahTokens.border(context).withValues(alpha: 0.75),
            width: 0.9,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 36,
              width: 36,
              decoration: BoxDecoration(
                color: isDark
                    ? JebnahTokens.navySurfaceDark
                    : JebnahTokens.surfaceMutedLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: (image != null && image.isNotEmpty)
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CustomImageWidget(
                        image: image,
                        height: 36,
                        width: 36,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Icon(
                      icon,
                      size: 18,
                      color: isDark
                          ? JebnahTokens.green
                          : JebnahTokens.navyMid,
                    ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: poppinsRegular.copyWith(
                      fontSize: 10.5,
                      color: JebnahTokens.textMuted(context),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: poppinsBold.copyWith(
                      fontSize: 12,
                      color: JebnahTokens.textPrimary(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
