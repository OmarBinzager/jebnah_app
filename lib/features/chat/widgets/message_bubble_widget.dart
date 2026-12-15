import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/custom_image_widget.dart';
import '../../../features/chat/domain/models/chat_model.dart';
import '../../../features/chat/widgets/image_dialog_widget.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/date_converter_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';

class MessageBubbleWidget extends StatelessWidget {
  final Messages? messages;
  final bool? isAdmin;

  const MessageBubbleWidget({super.key, this.messages, this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final msg = messages;
    if (msg == null) return const SizedBox.shrink();

    final splashProvider = Provider.of<SplashProvider>(context, listen: false);
    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );

    final bool adminChat = isAdmin ?? false;
    final bool isReplyFromAdmin = adminChat && (msg.isReply ?? false);
    final bool isFromDeliveryMan = !adminChat && msg.deliverymanId != null;
    final bool isMe = !isReplyFromAdmin && !isFromDeliveryMan;

    final String senderName;
    final String avatarUrl;
    final String placeholder;

    if (isReplyFromAdmin) {
      senderName = splashProvider.configModel?.ecommerceName ?? '';
      avatarUrl =
          '${splashProvider.baseUrls?.ecommerceImageUrl}/${splashProvider.configModel?.ecommerceLogo ?? ''}';
      placeholder = Images.appLogo;
    } else if (isFromDeliveryMan) {
      senderName = msg.deliverymanId?.name ?? '';
      avatarUrl =
          '${splashProvider.baseUrls?.deliveryManImageUrl}/${msg.deliverymanId?.image ?? ''}';
      placeholder = Images.profilePlaceholder;
    } else {
      final fName = profileProvider.userInfoModel?.fName ?? '';
      final lName = profileProvider.userInfoModel?.lName ?? '';
      senderName = '$fName $lName'.trim();
      avatarUrl =
          '${splashProvider.baseUrls?.customerImageUrl}/${profileProvider.userInfoModel?.image ?? ''}';
      placeholder = Images.profile;
    }

    final String? text = isReplyFromAdmin ? msg.reply : msg.message;
    final List<String> attachments = adminChat
        ? (msg.image ?? [])
        : (msg.attachment ?? []);
    final bool prefixChatBaseUrl = adminChat;

    final String? timeText = msg.createdAt != null
        ? DateConverterHelper.localDateToIsoStringAMPM(
            DateTime.parse(msg.createdAt!),
            context,
          )
        : null;

    final Widget avatar = Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: JebnahTokens.surfaceMuted(context),
        border: Border.all(color: JebnahTokens.border(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomImageWidget(
        placeholder: placeholder,
        fit: BoxFit.cover,
        width: 32,
        height: 32,
        image: avatarUrl,
      ),
    );

    final Color bubbleBg = isMe
        ? (JebnahTokens.isDark(context)
              ? JebnahTokens.green
              : JebnahTokens.navyDark)
        : JebnahTokens.surfaceMuted(context);

    final Color bubbleTextColor = isMe
        ? Colors.white
        : JebnahTokens.textPrimary(context);

    final BorderRadiusDirectional bubbleRadius = isMe
        ? const BorderRadiusDirectional.only(
            topStart: Radius.circular(18),
            topEnd: Radius.circular(18),
            bottomStart: Radius.circular(18),
            bottomEnd: Radius.circular(4),
          )
        : const BorderRadiusDirectional.only(
            topStart: Radius.circular(18),
            topEnd: Radius.circular(18),
            bottomEnd: Radius.circular(18),
            bottomStart: Radius.circular(4),
          );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        crossAxisAlignment: isMe
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (senderName.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 40,
                end: 40,
                bottom: 4,
              ),
              child: Text(
                senderName,
                style: poppinsMedium.copyWith(
                  fontSize: 11.5,
                  color: JebnahTokens.textMuted(context),
                ),
              ),
            ),
          Row(
            mainAxisAlignment: isMe
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isMe) ...[
                avatar,
                const SizedBox(width: 8),
              ],
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ResponsiveHelper.isDesktop(context)
                        ? 480
                        : MediaQuery.sizeOf(context).width * 0.72,
                  ),
                  child: Column(
                    crossAxisAlignment: isMe
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (text != null && text.trim().isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: bubbleBg,
                            borderRadius: bubbleRadius,
                            border: isMe
                                ? null
                                : Border.all(
                                    color: JebnahTokens.border(context),
                                  ),
                          ),
                          child: Text(
                            text,
                            style: poppinsRegular.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              color: bubbleTextColor,
                              height: 1.45,
                            ),
                          ),
                        ),
                      if (attachments.isNotEmpty) ...[
                        if (text != null && text.trim().isNotEmpty)
                          const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          alignment: isMe
                              ? WrapAlignment.end
                              : WrapAlignment.start,
                          children: attachments.map((img) {
                            final String trimmedImg = img.trim();
                            final String fullUrl =
                                (trimmedImg.startsWith('http://') ||
                                        trimmedImg.startsWith('https://'))
                                    ? trimmedImg
                                    : (prefixChatBaseUrl
                                        ? '${splashProvider.baseUrls?.chatImageUrl}/$trimmedImg'
                                        : trimmedImg);
                            return InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => showDialog(
                                context: context,
                                builder: (ctx) =>
                                    ImageDialogWidget(imageUrl: fullUrl),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CustomImageWidget(
                                  placeholder: Images.placeHolder,
                                  height: 92,
                                  width: 92,
                                  fit: BoxFit.cover,
                                  image: fullUrl,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (isMe) ...[
                const SizedBox(width: 8),
                avatar,
              ],
            ],
          ),
          if (timeText != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 40,
                end: 40,
                top: 4,
              ),
              child: Text(
                timeText,
                style: poppinsRegular.copyWith(
                  fontSize: 10.5,
                  color: JebnahTokens.textMuted(context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
