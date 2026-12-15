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
      viewportFraction: 0.78,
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
            ? 350
            : (MediaQuery.sizeOf(context).width * 0.74).clamp(240.0, 320.0);

        return SizedBox(
          width: MediaQuery.sizeOf(context).width,
          height: galleryHeight,
          child: activeImages.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: JebnahTokens.surfaceMuted(context),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: const CustomImageWidget(
                        image: '',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                )
              : PageView.builder(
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
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => RouteHelper.getProductImagesRoute(
                          widget.productModel?.name,
                          jsonEncode(activeImages),
                          splashProvider.baseUrls?.productImageUrl ?? '',
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? JebnahTokens.navyCardDark
                                : JebnahTokens.surfaceLight,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: JebnahTokens.border(context)
                                  .withValues(alpha: 0.65),
                              width: 0.9,
                            ),
                            boxShadow: JebnahTokens.productImageShadow(context),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(19),
                            child: CustomImageWidget(
                              image:
                                  '${splashProvider.baseUrls?.productImageUrl}/${activeImages[index]}',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
