import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../common/models/cart_model.dart';
import '../../../common/models/place_order_model.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/providers/currency_provider.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../features/address/providers/location_provider.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/checkout/domain/models/check_out_model.dart';
import '../../../features/coupon/providers/coupon_provider.dart';
import '../../../features/order/domain/models/offline_payment_model.dart';
import '../../../features/order/domain/models/order_model.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/wallet_and_loyalty/providers/wallet_provider.dart';
import '../../../helper/cart_helper.dart';
import '../../../helper/checkout_helper.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/app_localization.dart';
import '../../../localization/language_constraints.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../main.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';
import '../../../common/widgets/custom_button_widget.dart';
import '../../../common/widgets/custom_text_field_widget.dart';
import 'package:provider/provider.dart';
import 'package:scroll_to_index/scroll_to_index.dart';

class OfflinePaymentWidget extends StatefulWidget {
  final double totalAmount;
  final OfflinePaymentModel? selectedOfflineMethod;
  final OfflinePaymentInformation? orderOfflineData;
  final double? partialAmount;
  final String? orderId;
  final bool fromCheckout;
  final bool isWalletAddFund;
  final void Function({List<Map<String, String>>? selectedOfflineValue})?
  callBack;
  const OfflinePaymentWidget({
    super.key,
    required this.totalAmount,
    this.selectedOfflineMethod,
    this.callBack,
    this.partialAmount,
    this.orderId,
    this.orderOfflineData,
    this.fromCheckout = false,
    this.isWalletAddFund = false,
  });

  @override
  State<OfflinePaymentWidget> createState() => _OfflinePaymentWidgetState();
}

class _OfflinePaymentWidgetState extends State<OfflinePaymentWidget> {
  AutoScrollController? scrollController;
  Map<String, String>? selectedValue;
  final GlobalKey<FormState> _localFormKey = GlobalKey<FormState>();
  final TextEditingController _noteTextController = TextEditingController();
  bool _isLoadingMethods = false;

  OfflinePaymentModel? _resolveInitialMethod(
    List<OfflinePaymentModel?>? list,
  ) {
    if (list == null || list.isEmpty) return null;
    final List<OfflinePaymentModel> nonNull =
        list.whereType<OfflinePaymentModel>().toList();
    if (nonNull.isEmpty) return null;

    if (widget.selectedOfflineMethod != null) {
      for (final item in nonNull) {
        if (item.id == widget.selectedOfflineMethod!.id) {
          return item;
        }
      }
      return widget.selectedOfflineMethod;
    }

    final String? targetName = widget.orderOfflineData?.paymentName?.trim();
    if (targetName != null && targetName.isNotEmpty) {
      for (final item in nonNull) {
        if ((item.methodName ?? '').trim().toLowerCase() ==
            targetName.toLowerCase()) {
          return item;
        }
      }
    }

    return nonNull.first;
  }

  Future<void> _ensureMethodsAndSelection() async {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );
    final OrderProvider orderProvider = Provider.of<OrderProvider>(
      context,
      listen: false,
    );

    if (splashProvider.offlinePaymentModelList == null ||
        splashProvider.offlinePaymentModelList!.isEmpty) {
      if (mounted) {
        setState(() => _isLoadingMethods = true);
      }
      await splashProvider.getOfflinePaymentMethod(true);
      if (!mounted) return;
      setState(() => _isLoadingMethods = false);
    }

