import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/models/config_model.dart';
import '../../../features/address/providers/location_provider.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/checkout_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/order_constants.dart';
import '../../../utill/styles.dart';

class JebnahDeliveryOptionsWidget extends StatelessWidget {
  final double orderAmount;
  final double discount;
  final String freeDeliveryType;

  const JebnahDeliveryOptionsWidget({
    super.key,
    this.orderAmount = 0,
    this.discount = 0,
    this.freeDeliveryType = '',
  });

  @override
  Widget build(BuildContext context) {
    final splashProvider = Provider.of<SplashProvider>(context, listen: false);
    final ConfigModel configModel = splashProvider.configModel ?? ConfigModel();

    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        final infoList = splashProvider.deliveryInfoModelList;
        final deliveryInfo = (infoList != null &&
                orderProvider.branchIndex >= 0 &&
                orderProvider.branchIndex < infoList.length)
            ? infoList[orderProvider.branchIndex]
            : null;

        final locationProvider =
            Provider.of<LocationProvider>(context, listen: false);
        final double distance = CheckOutHelper.calculateDistance(
          configModel: configModel,
          orderProvider: orderProvider,
          locationProvider: locationProvider,
        );

        final double fastPrice = CheckOutHelper.resolveSetupDeliveryCharge(
          deliveryInfo: deliveryInfo,
          configModel: configModel,
          orderType: OrderConstants.deliveryType,
          distance: distance,
          fallbackToMinForArea: true,
        );
        final double convenientPrice = CheckOutHelper.resolveSetupDeliveryCharge(
          deliveryInfo: deliveryInfo,
          configModel: configModel,
          orderType: OrderConstants.convenientDelivery,
          distance: distance,
          fallbackToMinForArea: true,
        );

        final String fastPriceStr = fastPrice <= 0
            ? getTranslated('free', context)
            : PriceConverterHelper.convertPrice(context, fastPrice);
        final String convenientPriceStr = convenientPrice <= 0
            ? getTranslated('free', context)
            : PriceConverterHelper.convertPrice(context, convenientPrice);

        final String currentType =
            (orderProvider.orderType == null || orderProvider.orderType!.isEmpty)
                ? OrderConstants.deliveryType
                : orderProvider.orderType!;

        void selectOption(String value) {
          orderProvider.setOrderType(value);
          orderProvider.getCheckOutData?.copyWith(orderType: value);
          final double charge = freeDeliveryType == 'free_delivery'
              ? 0.0
              : (CheckOutHelper.isConvenientDelivery(value)
                  ? convenientPrice
                  : fastPrice);
          orderProvider.getCheckOutData?.copyWith(deliveryCharge: charge);
          orderProvider.setDeliveryCharge(charge);
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                getTranslated('delivery_option', context),
                style: poppinsBold.copyWith(
                  fontSize: 16,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
              const SizedBox(height: 10),
              _DeliveryOptionCard(
                title: getTranslated('fast_delivery', context),
                priceLabel: fastPriceStr,
                isSelected: currentType == OrderConstants.deliveryType ||
                    currentType == OrderConstants.fastDelivery,
                badgeText: getTranslated('today', context),
                onTap: () => selectOption(OrderConstants.deliveryType),
              ),
              const SizedBox(height: 10),
              _DeliveryOptionCard(
                title: getTranslated('convenient_delivery', context),
                priceLabel: convenientPriceStr,
                isSelected: CheckOutHelper.isConvenientDelivery(currentType),
                onTap: () => selectOption(OrderConstants.convenientDelivery),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DeliveryOptionCard extends StatelessWidget {
  final String title;
  final String priceLabel;
  final bool isSelected;
  final String? badgeText;
  final VoidCallback onTap;

  const _DeliveryOptionCard({
    required this.title,
    required this.priceLabel,
    required this.isSelected,
    this.badgeText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? JebnahTokens.greenDarkTint : JebnahTokens.greenLight)
              : (isDark
                  ? JebnahTokens.navyCardDark
                  : JebnahTokens.surface(context)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? JebnahTokens.green
                : JebnahTokens.border(context).withValues(alpha: 0.65),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? JebnahTokens.green : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? JebnahTokens.green
                      : JebnahTokens.textMuted(context).withValues(alpha: 0.5),
                  width: 1.6,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: poppinsBold.copyWith(
                        fontSize: 13.5,
                        color: JebnahTokens.textPrimary(context),
                      ),
                    ),
                  ),
                  if (badgeText != null && badgeText!.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: JebnahTokens.green,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        badgeText!,
                        style: poppinsSemiBold.copyWith(
                          fontSize: 10.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              priceLabel,
              style: poppinsBold.copyWith(
                fontSize: 13.5,
                color: JebnahTokens.textPrimary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
