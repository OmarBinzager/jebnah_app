import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../common/widgets/custom_image_widget.dart';
import '../../../features/order/domain/models/order_model.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';

class DeliveryManWidget extends StatelessWidget {
  final DeliveryMan? deliveryMan;
  const DeliveryManWidget({super.key, required this.deliveryMan});

  @override
  Widget build(BuildContext context) {
    final String fullName =
        '${deliveryMan?.fName ?? ''} ${deliveryMan?.lName ?? ''}'.trim();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: JebnahTokens.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: JebnahTokens.border(context)),
      ),
      child: Row(
        children: [
          ClipOval(
            child: CustomImageWidget(
              placeholder: Images.placeHolder,
              image:
                  '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.deliveryManImageUrl}/${deliveryMan?.image ?? ''}',
              height: 46,
              width: 46,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName.isEmpty
                      ? getTranslated('delivery_man', context)
                      : fullName,
                  style: poppinsBold.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: JebnahTokens.textPrimary(context),
                  ),
                ),
                if (deliveryMan?.email != null &&
                    deliveryMan!.email!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    deliveryMan!.email!,
                    style: poppinsRegular.copyWith(
                      fontSize: Dimensions.fontSizeExtraSmall,
                      color: JebnahTokens.textMuted(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () {
              if (deliveryMan?.phone != null) {
                launchUrlString('tel:${deliveryMan!.phone}');
              }
            },
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: JebnahTokens.greenTint(context),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.call_rounded,
                size: 20,
                color: JebnahTokens.green,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
