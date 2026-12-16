import 'package:flutter/material.dart';
import '../../../common/models/api_response_model.dart';
import '../../../features/notification/domain/models/notification_model.dart';
import '../../../features/notification/domain/reposotories/notification_repo.dart';
import '../../../helper/api_checker_helper.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationRepo? notificationRepo;
  NotificationProvider({required this.notificationRepo}) {
    _loadLocalStates();
  }

  List<NotificationModel>? _notificationList;
  List<NotificationModel>? get notificationList => _notificationList != null
      ? _notificationList!.reversed.toList()
      : _notificationList;

  final Set<int> _readIds = {};
  final Set<int> _deletedIds = {};

  void _loadLocalStates() {
    if (notificationRepo == null) return;
    _readIds
      ..clear()
      ..addAll(notificationRepo!.getReadNotificationIds());
    _deletedIds
      ..clear()
      ..addAll(notificationRepo!.getDeletedNotificationIds());
  }

  bool isRead(int? id) => id != null && _readIds.contains(id);

  bool isDeleted(int? id) => id != null && _deletedIds.contains(id);

  List<NotificationModel> get availableNotifications =>
      (notificationList ?? []).where((n) => !isDeleted(n.id)).toList();

  int get unreadCount =>
      availableNotifications.where((n) => !isRead(n.id)).length;

  bool get hasUnreadNotifications => unreadCount > 0;

  void markAsRead(int? id) {
    if (id == null || _readIds.contains(id)) return;
    _readIds.add(id);
    notificationRepo?.saveReadNotificationIds(_readIds);
    notifyListeners();
  }

  void markAllAsRead() {
    bool changed = false;
    for (final n in availableNotifications) {
      if (n.id != null && _readIds.add(n.id!)) {
        changed = true;
      }
    }
    if (changed) {
      notificationRepo?.saveReadNotificationIds(_readIds);
      notifyListeners();
    }
  }

  void deleteAll() {
    bool changed = false;
    for (final n in availableNotifications) {
      if (n.id != null && _deletedIds.add(n.id!)) {
        changed = true;
      }
    }
    if (changed) {
      notificationRepo?.saveDeletedNotificationIds(_deletedIds);
      notifyListeners();
    }
  }

  void deleteRead() {
    final Set<int> toDelete = availableNotifications
        .where((n) => n.id != null && _readIds.contains(n.id!))
        .map((n) => n.id!)
        .toSet();
    if (toDelete.isEmpty) return;
    _deletedIds.addAll(toDelete);
    notificationRepo?.saveDeletedNotificationIds(_deletedIds);
    notifyListeners();
  }

  Future<void> getNotificationList({bool isUpdate = true}) async {
    if (_notificationList == null && isUpdate) {
      notifyListeners();
    }

    ApiResponseModel apiResponse = await notificationRepo!
        .getNotificationList();
    if (apiResponse.response?.statusCode == 200) {
      final List<NotificationModel> loaded = [];
      apiResponse.response!.data.forEach(
        (notificationModel) =>
            loaded.add(NotificationModel.fromJson(notificationModel)),
      );
      _notificationList = loaded;
    } else {
      ApiCheckerHelper.checkApi(apiResponse);
    }
    notifyListeners();
  }
}
