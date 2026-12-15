import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/enums/footer_type_enum.dart';
import '../../../common/widgets/custom_app_bar_widget.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/no_data_widget.dart';
import '../../../common/widgets/not_login_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../features/address/domain/models/address_model.dart';
import '../../../features/address/providers/location_provider.dart';
import '../../../features/address/widgets/adress_widget.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/menu/screens/main_screen.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class AddressListScreen extends StatefulWidget {
  final AddressModel? addressModel;
  const AddressListScreen({super.key, this.addressModel});

  @override
  State<AddressListScreen> createState() => _AddressListScreenState();
}

class _AddressListScreenState extends State<AddressListScreen> {
  late bool _isLoggedIn;

  @override
  void initState() {
    super.initState();

    _isLoggedIn = Provider.of<AuthProvider>(
      context,
      listen: false,
    ).isLoggedIn();
    if (_isLoggedIn) {
      Provider.of<LocationProvider>(context, listen: false).initAddressList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);
    final bool isInsideMainScreen =
        context.findAncestorWidgetOfExactType<MainScreen>() != null;

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: (isDesktop || kIsWeb)
            ? const PreferredSize(
                preferredSize: Size.fromHeight(130),
                child: WebAppBarWidget(),
              )
            : (isInsideMainScreen
                ? null
                : CustomAppBarWidget(
                    title: getTranslated('address', context),
                    isCenter: false,
                  )),
        body: _isLoggedIn
            ? Consumer<LocationProvider>(
                builder: (context, locationProvider, child) {
                  return RefreshIndicator(
                    color: JebnahTokens.green,
                    onRefresh: () async {
                      await locationProvider.initAddressList();
                    },
                    child: CustomScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: Dimensions.webScreenWidth,
                              ),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  16,
                                  isDesktop ? 24 : 14,
                                  16,
                                  isDesktop
                                      ? 32
                                      : (isInsideMainScreen
                                            ? (MediaQuery.paddingOf(
                                                        context,
                                                      ).bottom +
                                                      24)
                                                  .clamp(100.0, 200.0)
                                            : 28),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Top Title & Add Button Row
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          getTranslated(
                                            'saved_address',
                                            context,
                                          ),
                                          style: poppinsBold.copyWith(
                                            fontSize: Dimensions.fontSizeLarge,
                                            color: JebnahTokens.textPrimary(
                                              context,
                                            ),
                                          ),
                                        ),
                                        ElevatedButton.icon(
                                          onPressed: () {
                                            locationProvider
                                                .updateAddressStatusMessage(
                                                  message: '',
                                                );
                                            RouteHelper.getAddAddressRoute(
                                              'address',
                                              'add',
                                              AddressModel(),
                                            );
                                          },
                                          style: ElevatedButton.styleFrom(
                                            elevation: 0,
                                            backgroundColor: JebnahTokens.green,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 9,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(24),
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.add_rounded,
                                            size: 18,
                                          ),
                                          label: Text(
                                            getTranslated('add_new', context),
                                            style: poppinsSemiBold.copyWith(
                                              fontSize:
                                                  Dimensions.fontSizeSmall,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),

                                    if (locationProvider.addressList == null)
                                      const Padding(
                                        padding: EdgeInsets.all(40),
                                        child: Center(
                                          child: CustomLoaderWidget(
                                            color: JebnahTokens.green,
                                          ),
                                        ),
                                      )
                                    else if (locationProvider
                                        .addressList!
                                        .isEmpty)
                                      NoDataWidget(
                                        icon: JebnahIcons.locationLine,
                                        title: getTranslated(
                                          'no_address_found',
                                          context,
                                        ),
                                        isFooter: false,
                                      )
                                    else if (isDesktop)
                                      GridView.builder(
                                        gridDelegate:
                                            const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisSpacing: 14,
                                              mainAxisSpacing: 14,
                                              mainAxisExtent: 108,
                                              crossAxisCount: 2,
                                            ),
                                        itemCount: locationProvider
                                            .addressList!
                                            .length,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        shrinkWrap: true,
                                        itemBuilder: (context, index) {
                                          return AddressWidget(
                                            addressModel: locationProvider
                                                .addressList![index],
                                            index: index,
                                          );
                                        },
                                      )
                                    else
                                      ListView.separated(
                                        itemCount: locationProvider
                                            .addressList!
                                            .length,
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        separatorBuilder: (_, _) =>
                                            const SizedBox(height: 10),
                                        itemBuilder: (context, index) =>
                                            AddressWidget(
                                              addressModel: locationProvider
                                                  .addressList![index],
                                              index: index,
                                            ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (isDesktop)
                          const FooterWebWidget(footerType: FooterType.sliver),
                      ],
                    ),
                  );
                },
              )
            : const NotLoggedInWidget(),
      ),
    );
  }
}
