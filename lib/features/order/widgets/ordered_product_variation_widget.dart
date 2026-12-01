import 'package:flutter/material.dart';
import '../../../features/order/domain/models/order_details_model.dart';
import '../../../features/product/widgets/variation_widget.dart';
import '../../../helper/order_helper.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class OrderedProductVariationWidget extends StatelessWidget {
  final OrderDetailsModel orderDetailsModel;
  const OrderedProductVariationWidget({
    super.key,
    required this.orderDetailsModel,
  });

  @override
  Widget build(BuildContext context) {
    final String formattedVal = OrderHelper.getVariationValue(
      orderDetailsModel.formattedVariation,
    );
    final String displayText = (formattedVal.isNotEmpty && formattedVal != 'null')
        ? formattedVal
        : (orderDetailsModel.variant ?? '');
    final Color? swatchColor = VariationWidget.parseHexColor(
      orderDetailsModel.colorCode,
    );

    return (displayText.isNotEmpty && displayText != 'null') || swatchColor != null
        ? Row(
            children: [
              Container(
                height: 11,
                width: 11,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: swatchColor ?? Theme.of(context).textTheme.bodyLarge!.color,
                  border: swatchColor != null
                      ? Border.all(color: Colors.black26, width: 0.7)
                      : null,
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeExtraSmall),

              if (displayText.isNotEmpty && displayText != 'null')
                Flexible(
                  child: Text(
                    displayText,
                    style: poppinsRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          )
        : const SizedBox();
  }
}
