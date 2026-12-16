import 'package:shared_preferences/shared_preferences.dart';

import '../../../../common/models/api_response_model.dart';
import '../../../../data/datasource/remote/dio/dio_client.dart';
import '../../../../data/datasource/remote/exception/api_error_handler.dart';
import '../../../../utill/app_constants.dart';

class NotificationRepo {
  final DioClient? dioClient;
  final SharedPreferences? sharedPreferences;

  NotificationRepo({required this.dioClient, this.sharedPreferences});

  Future<ApiResponseModel> getNotificationList() async {
    try {
      final response = await dioClient!.get(AppConstants.notificationUri);
      return ApiResponseModel.withSuccess(response);
    } catch (e) {
      return ApiResponseModel.withError(ApiErrorHandler.getMessage(e));
    }
  }

  Set<int> getReadNotificationIds() {
    final List<String> raw =
        sharedPreferences?.getStringList(AppConstants.readNotificationIds) ??
        const [];
    return raw.map(int.tryParse).whereType<int>().toSet();
  }

  Future<void> saveReadNotificationIds(Set<int> ids) async {
    await sharedPreferences?.setStringList(
      AppConstants.readNotificationIds,
      ids.map((e) => e.toString()).toList(),
    );
  }

  Set<int> getDeletedNotificationIds() {
    final List<String> raw =
        sharedPreferences?.getStringList(AppConstants.deletedNotificationIds) ??
        const [];
    return raw.map(int.tryParse).whereType<int>().toSet();
  }

  Future<void> saveDeletedNotificationIds(Set<int> ids) async {
    await sharedPreferences?.setStringList(
      AppConstants.deletedNotificationIds,
      ids.map((e) => e.toString()).toList(),
    );
  }
}
