import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/providers/product_provider.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/paginated_list_widget.dart';
import '../../../features/product/widgets/product_review_widget.dart';
import '../../../features/product/widgets/rating_bar_widget.dart';
import '../../../features/product/widgets/rating_line_widget.dart';
import '../../../helper/responsive_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class ProductDescriptionWidget extends StatelessWidget {
  final Function(int index)? onTabChange;
  final Function(bool status) onChangeButtonStatus;
  final int? tabIndex;
  final bool showSeeMoreButton;
  final ScrollController scrollController;

  const ProductDescriptionWidget({
    super.key,
    this.tabIndex,
    this.onTabChange,
    required this.showSeeMoreButton,
    required this.onChangeButtonStatus,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final int collapseThreshold = isDesktop ? 700 : 300;

    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        final product = productProvider.product;
        final String description =
            product?.description ?? getTranslated('no_description', context);
        final bool isLongDescription =
            (product?.description?.length ?? 0) > collapseThreshold;

        final double averageRating = (product?.rating?.isNotEmpty ?? false)
            ? (product!.rating!.first.average ?? 0.0)
            : 0.0;
        final int totalReviews =
            productProvider.productReviews?.totalSize ??
            product?.activeReviews?.length ??
            0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Section 1: Description ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeSmall,
              ),
              child: Text(
                getTranslated('description', context),
                style: poppinsBold.copyWith(
                  fontSize: Dimensions.fontSizeLarge,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            Stack(
              children: [
                Container(
                  height: isLongDescription && showSeeMoreButton ? 115 : null,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeSmall,
                  ).copyWith(bottom: isLongDescription && !showSeeMoreButton ? 44 : 8),
                  width: Dimensions.webScreenWidth,
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: HtmlWidget(
                      description,
                      textStyle: poppinsRegular.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        height: 1.6,
                        color: JebnahTokens.textMuted(context),
                      ),
                      onTapUrl: (String url) {
                        return launchUrl(Uri.parse(url));
                      },
                    ),
                  ),
                ),

                if (isLongDescription && showSeeMoreButton)
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: Dimensions.webScreenWidth,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              JebnahTokens.background(context).withValues(alpha: 0),
                              JebnahTokens.background(context),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                if (isLongDescription)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => onChangeButtonStatus(!showSeeMoreButton),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: JebnahTokens.card(context),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: JebnahTokens.border(context),
                            ),
                          ),
                          child: Text(
                            getTranslated(
                              showSeeMoreButton ? 'see_more' : 'see_less',
                              context,
                            ),
                            style: poppinsMedium.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: JebnahTokens.textPrimary(context),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeSmall,
                vertical: Dimensions.paddingSizeDefault,
              ),
              child: Divider(
                height: 1,
                color: JebnahTokens.border(context),
              ),
            ),

            // ── Section 2: Customer Reviews ────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeSmall,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    getTranslated('customer_reviews', context),
                    style: poppinsBold.copyWith(
                      fontSize: Dimensions.fontSizeLarge,
                      color: JebnahTokens.textPrimary(context),
                    ),
                  ),
                  if (totalReviews > 0)
                    Text(
                      '($totalReviews)',
                      style: poppinsMedium.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: JebnahTokens.textMuted(context),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            // Compact Rating Summary Card
            Container(
              margin: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeSmall,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: JebnahTokens.card(context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: JebnahTokens.border(context)),
              ),
              child: isDesktop
                  ? IntrinsicHeight(
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Dimensions.paddingSizeLarge,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${averageRating.toStringAsFixed(1)} / 5',
                                  style: poppinsBold.copyWith(
                                    fontSize: 32,
                                    color: JebnahTokens.textPrimary(context),
                                  ),
                                ),
                                RatingBarWidget(
                                  rating: averageRating,
                                  size: Dimensions.paddingSizeLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$totalReviews ${getTranslated('review', context)}',
                                  style: poppinsRegular.copyWith(
                                    fontSize: Dimensions.fontSizeDefault,
                                    color: JebnahTokens.textMuted(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          VerticalDivider(
                            color: JebnahTokens.border(context),
                            width: 1,
                          ),
                          const Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: Dimensions.paddingSizeSmall,
                                horizontal: Dimensions.paddingSizeLarge,
                              ),
                              child: RatingLineWidget(),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RatingBarWidget(
                              rating: averageRating,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${averageRating.toStringAsFixed(1)} / 5',
                              style: poppinsBold.copyWith(
                                fontSize: Dimensions.fontSizeDefault,
                                color: JebnahTokens.textPrimary(context),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: JebnahTokens.greenTint(context),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$totalReviews ${getTranslated('review', context)}',
                            style: poppinsSemiBold.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: JebnahTokens.green,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: Dimensions.paddingSizeSmall),

            // Reviews List
            PaginatedListWidget(
              scrollController: scrollController,
              offset: productProvider.productReviews?.offset,
              totalSize: productProvider.productReviews?.totalSize,
              limit: productProvider.productReviews?.limit,
              loaderBottomMargin: 70,
              onPaginate: (int? offset) async {
                await productProvider.getProductReviews(
                  id: productProvider.product?.id.toString(),
                  offset: offset,
                );
              },
              itemView:
                  productProvider.productReviews != null &&
                      (productProvider.productReviews!.reviewList?.isEmpty ??
                          true)
                  ? Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeSmall,
                        vertical: Dimensions.paddingSizeSmall,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 28,
                      ),
                      decoration: BoxDecoration(
                        color: JebnahTokens.card(context),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: JebnahTokens.border(context),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: JebnahTokens.isDark(context)
                                  ? JebnahTokens.amberDarkTint
                                  : JebnahTokens.amberTint,
                            ),
                            child: const Center(
                              child: JebnahIcon(
                                JebnahIcons.starLine,
                                size: 28,
                                color: JebnahTokens.amber,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            getTranslated('no_review_found', context),
                            textAlign: TextAlign.center,
                            style: poppinsSemiBold.copyWith(
                              fontSize: 15,
                              color: JebnahTokens.textPrimary(context),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            getTranslated('no_reviews_empty_sub', context),
                            textAlign: TextAlign.center,
                            style: poppinsRegular.copyWith(
                              fontSize: 12.5,
                              height: 1.5,
                              color: JebnahTokens.textMuted(context),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount:
                          productProvider.productReviews?.reviewList?.length ??
                          0,
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeSmall,
                      ),
                      itemBuilder: (context, index) {
                        return productProvider.productReviews?.reviewList !=
                                null
                            ? ProductReviewWidget(
                                review: productProvider
                                    .productReviews!
                                    .reviewList![index],
                              )
                            : const ReviewShimmer();
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
