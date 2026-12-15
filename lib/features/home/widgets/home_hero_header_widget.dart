import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/widgets/custom_asset_image_widget.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../features/notification/providers/notification_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/banner_tap_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';
import '../domain/models/banner_model.dart';
import '../providers/banner_provider.dart';
import 'dynamic_banner_widget.dart';

class HomeHeroHeaderWidget extends StatefulWidget {
  const HomeHeroHeaderWidget({super.key});

  @override
  State<HomeHeroHeaderWidget> createState() => _HomeHeroHeaderWidgetState();
}

class _HomeHeroHeaderWidgetState extends State<HomeHeroHeaderWidget> {
  int _currentBannerIndex = 0;
  final Map<String, double> _bannerAspectRatios = {};

  String _resolveBannerUrl(String baseUrl, BannerModel banner) {
    final raw = banner.image ?? '';
    return raw.startsWith('http') ? raw : '$baseUrl/$raw';
  }

  void _onAspectRatioResolved(String url, double aspectRatio) {
    if (!mounted || aspectRatio <= 0) return;
    final existing = _bannerAspectRatios[url];
    if (existing == null || (existing - aspectRatio).abs() > 0.01) {
      setState(() {
        _bannerAspectRatios[url] = aspectRatio;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarTop = MediaQuery.paddingOf(context).top;
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isDark = JebnahTokens.isDark(context);
    final String baseUrl =
        Provider.of<SplashProvider>(context, listen: false)
                .baseUrls
                ?.bannerImageUrl ??
            '';

    return Consumer<BannerProvider>(
      builder: (context, bannerProvider, _) {
        final List<BannerModel>? allBanners = bannerProvider.bannerList;
        final List<BannerModel> homeTopBanners =
            bannerProvider.getBannersForSection('home_top');
        final List<BannerGroup> groups =
            DynamicBannerWidget.groupBanners(homeTopBanners);

        // Only the 1st group of home_top goes in the Hero if it is single or carousel_horizontal.
        // Remaining home_top groups (and grid_2x2 if first) render below Categories.
        List<BannerModel> heroBanners = const [];
        if (groups.isNotEmpty) {
          final firstType = groups.first.displayType;
          if (firstType == 'single' || firstType == 'carousel_horizontal') {
            heroBanners = groups.first.items;
          }
        }
        final bool isLoading = allBanners == null;
        final bool hasBanners = isLoading || heroBanners.isNotEmpty;

        // Compute dynamic banner height from the active banner's natural aspect ratio
        final double bannerWidth = heroBanners.length <= 1
            ? (screenWidth - 32)
            : (screenWidth * 0.92 - 8);
        double bannerHeight = (screenWidth * 0.44).clamp(155.0, 210.0);
        if (!isLoading && heroBanners.isNotEmpty) {
          final int safeIdx = _currentBannerIndex % heroBanners.length;
          final String activeUrl = _resolveBannerUrl(
            baseUrl,
            heroBanners[safeIdx],
          );
          final double? ratio = _bannerAspectRatios[activeUrl];
          if (ratio != null && ratio > 0) {
            bannerHeight = (bannerWidth / ratio).clamp(110.0, 340.0);
          }
        }

        // Navy header backdrop height extends behind top half of the overlapping banner
        final double headerContentHeight = statusBarTop + 126;
        final double navyBackdropHeight =
            hasBanners ? headerContentHeight + (bannerHeight * 0.56) : headerContentHeight + 16;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                // 1. Deep Navy Radial Gradient Backdrop
                Container(
                  width: double.infinity,
                  height: navyBackdropHeight,
                  decoration: const BoxDecoration(
                    gradient: JebnahTokens.brandRadialGradient,
                  ),
                ),

                // 2. Foreground Content (Top Bar + Search + Overlapping Hero Banner)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: statusBarTop + 10),

                    // Top Bar: Logo (start) + Bag & Notification Bell (end)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const CustomAssetImageWidget(
                            Images.darkAppLogo,
                            height: 36,
                            fit: BoxFit.contain,
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Cart / Bag Icon with badge
                              Consumer<CartProvider>(
                                builder: (context, cartProvider, _) {
                                  final int count =
                                      cartProvider.getTotalCartQuantity();
                                  return _HeaderActionIcon(
                                    icon: JebnahIcons.bagLine,
                                    showDot: count > 0,
                                    count: count,
                                    onTap: () {
                                      Provider.of<SplashProvider>(
                                        context,
                                        listen: false,
                                      ).setPageIndex(2);
                                    },
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              // Notification Bell Icon with red dot
                              Consumer<NotificationProvider>(
                                builder: (context, notifProvider, _) {
                                  final bool hasNotif =
                                      (notifProvider.notificationList?.isNotEmpty ??
                                          false);
                                  return _HeaderActionIcon(
                                    icon: JebnahIcons.bellLine,
                                    showDot: hasNotif,
                                    onTap: () {
                                      RouteHelper.getNotificationScreen();
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Search Bar with Camera (Visual Search)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => RouteHelper.getSearchProduct(),
                        child: Container(
                          height: 46,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: JebnahTokens.navyInputDark.withValues(
                              alpha: 0.78,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.10),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              JebnahIcon(
                                JebnahIcons.search,
                                size: 20,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  getTranslated('search_for_product', context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: poppinsRegular.copyWith(
                                    fontSize: 13.5,
                                    color: Colors.white.withValues(alpha: 0.70),
                                  ),
                                ),
                              ),
                              InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => RouteHelper.getSearchProduct(),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: JebnahIcon(
                                    JebnahIcons.camera,
                                    size: 20,
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Overlapping Hero Banner Carousel
                    if (hasBanners) ...[
                      const SizedBox(height: 16),
                      if (isLoading)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Shimmer(
                              duration: const Duration(seconds: 2),
                              enabled: true,
                              child: Container(
                                height: bannerHeight,
                                width: double.infinity,
                                color: JebnahTokens.navyMid,
                              ),
                            ),
                          ),
                        )
                      else
                        _buildBannerCarousel(
                          context,
                          heroBanners,
                          bannerHeight,
                        ),
                    ],
                  ],
                ),
              ],
            ),

            // Pagination Pill Indicator below overlapping banner
            if (!isLoading && heroBanners.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(heroBanners.length, (idx) {
                    final bool isActive =
                        idx == (_currentBannerIndex % heroBanners.length);
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: isActive ? 26 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isActive
                            ? (isDark
                                ? JebnahTokens.green
                                : JebnahTokens.navyMid)
                            : JebnahTokens.border(context),
                        borderRadius: BorderRadius.circular(
                          JebnahTokens.radiusFull,
                        ),
                      ),
                    );
                  }),
                ),
              )
            else
              const SizedBox(height: 10),
          ],
        );
      },
    );
  }

  Widget _buildBannerCarousel(
    BuildContext context,
    List<BannerModel> banners,
    double height,
  ) {
    final String baseUrl =
        Provider.of<SplashProvider>(context, listen: false)
                .baseUrls
                ?.bannerImageUrl ??
            '';

    if (banners.length == 1) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: _BannerCard(
          banner: banners.first,
          baseUrl: baseUrl,
          height: height,
          onAspectRatioResolved: _onAspectRatioResolved,
        ),
      );
    }

