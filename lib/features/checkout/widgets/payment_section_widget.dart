import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../../common/models/config_model.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/order/domain/models/offline_payment_model.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../helper/checkout_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';
import '../../../common/widgets/custom_shadow_widget.dart';
import '../../../helper/custom_snackbar_helper.dart';
import 'package:provider/provider.dart';

import 'payment_method_bottom_sheet_widget.dart';

class PaymentSectionWidget extends StatelessWidget {
  final double total;
  const PaymentSectionWidget({super.key, required this.total});

  void openDialog(BuildContext context) {
    final OrderProvider orderProvider = Provider.of<OrderProvider>(
      context,
      listen: false,
    );

    final bool isSelfPickup = CheckOutHelper.isSelfPickup(
      orderType: orderProvider.getCheckOutData?.orderType,
    );

    if (orderProvider.addressIndex == -1 && !isSelfPickup) {
      showCustomSnackBarHelper(
        getTranslated('select_delivery_address', context),
        isError: true,
      );
    } else {
      ResponsiveHelper().showDialogOrBottomSheet(
        context,
        PaymentMethodBottomSheetWidget(totalPrice: total),
        isScrollControlled: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        if (!ResponsiveHelper.isDesktop(context)) {
          return _buildMobilePaymentSection(context);
        }
        bool showPayment = orderProvider.selectedPaymentMethod != null;

        return CustomShadowWidget(
          margin: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeSmall,
          ),
          padding: const EdgeInsets.only(
            top: Dimensions.paddingSizeDefault,
            bottom: 7,
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Dimensions.paddingSizeDefault,
                    ),
                    child: Text(
                      getTranslated('payment_method', context),
                      style: poppinsBold.copyWith(
                        fontSize: ResponsiveHelper.isDesktop(context)
                            ? Dimensions.fontSizeLarge
                            : Dimensions.fontSizeDefault,
                        fontWeight: ResponsiveHelper.isDesktop(context)
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Dimensions.paddingSizeSmall,
                    ),
                    child: TextButton(
                      onPressed: () => openDialog(context),
                      child: Text(
                        getTranslated(showPayment ? 'change' : 'add', context),
                        style: poppinsBold.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontSize: Dimensions.fontSizeDefault,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: Dimensions.paddingSizeExtraSmall),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeDefault,
                ),
                child: Divider(
                  thickness: 0.5,
                  height: 0.5,
                  color: Theme.of(context).hintColor.withValues(alpha: 0.4),
                ),
              ),

              if (!showPayment)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: Dimensions.paddingSizeDefault,
                    horizontal: Dimensions.paddingSizeDefault,
                  ),
                  child: InkWell(
                    onTap: () => openDialog(context),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.add_circle_outline,
                          size: Dimensions.paddingSizeLarge,
                        ),
                        const SizedBox(width: Dimensions.paddingSizeSmall),

                        Text(
                          getTranslated('add_payment_method', context),
                          style: poppinsSemiBold.copyWith(
                            fontSize: ResponsiveHelper.isDesktop(context)
                                ? Dimensions.fontSizeDefault
                                : Dimensions.fontSizeSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              if (showPayment)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: Dimensions.paddingSizeDefault,
                    horizontal: Dimensions.paddingSizeLarge,
                  ),
                  child: _SelectedPaymentView(total: total),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMobilePaymentSection(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);
    final SplashProvider splashProvider =
        Provider.of<SplashProvider>(context, listen: false);
    final AuthProvider authProvider =
        Provider.of<AuthProvider>(context, listen: false);
    final ConfigModel configModel = splashProvider.configModel ?? ConfigModel();

    return Consumer2<OrderProvider, ProfileProvider>(
      builder: (context, orderProvider, profileProvider, _) {
        final double walletBalance =
            profileProvider.userInfoModel?.walletBalance ?? 0;
        final bool canUseWallet = (configModel.walletStatus ?? false) &&
            authProvider.isLoggedIn() &&
            walletBalance > 0;
        final bool isPartialWallet = total > walletBalance;
        final bool isWalletApplied = isPartialWallet
            ? (orderProvider.partialAmount != null &&
                orderProvider.partialAmount! > 0)
            : orderProvider.selectedPaymentMethod?.getWay == 'wallet_payment';
        final bool isFullWalletSelected = !isPartialWallet && isWalletApplied;

        final selected = orderProvider.selectedPaymentMethod;
        final String? selectedWay = selected?.getWay;
        final bool isCodSelected =
            !isFullWalletSelected && selectedWay == 'cash_on_delivery';
        final bool isOfflineSelected = !isFullWalletSelected &&
            (selectedWay == 'offline_payment' ||
                orderProvider.selectedOfflineMethod != null);

        final List<OfflinePaymentModel> offlineMethods =
            (splashProvider.offlinePaymentModelList ?? [])
                .whereType<OfflinePaymentModel>()
                .toList();

        OfflinePaymentModel? activeOffline = orderProvider.selectedOfflineMethod;
        if (isOfflineSelected &&
            activeOffline == null &&
            offlineMethods.isNotEmpty) {
          activeOffline = offlineMethods.first;
        }

        // Ensure controllers exist for the active offline method's fields
        if (activeOffline != null &&
            activeOffline.methodInformations != null) {
          for (final info in activeOffline.methodInformations!) {
            final String key = info.informationName ?? '';
            if (key.isNotEmpty && !orderProvider.field.containsKey(key)) {
              orderProvider.field[key] = TextEditingController();
            }
          }
        }

        final String offlineNamesSummary =
            offlineMethods.map((m) => m.methodName ?? '').where((s) => s.isNotEmpty).join('، ');

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: "طريقة الدفع"
              Text(
                getTranslated('payment_method', context),
                style: poppinsBold.copyWith(
                  fontSize: 16,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
              const SizedBox(height: 12),

              // 0. Inline Wallet Payment Card ("استخدام أموال المحفظة")
              if (canUseWallet) ...[
                _PaymentOptionTile(
                  title: getTranslated('pay_via_wallet', context),
                  subtitle: isWalletApplied
                      ? '${getTranslated('paid_by_wallet', context)}: ${PriceConverterHelper.convertPrice(context, isPartialWallet ? walletBalance : total)}'
                      : '${getTranslated('wallet_balance', context)}: ${PriceConverterHelper.convertPrice(context, walletBalance)}',
                  subtitleMaxLines: 2,
                  extraContent: isWalletApplied
                      ? Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            '${getTranslated('remaining_bill', context)}: ${PriceConverterHelper.convertPrice(context, isPartialWallet ? (total - walletBalance).clamp(0, total) : 0.0)}',
                            style: poppinsSemiBold.copyWith(
                              fontSize: 12,
                              color: JebnahTokens.green,
                            ),
                          ),
                        )
                      : null,
                  icon: JebnahIcons.walletLine,
                  isSelected: isWalletApplied,
                  onTap: () {
                    if (isWalletApplied) {
                      // Toggle off wallet
                      if (isPartialWallet) {
                        orderProvider.savePaymentMethod(
                          index: orderProvider.paymentMethodIndex,
                          method: selected,
                          partialAmount: null,
                          selectedOfflineMethod:
                              orderProvider.selectedOfflineMethod,
                        );
                      } else {
                        orderProvider.changePaymentMethod(isClear: true);
                        if (configModel.cashOnDelivery ?? false) {
                          orderProvider.savePaymentMethod(
                            index: null,
                            method: PaymentMethod(
                              getWay: 'cash_on_delivery',
                              getWayTitle: 'cash_on_delivery',
                            ),
                          );
                        }
                      }
                    } else {
                      // Apply wallet (full or partial)
                      if (isPartialWallet) {
                        orderProvider.savePaymentMethod(
                          index: 0,
                          method: selected ??
                              ((configModel.cashOnDelivery ?? false)
                                  ? PaymentMethod(
                                      getWay: 'cash_on_delivery',
                                      getWayTitle: 'cash_on_delivery',
                                    )
                                  : null),
                          partialAmount: walletBalance,
                          selectedOfflineMethod:
                              orderProvider.selectedOfflineMethod,
                        );
                      } else {
                        orderProvider.changePaymentMethod(isClear: true);
                        orderProvider.savePaymentMethod(
                          index: 0,
                          method: PaymentMethod(
                            getWay: 'wallet_payment',
                            getWayTitle: 'wallet_payment',
                          ),
                          partialAmount: null,
                        );
                      }
                    }
                  },
                ),
                const SizedBox(height: 10),
              ],

              // 1. Cash on Delivery Card
              if (configModel.cashOnDelivery ?? false) ...[
                _PaymentOptionTile(
                  title: getTranslated('cash_on_delivery', context),
                  subtitle: getTranslated('pay_cash_on_delivery', context),
                  icon: JebnahIcons.walletLine,
                  isSelected: isCodSelected,
                  onTap: () {
                    orderProvider.changePaymentMethod(isClear: true);
                    orderProvider.savePaymentMethod(
                      index: null,
                      method: PaymentMethod(
                        getWay: 'cash_on_delivery',
                        getWayTitle: 'cash_on_delivery',
                      ),
                      partialAmount: isPartialWallet ? orderProvider.partialAmount : null,
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],

              // 2. Local Wallets & Banks (Offline Payment) Card
              if ((configModel.offlinePayment ?? false) &&
                  offlineMethods.isNotEmpty)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isOfflineSelected
                        ? (isDark
                            ? JebnahTokens.greenDarkTint
                            : JebnahTokens.greenLight)
                        : (isDark
                            ? JebnahTokens.navyCardDark
                            : JebnahTokens.surface(context)),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isOfflineSelected
                          ? JebnahTokens.green
                          : JebnahTokens.border(context)
                              .withValues(alpha: 0.65),
                      width: isOfflineSelected ? 1.5 : 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () {
                          final OfflinePaymentModel chosen =
                              activeOffline ?? offlineMethods.first;
                          orderProvider.changePaymentMethod(
                            offlinePaymentModel: chosen,
                          );
                          orderProvider.savePaymentMethod(
                            index: null,
                            method: PaymentMethod(
                              getWay: 'offline_payment',
                              getWayTitle: chosen.methodName ?? 'offline_payment',
                            ),
                            selectedOfflineMethod: chosen,
                            partialAmount: isPartialWallet ? orderProvider.partialAmount : null,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: JebnahTokens.card(context),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: JebnahTokens.border(context)
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                                child: Center(
                                  child: JebnahIcon(
                                    JebnahIcons.walletLine,
                                    size: 20,
                                    color: JebnahTokens.textPrimary(context),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      getTranslated(
                                        'local_wallets_and_banks',
                                        context,
                                      ),
                                      style: poppinsBold.copyWith(
                                        fontSize: 13.5,
                                        color:
                                            JebnahTokens.textPrimary(context),
                                      ),
                                    ),
                                    if (offlineNamesSummary.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        offlineNamesSummary,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: poppinsRegular.copyWith(
                                          fontSize: 11.5,
                                          color:
                                              JebnahTokens.textMuted(context),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              _SelectionCircle(isSelected: isOfflineSelected),
                            ],
                          ),
                        ),
                      ),

                      // Expanded 2-column Grid of Banks & Wallets + Instructions + Fields
                      if (isOfflineSelected) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: offlineMethods.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              childAspectRatio: 3.1,
                            ),
                            itemBuilder: (context, idx) {
                              final item = offlineMethods[idx];
                              final bool isThisSelected =
                                  activeOffline?.id == item.id;
                              final String? imgUrl =
                                  (item.imageFullPath != null &&
                                          item.imageFullPath!.isNotEmpty)
                                      ? item.imageFullPath
                                      : ((item.image != null &&
                                              item.image!.startsWith('http'))
                                          ? item.image
                                          : null);

                              return InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () {
                                  orderProvider.changePaymentMethod(
                                    offlinePaymentModel: item,
                                  );
                                  orderProvider.savePaymentMethod(
                                    index: null,
                                    method: PaymentMethod(
                                      getWay: 'offline_payment',
                                      getWayTitle:
                                          item.methodName ?? 'offline_payment',
                                    ),
                                    selectedOfflineMethod: item,
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: JebnahTokens.card(context),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isThisSelected
                                          ? JebnahTokens.green
                                          : JebnahTokens.border(context)
                                              .withValues(alpha: 0.6),
                                      width: isThisSelected ? 1.5 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          color: isThisSelected
                                              ? JebnahTokens.navyMid
                                              : JebnahTokens.surface(context),
                                          shape: BoxShape.circle,
                                        ),
                                        child: ClipOval(
                                          child: imgUrl != null
                                              ? CustomImageWidget(
                                                  image: imgUrl,
                                                  width: 30,
                                                  height: 30,
                                                  fit: BoxFit.cover,
                                                )
                                              : Center(
                                                  child: JebnahIcon(
                                                    JebnahIcons.cardLine,
                                                    size: 16,
                                                    color: isThisSelected
                                                        ? JebnahTokens.green
                                                        : JebnahTokens
                                                            .textPrimary(
                                                            context,
                                                          ),
                                                  ),
                                                ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          item.methodName ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: poppinsSemiBold.copyWith(
                                            fontSize: 12,
                                            color: JebnahTokens.textPrimary(
                                              context,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // Bank / Wallet Payment Instructions & Account Info
                        if (activeOffline != null &&
                            ((activeOffline.methodFields?.isNotEmpty ??
                                    false) ||
                                (activeOffline.instructions?.isNotEmpty ??
                                    false) ||
                                (activeOffline.paymentNote?.isNotEmpty ??
                                    false)))
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: JebnahTokens.card(context),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: JebnahTokens.border(context)
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (activeOffline.methodFields != null)
                                  ...activeOffline.methodFields!.map((f) {
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${f.fieldName ?? ''}: ${f.fieldData ?? ''}',
                                              style: poppinsMedium.copyWith(
                                                fontSize: 12,
                                                color: JebnahTokens.textPrimary(
                                                  context,
                                                ),
                                              ),
                                            ),
                                          ),
                                          if ((f.fieldData ?? '').isNotEmpty)
                                            InkWell(
                                              onTap: () {
                                                Clipboard.setData(
                                                  ClipboardData(
                                                    text: f.fieldData!,
                                                  ),
                                                );
                                                showCustomSnackBarHelper(
                                                  getTranslated(
                                                    'copied_to_clipboard',
                                                    context,
                                                  ),
                                                  isError: false,
                                                );
                                              },
                                              child: JebnahIcon(
                                                JebnahIcons.copyLine,
                                                size: 15,
                                                color: JebnahTokens.green,
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  }),
                                if ((activeOffline.instructions ??
                                        activeOffline.paymentNote ??
                                        '')
                                    .trim()
                                    .isNotEmpty)
                                  Text(
                                    (activeOffline.instructions ??
                                            activeOffline.paymentNote)!
                                        .trim(),
                                    style: poppinsRegular.copyWith(
                                      fontSize: 11.5,
                                      color: JebnahTokens.textMuted(context),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                        // Dynamic Customer Input Fields (transfer ref / wallet phone)
                        if (activeOffline != null &&
                            (activeOffline.methodInformations?.isNotEmpty ??
                                false))
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                            child: Form(
                              key: orderProvider.formKey,
                              child: Column(
                                children: activeOffline.methodInformations!
                                    .map((info) {
                                  final String key = info.informationName ?? '';
                                  final TextEditingController? ctrl =
                                      orderProvider.field[key];
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: TextFormField(
                                      controller: ctrl,
                                      style: poppinsMedium.copyWith(
                                        fontSize: 13,
                                        color: JebnahTokens.textPrimary(context),
                                      ),
                                      validator: (val) {
                                        if ((info.informationRequired ?? false) &&
                                            (val == null ||
                                                val.trim().isEmpty)) {
                                          return getTranslated(
                                            'this_field_is_required',
                                            context,
                                          );
                                        }
                                        return null;
                                      },
                                      decoration: InputDecoration(
                                        hintText: info
                                                .informationPlaceholder ??
                                            info.informationName ??
                                            '',
                                        hintStyle: poppinsRegular.copyWith(
                                          fontSize: 12.5,
                                          color:
                                              JebnahTokens.textMuted(context),
                                        ),
                                        filled: true,
                                        fillColor: JebnahTokens.card(context),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: BorderSide(
                                            color: JebnahTokens.border(context),
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: BorderSide(
                                            color: JebnahTokens.border(context)
                                                .withValues(alpha: 0.7),
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: const BorderSide(
                                            color: JebnahTokens.green,
                                            width: 1.4,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),

                        // Payment Note + Transfer Receipt Upload (inline)
                        if (activeOffline != null) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                            child: TextFormField(
                              initialValue: activeOffline.paymentNote ?? '',
                              maxLines: 2,
                              minLines: 1,
                              style: poppinsRegular.copyWith(
                                fontSize: 12.5,
                                color: JebnahTokens.textPrimary(context),
                              ),
                              onChanged: (val) {
                                activeOffline?.copyWith(note: val);
                              },
                              decoration: InputDecoration(
                                hintText: getTranslated(
                                  'enter_your_payment_note',
                                  context,
                                ),
                                hintStyle: poppinsRegular.copyWith(
                                  fontSize: 12.5,
                                  color: JebnahTokens.textMuted(context),
                                ),
                                filled: true,
                                fillColor: JebnahTokens.card(context),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: JebnahTokens.border(context),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: JebnahTokens.border(context)
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: JebnahTokens.green,
                                    width: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                            child: orderProvider.receiptFile != null
                                ? Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: Container(
                                          height: 110,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: JebnahTokens.green
                                                  .withValues(alpha: 0.6),
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: kIsWeb
                                              ? Image.network(
                                                  orderProvider
                                                      .receiptFile!.path,
                                                  fit: BoxFit.cover,
                                                )
                                              : Image.file(
                                                  File(orderProvider
                                                      .receiptFile!.path),
                                                  fit: BoxFit.cover,
                                                ),
                                        ),
                                      ),
                                      PositionedDirectional(
                                        top: 6,
                                        end: 6,
                                        child: InkWell(
                                          onTap: () => orderProvider
                                              .setReceiptFile(null),
                                          child: Container(
                                            width: 26,
                                            height: 26,
                                            decoration: const BoxDecoration(
                                              color: JebnahTokens.rose,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.close_rounded,
                                              size: 15,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () async {
                                      final ImagePicker picker = ImagePicker();
                                      final XFile? picked =
                                          await picker.pickImage(
                                        source: ImageSource.gallery,
                                        maxWidth: 1200,
                                        maxHeight: 1200,
                                        imageQuality: 80,
                                      );
                                      if (picked != null) {
                                        orderProvider.setReceiptFile(picked);
                                      }
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color: JebnahTokens.card(context),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: JebnahTokens.border(context)
                                              .withValues(alpha: 0.8),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const JebnahIcon(
                                            JebnahIcons.camera,
                                            size: 18,
                                            color: JebnahTokens.green,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            getTranslated(
                                              'attach_transfer_receipt',
                                              context,
                                            ),
                                            style: poppinsMedium.copyWith(
                                              fontSize: 12.5,
                                              color: JebnahTokens.textPrimary(
                                                context,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String icon;
  final bool isSelected;
  final VoidCallback onTap;
  final int subtitleMaxLines;
  final Widget? extraContent;

  const _PaymentOptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    this.subtitleMaxLines = 1,
    this.extraContent,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? JebnahTokens.greenDarkTint : JebnahTokens.greenLight)
              : (isDark
                  ? JebnahTokens.navyCardDark
                  : JebnahTokens.surface(context)),
          borderRadius: BorderRadius.circular(18),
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
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: JebnahTokens.card(context),
                shape: BoxShape.circle,
                border: Border.all(
                  color: JebnahTokens.border(context).withValues(alpha: 0.6),
                ),
              ),
              child: Center(
                child: JebnahIcon(
                  icon,
                  size: 20,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: poppinsBold.copyWith(
                      fontSize: 13.5,
                      color: JebnahTokens.textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: subtitleMaxLines,
                    overflow: TextOverflow.ellipsis,
                    style: poppinsRegular.copyWith(
                      fontSize: 11.5,
                      color: JebnahTokens.textMuted(context),
                    ),
                  ),
                  ?extraContent,
                ],
              ),
            ),
            const SizedBox(width: 10),
            _SelectionCircle(isSelected: isSelected),
          ],
        ),
      ),
    );
  }
}

class _SelectionCircle extends StatelessWidget {
  final bool isSelected;
  const _SelectionCircle({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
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
    );
  }
}

class _SelectedPaymentView extends StatelessWidget {
  const _SelectedPaymentView({required this.total});

  final double total;

  @override
  Widget build(BuildContext context) {
    final OrderProvider checkoutProvider = Provider.of<OrderProvider>(
      context,
      listen: false,
    );

    double paidAmount =
        checkoutProvider.partialAmount != null &&
            checkoutProvider.partialAmount! > 0
        ? (total - checkoutProvider.partialAmount!)
        : total;

    return Column(
      children: [
        if (checkoutProvider.partialAmount == null)
          rowTextWidget(
            title: checkoutProvider.selectedOfflineMethod != null
                ? '${getTranslated('offline_payment', context)} (${checkoutProvider.selectedOfflineMethod?.methodName})'
                : checkoutProvider.selectedPaymentMethod?.getWayTitle ?? '',
            subTitle: PriceConverterHelper.convertPrice(context, paidAmount),
            context: context,
          ),

        if (checkoutProvider.partialAmount != null) ...[
          rowTextWidget(
            title: getTranslated('paid_by_wallet', context),
            subTitle: PriceConverterHelper.convertPrice(
              context,
              checkoutProvider.partialAmount,
            ),
            context: context,
          ),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          rowTextWidget(
            title:
                "${checkoutProvider.selectedOfflineMethod != null ? "${getTranslated('paid_by', context)} ${checkoutProvider.selectedOfflineMethod?.methodName}" : checkoutProvider.selectedPaymentMethod?.getWayTitle ?? ''} (${getTranslated('due', context)})",
            subTitle: PriceConverterHelper.convertPrice(context, paidAmount),
            context: context,
          ),
        ],

        if (checkoutProvider.selectedOfflineValue != null)
          Padding(
            padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
            child: Column(
              children: checkoutProvider.selectedOfflineValue!
                  .map(
                    (method) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: Dimensions.paddingSizeExtraSmall,
                      ),
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              method.keys.single,
                              style: poppinsRegular.copyWith(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.color
                                    ?.withValues(alpha: 0.7),
                                fontSize: Dimensions.fontSizeSmall,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: Dimensions.paddingSizeSmall),

                          Flexible(
                            child: Text(
                              ' :  ${method.values.single}',
                              style: poppinsRegular.copyWith(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.color
                                    ?.withValues(alpha: 0.7),
                                fontSize: Dimensions.fontSizeSmall,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }

  Widget rowTextWidget({
    required String title,
    required String subTitle,
    required BuildContext context,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: poppinsMedium.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: Theme.of(
                context,
              ).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
            ),
          ),
        ),
        Text(
          subTitle,
          textDirection: TextDirection.ltr,
          style: poppinsSemiBold.copyWith(fontSize: Dimensions.fontSizeDefault),
        ),
      ],
    );
  }
}
