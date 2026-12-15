import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/enums/footer_type_enum.dart';
import '../../../common/widgets/custom_app_bar_widget.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/not_login_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/profile/widgets/profile_details_widget.dart';
import '../../../features/profile/widgets/profile_header_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();

    final bool isLoggedIn = Provider.of<AuthProvider>(
      context,
      listen: false,
    ).isLoggedIn();

    if (isLoggedIn) {
      Provider.of<ProfileProvider>(
        context,
        listen: false,
      ).getUserInfo(true, isUpdate: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: (isDesktop
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(120),
                    child: WebAppBarWidget(),
                  )
                : CustomAppBarWidget(
                    title: getTranslated('personal_info', context),
                    isCenter: false,
                    onBackPressed: () {
                      Provider.of<SplashProvider>(
                        context,
                        listen: false,
                      ).setPageIndex(0);
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        RouteHelper.getMainRoute(
                          action: RouteAction.pushNamedAndRemoveUntil,
                        );
                      }
                    },
                  ))
            as PreferredSizeWidget?,
        body: SafeArea(
          child: Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              final bool isLoggedIn = authProvider.isLoggedIn();
              if (!isLoggedIn) {
                return const NotLoggedInWidget();
              }
              return Consumer<ProfileProvider>(
                builder: (context, profileProvider, child) {
                  return const CustomScrollView(
                    physics: BouncingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(child: ProfileHeaderWidget()),
                      SliverToBoxAdapter(child: ProfileDetailsWidget()),
                      FooterWebWidget(footerType: FooterType.sliver),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
