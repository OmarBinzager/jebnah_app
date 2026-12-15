import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../common/models/product_model.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/title_widget.dart';
import '../../../features/home/providers/flash_deal_provider.dart';
import '../../../features/home/widgets/home_item_widget.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/product_type.dart';
import '../../../utill/styles.dart';

class FlashDealHomeCardWidget extends StatelessWidget {
  const FlashDealHomeCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FlashDealProvider>(
      builder: (context, flashDealProvider, child) {
        final ProductModel? model = flashDealProvider.flashDealModel;
        final List<Product>? products = model?.products;
        final Duration? duration = flashDealProvider.duration;

        // Hide section if loaded and empty or expired
        if (model != null && (products == null || products.isEmpty)) {
          return const SizedBox.shrink();
        }
        if (duration != null && duration <= Duration.zero) {
          return const SizedBox.shrink();
        }

        final int days = duration?.inDays ?? 0;
        final int hours = (duration?.inHours ?? 0) % 24;
        final int minutes = (duration?.inMinutes ?? 0) % 60;
        final int seconds = (duration?.inSeconds ?? 0) % 60;

        final String sectionTitle =
            (model?.flashDeal?.title?.trim().isNotEmpty ?? false)
                ? model!.flashDeal!.title!
                : getTranslated('exclusive_deals', context);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TitleWidget(
              title: sectionTitle,
              onTap: () => RouteHelper.getHomeItemRoute(ProductType.flashSale),
              trailingWidget: duration != null
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const JebnahIcon(
                          JebnahIcons.timerLine,
                          size: 18,
                          color: JebnahTokens.rose,
                        ),
                        const SizedBox(width: 5),
                        if (days > 0) ...[
                          _TimerPill(
                            value: days,
                            unit: getTranslated('day', context),
                          ),
                          const SizedBox(width: 3),
                        ],
                        _TimerPill(
                          value: hours,
                          unit: getTranslated('hour', context),
                        ),
                        const SizedBox(width: 3),
                        _TimerPill(
                          value: minutes,
                          unit: getTranslated('min', context),
                        ),
                        const SizedBox(width: 3),
                        _TimerPill(
                          value: seconds,
                          unit: getTranslated('sec', context),
                        ),
                      ],
                    )
                  : null,
            ),
            HomeItemWidget(
              productList: products,
              isFlashDeal: true,
            ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }
}

class _TimerPill extends StatelessWidget {
  final int value;
  final String unit;
  const _TimerPill({required this.value, required this.unit});

  @override
  Widget build(BuildContext context) {
    final String text = value < 10 ? '0$value' : '$value';
    return Container(
      constraints: const BoxConstraints(minWidth: 26, minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: JebnahTokens.rose,
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.center,
      child: Tooltip(
        message: unit,
        child: Text(
          text,
          style: poppinsBold.copyWith(
            fontSize: 11.5,
            color: Colors.white,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}
