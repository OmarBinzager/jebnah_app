import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/custom_image_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';

class ProfileHeaderWidget extends StatelessWidget {
  const ProfileHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );
    final bool isDesktop = ResponsiveHelper.isDesktop(context);

    return Center(
      child: Consumer<ProfileProvider>(
        builder: (context, profileProvider, _) {
          final userInfo = profileProvider.userInfoModel;
          final String fullName =
              '${userInfo?.fName ?? ''} ${userInfo?.lName ?? ''}'.trim();
          final String initial = fullName.isNotEmpty
              ? fullName.characters.first.toUpperCase()
              : '?';
          final bool hasImage =
              userInfo?.image != null && userInfo!.image!.isNotEmpty;

          if (isDesktop) {
            return Container(
              width: Dimensions.webScreenWidth,
              margin: const EdgeInsets.only(top: 24, bottom: 16),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: JebnahTokens.card(context),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: JebnahTokens.border(context)),
              ),
              child: Row(
                children: [
                  _buildAvatar(
                    context,
                    hasImage: hasImage,
                    imageUrl:
                        '${splashProvider.baseUrls?.customerImageUrl}/${userInfo?.image}',
                    initial: initial,
                    size: 96,
                    onEditTap: () => RouteHelper.getProfileEditRoute(),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName.isNotEmpty
                              ? fullName
                              : getTranslated('personal_info', context),
                          style: poppinsBold.copyWith(
                            fontSize: 22,
                            color: JebnahTokens.textPrimary(context),
                          ),
                        ),
                        if (userInfo?.email != null &&
                            userInfo!.email!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            userInfo.email!,
                            style: poppinsRegular.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              color: JebnahTokens.textMuted(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => RouteHelper.getProfileEditRoute(),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: JebnahTokens.green,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(
                      Icons.edit_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: Text(
                      getTranslated('edit', context),
                      style: poppinsSemiBold.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                _buildAvatar(
                  context,
                  hasImage: hasImage,
                  imageUrl:
                      '${splashProvider.baseUrls?.customerImageUrl}/${userInfo?.image}',
                  initial: initial,
                  size: 92,
                  onEditTap: () => RouteHelper.getProfileEditRoute(),
                ),
                const SizedBox(height: 12),
                Text(
                  fullName.isNotEmpty ? fullName : '...',
                  style: poppinsBold.copyWith(
                    fontSize: 18,
                    color: JebnahTokens.textPrimary(context),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatar(
    BuildContext context, {
    required bool hasImage,
    required String imageUrl,
    required String initial,
    required double size,
    required VoidCallback onEditTap,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            color: JebnahTokens.surfaceMuted(context),
            shape: BoxShape.circle,
            border: Border.all(
              color: JebnahTokens.border(context),
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: hasImage
              ? CustomImageWidget(
                  placeholder: Images.placeHolder,
                  height: size,
                  width: size,
                  fit: BoxFit.cover,
                  image: imageUrl,
                )
              : Center(
                  child: Text(
                    initial,
                    style: poppinsBold.copyWith(
                      fontSize: size * 0.36,
                      color: JebnahTokens.textPrimary(context),
                    ),
                  ),
                ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: InkWell(
            onTap: onEditTap,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: JebnahTokens.green,
                shape: BoxShape.circle,
                border: Border.all(
                  color: JebnahTokens.card(context),
                  width: 2,
                ),
              ),
              child: const Center(
                child: JebnahIcon(
                  JebnahIcons.camera,
                  size: 15,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
