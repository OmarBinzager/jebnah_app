import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/custom_image_widget.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/order/domain/models/order_model.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class PaymentInfoWidget extends StatelessWidget {
  final DeliveryAddress? deliveryAddress;
  const PaymentInfoWidget({super.key, required this.deliveryAddress});

  @override
  Widget build(BuildContext context) {
    final ProfileProvider profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    final OrderProvider orderProvider = Provider.of<OrderProvider>(
      context,
      listen: false,
    );
    final bool isLoggedIn = Provider.of<AuthProvider>(
      context,
      listen: false,
    ).isLoggedIn();
    final OfflinePaymentInformation? offlineInfo =
        orderProvider.trackModel?.offlinePaymentInformation;

    final String customerName = isLoggedIn
        ? '${profileProvider.userInfoModel?.fName ?? ''} ${profileProvider.userInfoModel?.lName ?? ''}'
              .trim()
        : deliveryAddress?.contactPersonName ?? '';
    final String customerPhone = isLoggedIn
        ? profileProvider.userInfoModel?.phone ?? ''
        : deliveryAddress?.contactPersonNumber ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: JebnahTokens.greenTint(context),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  size: 18,
                  color: JebnahTokens.green,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                getTranslated('payment_verification', context),
                style: poppinsBold.copyWith(
                  fontSize: 17,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _SectionBox(
            title: getTranslated('customer_info', context),
            children: [
              _PaymentDetailRow(
                label: getTranslated('name', context),
                value: customerName.isEmpty ? '-' : customerName,
              ),
              const SizedBox(height: 8),
              _PaymentDetailRow(
                label: getTranslated('phone_number', context),
                value: customerPhone.isEmpty ? '-' : customerPhone,
              ),
            ],
          ),
          const SizedBox(height: 12),

          _SectionBox(
            title: getTranslated('payment_info', context),
            children: [
              _PaymentDetailRow(
                label: getTranslated('method_name', context),
                value: offlineInfo?.paymentName ?? '-',
              ),
              if (offlineInfo?.methodInformation != null)
                ...offlineInfo!.methodInformation!.map(
                  (info) => Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _PaymentDetailRow(
                      label: info.key ?? '',
                      value: info.value ?? '',
                    ),
                  ),
                ),
              if (offlineInfo?.paymentNote != null &&
                  offlineInfo!.paymentNote!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                _PaymentDetailRow(
                  label: getTranslated('payment_note', context),
                  value: offlineInfo.paymentNote!,
                ),
              ],
            ],
          ),

          if (offlineInfo?.receiptFullPath != null &&
              offlineInfo!.receiptFullPath!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              getTranslated('transfer_receipt', context),
              style: poppinsSemiBold.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: JebnahTokens.textPrimary(context),
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: JebnahTokens.border(context)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: CustomImageWidget(
                  image: offlineInfo.receiptFullPath!,
                  height: 170,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionBox extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionBox({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: JebnahTokens.surfaceMuted(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: JebnahTokens.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: poppinsBold.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: JebnahTokens.textPrimary(context),
            ),
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: JebnahTokens.border(context)),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _PaymentDetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _PaymentDetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: poppinsRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: JebnahTokens.textMuted(context),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 6,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: poppinsSemiBold.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: JebnahTokens.textPrimary(context),
            ),
          ),
        ),
      ],
    );
  }
}
