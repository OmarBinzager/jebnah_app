import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../common/providers/product_provider.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/wish_button_widget.dart';
import '../../../helper/route_helper.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/app_constants.dart';
import '../../../utill/styles.dart';

class DetailsAppBarWidget extends StatefulWidget
    implements PreferredSizeWidget {
  final String? title;
  const DetailsAppBarWidget({super.key, this.title});

  @override
  DetailsAppBarWidgetState createState() => DetailsAppBarWidgetState();

  @override
  Size get preferredSize => const Size(double.maxFinite, 56);
}

class DetailsAppBarWidgetState extends State<DetailsAppBarWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void shake() {
    controller.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);

    return AppBar(
      backgroundColor: JebnahTokens.background(context),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      leadingWidth: 56,
      leading: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12),
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                if (context.canPop()) {
                  context.pop();
                } else if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  RouteHelper.getMainRoute(
                    action: RouteAction.pushNamedAndRemoveUntil,
                  );
                }
              },
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? JebnahTokens.navyCardDark
                      : JebnahTokens.surfaceMutedLight,
                  border: Border.all(
                    color: JebnahTokens.border(context).withValues(alpha: 0.7),
                    width: 0.8,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: JebnahTokens.textPrimary(context),
                    size: 17,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      title: Text(
        widget.title ?? '',
        style: poppinsBold.copyWith(
          fontSize: 16,
          color: JebnahTokens.textPrimary(context),
        ),
      ),
      actions: [
        Consumer<ProductProvider>(
          builder: (context, productProvider, _) {
            final product = productProvider.product;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (product != null)
                  IconButton(
                    onPressed: () {
                      final url =
                          '${AppConstants.webHostUrl}/product-details/${product.id}';
                      SharePlus.instance.share(
                        ShareParams(text: '${product.name ?? ''}\n$url'),
                      );
                    },
                    icon: JebnahIcon(
                      JebnahIcons.shareLine,
                      size: 21,
                      color: JebnahTokens.textPrimary(context),
                    ),
                  ),
                if (product != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: WishButtonWidget(
                      product: product,
                      size: 36,
                    ),
                  )
                else
                  const SizedBox(width: 12),
              ],
            );
          },
        ),
      ],
    );
  }
}
