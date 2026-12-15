import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../common/enums/product_filter_type_enum.dart';
import '../../../common/models/config_model.dart';
import '../../../common/providers/product_provider.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/no_data_widget.dart';
import '../../../common/widgets/on_hover_widget.dart';
import '../../../common/widgets/paginated_list_widget.dart';
import '../../../common/widgets/product_widget.dart';
import '../../../common/widgets/title_widget.dart';
import '../../../common/widgets/web_product_shimmer_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class AllProductListWidget extends StatefulWidget {
  const AllProductListWidget({super.key, required this.scrollController});

  final ScrollController scrollController;

  @override
  State<AllProductListWidget> createState() => _AllProductListWidgetState();
}

class _AllProductListWidgetState extends State<AllProductListWidget> {
  ProductFilterType filterType = ProductFilterType.latest;

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool isDark = JebnahTokens.isDark(context);

    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: TitleWidget(
                    title: getTranslated('new_arrivals', context),
                    badgeText: getTranslated('badge_new', context),
                    badgeBackgroundColor: JebnahTokens.greenTint(context),
                    badgeTextColor: JebnahTokens.green,
                  ),
                ),
                Selector<SplashProvider, ConfigModel?>(
                  selector: (_, splashProvider) => splashProvider.configModel,
                  builder: (context, config, _) {
                    return PopupMenuButton<ProductFilterType>(
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      onSelected: (ProductFilterType result) {
                        filterType = result;
                        productProvider.onChangeProductFilterType(result);
                        productProvider.getAllProductList(1, true);
                      },
                      itemBuilder: (BuildContext c) =>
                          <PopupMenuEntry<ProductFilterType>>[
                        PopupMenuItem<ProductFilterType>(
                          value: ProductFilterType.latest,
                          child: _PopUpItem(
                            title: getTranslated('latest_items', context),
                            type: ProductFilterType.latest,
                          ),
                        ),
                        PopupMenuItem<ProductFilterType>(
                          value: ProductFilterType.popular,
                          child: _PopUpItem(
                            title: getTranslated('popular_items', context),
                            type: ProductFilterType.popular,
                          ),
                        ),
                        if (config?.recommendedProductStatus ?? false)
                          PopupMenuItem<ProductFilterType>(
                            value: ProductFilterType.recommended,
                            child: _PopUpItem(
                              title: getTranslated('recommend_items', context),
                              type: ProductFilterType.recommended,
                            ),
                          ),
                        if (config?.trendingProductStatus ?? false)
                          PopupMenuItem<ProductFilterType>(
                            value: ProductFilterType.trending,
                            child: _PopUpItem(
                              title: getTranslated('trending_items', context),
                              type: ProductFilterType.trending,
                            ),
                          ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        margin: EdgeInsetsDirectional.only(
                          end: isDesktop ? 0 : 16,
                        ),
                        decoration: BoxDecoration(
                          color: JebnahTokens.card(context),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: JebnahTokens.border(context),
                          ),
                        ),
                        child: JebnahIcon(
                          JebnahIcons.filter,
                          color: isDark
                              ? JebnahTokens.green
                              : JebnahTokens.navyMid,
                          size: 18,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            PaginatedListWidget(
              onPaginate: (int? offset) async =>
                  await productProvider.getAllProductList(offset!, false),
              offset: productProvider.allProductModel?.offset,
              totalSize: productProvider.allProductModel?.totalSize,
              limit: productProvider.allProductModel?.limit,
              scrollController: widget.scrollController,
              itemView: Column(
                children: [
                  (productProvider.allProductModel != null &&
                          productProvider.allProductModel!.products!.isEmpty)
                      ? NoDataWidget(
                          isFooter: false,
                          title: getTranslated('not_product_found', context),
                        )
                      : GridView.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisSpacing: isDesktop ? 16 : 12,
                            mainAxisSpacing: isDesktop ? 18 : 16,
                            childAspectRatio: isDesktop
                                ? 0.66
                                : ResponsiveHelper.isTab(context)
                                    ? (screenWidth > 860 ? 0.72 : 0.62)
                                    : 0.60,
                            crossAxisCount: isDesktop
                                ? 5
                                : ResponsiveHelper.isTab(context)
                                    ? 3
                                    : 2,
                          ),
                          itemCount: productProvider.allProductModel == null
                              ? 6
                              : productProvider
                                  .allProductModel!.products!.length,
                          padding: EdgeInsets.symmetric(
                            horizontal: isDesktop ? 0 : 16,
                            vertical: 6,
                          ),
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemBuilder: (BuildContext context, int index) {
                            return productProvider.allProductModel != null
                                ? ProductWidget(
                                    product: productProvider
                                        .allProductModel!.products![index],
                                    isCenter: false,
                                    isGrid: true,
                                  )
                                : const WebProductShimmerWidget(
                                    isEnabled: true,
                                  );
                          },
                        ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PopUpItem extends StatelessWidget {
  final String title;
  final ProductFilterType type;
  const _PopUpItem({required this.title, required this.type});

  @override
  Widget build(BuildContext context) {
    return OnHoverWidget(
      child: Consumer<ProductProvider>(
        builder: (context, productProvider, _) {
          final bool isSelected = type == productProvider.selectedFilterType;
          return Text(
            title,
            style: poppinsMedium.copyWith(
              color: isSelected
                  ? JebnahTokens.green
                  : JebnahTokens.textPrimary(context),
              fontSize: isSelected
                  ? Dimensions.fontSizeDefault
                  : Dimensions.fontSizeSmall,
            ),
          );
        },
      ),
    );
  }
}
