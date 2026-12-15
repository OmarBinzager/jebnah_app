import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/enums/footer_type_enum.dart';
import '../../../common/widgets/custom_app_bar_widget.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../common/widgets/footer_web_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../common/widgets/web_app_bar_widget.dart';
import '../../../features/notification/domain/models/notification_model.dart';
import '../../../features/notification/providers/notification_provider.dart';
import '../../../features/notification/widgets/notification_item_widget.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/date_converter_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

enum _NotificationFilter { all, read, unread }

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  _NotificationFilter _filter = _NotificationFilter.all;
  final Set<int?> _readIds = {};
  final Set<int?> _deletedIds = {};

  @override
  void initState() {
    super.initState();
    Provider.of<NotificationProvider>(
      context,
      listen: false,
    ).getNotificationList(isUpdate: false);
  }

  String _formatGroupHeader(BuildContext context, DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime(date.year, date.month, date.day);

    if (target == today) {
      return getTranslated('today', context);
    }
    if (target == yesterday) {
      return getTranslated('yesterday', context);
    }
    return DateConverterHelper.isoStringToLocalDateOnly(date.toIso8601String());
  }

  @override
  Widget build(BuildContext context) {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );
    final bool isDesktop = ResponsiveHelper.isDesktop(context);

    return PopScope(
      canPop: ResponsiveHelper.isWeb() ? true : false,
      onPopInvokedWithResult: (bool didPop, _) {
        if (didPop) return;

        if (Navigator.canPop(context) && !isDesktop) {
          Navigator.pop(context);
          return;
        } else if (!didPop && !Navigator.canPop(context)) {
          RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
          splashProvider.setPageIndex(0);
          return;
        }
      },
      child: Scaffold(
        backgroundColor: JebnahTokens.background(context),
        appBar: (isDesktop
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(120),
                    child: WebAppBarWidget(),
                  )
                : CustomAppBarWidget(
                    title: getTranslated('notification', context),
                    isCenter: false,
                    titleBadge: Consumer<NotificationProvider>(
                      builder: (context, np, _) {
                        final int unread = (np.notificationList ?? [])
                            .where(
                              (n) =>
                                  !_deletedIds.contains(n.id) &&
                                  !_readIds.contains(n.id),
                            )
                            .length;
                        return Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: JebnahTokens.green,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '$unread',
                              style: poppinsBold.copyWith(
                                fontSize: 11,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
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
                  ))
            as PreferredSizeWidget?,
        body: SafeArea(
          bottom: false,
          child: Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) {
              final List<NotificationModel>? rawList =
                  notificationProvider.notificationList;
              final List<NotificationModel> available = (rawList ?? [])
                  .where((n) => !_deletedIds.contains(n.id))
                  .toList();

              final List<NotificationModel> filtered = available.where((n) {
                final isRead = _readIds.contains(n.id);
                switch (_filter) {
                  case _NotificationFilter.all:
                    return true;
                  case _NotificationFilter.read:
                    return isRead;
                  case _NotificationFilter.unread:
                    return !isRead;
                }
              }).toList();

              final List<DateTime> dateTimeList = [];

              return Column(
                children: [
                  // Filter Chips + Settings 3-dots
                  if (rawList != null && available.isNotEmpty)
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1170),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      _NotifFilterChip(
                                        label:
                                            '${getTranslated('all', context)} (${available.length})',
                                        isSelected:
                                            _filter == _NotificationFilter.all,
                                        onTap: () => setState(
                                          () =>
                                              _filter = _NotificationFilter.all,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _NotifFilterChip(
                                        label: getTranslated('read', context),
                                        isSelected:
                                            _filter == _NotificationFilter.read,
                                        onTap: () => setState(
                                          () => _filter =
                                              _NotificationFilter.read,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _NotifFilterChip(
                                        label: getTranslated('unread', context),
                                        isSelected:
                                            _filter ==
                                            _NotificationFilter.unread,
                                        onTap: () => setState(
                                          () => _filter =
                                              _NotificationFilter.unread,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    _showSettingsSheet(context, available),
                                icon: Icon(
                                  Icons.more_vert_rounded,
                                  color: JebnahTokens.textPrimary(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Body
                  Expanded(
                    child: rawList == null
                        ? const Center(
                            child: CustomLoaderWidget(
                              color: JebnahTokens.green,
                            ),
                          )
                        : filtered.isEmpty
                        ? _buildEmptyState(context, splashProvider)
                        : RefreshIndicator(
                            color: JebnahTokens.green,
                            onRefresh: () async {
                              await notificationProvider.getNotificationList();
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
                                      child: ListView.builder(
                                        itemCount: filtered.length,
                                        padding: const EdgeInsets.fromLTRB(
                                          16,
                                          4,
                                          16,
                                          32,
                                        ),
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        shrinkWrap: true,
                                        itemBuilder: (context, index) {
                                          final notif = filtered[index];
                                          final DateTime originalDateTime =
                                              DateConverterHelper.isoStringToLocalDate(
                                                notif.createdAt ??
                                                    DateTime.now()
                                                        .toIso8601String(),
                                              );
                                          final DateTime convertedDate =
                                              DateTime(
                                                originalDateTime.year,
                                                originalDateTime.month,
                                                originalDateTime.day,
                                              );
                                          bool addTitle = false;
                                          if (!dateTimeList.contains(
                                            convertedDate,
                                          )) {
                                            addTitle = true;
                                            dateTimeList.add(convertedDate);
                                          }

                                          return NotificationItemWidget(
                                            notification: notif,
                                            isTitle: addTitle,
                                            dateHeaderText: _formatGroupHeader(
                                              context,
                                              originalDateTime,
                                            ),
                                            isRead: _readIds.contains(notif.id),
                                            onMarkRead: () {
                                              if (!_readIds.contains(
                                                notif.id,
                                              )) {
                                                setState(() {
                                                  _readIds.add(notif.id);
                                                });
                                              }
                                            },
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
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, SplashProvider splashProvider) {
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
                        JebnahIcons.bellLine,
                        size: 38,
                        color: JebnahTokens.textPrimary(context),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: JebnahTokens.green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              getTranslated('no_notifications_yet', context),
              textAlign: TextAlign.center,
              style: poppinsBold.copyWith(
                fontSize: 18,
                color: JebnahTokens.textPrimary(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              getTranslated('no_notifications_sub', context),
              textAlign: TextAlign.center,
              style: poppinsRegular.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: JebnahTokens.textMuted(context),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () {
                splashProvider.setPageIndex(0);
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  RouteHelper.getMainRoute(
                    action: RouteAction.pushNamedAndRemoveUntil,
                  );
                }
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                side: BorderSide(
                  color: JebnahTokens.isDark(context)
                      ? JebnahTokens.green
                      : JebnahTokens.navyDark,
                  width: 1.5,
                ),
              ),
              child: Text(
                getTranslated('back_to_shopping', context),
                style: poppinsSemiBold.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsSheet(
    BuildContext context,
    List<NotificationModel> available,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: JebnahTokens.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: JebnahTokens.border(context),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    getTranslated('settings', context),
                    style: poppinsBold.copyWith(
                      fontSize: 18,
                      color: JebnahTokens.textPrimary(context),
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Navigator.pop(ctx),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: JebnahTokens.surfaceMuted(context),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: JebnahTokens.textPrimary(context),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingsSheetOption(
                icon: JebnahIcons.trashLine,
                title: getTranslated('delete_all', context),
                subtitle: getTranslated('delete_all_sub', context),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    _deletedIds.addAll(available.map((e) => e.id));
                  });
                },
              ),
              Divider(height: 1, color: JebnahTokens.border(context)),
              _SettingsSheetOption(
                icon: JebnahIcons.trashLine,
                title: getTranslated('delete_read', context),
                subtitle: getTranslated('delete_read_sub', context),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    _deletedIds.addAll(_readIds);
                  });
                },
              ),
              Divider(height: 1, color: JebnahTokens.border(context)),
              _SettingsSheetOption(
                icon: JebnahIcons.newBadgeLine,
                title: getTranslated('mark_all_as_read', context),
                subtitle: getTranslated('mark_all_as_read_sub', context),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    _readIds.addAll(available.map((e) => e.id));
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotifFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NotifFilterChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : JebnahTokens.card(context),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? selectedBg : JebnahTokens.border(context),
          ),
        ),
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
    );
  }
}

class _SettingsSheetOption extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsSheetOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: JebnahTokens.surfaceMuted(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: JebnahIcon(
                  icon,
                  size: 20,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: poppinsBold.copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                      color: JebnahTokens.textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: poppinsRegular.copyWith(
                      fontSize: Dimensions.fontSizeExtraSmall,
                      color: JebnahTokens.textMuted(context),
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
