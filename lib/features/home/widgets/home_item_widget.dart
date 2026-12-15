import 'package:flutter/material.dart';
import '../../../common/models/product_model.dart';
import '../../../common/widgets/custom_slider_list_widget.dart';
import '../../../common/widgets/product_widget.dart';
import '../../../common/widgets/web_product_shimmer_widget.dart';
import '../../../helper/responsive_helper.dart';
import '../../../utill/product_type.dart';

class HomeItemWidget extends StatefulWidget {
  final List<Product>? productList;
  final bool isFlashDeal;
  final bool isFeaturedItem;
  final bool isGridLayout;
  final int maxGridItems;

  const HomeItemWidget({
    super.key,
    this.productList,
    this.isFlashDeal = false,
    this.isFeaturedItem = false,
    this.isGridLayout = false,
    this.maxGridItems = 4,
  });

  @override
  State<HomeItemWidget> createState() => _HomeItemWidgetState();
}

class _HomeItemWidgetState extends State<HomeItemWidget> {
  final ScrollController scrollController = ScrollController();

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final double screenWidth = MediaQuery.sizeOf(context).width;

    if (widget.productList == null) {
      return SizedBox(
        height: 270,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 4,
          scrollDirection: Axis.horizontal,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            return SizedBox(
              width: isDesktop ? 220 : (screenWidth - 44) / 2,
              child: const WebProductShimmerWidget(isEnabled: true),
            );
          },
        ),
      );
    }

    if (widget.productList!.isEmpty) {
      return const SizedBox.shrink();
    }

    // 2-Column Grid Layout (matching Top Rated / Best Selling sections in Figma)
    if (widget.isGridLayout && !isDesktop) {
      final items = widget.productList!.take(widget.maxGridItems).toList();
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 16,
            childAspectRatio: 0.60,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            return ProductWidget(
              isGrid: true,
              product: items[index],
              productType: widget.isFlashDeal
                  ? ProductType.flashSale
                  : ProductType.dailyItem,
            );
          },
        ),
      );
    }

    // Horizontal Carousel (2-up visible cards on mobile, matching Exclusive Deals)
    final double cardWidth = isDesktop
        ? 220.0
        : ((screenWidth - 44) / 2).clamp(155.0, 210.0);

    return SizedBox(
      height: isDesktop ? 310 : 282,
      child: CustomSliderListWidget(
        controller: scrollController,
        verticalPosition: 110,
        isShowForwardButton: isDesktop && (widget.productList?.length ?? 0) > 4,
        child: ListView.separated(
          controller: scrollController,
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: isDesktop ? 0 : 16),
          itemCount: widget.productList!.length,
          scrollDirection: Axis.horizontal,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            return SizedBox(
              width: cardWidth,
              child: ProductWidget(
                isGrid: true,
                product: widget.productList![index],
                productType: widget.isFlashDeal
                    ? ProductType.flashSale
                    : ProductType.dailyItem,
              ),
            );
          },
        ),
      ),
    );
  }
}
