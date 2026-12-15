import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../common/enums/footer_type_enum.dart';
import '../../../common/widgets/custom_asset_image_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../helper/responsive_helper.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';

class AuthHeroScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? topTrailingAction;
  final bool showBackButton;
  final double maxWidth;

  const AuthHeroScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.topTrailingAction,
    this.showBackButton = true,
    this.maxWidth = 480,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool isDark = JebnahTokens.isDark(context);

    if (isDesktop) {
      return Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: const PreferredSize(
          preferredSize: Size.fromHeight(120),
          child: WebAppBarWidget(),
        ),
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Center(
                child: Container(
                  width: maxWidth,
                  margin: const EdgeInsets.symmetric(vertical: 36),
                  decoration: BoxDecoration(
                    color: JebnahTokens.card(context),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: JebnahTokens.border(context)),
                    boxShadow: JebnahTokens.cardShadow(context),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 28,
                        ),
                        decoration: const BoxDecoration(
                          gradient: JebnahTokens.brandRadialGradient,
                        ),
                        child: Column(
                          children: [
                            const CustomAssetImageWidget(
                              Images.darkAppLogo,
                              height: 42,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: poppinsBold.copyWith(
                                fontSize: 21,
                                color: Colors.white,
                              ),
                            ),
                            if (subtitle != null && subtitle!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                subtitle!,
                                textAlign: TextAlign.center,
                                style: poppinsRegular.copyWith(
                                  fontSize: 13,
                                  color: Colors.white.withValues(alpha: 0.78),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(28),
                        child: child,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const FooterWebWidget(footerType: FooterType.sliver),
          ],
        ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        body: Stack(
          children: [
            // Navy Radial Hero Backdrop
            Container(
              height: 280,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: JebnahTokens.brandRadialGradient,
              ),
            ),

            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // Top Bar (Back + Optional Skip)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (showBackButton && Navigator.canPop(context))
                          InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: Colors.white,
                                size: 17,
                              ),
                            ),
                          )
                        else
                          const SizedBox(width: 38, height: 38),
                        ?topTrailingAction,
                      ],
                    ),
                  ),

                  // Hero Logo & Heading
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 22),
                    child: Column(
                      children: [
                        const CustomAssetImageWidget(
                          Images.darkAppLogo,
                          height: 44,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: poppinsBold.copyWith(
                            fontSize: 21,
                            color: Colors.white,
                          ),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text(
                            subtitle!,
                            textAlign: TextAlign.center,
                            style: poppinsRegular.copyWith(
                              fontSize: 12.5,
                              color: Colors.white.withValues(alpha: 0.78),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Rounded Content Card
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark
                            ? JebnahTokens.bgDark
                            : JebnahTokens.bgLight,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(30),
                        ),
                      ),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(22, 26, 22, 32),
                        child: child,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthErrorBanner extends StatelessWidget {
  final String? message;
  const AuthErrorBanner({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    if (message == null || message!.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: JebnahTokens.rose.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: JebnahTokens.rose.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: JebnahTokens.rose,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message!,
              style: poppinsMedium.copyWith(
                fontSize: 12.5,
                color: JebnahTokens.rose,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
