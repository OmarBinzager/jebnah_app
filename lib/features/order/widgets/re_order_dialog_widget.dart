import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/models/cart_model.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/widgets/custom_alert_dialog_widget.dart';
import '../../../common/widgets/custom_directionality_widget.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/custom_single_child_list_widget.dart';
import '../../../features/order/domain/models/order_details_model.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/order_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';

class ReOrderDialogWidget extends StatelessWidget {
  const ReOrderDialogWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        return CustomAlertDialogWidget(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  getTranslated('re_order', context),
                  style: poppinsBold.copyWith(
                    fontSize: 17,
                    color: JebnahTokens.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: SingleChildScrollView(
                    child: CustomSingleChildListWidget(
                      itemCount: orderProvider.reOrderCartList.length,
                      itemBuilder: (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ReOrderProductItem(
                            cart: orderProvider.reOrderCartList[index],
                            index: index,
                            orderDetailsModel:
                                orderProvider.orderDetails![index],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          side: BorderSide(
                            color: JebnahTokens.border(context),
                          ),
                        ),
                        child: Text(
                          getTranslated('cancel', context),
                          style: poppinsSemiBold.copyWith(
                            color: JebnahTokens.textPrimary(context),
                            fontSize: Dimensions.fontSizeDefault,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => OrderHelper.addToCartReorderProduct(
                          cartList: orderProvider.reOrderCartList,
                        ),
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: JebnahTokens.green,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          getTranslated('confirm', context),
                          style: poppinsBold.copyWith(
                            color: Colors.white,
                            fontSize: Dimensions.fontSizeDefault,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ReOrderProductItem extends StatelessWidget {
  final OrderDetailsModel orderDetailsModel;
  final CartModel cart;
  final int index;
  const ReOrderProductItem({
    super.key,
    required this.cart,
    required this.index,
    required this.orderDetailsModel,
  });

  @override
  Widget build(BuildContext context) {
    String? variationText = '';
    if (cart.variation != null) {
      List<String> variationTypes = cart.variation!.type!.split('-');
      if (variationTypes.length == cart.product!.choiceOptions!.length) {
        int index = 0;
        for (var choice in cart.product!.choiceOptions!) {
          variationText =
              '${variationText!}${(index == 0) ? '' : ',  '}${choice.title} - ${variationTypes[index]}';
          index = index + 1;
        }
      } else {
        variationText = cart.product!.variations![0].type;
      }
    }

    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        bool isProductNotAvailable =
            (cartProvider.isExistInCart(cart) != null) ||
            (cart.stock != null && cart.stock! < 1);

        return Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isProductNotAvailable
                    ? JebnahTokens.rose.withValues(alpha: 0.08)
                    : JebnahTokens.surfaceMuted(context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isProductNotAvailable
                      ? JebnahTokens.rose.withValues(alpha: 0.35)
                      : JebnahTokens.border(context),
                ),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CustomImageWidget(
                      placeholder: Images.placeHolder,
                      image:
                          '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.productImageUrl}/${cart.image}',
                      height: 66,
                      width: 72,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 26),
                          child: Text(
                            cart.name!,
                            style: poppinsSemiBold.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: JebnahTokens.textPrimary(context),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: CustomDirectionalityWidget(
                                child: Text(
                                  PriceConverterHelper.convertPrice(
                                    context,
                                    cart.price,
                                  ),
                                  style: poppinsBold.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                    color: JebnahTokens.green,
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              '${cart.capacity} ${cart.unit}',
                              style: poppinsRegular.copyWith(
                                fontSize: Dimensions.fontSizeExtraSmall,
                                color: JebnahTokens.textMuted(context),
                              ),
                            ),
                          ],
                        ),
                        if (cart.product!.variations!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            variationText!,
                            maxLines: 1,
                            style: poppinsRegular.copyWith(
                              fontSize: Dimensions.fontSizeExtraSmall,
                              color: JebnahTokens.textMuted(context),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (orderDetailsModel.price != cart.price)
              Positioned(
                top: 0,
                left: 0,
                child: ReOrderTagView(
                  message: getTranslated('price_updated', context),
                  color: JebnahTokens.green,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    bottomRight: Radius.circular(10),
                  ),
                ),
              ),

            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isProductNotAvailable
                      ? JebnahTokens.rose
                      : JebnahTokens.green,
                ),
                child: Icon(
                  isProductNotAvailable
                      ? Icons.close_rounded
                      : Icons.check_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ),

            if (isProductNotAvailable)
              Positioned(
                bottom: 0,
                right: 0,
                child: ReOrderTagView(
                  message: getTranslated(
                    (cart.stock != null && cart.stock! < 1)
                        ? 'out_of_stock'
                        : 'already_added',
                    context,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class ReOrderTagView extends StatelessWidget {
  final BorderRadiusGeometry? borderRadius;
  final Color? color;
  final String message;
  const ReOrderTagView({
    super.key,
    this.borderRadius,
    this.color,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius:
            borderRadius ??
            const BorderRadius.only(
              topLeft: Radius.circular(10),
              bottomRight: Radius.circular(14),
            ),
        color: color ?? JebnahTokens.rose,
      ),
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
      child: Text(
        message,
        style: poppinsMedium.copyWith(
          fontSize: Dimensions.fontSizeExtraSmall,
          color: Colors.white,
        ),
      ),
    );
  }
}
