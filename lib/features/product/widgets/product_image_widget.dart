import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../common/models/product_model.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/providers/product_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../utill/dimensions.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/wish_button_widget.dart';
import 'package:provider/provider.dart';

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
    _lastColorCode = cartProvider.selectedColorCode;
    _lastSelectedIndex = cartProvider.productSelect;
    _pageController = PageController(initialPage: _lastSelectedIndex);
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
        if (!mounted || _pageController == null || !_pageController!.hasClients) return;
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

    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        final List<String> activeImages =
            widget.productModel?.imagesForColor(cartProvider.selectedColorCode) ?? [];
        _syncPageController(
          cartProvider.selectedColorCode,
          cartProvider.productSelect,
          activeImages.length,
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                InkWell(
                  onTap: activeImages.isEmpty
                      ? null
                      : () => RouteHelper.getProductImagesRoute(
                            widget.productModel?.name,
                            jsonEncode(activeImages),
                            splashProvider.baseUrls?.productImageUrl ?? '',
                          ),
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width,
                    height: ResponsiveHelper.isDesktop(context)
                        ? 350
                        : MediaQuery.of(context).size.height * 0.4,
                    child: activeImages.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: const CustomImageWidget(
                                image: '',
                                fit: BoxFit.contain,
                              ),
                            ),
                          )
                        : PageView.builder(
                            controller: _pageController,
                            itemCount: activeImages.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: CustomImageWidget(
                                    image:
                                        '${splashProvider.baseUrls?.productImageUrl}/${activeImages[index]}',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              );
                            },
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
                          ),
                  ),
                ),

                Positioned(
                  top: 26,
                  right: 26,
                  child: WishButtonWidget(
                    product: widget.productModel,
                    edgeInset: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
