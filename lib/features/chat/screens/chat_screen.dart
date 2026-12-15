import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/jebnah_stacked_app_bar.dart';
import '../../../helper/responsive_helper.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/chat/providers/chat_provider.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/app_localization.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../common/widgets/not_login_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../features/chat/widgets/message_bubble_widget.dart';
import '../../../features/chat/widgets/message_bubble_shimmer_widget.dart';

import 'package:provider/provider.dart';

class ChatScreen extends StatefulWidget {
  final String orderId;
  final String userName;
  final String senderType;
  final String profileImage;
  final bool isAppBar;
  const ChatScreen({
    super.key,
    required this.orderId,
    this.isAppBar = false,
    required this.userName,
    required this.senderType,
    required this.profileImage,
  });
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _inputMessageController = TextEditingController();
  late bool _isLoggedIn;
  bool _isFirst = true;

  @override
  void initState() {
    super.initState();

    final ChatProvider chatProvider = Provider.of<ChatProvider>(
      context,
      listen: false,
    );

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (!kIsWeb) {
        chatProvider.getMessages(1, widget.orderId, false, widget.senderType);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      chatProvider.getMessages(1, widget.orderId, false, widget.senderType);
    });

    _isLoggedIn = Provider.of<AuthProvider>(
      context,
      listen: false,
    ).isLoggedIn();

