import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

import '../../../common/widgets/custom_image_widget.dart';
import '../../../helper/banner_tap_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../splash/providers/splash_provider.dart';
import '../domain/models/banner_model.dart';
import '../providers/banner_provider.dart';

class DynamicBannerWidget extends StatelessWidget {
  final String section;
  final EdgeInsetsGeometry? padding;
  final bool skipFirstHeroGroup;

  const DynamicBannerWidget({
    super.key,
    required this.section,
    this.padding,
    this.skipFirstHeroGroup = false,
  });

  /// تجميع البانرات بذكاء حسب نوع العرض
  static List<BannerGroup> groupBanners(List<BannerModel> banners) {
    final List<BannerGroup> groups = [];

    for (final banner in banners) {
      final type = banner.displayType ?? 'single';

      if (type == 'single') {
        groups.add(BannerGroup(displayType: 'single', items: [banner]));
      } else {
        if (groups.isNotEmpty &&
            groups.last.displayType == type &&
            (type != 'grid_2x2' || groups.last.items.length < 4)) {
          groups.last.items.add(banner);
        } else {
          groups.add(BannerGroup(displayType: type, items: [banner]));
        }
      }
    }

    return groups;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BannerProvider>(
      builder: (context, bannerProvider, _) {
        // إذا كانت البيانات لا تزال قيد التحميل لأول مرة
        if (bannerProvider.bannerList == null) {
          return skipFirstHeroGroup
              ? const SizedBox.shrink()
              : _buildShimmer(context);
        }

        // جلب البانرات التابعة لهذا القسم تحديداً
        final banners = bannerProvider.getBannersForSection(section);

        // إذا لم توجد أي بانرات لهذا القسم، يختفي الويدجت تماماً دون ترك أي فراغ
        if (banners.isEmpty) {
          return const SizedBox.shrink();
        }

        // التجميع الذكي: تجميع البانرات المتتالية حسب نوع العرض لتمكين الدمج المتنوع في نفس القسم
        List<BannerGroup> groups = groupBanners(banners);

        // في القسم العلوي للموبايل: إذا كان أول عنصر مفرد أو سلايدر أفقي فقد تم عرضه فوق الفئات
        if (skipFirstHeroGroup && groups.isNotEmpty) {
          final firstType = groups.first.displayType;
          if (firstType == 'single' || firstType == 'carousel_horizontal') {
            groups = groups.skip(1).toList();
          }
        }

        if (groups.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: padding ??
              const EdgeInsets.symmetric(
                vertical: Dimensions.paddingSizeSmall,
              ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < groups.length; i++) ...[
                if (i > 0)
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                _renderGroup(context, groups[i]),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _renderGroup(BuildContext context, BannerGroup group) {
    // 1. شبكة 2×2
    if (group.displayType == 'grid_2x2') {
      return _buildGrid2x2(context, group.items);
    }

    // 2. سلايدر أفقي متحرك
    if (group.displayType == 'carousel_horizontal') {
      if (group.items.length == 1) {
        return _buildSingleBanner(context, group.items.first);
      }
      return _CarouselSectionWidget(
        banners: group.items,
        section: section,
      );
    }

    // 3. بانر مفرد ثابت
    return _buildSingleBanner(context, group.items.first);
  }

  /// بناء بانر مفرد ثابت بارتفاع ديناميكي متناسق مع أبعاد الصورة دون اقتصاص
  Widget _buildSingleBanner(BuildContext context, BannerModel banner) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final baseUrl =
        Provider.of<SplashProvider>(context, listen: false).baseUrls?.bannerImageUrl ?? '';

    return Center(
      child: Container(
        width: isDesktop ? Dimensions.webScreenWidth : double.infinity,
        margin: EdgeInsets.symmetric(
          horizontal: isDesktop ? Dimensions.paddingSizeDefault : 0,
        ),
        child: _DynamicAspectBannerTile(
          banner: banner,
          baseUrl: baseUrl,
          borderRadius: 16,
          fallbackHeight: isDesktop ? 180.0 : 140.0,
        ),
      ),
    );
  }

  /// بناء شبكة 2×2 للبانرات
  Widget _buildGrid2x2(BuildContext context, List<BannerModel> banners) {
    final Size size = MediaQuery.sizeOf(context);
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final baseUrl =
        Provider.of<SplashProvider>(context, listen: false).baseUrls?.bannerImageUrl ?? '';

    // نأخذ حتى 4 بانرات
    final displayBanners = banners.take(4).toList();

    return Container(
      width: Dimensions.webScreenWidth,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop
            ? Dimensions.paddingSizeLarge
            : Dimensions.paddingSizeDefault,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double itemWidth = isDesktop
              ? (Dimensions.webScreenWidth - 40) / 2
              : (constraints.maxWidth - Dimensions.paddingSizeSmall) / 2;
          final double itemHeight = isDesktop
              ? 220.0
              : (size.width * 0.48).clamp(140.0, 220.0).roundToDouble();

          return Column(
            children: [
              // الصف الأول
              Row(
                children: [
                  Expanded(
                    child: _buildGridTile(
                      context,
                      displayBanners[0],
                      itemWidth,
                      itemHeight,
                      baseUrl,
                    ),
                  ),
                  if (displayBanners.length > 1) ...[
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Expanded(
                      child: _buildGridTile(
                        context,
                        displayBanners[1],
                        itemWidth,
                        itemHeight,
                        baseUrl,
                      ),
                    ),
                  ],
                ],
              ),

              // الصف الثاني إن وجد
              if (displayBanners.length > 2) ...[
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Row(
                  children: [
                    Expanded(
                      child: _buildGridTile(
                        context,
                        displayBanners[2],
                        itemWidth,
                        itemHeight,
                        baseUrl,
                      ),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Expanded(
                      child: displayBanners.length > 3
                          ? _buildGridTile(
                              context,
                              displayBanners[3],
                              itemWidth,
                              itemHeight,
                              baseUrl,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildGridTile(
    BuildContext context,
    BannerModel banner,
    double width,
    double height,
    String baseUrl,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
      onTap: () => BannerTapHelper.onBannerTap(context, banner),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
          child: CustomImageWidget(
            height: height,
            width: width,
            placeholder: Images.placeHolder,
            image: '$baseUrl/${banner.image}',
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  /// تأثير الشيمر أثناء التحميل الأولي
  Widget _buildShimmer(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double shimmerHeight = section == 'home_top'
        ? (size.width * 0.25).clamp(80.0, 140.0)
        : (size.width * 0.45).clamp(120.0, 180.0);

    return Shimmer(
      duration: const Duration(seconds: 2),
      enabled: true,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeDefault,
          vertical: Dimensions.paddingSizeSmall,
        ),
        height: shimmerHeight,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
          color: Theme.of(context).shadowColor.withValues(alpha: 0.1),
        ),
      ),
    );
  }
}

/// ويدجت السلايدر المتحرك المستقل (StatefulWidget للحفاظ على حالة المؤشر الخاصة به)
class _CarouselSectionWidget extends StatefulWidget {
  final List<BannerModel> banners;
  final String section;

  const _CarouselSectionWidget({
    required this.banners,
    required this.section,
  });

  @override
  State<_CarouselSectionWidget> createState() => _CarouselSectionWidgetState();
}

class _CarouselSectionWidgetState extends State<_CarouselSectionWidget> {
  int _carouselIndex = 0;
  final Map<String, double> _aspectRatios = {};

  String _imgUrl(String baseUrl, BannerModel banner) {
    final raw = banner.image ?? '';
    return raw.startsWith('http') ? raw : '$baseUrl/$raw';
  }

  void _onRatioResolved(String url, double ratio) {
    if (!mounted || ratio <= 0) return;
    final existing = _aspectRatios[url];
    if (existing == null || (existing - ratio).abs() > 0.01) {
      setState(() => _aspectRatios[url] = ratio);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final baseUrl =
        Provider.of<SplashProvider>(context, listen: false).baseUrls?.bannerImageUrl ?? '';

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final double viewportFraction = isDesktop ? 0.33 : 0.90;
        final double itemWidth = maxWidth * viewportFraction - 12;

        double carouselHeight = isDesktop ? 160.0 : (itemWidth * 0.45).clamp(110.0, 260.0);
        if (widget.banners.isNotEmpty) {
          final safeIdx = _carouselIndex % widget.banners.length;
          final activeUrl = _imgUrl(baseUrl, widget.banners[safeIdx]);
          final ratio = _aspectRatios[activeUrl];
          if (ratio != null && ratio > 0) {
            carouselHeight = (itemWidth / ratio).clamp(90.0, 320.0);
          }
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: Dimensions.webScreenWidth,
              height: carouselHeight,
              child: CarouselSlider.builder(
                options: CarouselOptions(
                  height: carouselHeight,
                  autoPlay: widget.banners.length > 1,
                  autoPlayInterval: const Duration(seconds: 5),
                  autoPlayAnimationDuration: const Duration(milliseconds: 800),
                  enlargeCenterPage: isDesktop,
                  viewportFraction: viewportFraction,
                  enlargeFactor: 0.12,
                  enableInfiniteScroll: widget.banners.length > 1,
                  onPageChanged: (index, _) {
                    setState(() {
                      _carouselIndex = index;
                    });
                  },
                ),
                itemCount: widget.banners.length,
                itemBuilder: (context, index, _) {
                  final banner = widget.banners[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: _DynamicAspectBannerTile(
                      banner: banner,
                      baseUrl: baseUrl,
                      borderRadius: 16,
                      fallbackHeight: carouselHeight,
                      fixedHeight: carouselHeight,
                      onAspectRatioResolved: _onRatioResolved,
                    ),
                  );
                },
              ),
            ),

            // مؤشر الصفحات (Dots Indicator)
            if (widget.banners.length > 1) ...[
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.banners.length, (index) {
                  final isSelected = index == _carouselIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 5,
                    width: isSelected ? 18 : 6,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : Theme.of(context).primaryColor.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
                    ),
                  );
                }),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _DynamicAspectBannerTile extends StatefulWidget {
  final BannerModel banner;
  final String baseUrl;
  final double borderRadius;
  final double fallbackHeight;
  final double? fixedHeight;
  final void Function(String url, double ratio)? onAspectRatioResolved;

  const _DynamicAspectBannerTile({
    required this.banner,
    required this.baseUrl,
    required this.borderRadius,
    required this.fallbackHeight,
    this.fixedHeight,
    this.onAspectRatioResolved,
  });

  @override
  State<_DynamicAspectBannerTile> createState() =>
      _DynamicAspectBannerTileState();
}

class _DynamicAspectBannerTileState extends State<_DynamicAspectBannerTile> {
  ImageStream? _imageStream;
  ImageStreamListener? _listener;
  double? _aspectRatio;

  String get _imgUrl {
    final raw = widget.banner.image ?? '';
    return raw.startsWith('http') ? raw : '${widget.baseUrl}/$raw';
  }

  @override
  void initState() {
    super.initState();
    _resolveSize();
  }

  @override
  void didUpdateWidget(covariant _DynamicAspectBannerTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.banner.image != widget.banner.image ||
        oldWidget.baseUrl != widget.baseUrl) {
      _detach();
      _resolveSize();
    }
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  void _detach() {
    if (_imageStream != null && _listener != null) {
      _imageStream!.removeListener(_listener!);
    }
    _imageStream = null;
    _listener = null;
  }

  void _resolveSize() {
    final url = _imgUrl;
    if (url.isEmpty || url.endsWith('/')) return;
    final provider = CachedNetworkImageProvider(url);
    final stream = provider.resolve(ImageConfiguration.empty);
    _imageStream = stream;
    _listener = ImageStreamListener(
      (ImageInfo info, bool _) {
        final w = info.image.width.toDouble();
        final h = info.image.height.toDouble();
        if (w > 0 && h > 0) {
          final ratio = w / h;
          if (mounted && (_aspectRatio == null || (_aspectRatio! - ratio).abs() > 0.01)) {
            setState(() => _aspectRatio = ratio);
          }
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.onAspectRatioResolved?.call(url, ratio);
          });
        }
      },
      onError: (_, _) {},
    );
    stream.addListener(_listener!);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final double targetHeight = widget.fixedHeight ??
            (_aspectRatio != null && _aspectRatio! > 0
                ? (width / _aspectRatio!).clamp(80.0, 360.0)
                : widget.fallbackHeight);

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          width: double.infinity,
          height: targetHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            color: Theme.of(context).cardColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: InkWell(
              onTap: () => BannerTapHelper.onBannerTap(context, widget.banner),
              child: CustomImageWidget(
                height: targetHeight,
                width: double.infinity,
                placeholder: Images.placeHolder,
                image: _imgUrl,
                fit: BoxFit.contain,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// هيكل بيانات تجميع البانرات حسب نوع العرض
class BannerGroup {
  final String displayType;
  final List<BannerModel> items;

  BannerGroup({required this.displayType, required this.items});
}
