import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/enums/footer_type_enum.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/jebnah_search_top_bar.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/not_login_widget.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/order/domain/models/order_model.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/order/widgets/order_item_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/order_constants.dart';
import '../../../utill/styles.dart';

enum _OrderFilter { all, inProgress, delivered, canceled }

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  _OrderFilter _selectedFilter = _OrderFilter.all;

  @override
  void initState() {
    super.initState();

    final bool isLoggedIn = Provider.of<AuthProvider>(
      context,
      listen: false,
    ).isLoggedIn();
    Provider.of<OrderProvider>(
      context,
      listen: false,
    ).changeActiveOrderStatus(true, isUpdate: false);

    if (isLoggedIn) {
      Provider.of<OrderProvider>(context, listen: false).getOrderList(context);
    }
  }

  List<OrderModel> _combineOrders(OrderProvider orderProvider) {
    final List<OrderModel> all = [];
    final seenIds = <int?>{};
    for (final order in (orderProvider.runningOrderList ?? []).reversed) {
      if (seenIds.add(order.id)) all.add(order);
    }
    for (final order in (orderProvider.historyOrderList ?? []).reversed) {
      if (seenIds.add(order.id)) all.add(order);
    }
    return all;
  }

  bool _isInProgress(OrderModel order) {
    final s = order.orderStatus ?? '';
    return s != OrderConstants.delivered &&
        s != OrderConstants.canceled &&
        s != OrderConstants.failed &&
        s != OrderConstants.returned;
  }

  bool _isDelivered(OrderModel order) =>
      order.orderStatus == OrderConstants.delivered;

  bool _isCanceled(OrderModel order) {
    final s = order.orderStatus ?? '';
    return s == OrderConstants.canceled ||
        s == OrderConstants.failed ||
        s == OrderConstants.returned;
  }

  List<OrderModel> _applyFilter(List<OrderModel> allOrders) {
    switch (_selectedFilter) {
      case _OrderFilter.all:
        return allOrders;
      case _OrderFilter.inProgress:
        return allOrders.where(_isInProgress).toList();
      case _OrderFilter.delivered:
        return allOrders.where(_isDelivered).toList();
      case _OrderFilter.canceled:
        return allOrders.where(_isCanceled).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn = Provider.of<AuthProvider>(
      context,
      listen: false,
    ).isLoggedIn();
    final bool isDesktop = ResponsiveHelper.isDesktop(context) || kIsWeb;

    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: isDesktop
            ? const PreferredSize(
                preferredSize: Size.fromHeight(130),
                child: WebAppBarWidget(),
              )
            : null,
        body: !isLoggedIn
            ? Column(
                children: [
                  if (!isDesktop)
                    const JebnahSearchTopBar(showDivider: false),
                  const Expanded(child: NotLoggedInWidget()),
                ],
              )
            : Consumer<OrderProvider>(
                builder: (context, orderProvider, child) {
                  final bool isLoaded =
                      orderProvider.runningOrderList != null;
                  final List<OrderModel> allOrders = isLoaded
                      ? _combineOrders(orderProvider)
                      : [];
                  final int inProgressCount = allOrders
                      .where(_isInProgress)
                      .length;
                  final int deliveredCount = allOrders
                      .where(_isDelivered)
                      .length;
                  final int canceledCount = allOrders
                      .where(_isCanceled)
                      .length;
                  final List<OrderModel> filteredOrders = _applyFilter(
                    allOrders,
                  );

                  return Column(
                    children: [
                      if (!isDesktop)
                        const JebnahSearchTopBar(showDivider: false)
                      else
                        Padding(
                          padding: const EdgeInsets.only(top: 24, bottom: 12),
                          child: Text(
                            getTranslated('my_order', context),
                            style: poppinsBold.copyWith(
                              fontSize: 22,
                              color: JebnahTokens.textPrimary(context),
                            ),
                          ),
                        ),

                        // Filter Chips Row
                        if (isLoaded)
                          SizedBox(
                            height: 44,
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 1170,
                                ),
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  children: [
                                    _OrderFilterChip(
                                      label:
                                          '${getTranslated('all', context)} (${allOrders.length})',
                                      isSelected:
                                          _selectedFilter == _OrderFilter.all,
                                      onTap: () => setState(
                                        () =>
                                            _selectedFilter = _OrderFilter.all,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _OrderFilterChip(
                                      label:
                                          '${getTranslated('in_progress', context)} ($inProgressCount)',
                                      isSelected:
                                          _selectedFilter ==
                                          _OrderFilter.inProgress,
                                      onTap: () => setState(
                                        () => _selectedFilter =
                                            _OrderFilter.inProgress,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _OrderFilterChip(
                                      label:
                                          '${getTranslated('delivered', context)} ($deliveredCount)',
                                      isSelected:
                                          _selectedFilter ==
                                          _OrderFilter.delivered,
                                      onTap: () => setState(
                                        () => _selectedFilter =
                                            _OrderFilter.delivered,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _OrderFilterChip(
                                      label:
                                          '${getTranslated('canceled', context)} ($canceledCount)',
                                      isSelected:
                                          _selectedFilter ==
                                          _OrderFilter.canceled,
                                      onTap: () => setState(
                                        () => _selectedFilter =
                                            _OrderFilter.canceled,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 8),

                        Expanded(
                          child: !isLoaded
                              ? const Center(
                                  child: CustomLoaderWidget(
                                    color: JebnahTokens.green,
                                  ),
                                )
                              : filteredOrders.isEmpty
                              ? _buildEmptyState(context)
                              : RefreshIndicator(
                                  color: JebnahTokens.green,
                                  onRefresh: () async {
                                    await orderProvider.getOrderList(context);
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
                                              maxWidth: 1170,
                                            ),
                                            child: ListView.separated(
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              shrinkWrap: true,
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                    16,
                                                    8,
                                                    16,
                                                    100,
                                                  ),
                                              itemCount: filteredOrders.length,
                                              separatorBuilder: (_, _) =>
                                                  const SizedBox(height: 12),
                                              itemBuilder: (context, index) {
                                                return OrderItemWidget(
                                                  orderList: filteredOrders,
                                                  index: index,
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (isDesktop)
                                        const FooterWebWidget(
                                          footerType: FooterType.sliver,
                                        ),
                                    ],
                                  ),
                                ),
                        ),
                      ],
                    );
                  },
              ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 106,
              height: 106,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: JebnahTokens.surfaceMuted(context),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: JebnahIcon(
                        JebnahIcons.boxLine,
                        size: 38,
                        color: JebnahTokens.textPrimary(context),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 8,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: JebnahTokens.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    left: 8,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: JebnahTokens.isDark(context)
                            ? Colors.white70
                            : JebnahTokens.navyDark,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              getTranslated('no_orders_in_section', context),
              textAlign: TextAlign.center,
              style: poppinsBold.copyWith(
                fontSize: 18,
                color: JebnahTokens.textPrimary(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              getTranslated('no_orders_empty_sub', context),
              textAlign: TextAlign.center,
              style: poppinsRegular.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: JebnahTokens.textMuted(context),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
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
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: JebnahTokens.isDark(context)
                    ? JebnahTokens.green
                    : JebnahTokens.navyDark,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: Text(
                getTranslated('browse_products', context),
                style: poppinsSemiBold.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _OrderFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color selectedBg = JebnahTokens.isDark(context)
        ? JebnahTokens.green
        : JebnahTokens.navyDark;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : JebnahTokens.card(context),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? selectedBg : JebnahTokens.border(context),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: poppinsSemiBold.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: isSelected
                  ? Colors.white
                  : JebnahTokens.textPrimary(context),
            ),
          ),
        ),
      ),
    );
  }
}
