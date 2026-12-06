import 'package:flutter/material.dart';
import '../../../common/models/product_model.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/providers/product_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';
import 'package:provider/provider.dart';

class VariationWidget extends StatelessWidget {
  final Product? product;
  const VariationWidget({super.key, required this.product});

  static Color? parseHexColor(String? code) {
    final norm = Product.normalizeHexColor(code);
    if (norm == null) return null;
    final hex = norm.replaceFirst('#', '');
    if (hex.length == 6) {
      final int? value = int.tryParse('FF$hex', radix: 16);
      return value != null ? Color(value) : null;
    }
    if (hex.length == 3) {
      final expanded = hex.split('').map((c) => '$c$c').join();
      final int? value = int.tryParse('FF$expanded', radix: 16);
      return value != null ? Color(value) : null;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (product == null) return const SizedBox.shrink();

    final List<ColorImageModel> colorVariants = product!.resolvedColorVariants;
    final List<ChoiceOptions> choices = product!.choiceOptions ?? [];
    if (colorVariants.isEmpty && choices.isEmpty) {
      return const SizedBox.shrink();
    }

    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        final String? selectedColorCode = cartProvider.selectedColorCode;
        String? selectedColorName;
        for (final cv in colorVariants) {
          if (cv.code == selectedColorCode) {
            selectedColorName = cv.name;
            break;
          }
        }

        return Padding(
          padding: ResponsiveHelper.isDesktop(context)
              ? const EdgeInsets.symmetric(
                  vertical: Dimensions.paddingSizeSmall,
                  horizontal: Dimensions.paddingSizeLarge,
                )
              : const EdgeInsets.symmetric(
                  vertical: Dimensions.paddingSizeSmall,
                  horizontal: Dimensions.paddingSizeLarge,
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (colorVariants.isNotEmpty) ...[
                Row(
                  children: [
                    Text(
                      isRtl ? 'اللون:' : 'Color:',
                      style: poppinsMedium.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (selectedColorName != null &&
                        selectedColorName.isNotEmpty &&
                        selectedColorName != selectedColorCode) ...[
                      const SizedBox(width: 6),
                      Text(
                        selectedColorName,
                        style: poppinsRegular.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: colorVariants.map((cv) {
                    final bool isSelected = cv.code == selectedColorCode;
                    final bool inStock = product!.isColorInStock(cv.code);
                    final Color swatchColor =
                        parseHexColor(cv.code) ?? Theme.of(context).primaryColor;
                    final bool isLight = swatchColor.computeLuminance() > 0.72;

                    return Tooltip(
                      message: cv.name ?? cv.code ?? '',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () {
                          cartProvider.setSelectedColor(
                            cv.code,
                            product: product,
                          );
                          Provider.of<ProductProvider>(
                            context,
                            listen: false,
                          ).setImageSliderSelectedIndex(0);
                        },
                        child: Container(
                          width: 38,
                          height: 38,
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : Theme.of(context).dividerColor,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: inStock
                                      ? swatchColor
                                      : swatchColor.withValues(alpha: 0.45),
                                  border: Border.all(
                                    color: Colors.black.withValues(alpha: 0.12),
                                    width: 0.7,
                                  ),
                                ),
                              ),
                              if (!inStock)
                                Transform.rotate(
                                  angle: -0.785,
                                  child: Container(
                                    width: 28,
                                    height: 2,
                                    color: isLight ? Colors.black54 : Colors.white,
                                  ),
                                )
                              else if (isSelected)
                                Icon(
                                  Icons.check,
                                  size: 16,
                                  color: isLight ? Colors.black87 : Colors.white,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (choices.isNotEmpty) const SizedBox(height: 16),
              ],

              ...() {
                final Map<String, String> priorOptions = {};
                return List.generate(choices.length, (attrIdx) {
                  final choice = choices[attrIdx];
                  final List<String> opts = choice.options ?? [];
                  if (opts.isEmpty) return const SizedBox.shrink();

                  final List<int> validIndices = product!.validOptionIndicesForChoice(
                    attrIdx,
                    colorCode: selectedColorCode,
                    priorOptions: priorOptions,
                  );
                  if (validIndices.isEmpty) return const SizedBox.shrink();

                  final int rawSelectedIdx = (cartProvider.variationIndex != null &&
                          attrIdx < cartProvider.variationIndex!.length)
                      ? cartProvider.variationIndex![attrIdx]
                      : validIndices.first;
                  final int selectedIdx = validIndices.contains(rawSelectedIdx)
                      ? rawSelectedIdx
                      : validIndices.first;

                  final Map<String, String> currentPrior = Map<String, String>.from(priorOptions);
                  if (choice.name != null && selectedIdx >= 0 && selectedIdx < opts.length) {
                    priorOptions[choice.name!] = opts[selectedIdx].trim();
                  }

                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: attrIdx < choices.length - 1 ? 14 : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${choice.title ?? choice.name ?? ''}:',
                          style: poppinsMedium.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: validIndices.map((valIdx) {
                            final String label = opts[valIdx].trim();
                            final bool isSelected = selectedIdx == valIdx;
                            final bool isOptionAvailable =
                                product!.hasAttributeValueInStock(
                              choice.name ?? '',
                              label,
                              colorCode: selectedColorCode,
                              priorOptions: currentPrior,
                            );

                            return InkWell(
                              borderRadius: BorderRadius.circular(
                                Dimensions.radiusSizeTen,
                              ),
                              onTap: () {
                                cartProvider.setCartVariationIndex(
                                  attrIdx,
                                  valIdx,
                                  product: product,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Theme.of(context)
                                          .primaryColor
                                          .withValues(alpha: 0.12)
                                      : isOptionAvailable
                                          ? Theme.of(context).canvasColor
                                          : Theme.of(context)
                                              .disabledColor
                                              .withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(
                                    Dimensions.radiusSizeTen,
                                  ),
                                  border: Border.all(
                                    color: isSelected
                                        ? Theme.of(context).primaryColor
                                        : isOptionAvailable
                                            ? Theme.of(context)
                                                .dividerColor
                                                .withValues(alpha: 0.4)
                                            : Theme.of(context)
                                                .disabledColor
                                                .withValues(alpha: 0.25),
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                child: Text(
                                  label,
                                  style: poppinsMedium.copyWith(
                                    fontSize: Dimensions.fontSizeDefault,
                                    decoration: isOptionAvailable
                                        ? TextDecoration.none
                                        : TextDecoration.lineThrough,
                                    color: isSelected
                                        ? Theme.of(context).primaryColor
                                        : isOptionAvailable
                                            ? Theme.of(context)
                                                .textTheme
                                                .bodyLarge
                                                ?.color
                                            : Theme.of(context).disabledColor,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  );
                });
              }(),
            ],
          ),
        );
      },
    );
  }
}
