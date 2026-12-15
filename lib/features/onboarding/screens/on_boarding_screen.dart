import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../common/widgets/custom_pop_scope_widget.dart';
import '../../../features/onboarding/providers/onboarding_provider.dart';
import '../../../features/onboarding/widgets/on_boarding_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<OnBoardingProvider>(
          context,
          listen: false,
        ).getBoardingList(context);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _completeOnboarding() {
    Provider.of<SplashProvider>(context, listen: false).disableIntro();
    RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = JebnahTokens.isDark(context);
    final Color scaffoldBg = isDark ? JebnahTokens.bgDark : JebnahTokens.bgLight;
    final Color cardColor = isDark ? Colors.white : JebnahTokens.navyMid;
    final Color titleColor = isDark ? JebnahTokens.textLight : Colors.white;
    final Color descColor = isDark
        ? const Color(0xFF334155)
        : Colors.white.withValues(alpha: 0.88);
    final Color inactiveDotColor = isDark
        ? const Color(0xFFD1D5DB)
        : Colors.white.withValues(alpha: 0.85);
    final Color buttonFgColor = isDark ? JebnahTokens.navyMid : Colors.white;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: CustomPopScopeWidget(
        child: Scaffold(
          backgroundColor: scaffoldBg,
          body: SafeArea(
            child: Consumer<OnBoardingProvider>(
              builder: (context, onBoarding, child) {
                if (onBoarding.onBoardingList.isEmpty) {
                  return const SizedBox.shrink();
                }

                final int totalPages = onBoarding.onBoardingList.length;
                final int currentIndex = onBoarding.selectedIndex.clamp(
                  0,
                  totalPages - 1,
                );
                final bool isLastPage = currentIndex == totalPages - 1;
                final currentModel = onBoarding.onBoardingList[currentIndex];

                return Column(
                  children: [
                    // Top Skip Action
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Visibility(
                          visible: !isLastPage,
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          child: TextButton(
                            onPressed: _completeOnboarding,
                            style: TextButton.styleFrom(
                              foregroundColor: JebnahTokens.green,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              minimumSize: const Size(48, 36),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  getTranslated('skip', context),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        color: JebnahTokens.green,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: JebnahTokens.green,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Upper Illustration PageView
                    Expanded(
                      flex: 5,
                      child: PageView.builder(
                        itemCount: totalPages,
                        controller: _pageController,
                        physics: const BouncingScrollPhysics(),
                        onPageChanged: (index) =>
                            onBoarding.setSelectIndex(index),
                        itemBuilder: (context, index) {
                          return OnBoardingWidget(
                            onBoardingModel: onBoarding.onBoardingList[index],
                          );
                        },
                      ),
                    ),

                    // Bottom Slanted Card with Center Bottom Notch & CTA
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          const double slantDrop = 22.0;
                          const double notchDepth = 34.0;
                          const double buttonSize = 64.0;

                          return Stack(
                            alignment: Alignment.bottomCenter,
                            clipBehavior: Clip.none,
                            children: [
                              CustomPaint(
                                painter: _OnboardingCardPainter(
                                  color: cardColor,
                                  slantDrop: slantDrop,
                                  notchDepth: notchDepth,
                                  shadowColor: isDark
                                      ? Colors.black.withValues(alpha: 0.25)
                                      : JebnahTokens.navyDark.withValues(
                                          alpha: 0.14,
                                        ),
                                ),
                                child: Container(
                                  width: double.infinity,
                                  constraints: const BoxConstraints(
                                    minHeight: 270,
                                  ),
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    32 + slantDrop * 0.35,
                                    24,
                                    notchDepth + 32,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Pagination Dots
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: List.generate(totalPages, (
                                          index,
                                        ) {
                                          final bool isActive =
                                              index == currentIndex;
                                          return AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 220,
                                            ),
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                            ),
                                            width: 9,
                                            height: 9,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: isActive
                                                  ? JebnahTokens.green
                                                  : inactiveDotColor,
                                            ),
                                          );
                                        }),
                                      ),
                                      const SizedBox(height: 18),

                                      // Title & Description
                                      AnimatedSwitcher(
                                        duration: const Duration(
                                          milliseconds: 220,
                                        ),
                                        child: Column(
                                          key: ValueKey<int>(currentIndex),
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              currentModel.title ?? '',
                                              textAlign: TextAlign.center,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headlineSmall
                                                  ?.copyWith(
                                                    color: titleColor,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 22,
                                                    height: 1.3,
                                                  ),
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              currentModel.description ?? '',
                                              textAlign: TextAlign.center,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: descColor,
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 14.5,
                                                    height: 1.6,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Circular Green CTA Button inside bottom notch
                              Positioned(
                                bottom: 6,
                                child: Material(
                                  color: JebnahTokens.green,
                                  shape: const CircleBorder(),
                                  elevation: 4,
                                  shadowColor: JebnahTokens.green.withValues(
                                    alpha: 0.4,
                                  ),
                                  child: InkWell(
                                    onTap: () {
                                      if (isLastPage) {
                                        _completeOnboarding();
                                      } else {
                                        _pageController.nextPage(
                                          duration: const Duration(
                                            milliseconds: 400,
                                          ),
                                          curve: Curves.easeOutCubic,
                                        );
                                      }
                                    },
                                    customBorder: const CircleBorder(),
                                    child: SizedBox(
                                      width: buttonSize,
                                      height: buttonSize,
                                      child: Center(
                                        child: isLastPage
                                            ? Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    getTranslated(
                                                      'get_started',
                                                      context,
                                                    ),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .labelLarge
                                                        ?.copyWith(
                                                          color: buttonFgColor,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          fontSize: 14,
                                                        ),
                                                  ),
                                                  const SizedBox(width: 2),
                                                  Icon(
                                                    Icons.chevron_right_rounded,
                                                    color: buttonFgColor,
                                                    size: 18,
                                                  ),
                                                ],
                                              )
                                            : Icon(
                                                Icons.chevron_right_rounded,
                                                color: buttonFgColor,
                                                size: 30,
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingCardPainter extends CustomPainter {
  final Color color;
  final Color shadowColor;
  final double slantDrop;
  final double notchDepth;

  const _OnboardingCardPainter({
    required this.color,
    required this.shadowColor,
    required this.slantDrop,
    required this.notchDepth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double bodyBottom = h - notchDepth;
    const double r = 28.0;
    final double cx = w / 2;
    const double halfNeck = 64.0;
    const double bulgeRadius = 36.0;

    final Path path = Path()
      // Start just after top-left rounded corner
      ..moveTo(r, 0)
      // Slanted top edge to top-right
      ..lineTo(w - r, slantDrop)
      // Top-right rounded corner
      ..quadraticBezierTo(w, slantDrop, w, slantDrop + r)
      // Right edge down to bottom-right corner
      ..lineTo(w, bodyBottom - r)
      // Bottom-right rounded corner
      ..quadraticBezierTo(w, bodyBottom, w - r, bodyBottom)
      // Bottom-right horizontal segment to notch start
      ..lineTo(cx + halfNeck, bodyBottom)
      // Smooth S-curve down into center bottom bulge
      ..cubicTo(
        cx + halfNeck - 22,
        bodyBottom,
        cx + bulgeRadius + 6,
        h,
        cx,
        h,
      )
      // Smooth S-curve back up to bottom-left horizontal segment
      ..cubicTo(
        cx - bulgeRadius - 6,
        h,
        cx - halfNeck + 22,
        bodyBottom,
        cx - halfNeck,
        bodyBottom,
      )
      // Bottom-left horizontal segment
      ..lineTo(r, bodyBottom)
      // Bottom-left rounded corner
      ..quadraticBezierTo(0, bodyBottom, 0, bodyBottom - r)
      // Left edge up to top-left corner
      ..lineTo(0, r)
      // Top-left rounded corner
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();

    canvas.drawShadow(path, shadowColor, 12, false);
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _OnboardingCardPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.slantDrop != slantDrop ||
        oldDelegate.notchDepth != notchDepth;
  }
}
