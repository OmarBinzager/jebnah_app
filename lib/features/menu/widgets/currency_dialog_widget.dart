import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/models/currency_model.dart';
import '../../../common/providers/currency_provider.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class CurrencyDialogWidget extends StatefulWidget {
  const CurrencyDialogWidget({super.key});

  @override
  State<CurrencyDialogWidget> createState() => _CurrencyDialogWidgetState();
}

class _CurrencyDialogWidgetState extends State<CurrencyDialogWidget> {
  CurrencyModel? _tempSelected;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<CurrencyProvider>(context, listen: false);
    _tempSelected = provider.selectedCurrency;
  }

  String _getCurrencyName(BuildContext context, CurrencyModel currency) {
    final code = currency.currencyCode?.toUpperCase();
    if (code == 'YER') {
      return getTranslated('yemeni_rial', context);
    } else if (code == 'SAR') {
      return getTranslated('saudi_riyal', context);
    } else if (code == 'USD') {
      return getTranslated('us_dollar', context);
    }
    return currency.country ?? currency.currencyCode ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: JebnahTokens.card(context),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: JebnahTokens.border(context)),
      ),
      child: Container(
        width: 380,
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Consumer<CurrencyProvider>(
          builder: (context, currencyProvider, child) {
            final currencyList = currencyProvider.currencyList;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              getTranslated('select_currency', context),
                              style: poppinsBold.copyWith(
                                fontSize: Dimensions.fontSizeLarge,
                                color: JebnahTokens.textPrimary(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              getTranslated('preferred_currency_hint', context),
                              style: poppinsRegular.copyWith(
                                fontSize: Dimensions.fontSizeExtraSmall,
                                color: JebnahTokens.textMuted(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_tempSelected?.currencyCode != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: JebnahTokens.greenTint(context),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _tempSelected!.currencyCode!,
                            style: poppinsBold.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: JebnahTokens.green,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Divider(height: 1, color: JebnahTokens.border(context)),

                Flexible(
                  child: currencyList.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              getTranslated('no_currency_found', context),
                              style: poppinsRegular.copyWith(
                                color: JebnahTokens.textMuted(context),
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(14),
                          itemCount: currencyList.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final currency = currencyList[index];
                            final bool isSelected =
                                _tempSelected?.currencyCode?.toUpperCase() ==
                                currency.currencyCode?.toUpperCase();

                            return InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                setState(() {
                                  _tempSelected = currency;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? JebnahTokens.greenTint(context)
                                      : JebnahTokens.surface(context),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? JebnahTokens.green
                                        : JebnahTokens.border(context),
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? JebnahTokens.green.withValues(
                                                alpha: 0.18,
                                              )
                                            : JebnahTokens.card(context),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? JebnahTokens.green
                                              : JebnahTokens.border(context),
                                        ),
                                      ),
                                      child: Text(
                                        currency.currencySymbol ?? '',
                                        style: poppinsBold.copyWith(
                                          fontSize: Dimensions.fontSizeDefault,
                                          color: isSelected
                                              ? JebnahTokens.green
                                              : JebnahTokens.textPrimary(
                                                  context,
                                                ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                currency.currencyCode ?? '',
                                                style: poppinsBold.copyWith(
                                                  fontSize:
                                                      Dimensions.fontSizeDefault,
                                                  color:
                                                      JebnahTokens.textPrimary(
                                                        context,
                                                      ),
                                                ),
                                              ),
                                              if (currency.isBase == true) ...[
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: JebnahTokens.greenTint(
                                                      context,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(6),
                                                  ),
                                                  child: Text(
                                                    getTranslated(
                                                      'base_currency',
                                                      context,
                                                    ),
                                                    style: poppinsMedium.copyWith(
                                                      fontSize: 10,
                                                      color: JebnahTokens.green,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          Text(
                                            _getCurrencyName(context, currency),
                                            style: poppinsRegular.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeSmall,
                                              color: JebnahTokens.textMuted(
                                                context,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      isSelected
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      color: isSelected
                                          ? JebnahTokens.green
                                          : JebnahTokens.textMuted(context),
                                      size: 22,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),

                Divider(height: 1, color: JebnahTokens.border(context)),
                const SizedBox(height: 14),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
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
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (_tempSelected != null) {
                              currencyProvider.setCurrency(_tempSelected!);
                            }
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: JebnahTokens.green,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            getTranslated('ok', context),
                            style: poppinsBold.copyWith(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
