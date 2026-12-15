import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/custom_directionality_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../features/wallet_and_loyalty/domain/models/wallet_model.dart';
import '../../../helper/date_converter_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';

class HistoryWidget extends StatelessWidget {
  final int index;
  final bool formEarning;
  final List<Transaction>? data;
  const HistoryWidget({
    super.key,
    required this.index,
    required this.formEarning,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final item = data![index];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: JebnahTokens.card(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: JebnahTokens.border(context)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: formEarning
                  ? JebnahTokens.greenTint(context)
                  : JebnahTokens.surfaceMuted(context),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(9),
            child: Image.asset(
              formEarning ? Images.earningImage : Images.convertedImage,
              color: formEarning
                  ? JebnahTokens.green
                  : JebnahTokens.textPrimary(context),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getTranslated(item.transactionType ?? '', context),
                  style: poppinsSemiBold.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: JebnahTokens.textPrimary(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.createdAt != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    DateConverterHelper.formatDate(item.createdAt!),
                    style: poppinsRegular.copyWith(
                      fontSize: Dimensions.fontSizeExtraSmall,
                      color: JebnahTokens.textMuted(context),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${formEarning ? '+' : '-'}${formEarning ? item.credit : item.debit}',
                style: poppinsBold.copyWith(
                  fontSize: 16,
                  color: formEarning
                      ? JebnahTokens.green
                      : JebnahTokens.textPrimary(context),
                ),
              ),
              Text(
                getTranslated('points', context),
                style: poppinsRegular.copyWith(
                  fontSize: 11,
                  color: JebnahTokens.textMuted(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WalletHistory extends StatelessWidget {
  final Transaction? transaction;
  const WalletHistory({super.key, this.transaction});

  @override
  Widget build(BuildContext context) {
    final bool isDebit = (transaction?.debit ?? 0) > 0;
    final Color accent = isDebit ? JebnahTokens.rose : JebnahTokens.green;
    final Color accentBg = isDebit
        ? JebnahTokens.rose.withValues(alpha: 0.12)
        : JebnahTokens.greenTint(context);
    final String currencySymbol =
        Provider.of<SplashProvider>(
          context,
          listen: false,
        ).configModel?.currencySymbol ??
        '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: JebnahTokens.card(context),
        border: Border.all(color: JebnahTokens.border(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accentBg,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${isDebit ? '-' : '+'}$currencySymbol',
                style: poppinsBold.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                  color: accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomDirectionalityWidget(
                  child: Text(
                    PriceConverterHelper.convertPrice(
                      context,
                      isDebit ? transaction!.debit : transaction!.credit,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: poppinsBold.copyWith(
                      fontSize: 16,
                      color: accent,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  getTranslated(transaction!.transactionType ?? '', context),
                  style: poppinsRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: JebnahTokens.textMuted(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (transaction!.createdAt != null) ...[
            const SizedBox(width: 8),
            Text(
              DateConverterHelper.formatDate(
                transaction!.createdAt!.toLocal(),
              ),
              style: poppinsRegular.copyWith(
                fontSize: Dimensions.fontSizeExtraSmall,
                color: JebnahTokens.textMuted(context),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CustomLayoutDivider extends StatelessWidget {
  final double height;
  final double dashWidth;
  final Color color;
  final Axis axis;
  const CustomLayoutDivider({
    super.key,
    this.height = 1,
    this.dashWidth = 5,
    this.color = Colors.black,
    this.axis = Axis.horizontal,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        final dashHeight = height;
        final dashCount = (boxWidth / (2 * dashWidth)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: axis,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: dashHeight,
              child: DecoratedBox(decoration: BoxDecoration(color: color)),
            );
          }),
        );
      },
    );
  }
}
