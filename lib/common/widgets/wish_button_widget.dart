import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../common/models/product_model.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../../../features/wishlist/providers/wishlist_provider.dart';
import '../../../../helper/custom_snackbar_helper.dart';
import '../../../../localization/language_constraints.dart';
import '../../../../theme/jebnah_design_tokens.dart';
import 'jebnah_icon.dart';

class WishButtonWidget extends StatelessWidget {
  final Product? product;
  final EdgeInsetsGeometry edgeInset;
  final double size;

  const WishButtonWidget({
    super.key,
    required this.product,
    this.edgeInset = EdgeInsets.zero,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);

    return Consumer<WishListProvider>(
      builder: (context, wishList, child) {
        final bool isWishlisted =
            product != null && wishList.wishIdList.contains(product!.id);

        return Tooltip(
          message: getTranslated('click_to_add_to_your_wish_list', context),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                if (product == null) return;
                if (Provider.of<AuthProvider>(
                  context,
                  listen: false,
                ).isLoggedIn()) {
                  isWishlisted
                      ? wishList.removeFromWishList(product!, context)
                      : wishList.addToWishList(product!, context);
                } else {
                  showCustomSnackBarHelper(
                    getTranslated('now_you_are_in_guest_mode', context),
                  );
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: size,
                height: size,
                padding: edgeInset,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? JebnahTokens.navyDark.withValues(alpha: 0.92)
                      : Colors.white.withValues(alpha: 0.96),
                  border: Border.all(
                    color: isDark
                        ? JebnahTokens.borderDark
                        : Colors.black.withValues(alpha: 0.06),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.3 : 0.08,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: JebnahIcon(
                    isWishlisted ? JebnahIcons.heartFill : JebnahIcons.heartLine,
                    size: size * 0.54,
                    color: isWishlisted
                        ? JebnahTokens.rose
                        : (isDark
                            ? JebnahTokens.mutedDark
                            : JebnahTokens.textLight),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
