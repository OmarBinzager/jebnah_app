import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/custom_image_widget.dart';
import '../../../features/notification/domain/models/notification_model.dart';
import '../../../features/notification/widgets/notification_dialog_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/date_converter_helper.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';

class NotificationItemWidget extends StatelessWidget {
  const NotificationItemWidget({
    super.key,
    required this.notification,
    required this.isTitle,
    this.dateHeaderText,
    this.isRead = false,
    this.onMarkRead,
  });

  final NotificationModel notification;
  final bool isTitle;
  final String? dateHeaderText;
  final bool isRead;
  final VoidCallback? onMarkRead;

  @override
  Widget build(BuildContext context) {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );

    final String timeLabel = notification.createdAt != null
        ? DateConverterHelper.getDateToDateDifference(
            DateConverterHelper.convertStringToDatetime(
              notification.createdAt!,
            ),
            context,
          )
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isTitle)
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8, left: 4, right: 4),
            child: Text(
              dateHeaderText ??
                  DateConverterHelper.isoStringToLocalDateOnly(
                    notification.createdAt ?? '',
                  ),
              style: poppinsMedium.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: JebnahTokens.textMuted(context),
              ),
            ),
          ),

        InkWell(
          borderRadius: BorderRadius.circular(16),
          hoverColor: Colors.transparent,
          onTap: () {
            onMarkRead?.call();
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return NotificationDialogWidget(notificationModel: notification);
              },
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: JebnahTokens.card(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isRead
                    ? JebnahTokens.border(context)
                    : JebnahTokens.green.withValues(alpha: 0.45),
                width: isRead ? 1 : 1.4,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: JebnahTokens.surfaceMuted(context),
                    border: Border.all(color: JebnahTokens.border(context)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: (notification.image != null &&
                          notification.image!.isNotEmpty)
                      ? CustomImageWidget(
                          placeholder: Images.placeHolder,
                          image:
                              '${splashProvider.baseUrls?.notificationImageUrl}/${notification.image}',
                          height: 44,
                          width: 44,
                          fit: BoxFit.cover,
                        )
                      : Icon(
                          Icons.notifications_none_rounded,
                          size: 22,
                          color: JebnahTokens.textPrimary(context),
                        ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: poppinsBold.copyWith(
                                fontSize: Dimensions.fontSizeDefault,
                                color: JebnahTokens.textPrimary(context),
                              ),
                            ),
                          ),
                          if (!isRead) ...[
                            const SizedBox(width: 8),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: JebnahTokens.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (notification.description != null &&
                          notification.description!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          notification.description!,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: poppinsRegular.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            color: JebnahTokens.textMuted(context),
                            height: 1.45,
                          ),
                        ),
                      ],
                      if (timeLabel.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          timeLabel,
                          style: poppinsRegular.copyWith(
                            fontSize: Dimensions.fontSizeExtraSmall,
                            color: JebnahTokens.textMuted(context),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
