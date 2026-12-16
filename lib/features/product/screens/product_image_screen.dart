import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:provider/provider.dart';

import '../../../common/providers/product_provider.dart';
import '../../../common/widgets/custom_app_bar_widget.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../theme/jebnah_design_tokens.dart';

class ProductImageScreen extends StatefulWidget {
  final String? title;
  final String? baseUrl;
  final List<dynamic>? imageList;
  const ProductImageScreen({
    super.key,
    required this.title,
    required this.imageList,
    required this.baseUrl,
  });

  @override
  State<ProductImageScreen> createState() => _ProductImageScreenState();
}

class _ProductImageScreenState extends State<ProductImageScreen> {
  int pageIndex = 0;
  PageController? _pageController;

  @override
  void initState() {
    super.initState();
    final int sliderIdx =
        Provider.of<ProductProvider>(context, listen: false).imageSliderIndex ??
        0;
    final int count = widget.imageList?.length ?? 0;
    pageIndex = count > 0 ? sliderIdx.clamp(0, count - 1) : 0;
    _pageController = PageController(initialPage: pageIndex);
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int imageCount = widget.imageList?.length ?? 0;

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: CustomAppBarWidget(title: widget.title, isCenter: false),
        body: Center(
          child: SizedBox(
            width: 1170,
            child: Stack(
              children: [
                PhotoViewGallery.builder(
                  scrollPhysics: const BouncingScrollPhysics(),
                  builder: (BuildContext context, int index) {
                    return PhotoViewGalleryPageOptions(
                      onScaleEnd: (context, scaleEndDetails, controllerValue) {},
                      imageProvider: NetworkImage(
                        '${widget.baseUrl}/${widget.imageList![index]}',
                      ),
                      initialScale: PhotoViewComputedScale.contained,
                    );
                  },
                  backgroundDecoration: BoxDecoration(
                    color: JebnahTokens.background(context),
                  ),
                  itemCount: imageCount,
                  loadingBuilder: (context, event) => Center(
                    child: SizedBox(
                      width: 24.0,
                      height: 24.0,
                      child: CircularProgressIndicator(
                        value:
                            (event == null ||
                                event.expectedTotalBytes == null ||
                                event.expectedTotalBytes == 0)
                            ? null
                            : event.cumulativeBytesLoaded /
                                  event.expectedTotalBytes!,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          JebnahTokens.green,
                        ),
                      ),
                    ),
                  ),
                  pageController: _pageController,
                  onPageChanged: (int index) {
                    setState(() {
                      pageIndex = index;
                    });
                  },
                ),

                if (imageCount > 1) ...[
                  Positioned(
                    left: 12,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: pageIndex > 0
                            ? () {
                                _pageController?.animateToPage(
                                  pageIndex - 1,
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: JebnahTokens.card(
                              context,
                            ).withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: JebnahTokens.border(context),
                            ),
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: pageIndex > 0
                                ? JebnahTokens.textPrimary(context)
                                : JebnahTokens.textMuted(
                                    context,
                                  ).withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: pageIndex < imageCount - 1
                            ? () {
                                _pageController?.animateToPage(
                                  pageIndex + 1,
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: JebnahTokens.card(
                              context,
                            ).withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: JebnahTokens.border(context),
                            ),
                          ),
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 18,
                            color: pageIndex < imageCount - 1
                                ? JebnahTokens.textPrimary(context)
                                : JebnahTokens.textMuted(
                                    context,
                                  ).withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