    final List<OfflinePaymentModel?>? list =
        splashProvider.offlinePaymentModelList;
    final OfflinePaymentModel? resolved = _resolveInitialMethod(list);
    if (resolved != null) {
      orderProvider.changePaymentMethod(
        offlinePaymentModel: resolved,
        isUpdate: true,
      );
      final int? idx = list?.indexOf(resolved);
      if (idx != null && idx >= 0 && scrollController != null) {
        await scrollController!.scrollToIndex(
          idx,
          preferPosition: AutoScrollPosition.middle,
        );
        await scrollController!.highlight(idx);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    scrollController = AutoScrollController(
      viewportBoundaryGetter: () =>
          Rect.fromLTRB(0, 0, 0, MediaQuery.of(context).padding.bottom),
      axis: Axis.horizontal,
    );

    if (widget.orderOfflineData?.paymentNote != null) {
      _noteTextController.text = widget.orderOfflineData!.paymentNote!;
    }

    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );
    final OrderProvider orderProvider = Provider.of<OrderProvider>(
      context,
      listen: false,
    );
    final OfflinePaymentModel? resolved = _resolveInitialMethod(
      splashProvider.offlinePaymentModelList,
    );
    if (resolved != null) {
      orderProvider.changePaymentMethod(
        offlinePaymentModel: resolved,
        isUpdate: false,
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _ensureMethodsAndSelection();
      }
    });
  }

  @override
  void dispose() {
    scrollController?.dispose();
    _noteTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final String sheetTitle = widget.orderOfflineData != null
        ? getTranslated('update_payment_info', context)
        : getTranslated('offline_payment', context);

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        width: 550,
        margin: const EdgeInsets.only(top: kIsWeb ? 0 : 20),
        decoration: BoxDecoration(
          color: JebnahTokens.card(context),
          borderRadius: ResponsiveHelper.isMobile()
              ? const BorderRadius.vertical(top: Radius.circular(28))
              : BorderRadius.circular(20),
          border: Border(
            top: BorderSide(color: JebnahTokens.border(context)),
          ),
        ),
        padding: EdgeInsets.only(
          top: 12,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 12,
        ),
        child: Consumer2<OrderProvider, SplashProvider>(
          builder: (context, orderProvider, splashProvider, _) {
            final List<OfflinePaymentModel> methods =
                (splashProvider.offlinePaymentModelList ?? [])
                    .whereType<OfflinePaymentModel>()
                    .toList();

            final OfflinePaymentModel? activeMethod =
                orderProvider.selectedOfflineMethod ??
                _resolveInitialMethod(methods);

            if (activeMethod != null &&
                orderProvider.selectedOfflineMethod == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  orderProvider.changePaymentMethod(
                    offlinePaymentModel: activeMethod,
                  );
                }
              });
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isDesktop) ...[
                  Container(
                    height: 4,
                    width: 42,
                    decoration: BoxDecoration(
                      color: JebnahTokens.border(context),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: JebnahTokens.greenTint(context),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: JebnahIcon(
                            JebnahIcons.walletLine,
                            size: 18,
                            color: JebnahTokens.green,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          sheetTitle,
                          style: poppinsBold.copyWith(
                            fontSize: 16,
                            color: JebnahTokens.textPrimary(context),
                          ),
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: JebnahTokens.surfaceMuted(context),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: JebnahTokens.textPrimary(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: JebnahTokens.border(context)),

                if (_isLoadingMethods && methods.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: CustomLoaderWidget(color: JebnahTokens.green),
                  )
                else if (methods.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 36,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 42,
                          color: JebnahTokens.textMuted(context),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          getTranslated('no_data_found', context),
                          style: poppinsMedium.copyWith(
                            color: JebnahTokens.textMuted(context),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        OutlinedButton(
                          onPressed: _ensureMethodsAndSelection,
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            side: const BorderSide(color: JebnahTokens.green),
                          ),
                          child: Text(
                            getTranslated('try_again', context),
                            style: poppinsSemiBold.copyWith(
                              color: JebnahTokens.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(top: 14, bottom: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              getTranslated(
                                'pay_your_bill_using_the_info',
                                context,
                              ),
                              textAlign: TextAlign.center,
                              style: poppinsRegular.copyWith(
                                fontSize: Dimensions.fontSizeSmall,
                                color: JebnahTokens.textMuted(context),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: JebnahTokens.surfaceMuted(context),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: JebnahTokens.border(context),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (widget.orderId != null &&
                                    widget.orderId!.isNotEmpty &&
                                    widget.orderId != "null")
                                  Text(
                                    '${getTranslated('order', context)} #${widget.orderId}',
                                    style: poppinsSemiBold.copyWith(
                                      fontSize: Dimensions.fontSizeDefault,
                                      color: JebnahTokens.textPrimary(context),
                                    ),
                                  )
                                else
                                  Text(
                                    getTranslated('total_bill', context),
                                    style: poppinsMedium.copyWith(
                                      fontSize: Dimensions.fontSizeDefault,
                                      color: JebnahTokens.textMuted(context),
                                    ),
                                  ),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    PriceConverterHelper.convertPrice(
                                      context,
                                      widget.totalAmount,
                                    ),
                                    style: poppinsBold.copyWith(
                                      fontSize: 17,
                                      color: JebnahTokens.green,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (widget.partialAmount != null &&
                              ((widget.totalAmount -
                                      (widget.partialAmount ?? 0))) >
                                  0)
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: JebnahTokens.surfaceMuted(context),
                                border: Border.all(
                                  color: JebnahTokens.border(context),
                                ),
                              ),
                              margin: const EdgeInsets.only(top: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${getTranslated('wallet', context)}: ',
                                    style: poppinsRegular.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      color: JebnahTokens.textMuted(context),
                                    ),
                                  ),
                                  Text(
                                    PriceConverterHelper.convertPrice(
                                      context,
                                      (widget.totalAmount -
                                          (widget.partialAmount ?? 0)),
                                    ),
                                    style: poppinsBold.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      color: JebnahTokens.textPrimary(context),
                                    ),
                                  ),
                                  Container(
                                    height: 14,
                                    width: 1,
                                    color: JebnahTokens.border(context),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                  ),
                                  Text(
                                    '${getTranslated('offline', context)}: ',
                                    style: poppinsRegular.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      color: JebnahTokens.textMuted(context),
                                    ),
                                  ),
                                  Text(
                                    PriceConverterHelper.convertPrice(
                                      context,
                                      widget.partialAmount ?? 0,
                                    ),
                                    style: poppinsBold.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      color: JebnahTokens.green,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(height: 14),

                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: SingleChildScrollView(
                              controller: scrollController,
                              scrollDirection: Axis.horizontal,
                              child: IntrinsicHeight(
                                child: Row(
                                  children: methods.asMap().entries.map((entry) {
                                    final int idx = entry.key;
                                    final OfflinePaymentModel offline =
                                        entry.value;
                                    final bool isSelected =
                                        offline.id == activeMethod?.id;
                                    return AutoScrollTag(
                                      controller: scrollController!,
                                      key: ValueKey(offline.id ?? idx),
                                      index: idx,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: () async {
                                          orderProvider.formKey.currentState
                                              ?.reset();
                                          orderProvider.changePaymentMethod(
                                            offlinePaymentModel: offline,
                                          );
                                          await scrollController!.scrollToIndex(
                                            idx,
                                            preferPosition:
                                                AutoScrollPosition.middle,
                                          );
                                          await scrollController!.highlight(
                                            idx,
                                          );
                                        },
                                        child: Container(
                                          width: methods.length <= 1
                                              ? (MediaQuery.sizeOf(context)
                                                        .width -
                                                    32)
                                              : ResponsiveHelper.isMobile()
                                              ? (MediaQuery.sizeOf(context)
                                                            .width *
                                                        0.84)
                                                    .clamp(280.0, 440.0)
                                              : 340,
                                          constraints: const BoxConstraints(
                                            minHeight: 130,
                                          ),
                                          padding: const EdgeInsets.all(14),
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? JebnahTokens.greenTint(
                                                    context,
                                                  ).withValues(alpha: 0.45)
                                                : JebnahTokens.surfaceMuted(
                                                    context,
                                                  ),
                                            border: Border.all(
                                              color: isSelected
                                                  ? JebnahTokens.green
                                                  : JebnahTokens.border(
                                                      context,
                                                    ),
                                              width: isSelected ? 1.5 : 1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Expanded(
                                                    child: Row(
                                                      children: [
                                                        if (offline
                                                                    .imageFullPath !=
                                                                null &&
                                                            offline
                                                                .imageFullPath!
                                                                .isNotEmpty) ...[
                                                          ClipRRect(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  8,
                                                                ),
                                                            child:
                                                                CustomImageWidget(
                                                                  image: offline
                                                                      .imageFullPath!,
                                                                  height: 32,
                                                                  width: 32,
                                                                  fit: BoxFit
                                                                      .contain,
                                                                ),
                                                          ),
                                                          const SizedBox(
                                                            width: 8,
                                                          ),
                                                        ],
                                                        Expanded(
                                                          child: Text(
                                                            offline.methodName ??
                                                                '',
                                                            style: poppinsBold.copyWith(
                                                              fontSize: Dimensions
                                                                  .fontSizeDefault,
                                                              color: isSelected
                                                                  ? JebnahTokens
                                                                        .green
                                                                  : JebnahTokens.textPrimary(
                                                                      context,
                                                                    ),
                                                            ),
                                                            maxLines: 2,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  if (isSelected) ...[
                                                    const SizedBox(width: 6),
                                                    Container(
                                                      decoration: BoxDecoration(
                                                        color: JebnahTokens.green,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              10,
                                                            ),
                                                      ),
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            vertical: 3,
                                                            horizontal: 8,
                                                          ),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Text(
                                                            getTranslated(
                                                              'pay_on_this_account',
                                                              context,
                                                            ),
                                                            style: poppinsMedium
                                                                .copyWith(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize: 10,
                                                                ),
                                                          ),
                                                          const SizedBox(
                                                            width: 4,
                                                          ),
                                                          const Icon(
                                                            Icons
                                                                .check_circle_rounded,
                                                            color: Colors.white,
                                                            size: 13,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                              const SizedBox(height: 12),
                                              if (offline.methodFields != null)
                                                _BillInfoWidget(
                                                  methodList:
                                                      offline.methodFields!,
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          if (activeMethod != null) ...[
                            _TransferInstructionsWidget(
                              selectedMethod: activeMethod,
                            ),
                            const SizedBox(height: 12),
                            _PaymentInfoWidget(
                              key: ObjectKey(activeMethod),
                              methodInfo:
                                  activeMethod.methodInformations ?? const [],
                              orderOfflineData: widget.orderOfflineData,
                              methodName: activeMethod.methodName ?? '',
                              formKey: _localFormKey,
                              noteController: _noteTextController,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: (orderProvider.isLoading ||
                            (widget.isWalletAddFund &&
                                Provider.of<WalletAndLoyaltyProvider>(context)
                                    .isLoading))
                        ? const CustomLoaderWidget(color: JebnahTokens.green)
                        : CustomButtonWidget(
                            borderRadius: 14,
                            height: 48,
                            backgroundColor: JebnahTokens.green,
                            buttonText: getTranslated(
                              widget.orderOfflineData != null
                                  ? 'update_payment_info'
                                  : 'confirm_payment',
                              context,
                            ),
                            onPressed: activeMethod == null
                                ? null
                                : () {
                                    if (_localFormKey.currentState
                                            ?.validate() ??
                                        true) {
                                      FocusScope.of(context).unfocus();

                                      final List<Map<String, String>>
                                      collectedData = [];
                                      orderProvider.field.forEach((key, ctrl) {
                                        collectedData.add({key: ctrl.text});
                                      });
                                      orderProvider.setOfflineSelectedValue(
                                        collectedData,
                                      );

                                      final String typedNote =
                                          _noteTextController.text.trim();
                                      final offlinePaymentInfo =
                                          OfflinePaymentInfo(
                                            methodFields:
                                                CheckOutHelper.getOfflineMethodJson(
                                                  activeMethod.methodFields,
                                                ),
                                            methodInformation: collectedData,
                                            paymentName:
                                                activeMethod.methodName,
                                            paymentNote: typedNote.isNotEmpty
                                                ? typedNote
                                                : activeMethod.paymentNote,
                                            customerReceiptBase64:
                                                orderProvider.receiptBase64,
                                          );

                                      if (widget.isWalletAddFund) {
                                        _submitWalletAddFund(
                                          context: context,
                                          activeMethod: activeMethod,
                                          collectedData: collectedData,
                                          typedNote: typedNote,
                                          receiptBase64:
                                              orderProvider.receiptBase64,
                                        );
                                      } else if (widget.orderId != null &&
                                          widget.orderId != "null" &&
                                          widget.orderId!.trim().isNotEmpty) {
                                        orderProvider.storeOfflineData(
                                          orderId: widget.orderId,
                                          paymentInfo: offlinePaymentInfo,
                                          fromOrderDetails:
                                              widget.orderOfflineData != null,
                                          isPartial: widget.fromCheckout
                                              ? "0"
                                              : widget.partialAmount != null &&
                                                    ((widget.totalAmount -
                                                            (widget.partialAmount ??
                                                                0))) >
                                                        0
                                              ? '1'
                                              : '0',
                                          callback: _callback,
                                        );
                                      } else {
                                        _placeOrderWithOfflineInfo(
                                          orderProvider: orderProvider,
                                          offlinePaymentInfo:
                                              offlinePaymentInfo,
                                          context: context,
                                        );
                                      }
                                    }
                                  },
                          ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  void _placeOrderWithOfflineInfo({
    required OrderProvider orderProvider,
    required OfflinePaymentInfo offlinePaymentInfo,
    required BuildContext context,
  }) {
    final AuthProvider authProvider = Provider.of<AuthProvider>(
      context,
      listen: false,
    );
    final ProfileProvider profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );

    CheckOutModel? checkOutData = orderProvider.getCheckOutData;
    final configModel = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel;
    List<CartModel> cartList = Provider.of<CartProvider>(
      context,
      listen: false,
    ).cartList;
    List<Cart> carts = [];

    for (int index = 0; index < cartList.length; index++) {
      carts.add(CartHelper.toPlaceOrderCart(cartList[index]));
    }

    String? senderName;
    String? txRef;
    if (offlinePaymentInfo.methodInformation != null) {
      for (final map in offlinePaymentInfo.methodInformation!) {
        map.forEach((k, v) {
          if (senderName == null && (k.contains('مرسل') || k.contains('اسم') || k.contains('مودع') || k.contains('name') || k.contains('sender'))) {
            senderName = v;
          }
          if (txRef == null && (k.contains('اشعار') || k.contains('إشعار') || k.contains('سند') || k.contains('حوالة') || k.contains('عملية') || k.contains('ref') || k.contains('number') || k.contains('trans'))) {
            txRef = v;
          }
        });
      }
    }

    int branchId = 1;
    if (configModel?.branches != null &&
        configModel!.branches!.isNotEmpty &&
        orderProvider.branchIndex < configModel.branches!.length) {
      branchId = configModel.branches![orderProvider.branchIndex].id ?? 1;
    }

    final String trimmedNote = (checkOutData?.orderNote ?? '').trim();

    PlaceOrderModel placeOrderBody = PlaceOrderModel(
      cart: carts,
      orderType: checkOutData?.orderType,
      couponCode: checkOutData?.couponCode,
      orderNote: trimmedNote.isNotEmpty ? trimmedNote : null,
      branchId: branchId,
      deliveryAddressId: (orderProvider.addressIndex != -1 &&
              Provider.of<LocationProvider>(
                context,
                listen: false,
              ).addressList != null &&
              orderProvider.addressIndex <
                  Provider.of<LocationProvider>(
                    context,
                    listen: false,
                  ).addressList!.length)
          ? Provider.of<LocationProvider>(
              context,
              listen: false,
            ).addressList![orderProvider.addressIndex].id
          : null,
      distance: orderProvider.distance == -1 ? 0 : orderProvider.distance,
      couponDiscountAmount: Provider.of<CouponProvider>(
        context,
        listen: false,
      ).discount,
      timeSlotId: (orderProvider.timeSlots != null &&
              orderProvider.timeSlots!.isNotEmpty &&
              orderProvider.selectTimeSlot >= 0 &&
              orderProvider.selectTimeSlot < orderProvider.timeSlots!.length)
          ? orderProvider.timeSlots![orderProvider.selectTimeSlot].id
          : null,
      paymentMethod: 'offline_payment',
      paymentBy: senderName ?? offlinePaymentInfo.paymentName ?? 'العميل',
      transactionReference: txRef ?? 'سند تحويل',
      paymentNote: offlinePaymentInfo.paymentNote,
      paymentInfo: offlinePaymentInfo,
      deliveryDate: orderProvider.getDateList().isNotEmpty &&
              orderProvider.selectDateSlot < orderProvider.getDateList().length
          ? orderProvider.getDateList()[orderProvider.selectDateSlot]
          : '',
      couponDiscountTitle: '',
      orderAmount:
          (checkOutData?.amount ?? 0) +
          (orderProvider.deliveryCharge ?? 0),
      selectedDeliveryArea: orderProvider.selectedAreaID,
      isPartial: (widget.partialAmount != null &&
              ((widget.totalAmount - (widget.partialAmount ?? 0)) > 0.01))
          ? '1'
          : '0',
      bringChangeAmount: orderProvider.bringChangeAmount,
      isGuest: authProvider.isLoggedIn() ? "0" : "1",
      customerId: authProvider.isLoggedIn()
          ? profileProvider.userInfoModel?.id?.toString() ?? ''
          : '',
      paymentPlatform: kIsWeb ? 'web' : 'app',
      currencyCode: Provider.of<CurrencyProvider>(context, listen: false).selectedCurrency?.currencyCode,
    );

    orderProvider.placeOrder(
      placeOrderBody,
      (bool isSuccess, String message, String orderID) {
        if (isSuccess) {
          Navigator.of(context).pop();
          try {
            Provider.of<CartProvider>(Get.context ?? context, listen: false).clearCartList();
          } catch (_) {}
          final SplashProvider splashProvider = Provider.of<SplashProvider>(
            context,
            listen: false,
          );
          splashProvider.setPageIndex(0);
          RouteHelper.getOrderSuccessRoute(
            orderID,
            'success',
            action: RouteAction.pushReplacement,
          );
          showFlutterCustomToaster(
            "now_wait_for_your_payment_to_be_verified",
            toasterTitle: "your_payment_confirm_successfully",
            context: context,
            type: ToasterMessageType.success,
            duration: 4,
          );
        } else {
          showFlutterCustomToaster(message, context: context);
        }
      },
      context: context,
    );
  }

  Future<void> _submitWalletAddFund({
    required BuildContext context,
    required OfflinePaymentModel activeMethod,
    required List<Map<String, String>> collectedData,
    required String typedNote,
    String? receiptBase64,
  }) async {
    final WalletAndLoyaltyProvider walletProvider =
        Provider.of<WalletAndLoyaltyProvider>(context, listen: false);
    final ProfileProvider profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );

    String senderName = '';
    String transactionRef = '';

    for (final entry in collectedData) {
      if (entry.isEmpty) continue;
      final String k = entry.keys.first.toLowerCase();
      final String v = entry.values.first.trim();
      if (v.isEmpty) continue;
      if (senderName.isEmpty &&
          (k.contains('name') || k.contains('اسم') || k.contains('مرسل'))) {
        senderName = v;
      } else if (transactionRef.isEmpty &&
          (k.contains('ref') ||
              k.contains('trans') ||
              k.contains('رقم') ||
              k.contains('حوال') ||
              k.contains('اشعار') ||
              k.contains('إشعار'))) {
        transactionRef = v;
      }
    }

    if (senderName.isEmpty) {
      final user = profileProvider.userInfoModel;
      senderName =
          '${user?.fName ?? ''} ${user?.lName ?? ''}'.trim();
    }
    if (transactionRef.isEmpty) {
      transactionRef = typedNote.isNotEmpty ? typedNote : 'غير متوفر';
    }

    final Map<String, dynamic> paymentInfo = {
      'payment_name': activeMethod.methodName ?? 'تحويل بنكي',
      'sender_name': senderName,
      'transaction_ref': transactionRef,
      'method_information': collectedData,
      if (typedNote.isNotEmpty) 'payment_note': typedNote,
      if (receiptBase64 != null && receiptBase64.isNotEmpty)
        'customer_receipt_base64': receiptBase64,
    };

    final (bool isSuccess, String message) = await walletProvider
        .submitOfflineAddFund(
          amount: widget.totalAmount,
          offlinePaymentId: activeMethod.id ?? 0,
          paymentInfo: paymentInfo,
        );

    if (!context.mounted) return;
    if (isSuccess) {
      walletProvider.getLoyaltyTransactionList('1', false, true);
      Navigator.of(context).pop();
      showCustomSnackBarHelper(
        message.isNotEmpty
            ? message
            : getTranslated('now_wait_for_your_payment_to_be_verified', context),
        isError: false,
      );
    } else if (message.isNotEmpty) {
      showCustomSnackBarHelper(message, isError: true);
    }
  }

  void _callback(
    bool isSuccess,
    String message,
    String orderID,
    bool fromOderDetails,
  ) async {
    if (isSuccess) {
      final SplashProvider splashProvider = Provider.of<SplashProvider>(
        context,
        listen: false,
      );
      if (fromOderDetails) {
        Navigator.of(context).pop();
        showCustomSnackBarHelper(
          getTranslated("your_payment_update_successfully", context),
          isError: false,
        );
      } else {
        try {
          Provider.of<CartProvider>(Get.context ?? context, listen: false).clearCartList();
        } catch (_) {}
        splashProvider.setPageIndex(0);
        RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
        showFlutterCustomToaster(
          "now_wait_for_your_payment_to_be_verified",
          toasterTitle: "your_payment_confirm_successfully",
          context: context,
          type: ToasterMessageType.success,
          duration: 4,
        );
      }
    } else {
      showFlutterCustomToaster(message, context: context);
    }
  }
}

class _BillInfoWidget extends StatelessWidget {
  final List<MethodField> methodList;
  const _BillInfoWidget({required this.methodList});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: methodList
          .map(
            (method) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${method.fieldName ?? ''} : ',
                    style: poppinsRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: JebnahTokens.textMuted(context),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      method.fieldData ?? '',
                      style: poppinsSemiBold.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: JebnahTokens.textPrimary(context),
                      ),
                      softWrap: true,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _PaymentInfoWidget extends StatefulWidget {
  final List<MethodInformation> methodInfo;
  final OfflinePaymentInformation? orderOfflineData;
  final String methodName;
  final GlobalKey<FormState> formKey;
  final TextEditingController noteController;

  const _PaymentInfoWidget({
    super.key,
    required this.methodInfo,
    this.orderOfflineData,
    required this.methodName,
    required this.formKey,
    required this.noteController,
  });

  @override
  State<_PaymentInfoWidget> createState() => _PaymentInfoWidgetState();
}

class _PaymentInfoWidgetState extends State<_PaymentInfoWidget> {
  @override
  void initState() {
    final OrderProvider orderProvider = Provider.of<OrderProvider>(
      context,
      listen: false,
    );
    orderProvider.setReceiptFile(null, isUpdate: false);
    orderProvider.field = {};
    final bool sameMethod =
        (widget.methodName).trim().toLowerCase() ==
        (widget.orderOfflineData?.paymentName ?? '').trim().toLowerCase();

    for (int i = 0; i < widget.methodInfo.length; i++) {
      final String fieldKey = widget.methodInfo[i].informationName ?? '';
      String initialValue = '';
      if (sameMethod && widget.orderOfflineData?.methodInformation != null) {
        for (final element in widget.orderOfflineData!.methodInformation!) {
          if (element.key == fieldKey) {
            initialValue = element.value ?? '';
            break;
          }
        }
      }
      orderProvider.field[fieldKey] = TextEditingController(text: initialValue);
    }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            getTranslated('payment_info', context),
            style: poppinsBold.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: JebnahTokens.textPrimary(context),
            ),
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: JebnahTokens.surfaceMuted(context),
              border: Border.all(color: JebnahTokens.border(context)),
            ),
            child: Consumer<OrderProvider>(
              builder: (context, orderProvider, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Form(
                      key: widget.formKey,
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: widget.methodInfo.length,
                        padding: EdgeInsets.zero,
                        itemBuilder: (context, index) {
                          final MethodInformation info =
                              widget.methodInfo[index];
                          final String fieldKey = info.informationName ?? '';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fieldKey,
                                  style: poppinsMedium.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                    color: JebnahTokens.textPrimary(context),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                CustomTextFieldWidget(
                                  onValidate: (info.informationRequired ?? false)
                                      ? (String? value) {
                                          return value != null && value.isEmpty
                                              ? '${fieldKey.replaceAll("_", " ").toCapitalized()} ${getTranslated('is_required', context)}'
                                              : null;
                                        }
                                      : null,
                                  isShowBorder: true,
                                  controller: orderProvider.field[fieldKey],
                                  hintText: info.informationPlaceholder,
                                  fillColor: JebnahTokens.card(context),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    Text(
                      getTranslated('note', context),
                      style: poppinsMedium.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: JebnahTokens.textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    CustomTextFieldWidget(
                      fillColor: JebnahTokens.card(context),
                      isShowBorder: true,
                      controller: widget.noteController,
                      hintText: getTranslated(
                        'enter_your_payment_note',
                        context,
                      ),
                      maxLines: 3,
                      inputType: TextInputType.multiline,
                      inputAction: TextInputAction.newline,
                      capitalization: TextCapitalization.sentences,
                    ),

                    const SizedBox(height: 14),

                    Text(
                      getTranslated('transfer_receipt', context),
                      style: poppinsMedium.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: JebnahTokens.textPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 8),

                    orderProvider.receiptFile != null
                        ? Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  height: 130,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: JebnahTokens.green.withValues(
                                        alpha: 0.4,
                                      ),
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: kIsWeb
                                      ? Image.network(
                                          orderProvider.receiptFile!.path,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.file(
                                          File(
                                            orderProvider.receiptFile!.path,
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: InkWell(
                                  onTap: () =>
                                      orderProvider.setReceiptFile(null),
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: const BoxDecoration(
                                      color: JebnahTokens.rose,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      size: 16,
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
                              final XFile? picked = await picker.pickImage(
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
                                vertical: 18,
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: JebnahTokens.card(context),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: JebnahTokens.border(context),
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: JebnahTokens.greenTint(context),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Center(
                                      child: JebnahIcon(
                                        JebnahIcons.camera,
                                        size: 22,
                                        color: JebnahTokens.green,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    getTranslated(
                                      'attach_transfer_receipt',
                                      context,
                                    ),
                                    style: poppinsMedium.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      color: JebnahTokens.textMuted(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _TransferInstructionsWidget extends StatefulWidget {
  final OfflinePaymentModel? selectedMethod;
  const _TransferInstructionsWidget({required this.selectedMethod});

  @override
  State<_TransferInstructionsWidget> createState() =>
      _TransferInstructionsWidgetState();
}

class _TransferInstructionsWidgetState
    extends State<_TransferInstructionsWidget> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);
    final String methodName = widget.selectedMethod?.methodName ?? '';
    final String? customInstructions = widget.selectedMethod?.instructions;
    final bool hasCustomInstructions =
        customInstructions != null && customInstructions.trim().isNotEmpty;
    const Color amberAccent = Color(0xFFD97706);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: JebnahTokens.surfaceMuted(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: amberAccent.withValues(alpha: isDark ? 0.35 : 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: amberAccent.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.info_outline_rounded,
                      color: amberAccent,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'إرشادات إتمام التحويل',
                          style: poppinsBold.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: isDark
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFF9A3412),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'اتبع هذه الخطوات لتأكيد طلبك بأسرع وقت',
                          style: poppinsRegular.copyWith(
                            fontSize: Dimensions.fontSizeExtraSmall,
                            color: JebnahTokens.textMuted(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: JebnahTokens.textMuted(context),
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            Divider(height: 1, color: JebnahTokens.border(context)),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasCustomInstructions)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: JebnahTokens.card(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: JebnahTokens.border(context),
                        ),
                      ),
                      child: Text(
                        customInstructions.trim(),
                        style: poppinsRegular.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: JebnahTokens.textPrimary(context),
                          height: 1.5,
                        ),
                      ),
                    )
                  else ...[
                    _buildStepRow(
                      number: '1',
                      title: 'نسخ رقم الحساب',
                      description:
                          'انسخ رقم الحساب من الحساب الموضح أعلاه أو اضغط على نسخ للانتقال السريع إلى تطبيق $methodName.',
                    ),
                    const SizedBox(height: 10),
                    _buildStepRow(
                      number: '2',
                      title: 'التحويل من تطبيق ($methodName)',
                      description:
                          'قم بتحويل المبلغ المطلوب بدقة إلى الحساب الموضح مع التقاط صورة للإشعار.',
                    ),
                    const SizedBox(height: 10),
                    _buildStepRow(
                      number: '3',
                      title: 'تأكيد الحوالة وإرفاق إثبات الدفع',
                      description:
                          'أرفق صورة الإشعار أو اكتب الرقم المرجعي للحوالة ثم اضغط "تأكيد الدفع".',
                    ),
                  ],
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: JebnahTokens.greenTint(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: JebnahTokens.green.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          color: JebnahTokens.green,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'ملاحظة: ',
                                  style: poppinsBold.copyWith(
                                    fontSize: 11,
                                    color: JebnahTokens.green,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      'إذا أُغلق التطبيق تلقائياً أثناء وجودك في تطبيق البنك أو المحفظة لا تقلق! سيتم إعادتك تلقائياً إلى هذه الشاشة لمتابعة الدفع فور فتح التطبيق مجدداً.',
                                  style: poppinsRegular.copyWith(
                                    fontSize: 11,
                                    color: JebnahTokens.textPrimary(context),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStepRow({
    required String number,
    required String title,
    required String description,
  }) {
    const Color amberAccent = Color(0xFFD97706);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: amberAccent.withValues(alpha: 0.14),
            shape: BoxShape.circle,
            border: Border.all(color: amberAccent.withValues(alpha: 0.4)),
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: poppinsBold.copyWith(fontSize: 11, color: amberAccent),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: poppinsBold.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: poppinsRegular.copyWith(
                  fontSize: Dimensions.fontSizeExtraSmall,
                  color: JebnahTokens.textMuted(context),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
