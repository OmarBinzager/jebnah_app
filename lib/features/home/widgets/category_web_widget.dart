import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../features/category/providers/category_provider.dart';
import '../../../features/home/widgets/category_shimmer_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class CategoryWidget extends StatelessWidget {
  const CategoryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool isDark = JebnahTokens.isDark(context);

    return Consumer<CategoryProvider>(
      builder: (context, categoryProvider, child) {
        if (categoryProvider.categoryList == null) {
          return const CategoriesShimmerWidget();
        }
        final categoryList = categoryProvider.categoryList!;
        if (categoryList.isEmpty) {
          return const SizedBox.shrink();
        }

        // Desktop: clean horizontal scrollable row
        if (isDesktop) {
          return SizedBox(
            height: 138,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeDefault,
                vertical: 10,
              ),
              itemCount: categoryList.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                if (index == categoryList.length) {
                  return _buildMoreTile(context, size: 76, isDark: isDark);
                }
                final category = categoryList[index];
                return _buildCategoryTile(
                  context,
                  name: category.name ?? '',
                  imageUrl:
                      '${splashProvider.baseUrls?.categoryImageUrl}/${category.image}',
                  size: 76,
                  onTap: () {
                    categoryProvider.onChangeSelectIndex(-1, notify: false);
                    RouteHelper.getCategoryProductsRoute(
                      categoryId: '${category.id}',
                      categoryName: '${category.name}',
                    );
                  },
                );
              },
            ),
          );
        }

        // Mobile: Exact 2-row × 5-column circular grid (9 categories + "المزيد")
        final int maxCategories =
            categoryList.length > 9 ? 9 : categoryList.length;
        final int totalItems = maxCategories + 1;

        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 8,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemCount: totalItems,
            itemBuilder: (context, index) {
              if (index == maxCategories) {
                return _buildMoreTile(context, size: 54, isDark: isDark);
              }
              final category = categoryList[index];
              return _buildCategoryTile(
                context,
                name: category.name ?? '',
                imageUrl:
                    '${splashProvider.baseUrls?.categoryImageUrl}/${category.image}',
                size: 54,
                onTap: () {
                  categoryProvider.onChangeSelectIndex(-1, notify: false);
                  RouteHelper.getCategoryProductsRoute(
                    categoryId: '${category.id}',
                    categoryName: '${category.name}',
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCategoryTile(
    BuildContext context, {
    required String name,
    required String imageUrl,
    required double size,
    required VoidCallback onTap,
  }) {
    final bool isDark = JebnahTokens.isDark(context);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? JebnahTokens.navyCardDark
                  : JebnahTokens.navyMid,
              border: Border.all(
                color: isDark
                    ? JebnahTokens.borderDark
                    : JebnahTokens.borderLight,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: JebnahTokens.navyDark.withValues(
                    alpha: isDark ? 0.30 : 0.08,
                  ),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipOval(
              child: CustomImageWidget(
                image: imageUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: poppinsMedium.copyWith(
              fontSize: 11,
              color: JebnahTokens.textPrimary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoreTile(
    BuildContext context, {
    required double size,
    required bool isDark,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => RouteHelper.getAllCategoryScreen(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark ? JebnahTokens.green : JebnahTokens.navyMid,
              boxShadow: [
                BoxShadow(
                  color: (isDark ? JebnahTokens.green : JebnahTokens.navyMid)
                      .withValues(alpha: 0.28),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: JebnahIcon(
                JebnahIcons.categoriesFill,
                size: 24,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            getTranslated('more', context),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: poppinsSemiBold.copyWith(
              fontSize: 11,
              color: isDark ? JebnahTokens.green : JebnahTokens.navyMid,
            ),
          ),
        ],
      ),
    );
  }
}