    return CarouselSlider.builder(
      itemCount: banners.length,
      options: CarouselOptions(
        height: height,
        viewportFraction: 0.92,
        enlargeCenterPage: true,
        enlargeFactor: 0.08,
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 5),
        onPageChanged: (index, _) {
          setState(() => _currentBannerIndex = index);
        },
      ),
      itemBuilder: (context, index, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: _BannerCard(
            banner: banners[index],
            baseUrl: baseUrl,
            height: height,
            onAspectRatioResolved: _onAspectRatioResolved,
          ),
        );
      },
    );
  }
}

class _BannerCard extends StatefulWidget {
  final BannerModel banner;
  final String baseUrl;
  final double height;
  final void Function(String url, double aspectRatio) onAspectRatioResolved;

  const _BannerCard({
    required this.banner,
    required this.baseUrl,
    required this.height,
    required this.onAspectRatioResolved,
  });

  @override
  State<_BannerCard> createState() => _BannerCardState();
}

class _BannerCardState extends State<_BannerCard> {
  ImageStream? _imageStream;
  ImageStreamListener? _listener;

  String get _imgUrl {
    final raw = widget.banner.image ?? '';
    return raw.startsWith('http') ? raw : '${widget.baseUrl}/$raw';
  }

  @override
  void initState() {
    super.initState();
    _resolveImageSize();
  }

  @override
  void didUpdateWidget(covariant _BannerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.banner.image != widget.banner.image ||
        oldWidget.baseUrl != widget.baseUrl) {
      _detachListener();
      _resolveImageSize();
    }
  }

  @override
  void dispose() {
    _detachListener();
    super.dispose();
  }

  void _detachListener() {
    if (_imageStream != null && _listener != null) {
      _imageStream!.removeListener(_listener!);
    }
    _imageStream = null;
    _listener = null;
  }

  void _resolveImageSize() {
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
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.onAspectRatioResolved(url, w / h);
          });
        }
      },
      onError: (_, _) {},
    );
    stream.addListener(_listener!);
  }

  @override
  Widget build(BuildContext context) {
    final String img = _imgUrl;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: JebnahTokens.navyDark.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: () => BannerTapHelper.onBannerTap(context, widget.banner),
          child: CustomImageWidget(
            image: img,
            height: widget.height,
            width: double.infinity,
            fit: BoxFit.contain,
            placeholder: Images.placeHolder,
          ),
        ),
      ),
    );
  }
}

class _HeaderActionIcon extends StatelessWidget {
  final String icon;
  final bool showDot;
  final int count;
  final VoidCallback onTap;

  const _HeaderActionIcon({
    required this.icon,
    required this.onTap,
    this.showDot = false,
    this.count = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              JebnahIcon(icon, size: 23, color: Colors.white),
              if (showDot)
                PositionedDirectional(
                  top: -2,
                  end: -2,
                  child: count > 0
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 15,
                            minHeight: 15,
                          ),
                          decoration: const BoxDecoration(
                            color: JebnahTokens.rose,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              count > 99 ? '99+' : '$count',
                              style: poppinsBold.copyWith(
                                fontSize: 8.5,
                                color: Colors.white,
                                height: 1.1,
                              ),
                            ),
                          ),
                        )
                      : Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: JebnahTokens.rose,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: JebnahTokens.navyMid,
                              width: 1.2,
                            ),
                          ),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
