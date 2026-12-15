import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/title_widget.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';
import '../../brand/providers/brand_provider.dart';
import '../../splash/providers/splash_provider.dart';

class BrandCarouselWidget extends StatefulWidget {
  const BrandCarouselWidget({super.key});

  @override
  State<BrandCarouselWidget> createState() => _BrandCarouselWidgetState();
}

class _BrandCarouselWidgetState extends State<BrandCarouselWidget> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);
    final String baseUrl =
        Provider.of<SplashProvider>(context, listen: false)
                .baseUrls
                ?.brandImageUrl ??
            '';

    return Consumer<BrandProvider>(
      builder: (context, brandProvider, _) {
        final brands = brandProvider.brandList;
        if (brands != null && brands.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TitleWidget(
              title: getTranslated('top_brands', context),
              onTap: () => RouteHelper.getAllBrandsScreen(),
            ),
            SizedBox(
              height: 64,
              child: brands == null
                  ? ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: 6,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (_, idx) => Shimmer(
                        duration: const Duration(seconds: 2),
                        enabled: true,
                        child: Container(
                          width: idx == 0 ? 140 : 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: JebnahTokens.surfaceMuted(context),
                            borderRadius: BorderRadius.circular(
                              JebnahTokens.radiusFull,
                            ),
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      itemCount: brands.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final brand = brands[index];
                        final bool isSelected = index == _selectedIndex;
                        final String imgUrl =
                            (brand.image ?? '').startsWith('http')
                                ? brand.image!
                                : '$baseUrl/${brand.image}';

                        return GestureDetector(
                          onTap: () {
                            if (isSelected) {
                              brandProvider.onChangeBrandIndex(index);
                              RouteHelper.getBrandProductsRoute(
                                brandId: '${brand.id}',
                                brandName: brand.name ?? '',
                              );
                            } else {
                              setState(() => _selectedIndex = index);
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            padding: isSelected
                                ? const EdgeInsetsDirectional.fromSTEB(
                                    6,
                                    5,
                                    14,
                                    5,
                                  )
                                : const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? JebnahTokens.green
                                  : JebnahTokens.card(context),
                              borderRadius: BorderRadius.circular(
                                JebnahTokens.radiusFull,
                              ),
                              border: Border.all(
                                color: isSelected
                                    ? JebnahTokens.green
                                    : JebnahTokens.border(context),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (isSelected
                                          ? JebnahTokens.green
                                          : Colors.black)
                                      .withValues(
                                    alpha: isSelected
                                        ? 0.25
                                        : (isDark ? 0.22 : 0.05),
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                  child: ClipOval(
                                    child: CustomImageWidget(
                                      image: imgUrl,
                                      width: 36,
                                      height: 36,
                                      fit: BoxFit.contain,
                                      placeholder: Images.placeHolder,
                                    ),
                                  ),
                                ),
                                if (isSelected) ...[
                                  const SizedBox(width: 8),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 110,
                                    ),
                                    child: Text(
                                      brand.name ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: poppinsBold.copyWith(
                                        fontSize: 12.5,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }
}
