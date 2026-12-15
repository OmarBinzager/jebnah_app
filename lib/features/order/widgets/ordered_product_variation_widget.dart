import 'package:flutter/material.dart';
import '../../../features/order/domain/models/order_details_model.dart';
import '../../../features/product/widgets/variation_widget.dart';
import '../../../helper/order_helper.dart';
import '../../../theme/jebnah_design_tokens.dart';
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
    final String rawVariant = (orderDetailsModel.variant ?? '').trim();
    final String displayText =
        (formattedVal.isNotEmpty && formattedVal != 'null')
            ? formattedVal
            : (rawVariant != 'null' ? rawVariant : '');

    Color? swatchColor = VariationWidget.parseHexColor(
      orderDetailsModel.colorCode,
    );
    if (swatchColor == null &&
        orderDetailsModel.formattedVariation != null) {
      for (final entry in orderDetailsModel.formattedVariation!.entries) {
        final String keyLower = entry.key.toLowerCase();
        if (keyLower == 'color' || keyLower == 'colour' || keyLower == 'اللون') {
          swatchColor = VariationWidget.parseHexColor(entry.value?.toString());
          if (swatchColor != null) break;
        }
      }
    }

    if (displayText.isEmpty && swatchColor == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: JebnahTokens.surface(context),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: JebnahTokens.border(context).withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (swatchColor != null) ...[
            Container(
              height: 11,
              width: 11,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: swatchColor,
                border: Border.all(color: Colors.black26, width: 0.7),
              ),
            ),
            if (displayText.isNotEmpty) const SizedBox(width: 5),
          ],
          if (displayText.isNotEmpty)
            Flexible(
              child: Text(
                displayText,
                style: poppinsRegular.copyWith(
                  fontSize: Dimensions.fontSizeExtraSmall,
                  color: JebnahTokens.textMuted(context),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}
