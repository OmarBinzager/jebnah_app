import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../common/providers/cart_provider.dart';
import '../../../../features/category/providers/category_provider.dart';
import '../../../../features/splash/providers/splash_provider.dart';
import '../../../../helper/route_helper.dart';
import '../../../../localization/language_constraints.dart';
import '../../../../theme/jebnah_design_tokens.dart';
import '../../../../utill/styles.dart';

class CustomAppBarWidget extends StatelessWidget
    implements PreferredSizeWidget {
  final String? title;
  final Widget? titleBadge;
  final Widget? subTitle;
  final bool isBackButtonExist;
  final Function? onBackPressed;
  final bool isCenter;
  final bool isElevation;
  final bool fromCategory;
  final Widget? actionView;

  const CustomAppBarWidget({
    super.key,
    required this.title,
    this.titleBadge,
    this.isBackButtonExist = true,
    this.onBackPressed,
    this.isCenter = true,
    this.isElevation = false,
    this.fromCategory = false,
    this.actionView,
    this.subTitle,
  });

  @override
  Widget build(BuildContext context) {
    final CategoryProvider categoryProvider = Provider.of<CategoryProvider>(
      context,
      listen: false,
    );

    return AppBar(
      title: Column(
        crossAxisAlignment: isCenter
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  title ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: poppinsBold.copyWith(
                    fontSize: 18,
                    color: JebnahTokens.textPrimary(context),
                  ),
                ),
              ),
              if (titleBadge != null) ...[
                const SizedBox(width: 8),
                titleBadge!,
              ],
            ],
          ),
          ?subTitle,
        ],
      ),
      centerTitle: isCenter,
      leading: isBackButtonExist
          ? IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: JebnahTokens.textPrimary(context),
              ),
              onPressed: () {
                if (onBackPressed != null) {
                  onBackPressed!();
                  return;
                } else if (context.canPop()) {
                  context.pop();
                  return;
                } else if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                  return;
                } else {
                  RouteHelper.getMainRoute(
                    action: RouteAction.pushNamedAndRemoveUntil,
                  );
                  return;
                }
              },
            )
          : const SizedBox(),
      backgroundColor: JebnahTokens.background(context),
      surfaceTintColor: Colors.transparent,
      elevation: isElevation ? 2 : 0,
      bottom: isElevation
          ? null
          : PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                color: JebnahTokens.border(context).withValues(alpha: 0.6),
              ),
            ),
      actions: [
        if (fromCategory)
          IconButton(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  color: JebnahTokens.textPrimary(context),
                  size: 24,
                ),
                Positioned(
                  top: -6,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: JebnahTokens.green,
                    ),
                    child: Text(
                      '${Provider.of<CartProvider>(context).getTotalCartQuantity()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            onPressed: () {
              Provider.of<SplashProvider>(
                context,
                listen: false,
              ).setPageIndex(2);
              RouteHelper.getMainRoute(
                action: RouteAction.pushReplacement,
                pageIndex: 2,
              );
            },
          ),

        if (fromCategory)
          PopupMenuButton(
            elevation: 8,
            enabled: true,
            icon: Icon(
              Icons.more_vert_rounded,
              color: JebnahTokens.textPrimary(context),
            ),
            onSelected: (String? value) {
              int index = categoryProvider.allSortBy.indexOf(value);
              categoryProvider.sortCategoryProduct(index);
            },
            itemBuilder: (context) {
              return categoryProvider.allSortBy.map((choice) {
                return PopupMenuItem(
                  value: choice,
                  child: Text(getTranslated(choice, context)),
                );
              }).toList();
            },
          ),

        ?actionView,
      ],
    );
  }

  @override
  Size get preferredSize => const Size(double.maxFinite, 56);
}