    if (_isLoggedIn) {
      if (_isFirst) {
        chatProvider.getMessages(1, widget.orderId, true, widget.senderType);
      } else {
        chatProvider.getMessages(1, widget.orderId, false, widget.senderType);
        _isFirst = false;
      }

      Provider.of<ProfileProvider>(context, listen: false).getUserInfo(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );
    final bool isAdmin = widget.senderType == "admin";

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: (ResponsiveHelper.isDesktop(context)
            ? const PreferredSize(
                preferredSize: Size.fromHeight(120),
                child: WebAppBarWidget(),
              )
            : ResponsiveHelper.isMobilePhone() && isAdmin && !widget.isAppBar
                ? null
                : JebnahStackedAppBar(
                    title: isAdmin
                        ? (Provider.of<SplashProvider>(context, listen: false)
                                .configModel
                                ?.ecommerceName ??
                            '')
                        : widget.userName,
                    actions: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            width: 1.5,
                            color: JebnahTokens.border(context),
                          ),
                          color: JebnahTokens.card(context),
                        ),
                        child: ClipOval(
                          child: CustomImageWidget(
                            fit: BoxFit.cover,
                            placeholder: isAdmin
                                ? Images.appLogo
                                : Images.profilePlaceholder,
                            image: isAdmin
                                ? ''
                                : '${splashProvider.baseUrls?.deliveryManImageUrl}/${widget.profileImage}',
                          ),
                        ),
                      ),
                    ],
                    onBackPressed: () {
                      if (!Navigator.canPop(context)) {
                        RouteHelper.getMainRoute(
                          action: RouteAction.pushNamedAndRemoveUntil,
                        );
                        splashProvider.setPageIndex(0);
                      } else {
                        Navigator.pop(context);
                      }
                    },
                  )) as PreferredSizeWidget?,
        body: _isLoggedIn
            ? Center(
                child: SizedBox(
                  width: ResponsiveHelper.isDesktop(context)
                      ? Dimensions.webScreenWidth
                      : MediaQuery.of(context).size.width,
                  child: Column(
                    children: [
                      ResponsiveHelper.isDesktop(context)
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: Dimensions.paddingSizeExtraLarge,
                              ),
                              child: Center(
                                child: Text(
                                  "chat".tr,
                                  style: poppinsSemiBold.copyWith(
                                    fontSize: Dimensions.fontSizeLarge,
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox(),

                      Expanded(
                        child: Consumer<ChatProvider>(
                          builder: (context, chatProvider, child) {
                            return chatProvider.messageList == null
                                ? ListView.builder(
                                    reverse: true,
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    itemCount: 15,
                                    itemBuilder: (context, index) =>
                                        MessageBubbleShimmerWidget(
                                          isMe: index.isOdd,
                                        ),
                                  )
                                : ListView.builder(
                                    reverse: true,
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    itemCount: chatProvider.messageList!.length,
                                    itemBuilder: (context, index) {
                                      return MessageBubbleWidget(
                                        messages:
                                            chatProvider.messageList![index],
                                        isAdmin: isAdmin,
                                      );
                                    },
                                  );
                          },
                        ),
                      ),

                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            ResponsiveHelper.isDesktop(context) ? 0 : 12,
                            ResponsiveHelper.isDesktop(context) ? 0 : 6,
                            ResponsiveHelper.isDesktop(context) ? 0 : 12,
                            (ResponsiveHelper.isMobilePhone() &&
                                    isAdmin &&
                                    !widget.isAppBar)
                                ? 4
                                : (ResponsiveHelper.isDesktop(context)
                                    ? 0
                                    : 10),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: JebnahTokens.card(context),
                              border: Border.all(
                                color: JebnahTokens.border(context),
                              ),
                              borderRadius: BorderRadius.circular(26),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: JebnahTokens.isDark(context)
                                        ? 0.25
                                        : 0.05,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          child: Column(
                            children: [
                              Consumer<ChatProvider>(
                                builder: (context, chatProvider, _) {
                                  return (chatProvider.chatImage?.isNotEmpty ??
                                          false)
                                      ? SizedBox(
                                          height: 100,
                                          child: ListView.builder(
                                            scrollDirection: Axis.horizontal,
                                            shrinkWrap: true,
                                            itemCount:
                                                chatProvider.chatImage!.length,
                                            itemBuilder: (BuildContext context, index) {
                                              return chatProvider
                                                      .chatImage!
                                                      .isNotEmpty
                                                  ? Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            8.0,
                                                          ),
                                                      child: Stack(
                                                        children: [
                                                          Container(
                                                            width: 100,
                                                            height: 100,
                                                            decoration: const BoxDecoration(
                                                              color:
                                                                  Colors.white,
                                                              borderRadius:
                                                                  BorderRadius.all(
                                                                    Radius.circular(
                                                                      20,
                                                                    ),
                                                                  ),
                                                            ),
                                                            child: ClipRRect(
                                                              borderRadius:
                                                                  const BorderRadius.all(
                                                                    Radius.circular(
                                                                      Dimensions
                                                                          .paddingSizeDefault,
                                                                    ),
                                                                  ),
                                                              child:
                                                                  ResponsiveHelper.isWeb()
                                                                  ? Image.network(
                                                                      chatProvider
                                                                          .chatImage![index]
                                                                          .path,
                                                                      width:
                                                                          100,
                                                                      height:
                                                                          100,
                                                                      fit: BoxFit
                                                                          .cover,
                                                                    )
                                                                  : Image.file(
                                                                      File(
                                                                        chatProvider
                                                                            .chatImage![index]
                                                                            .path,
                                                                      ),
                                                                      width:
                                                                          100,
                                                                      height:
                                                                          100,
                                                                      fit: BoxFit
                                                                          .cover,
                                                                    ),
                                                            ),
                                                          ),
                                                          Positioned(
                                                            top: 0,
                                                            right: 0,
                                                            child: InkWell(
                                                              onTap: () =>
                                                                  chatProvider
                                                                      .removeImage(
                                                                        index,
                                                                      ),
                                                              child: Container(
                                                                decoration: const BoxDecoration(
                                                                  color: Colors
                                                                      .white,
                                                                  borderRadius: BorderRadius.all(
                                                                    Radius.circular(
                                                                      Dimensions
                                                                          .paddingSizeDefault,
                                                                    ),
                                                                  ),
                                                                ),
                                                                child: const Padding(
                                                                  padding:
                                                                      EdgeInsets.all(
                                                                        4.0,
                                                                      ),
                                                                  child: Icon(
                                                                    Icons.clear,
                                                                    color: Colors
                                                                        .red,
                                                                    size: 15,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    )
                                                  : const SizedBox();
                                            },
                                          ),
                                        )
                                      : const SizedBox();
                                },
                              ),

                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () async {
                                      Provider.of<ChatProvider>(
                                        context,
                                        listen: false,
                                      ).onPickImage(context, false);
                                    },
                                    child: Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: JebnahTokens.surfaceMuted(
                                          context,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.image_outlined,
                                        size: 20,
                                        color: JebnahTokens.textMuted(context),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxHeight:
                                            MediaQuery.sizeOf(context).height *
                                            0.2,
                                      ),
                                      child: TextField(
                                        inputFormatters: [
                                          LengthLimitingTextInputFormatter(
                                            Dimensions.messageInputLength,
                                          ),
                                        ],
                                        controller: _inputMessageController,
                                        textCapitalization:
                                            TextCapitalization.sentences,
                                        style: poppinsRegular.copyWith(
                                          fontSize: Dimensions.fontSizeDefault,
                                          color: JebnahTokens.textPrimary(
                                            context,
                                          ),
                                        ),
                                        keyboardType: TextInputType.multiline,
                                        maxLines: null,
                                        decoration: InputDecoration(
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          isDense: true,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                vertical: 10,
                                              ),
                                          hintText: getTranslated(
                                            'type_here',
                                            context,
                                          ),
                                          hintStyle: poppinsRegular.copyWith(
                                            color: JebnahTokens.textMuted(
                                              context,
                                            ),
                                            fontSize:
                                                Dimensions.fontSizeDefault,
                                          ),
                                        ),
                                        onSubmitted: (String newText) {
                                          if (newText.trim().isNotEmpty &&
                                              !Provider.of<ChatProvider>(
                                                context,
                                                listen: false,
                                              ).isSendButtonActive) {
                                            Provider.of<ChatProvider>(
                                              context,
                                              listen: false,
                                            ).onChangeSendButtonActivity();
                                          } else if (newText.isEmpty &&
                                              Provider.of<ChatProvider>(
                                                context,
                                                listen: false,
                                              ).isSendButtonActive) {
                                            Provider.of<ChatProvider>(
                                              context,
                                              listen: false,
                                            ).onChangeSendButtonActivity();
                                          }
                                        },
                                        onChanged: (String newText) {
                                          if (newText.trim().isNotEmpty &&
                                              !Provider.of<ChatProvider>(
                                                context,
                                                listen: false,
                                              ).isSendButtonActive) {
                                            Provider.of<ChatProvider>(
                                              context,
                                              listen: false,
                                            ).onChangeSendButtonActivity();
                                          } else if (newText.isEmpty &&
                                              Provider.of<ChatProvider>(
                                                context,
                                                listen: false,
                                              ).isSendButtonActive) {
                                            Provider.of<ChatProvider>(
                                              context,
                                              listen: false,
                                            ).onChangeSendButtonActivity();
                                          }
                                        },
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 8),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () async {
                                      if (Provider.of<ChatProvider>(
                                        context,
                                        listen: false,
                                      ).isSendButtonActive) {
                                        Provider.of<ChatProvider>(
                                          context,
                                          listen: false,
                                        ).sendMessage(
                                          _inputMessageController.text,
                                          context,
                                          Provider.of<AuthProvider>(
                                            context,
                                            listen: false,
                                          ).getUserToken(),
                                          widget.orderId,
                                          widget.senderType,
                                        );
                                        _inputMessageController.clear();
                                        Provider.of<ChatProvider>(
                                          context,
                                          listen: false,
                                        ).onChangeSendButtonActivity();
                                      } else {
                                        showCustomSnackBarHelper(
                                          'write_somethings',
                                        );
                                      }
                                    },
                                    child: Consumer<ChatProvider>(
                                      builder: (context, chatProvider, _) {
                                        final bool isActive =
                                            chatProvider.isSendButtonActive;
                                        return Container(
                                          width: 38,
                                          height: 38,
                                          decoration: BoxDecoration(
                                            color: isActive
                                                ? JebnahTokens.green
                                                : JebnahTokens.surfaceMuted(
                                                    context,
                                                  ),
                                            shape: BoxShape.circle,
                                          ),
                                          child: chatProvider.isLoading
                                              ? const Padding(
                                                  padding: EdgeInsets.all(9),
                                                  child: CustomLoaderWidget(
                                                    color: Colors.white,
                                                  ),
                                                )
                                              : Transform(
                                                  alignment: Alignment.center,
                                                  transform:
                                                      Matrix4.diagonal3Values(
                                                        Directionality.of(
                                                                  context,
                                                                ) ==
                                                                TextDirection
                                                                    .rtl
                                                            ? -1.0
                                                            : 1.0,
                                                        1.0,
                                                        1.0,
                                                      ),
                                                  child: Icon(
                                                    Icons.send_rounded,
                                                    size: 18,
                                                    color: isActive
                                                        ? Colors.white
                                                        : JebnahTokens.textMuted(
                                                            context,
                                                          ),
                                                  ),
                                                ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                      if (ResponsiveHelper.isDesktop(context)) ...[
                        const SizedBox(height: Dimensions.paddingSizeLarge),
                      ],
                    ],
                  ),
                ),
              )
            : const NotLoggedInWidget(),
      ),
    );
  }
}
