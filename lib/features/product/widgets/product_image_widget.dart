import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../common/models/product_model.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/providers/product_provider.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../theme/jebnah_design_tokens.dart';

class ProductImageWidget extends StatefulWidget {
  final Product? productModel;
  const ProductImageWidget({super.key, required this.productModel});

  @override
  State<ProductImageWidget> createState() => _ProductImageWidgetState();
}

class _ProductImageWidgetState extends State<ProductImageWidget> {
  PageController? _pageController;
  String? _lastColorCode;
  int _lastSelectedIndex = 0;

  @override
  void initState() {
    super.initState();
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    _lastColorCode = cartProvider.galleryColorCode;
    _lastSelectedIndex = cartProvider.productSelect;
    _pageController = PageController(
      initialPage: _lastSelectedIndex,
      viewportFraction: 1.0,
    );
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  void _syncPageController(String? colorCode, int targetIndex, int imageCount) {
    if (imageCount <= 0) return;
    final int safeIndex = targetIndex.clamp(0, imageCount - 1);
    final bool colorChanged = colorCode != _lastColorCode;
    final bool indexChanged = safeIndex != _lastSelectedIndex;

    if (colorChanged || indexChanged) {
      _lastColorCode = colorCode;
      _lastSelectedIndex = safeIndex;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted ||
            _pageController == null ||
            !_pageController!.hasClients) {
          return;
        }
        final current = _pageController!.page?.round() ?? 0;
        if (colorChanged) {
          _pageController!.jumpToPage(safeIndex);
        } else if (current != safeIndex) {
          _pageController!.animateToPage(
            safeIndex,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool isDark = JebnahTokens.isDark(context);

    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        final List<String> activeImages =
            widget.productModel?.imagesForColor(cartProvider.galleryColorCode) ??
                [];
        _syncPageController(
          cartProvider.galleryColorCode,
          cartProvider.productSelect,
          activeImages.length,
        );

        final double galleryHeight = isDesktop
            ? 380
            : (MediaQuery.sizeOf(context).width * 0.88).clamp(270.0, 380.0);
        final int activePage = activeImages.isEmpty
            ? 0
            : cartProvider.productSelect.clamp(0, activeImages.length - 1);

        return SizedBox(
          width: double.infinity,
          height: galleryHeight,
          child: activeImages.isEmpty
              ? Container(
                  width: double.infinity,
                  height: galleryHeight,
                  color: JebnahTokens.surfaceMuted(context),
                  child: const CustomImageWidget(
                    image: '',
                    fit: BoxFit.contain,
                  ),
                )
              : Stack(
                  children: [
                    PageView.builder(
                      controller: _pageController,
                      itemCount: activeImages.length,
                      onPageChanged: (index) {
                        _lastSelectedIndex = index;
                        Provider.of<CartProvider>(
                          context,
                          listen: false,
                        ).onSelectProductStatus(index, true);
                        Provider.of<ProductProvider>(
                          context,
                          listen: false,
                        ).setImageSliderSelectedIndex(index);
                      },
                      itemBuilder: (context, index) {
                        return InkWell(
                          onTap: () => RouteHelper.getProductImagesRoute(
                            widget.productModel?.name,
                            jsonEncode(activeImages),
                            splashProvider.baseUrls?.productImageUrl ?? '',
                          ),
                          child: Container(
                            width: double.infinity,
                            height: galleryHeight,
                            color: isDark
                                ? JebnahTokens.navyCardDark
                                : JebnahTokens.surfaceMutedLight,
                            child: CustomImageWidget(
                              image:
                                  '${splashProvider.baseUrls?.productImageUrl}/${activeImages[index]}',
                              width: double.infinity,
                              height: galleryHeight,
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    ),
                    if (activeImages.length > 1)
                      Positioned(
                        bottom: 12,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(
                                activeImages.length,
                                (i) {
                                  final bool isSelected = i == activePage;
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    width: isSelected ? 16 : 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? JebnahTokens.green
                                          : Colors.white.withValues(alpha: 0.6),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}
