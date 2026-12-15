import 'package:flutter/material.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../common/widgets/custom_directionality_widget.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../features/checkout/domain/models/check_out_model.dart';
import '../../../common/models/config_model.dart';
import '../../../features/checkout/widgets/image_note_upload_widget.dart';
import '../../../features/checkout/widgets/jebnah_delivery_options_widget.dart';
import '../../../features/coupon/providers/coupon_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';
import '../../../common/widgets/custom_shadow_widget.dart';
import '../../../common/widgets/custom_text_field_widget.dart';
import '../../../features/checkout/widgets/payment_section_widget.dart';
import 'package:provider/provider.dart';

class DetailsWidget extends StatelessWidget {
  const DetailsWidget({
    super.key,
    required this.paymentList,
    required this.noteController,
    required this.weightCharge,
  });

  final List<PaymentMethod> paymentList;
  final TextEditingController noteController;
  final double weightCharge;

  @override
  Widget build(BuildContext context) {
    CheckOutModel? checkOutData = Provider.of<OrderProvider>(
      context,
      listen: false,
    ).getCheckOutData;
    final splashProvider = Provider.of<SplashProvider>(context);
    final bool isOrderImageEnabled =
        splashProvider.configModel?.orderImageStatus ?? false;

    if (!ResponsiveHelper.isDesktop(context)) {
      return _buildMobileDetails(
        context,
        checkOutData,
        splashProvider,
        isOrderImageEnabled,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PaymentSectionWidget(
          total:
              (checkOutData?.amount ?? 0) +
              (checkOutData?.deliveryCharge ?? 0) +
              weightCharge,
        ),

        //PartialPayWidget(totalPrice: (checkOutData?.amount ?? 0) + (checkOutData?.deliveryCharge ?? 0)),
        if (isOrderImageEnabled) const ImageNoteUploadWidget(),

        CustomShadowWidget(
          margin: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeSmall,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeDefault,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                getTranslated('add_delivery_note', context),
                style: poppinsRegular,
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              CustomTextFieldWidget(
                fillColor: Theme.of(context).canvasColor,
                isShowBorder: true,
                controller: noteController,
                hintText: getTranslated('type', context),
                maxLines: 3,
                inputType: TextInputType.multiline,
                inputAction: TextInputAction.newline,
                capitalization: TextCapitalization.sentences,
                onChanged: (String value) {
                  Provider.of<OrderProvider>(
                    context,
                    listen: false,
                  ).getCheckOutData?.copyWith(orderNote: value);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileDetails(
    BuildContext context,
    CheckOutModel? checkOutData,
    SplashProvider splashProvider,
    bool isOrderImageEnabled,
  ) {
    final bool isDark = JebnahTokens.isDark(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),

        // Products Header + "إضافة كوبون" pill
        Consumer2<CartProvider, CouponProvider>(
          builder: (context, cartProvider, couponProvider, _) {
            final items = cartProvider.cartList;
            final bool hasCoupon = couponProvider.coupon != null &&
                (couponProvider.coupon?.code?.isNotEmpty ?? false);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        getTranslated('products_label', context),
                        style: poppinsBold.copyWith(
                          fontSize: 16,
                          color: JebnahTokens.textPrimary(context),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: JebnahTokens.surface(context),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${items.length}',
                          style: poppinsBold.copyWith(
                            fontSize: 12,
                            color: JebnahTokens.textPrimary(context),
                          ),
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => _openCouponSheet(context, checkOutData),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: hasCoupon
                                ? (isDark
                                    ? JebnahTokens.greenDarkTint
                                    : JebnahTokens.greenLight)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: hasCoupon
                                  ? JebnahTokens.green
                                  : JebnahTokens.border(context),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              JebnahIcon(
                                JebnahIcons.ticketLine,
                                size: 15,
                                color: hasCoupon
                                    ? JebnahTokens.green
                                    : JebnahTokens.textPrimary(context),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                hasCoupon
                                    ? couponProvider.coupon!.code!
                                    : getTranslated('add_coupon', context),
                                style: poppinsSemiBold.copyWith(
                                  fontSize: 12,
                                  color: hasCoupon
                                      ? JebnahTokens.green
                                      : JebnahTokens.textPrimary(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Compact Cart Items
                  ...items.map((item) {
                    final double itemTotal =
                        ((item.discountedPrice ?? item.price ?? 0).toDouble()) *
                            (item.quantity ?? 1);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 56,
                            height: 56,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? JebnahTokens.navyCardDark
                                        : JebnahTokens.surface(context),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: JebnahTokens.border(context)
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: CustomImageWidget(
                                      image:
                                          '${splashProvider.baseUrls?.productImageUrl}/${item.image}',
                                      width: 52,
                                      height: 52,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                PositionedDirectional(
                                  top: -4,
                                  start: -4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? JebnahTokens.green
                                          : JebnahTokens.navyMid,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: JebnahTokens.background(context),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      '${item.quantity ?? 1}',
                                      style: poppinsBold.copyWith(
                                        fontSize: 10,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item.name ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: poppinsMedium.copyWith(
                                fontSize: 13.5,
                                color: JebnahTokens.textPrimary(context),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          CustomDirectionalityWidget(
                            child: Text(
                              PriceConverterHelper.convertPrice(
                                context,
                                itemTotal,
                              ),
                              style: poppinsBold.copyWith(
                                fontSize: 14,
                                color: JebnahTokens.textPrimary(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        // Delivery Options ("خيارات التوصيل")
        JebnahDeliveryOptionsWidget(
          orderAmount: checkOutData?.amount ?? 0,
          discount: checkOutData?.placeOrderDiscount ?? 0,
          freeDeliveryType: checkOutData?.freeDeliveryType ?? '',
        ),

        const SizedBox(height: 14),

        // Delivery Instructions Note
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              color: isDark
                  ? JebnahTokens.navyCardDark
                  : JebnahTokens.surface(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: JebnahTokens.border(context).withValues(alpha: 0.5),
              ),
            ),
            child: TextField(
              controller: noteController,
              maxLines: 3,
              minLines: 2,
              textCapitalization: TextCapitalization.sentences,
              style: poppinsRegular.copyWith(
                fontSize: 13.5,
                color: JebnahTokens.textPrimary(context),
              ),
              decoration: InputDecoration(
                hintText: getTranslated('delivery_instructions_hint', context),
                hintStyle: poppinsRegular.copyWith(
                  fontSize: 13,
                  color: JebnahTokens.textMuted(context),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(14),
              ),
              onChanged: (String value) {
                Provider.of<OrderProvider>(
                  context,
                  listen: false,
                ).getCheckOutData?.copyWith(orderNote: value);
              },
            ),
          ),
        ),

        if (isOrderImageEnabled) ...[
          const SizedBox(height: 8),
          const ImageNoteUploadWidget(),
        ],

        const SizedBox(height: 18),

        // Payment Method Section
        PaymentSectionWidget(
          total: (checkOutData?.amount ?? 0) +
              (checkOutData?.deliveryCharge ?? 0) +
              weightCharge,
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  void _openCouponSheet(BuildContext context, CheckOutModel? checkOutData) {
    final TextEditingController codeController = TextEditingController();
    final CouponProvider couponProvider =
        Provider.of<CouponProvider>(context, listen: false);
    if (couponProvider.coupon?.code != null) {
      codeController.text = couponProvider.coupon!.code!;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: JebnahTokens.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: JebnahTokens.border(sheetContext),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                getTranslated('add_coupon', sheetContext),
                style: poppinsBold.copyWith(
                  fontSize: 16,
                  color: JebnahTokens.textPrimary(sheetContext),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: codeController,
                      style: poppinsMedium.copyWith(
                        color: JebnahTokens.textPrimary(sheetContext),
                      ),
                      decoration: InputDecoration(
                        hintText:
                            getTranslated('apply_coupon_hint', sheetContext),
                        filled: true,
                        fillColor: JebnahTokens.surface(sheetContext),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        final String code = codeController.text.trim();
                        if (code.isEmpty) return;
                        final double orderAmt =
                            (checkOutData?.amount ?? 0).toDouble();
                        await couponProvider.applyCoupon(code, orderAmt);
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: JebnahTokens.isDark(sheetContext)
                            ? JebnahTokens.green
                            : JebnahTokens.navyMid,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        getTranslated('apply', sheetContext),
                        style: poppinsBold.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
