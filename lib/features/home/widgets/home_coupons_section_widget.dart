import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../common/widgets/title_widget.dart';
import '../../../features/coupon/domain/models/coupon_model.dart';
import '../../../features/coupon/providers/coupon_provider.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/styles.dart';

class HomeCouponsSectionWidget extends StatelessWidget {
  const HomeCouponsSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CouponProvider>(
      builder: (context, couponProvider, _) {
        final List<CouponModel>? coupons = couponProvider.couponList;
        if (coupons == null || coupons.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TitleWidget(
              title: getTranslated('exclusive_coupons', context),
              onTap: () => RouteHelper.getCouponRoute(),
            ),
            SizedBox(
              height: 118,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: coupons.length > 6 ? 6 : coupons.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return CouponTicketCard(
                    coupon: coupons[index],
                    isDarkVariant: index.isEven,
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
          ],
        );
      },
    );
  }
}

class CouponTicketCard extends StatelessWidget {
  final CouponModel coupon;
  final bool isDarkVariant;
  final double? width;
  final VoidCallback? onTap;

  const CouponTicketCard({
    super.key,
    required this.coupon,
    required this.isDarkVariant,
    this.width = 286,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = JebnahTokens.isDark(context);
    final bool useDarkCard = isDarkVariant;

    final Color cardBg = useDarkCard
        ? (isDarkTheme ? JebnahTokens.navyCardDark : JebnahTokens.navyMid)
        : (isDarkTheme ? JebnahTokens.navySurfaceDark : JebnahTokens.greenLight);

    final Color borderColor = useDarkCard
        ? (isDarkTheme
            ? JebnahTokens.borderDark
            : Colors.white.withValues(alpha: 0.08))
        : JebnahTokens.green.withValues(alpha: isDarkTheme ? 0.45 : 0.65);

    final Color titleColor = useDarkCard
        ? JebnahTokens.green
        : (isDarkTheme ? Colors.white : JebnahTokens.textLight);

    final Color subtitleColor = useDarkCard
        ? Colors.white.withValues(alpha: 0.90)
        : (isDarkTheme
            ? JebnahTokens.textDark.withValues(alpha: 0.85)
            : JebnahTokens.textLight.withValues(alpha: 0.80));

    final Color mutedColor = useDarkCard
        ? Colors.white.withValues(alpha: 0.62)
        : JebnahTokens.textMuted(context);

    final bool isFreeDelivery = coupon.couponType == 'free_delivery';
    final bool isPercent = coupon.discountType == 'percent';
    final String headline = isFreeDelivery
        ? getTranslated('free_shipping', context)
        : isPercent
            ? '${getTranslated('discount_word', context)} ${(coupon.discount ?? 0).toStringAsFixed(0)}%'
            : '${getTranslated('discount_word', context)} ${PriceConverterHelper.convertPrice(context, coupon.discount ?? 0)}';

    final String minOrderText = (coupon.minPurchase != null &&
            coupon.minPurchase! > 0)
        ? '${getTranslated('min_order_label', context)} ${PriceConverterHelper.convertPrice(context, coupon.minPurchase)}'
        : (coupon.expireDate ?? '');

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: ClipPath(
        clipper: _TicketNotchClipper(notchRadius: 8),
        child: Container(
          width: width,
          height: 118,
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.2),
          ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Start side: Discount info
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    headline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: poppinsExtraBold.copyWith(
                      fontSize: 16,
                      color: titleColor,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    coupon.title ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: poppinsMedium.copyWith(
                      fontSize: 12,
                      color: subtitleColor,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    minOrderText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: poppinsRegular.copyWith(
                      fontSize: 10.5,
                      color: mutedColor,
                    ),
                  ),
                ],
              ),
            ),

            // Dashed vertical divider
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: SizedBox(
                height: 82,
                width: 1,
                child: CustomPaint(
                  painter: _DashedVerticalLinePainter(
                    color: JebnahTokens.green.withValues(alpha: 0.65),
                  ),
                ),
              ),
            ),

            // End side: Code box + Copy CTA
            SizedBox(
              width: 92,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DottedBorder(
                    options: RoundedRectDottedBorderOptions(
                      radius: const Radius.circular(8),
                      dashPattern: const [4, 3],
                      strokeWidth: 1,
                      color: useDarkCard
                          ? Colors.white.withValues(alpha: 0.45)
                          : JebnahTokens.green.withValues(alpha: 0.7),
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 5,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        (coupon.code ?? '').toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: poppinsBold.copyWith(
                          fontSize: 11,
                          letterSpacing: 0.6,
                          color: useDarkCard
                              ? Colors.white
                              : (isDarkTheme
                                  ? Colors.white
                                  : JebnahTokens.navyMid),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 30,
                    child: ElevatedButton(
                      onPressed: () {
                        final code = coupon.code ?? '';
                        if (code.isNotEmpty) {
                          Clipboard.setData(ClipboardData(text: code));
                          showCustomSnackBarHelper(
                            '${getTranslated('copied', context)}: $code',
                            isError: false,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: JebnahTokens.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            JebnahTokens.radiusFull,
                          ),
                        ),
                      ),
                      child: Text(
                        getTranslated('copy', context),
                        style: poppinsBold.copyWith(
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _TicketNotchClipper extends CustomClipper<Path> {
  final double notchRadius;
  _TicketNotchClipper({required this.notchRadius});

  @override
  Path getClip(Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(16),
        ),
      );

    final notchPath = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(0, size.height / 2),
          radius: notchRadius,
        ),
      )
      ..addOval(
        Rect.fromCircle(
          center: Offset(size.width, size.height / 2),
          radius: notchRadius,
        ),
      );

    return Path.combine(PathOperation.difference, path, notchPath);
  }

  @override
  bool shouldReclip(covariant _TicketNotchClipper oldClipper) =>
      oldClipper.notchRadius != notchRadius;
}

class _DashedVerticalLinePainter extends CustomPainter {
  final Color color;
  _DashedVerticalLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    double y = 0;
    const double dash = 4;
    const double gap = 4;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(0, (y + dash).clamp(0, size.height)), paint);
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedVerticalLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
