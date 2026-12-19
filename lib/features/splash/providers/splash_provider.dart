import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import '../../../common/enums/data_source_enum.dart';
import '../../../common/enums/html_type_enum.dart';
import '../../../common/models/api_response_model.dart';
import '../../../common/models/config_model.dart';
import '../../../common/providers/currency_provider.dart';
import '../../../common/models/delivery_info_model.dart';
import '../../../data/datasource/local/cache_response.dart';
import '../../../features/address/screens/address_list_screen.dart';
import '../../../features/cart/screens/cart_screen.dart';
import '../../../features/category/screens/all_categories_screen.dart';
import '../../../features/chat/screens/chat_screen.dart';
import '../../../features/coupon/screens/coupon_screen.dart';
import '../../../features/home/screens/home_screens.dart';
import '../../../features/html/screens/html_viewer_screen.dart';
import '../../../features/menu/domain/models/main_screen_model.dart';
import '../../../features/menu/screens/setting_screen.dart';
import '../../../features/order/domain/models/offline_payment_model.dart';
import '../../../features/order/screens/order_list_screen.dart';
import '../../../features/order/screens/order_search_screen.dart';
import '../../../features/refer_and_earn/screens/refer_and_earn_screen.dart';
import '../../../features/splash/domain/reposotories/splash_repo.dart';
import '../../../features/wallet_and_loyalty/screens/loyalty_screen.dart';
import '../../../features/wallet_and_loyalty/screens/wallet_screen.dart';
import '../../../features/wishlist/screens/wishlist_screen.dart';
import '../../../helper/api_checker_helper.dart';
import '../../../helper/data_sync_helper.dart';
import '../../../helper/maintenance_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../utill/app_constants.dart';
import '../../../utill/images.dart';
import 'package:provider/provider.dart';

import '../../wallet_and_loyalty/screens/game_screen.dart';

class SplashProvider extends ChangeNotifier {
  final SplashRepo? splashRepo;
  SplashProvider({required this.splashRepo});

  ConfigModel? _configModel;
  List<DeliveryInfoModel>? _deliveryInfoModelList;
  BaseUrls? _baseUrls;
  int _pageIndex = 0;
  bool _fromSetting = false;
  Future<ConfigModel?>? _inFlightClientConfig;
  bool _firstTimeConnectionCheck = true;
  bool _cookiesShow = true;
  List<OfflinePaymentModel?>? _offlinePaymentModelList;
  List<MainScreenModel> _screenList = [];

  List<MainScreenModel> get screenList => _screenList;
  ConfigModel? get configModel => _configModel;
  List<DeliveryInfoModel>? get deliveryInfoModelList => _deliveryInfoModelList;
  BaseUrls? get baseUrls => _baseUrls;
  int get pageIndex => _pageIndex;
  bool get fromSetting => _fromSetting;
  bool get firstTimeConnectionCheck => _firstTimeConnectionCheck;
  bool get cookiesShow => _cookiesShow;
  List<OfflinePaymentModel?>? get offlinePaymentModelList =>
      _offlinePaymentModelList;

  void _startTimer(DateTime startTime) {
    Timer.periodic(const Duration(seconds: 30), (Timer timer) {
      DateTime now = DateTime.now();

      if (now.isAfter(startTime) || now.isAtSameMomentAs(startTime)) {
        timer.cancel();
        RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
      }
    });
  }

  Future<ConfigModel?> initConfig(
    BuildContext context, {
    bool fromNotification = false,
    DataSourceEnum source = DataSourceEnum.local,
    bool allowRemoteFallback = true,
  }) async {
    if (source == DataSourceEnum.local) {
      ApiResponseModel<CacheResponseData> responseModel = await splashRepo!
          .getConfig(source: DataSourceEnum.local);

      if (responseModel.isSuccess) {
        try {
          final decoded = jsonDecode(responseModel.response!.response);
          if (decoded is Map<String, dynamic>) {
            _configModel = ConfigModel.fromJson(decoded);
            _baseUrls = _configModel?.baseUrls;
            if (context.mounted) {
              await _onConfigAction(context, fromNotification);
            }

            if (context.mounted) {
              unawaited(
                initConfig(
                  context,
                  fromNotification: fromNotification,
                  source: DataSourceEnum.client,
                ),
              );
            }
            return _configModel;
          } else {
            if (kDebugMode) {
              print(
                'SplashProvider: Local cache contained unexpected data type '
                '(${decoded.runtimeType}). Falling back to API fetch.',
              );
            }
          }
        } catch (e) {
          if (kDebugMode) {
            print('SplashProvider: Failed to parse local cache config: $e');
          }
        }
        if (allowRemoteFallback && context.mounted) {
          return await initConfig(
            context,
            fromNotification: fromNotification,
            source: DataSourceEnum.client,
          );
        }
      } else {
        if (allowRemoteFallback && context.mounted) {
          return await initConfig(
            context,
            fromNotification: fromNotification,
            source: DataSourceEnum.client,
          );
        }
      }
      return _configModel;
    }

    // Coalesce concurrent client config fetches during cold startup so we don't
    // race Drift cache inserts or duplicate guest/token initialization.
    _inFlightClientConfig ??= _fetchClientConfig(
      context,
      fromNotification: fromNotification,
    ).whenComplete(() {
      _inFlightClientConfig = null;
    });
    return _inFlightClientConfig!;
  }

  Future<ConfigModel?> _fetchClientConfig(
    BuildContext context, {
    required bool fromNotification,
  }) async {
    ApiResponseModel<Response> apiResponseModel = await splashRepo!.getConfig(
      source: DataSourceEnum.client,
    );

    if (apiResponseModel.isSuccess) {
      // Guard against the server returning an HTML page instead of JSON.
      // If the response data is not a Map, we cannot parse it as a config.
      final responseData = apiResponseModel.response?.data;
      if (responseData is Map<String, dynamic>) {
        _configModel = ConfigModel.fromJson(responseData);
        _baseUrls = _configModel?.baseUrls;

        if (context.mounted) {
          await _onConfigAction(context, fromNotification);
        }
      } else {
        if (kDebugMode) {
          print(
            'SplashProvider.initConfig: Unexpected response type '
            '(${responseData.runtimeType}) from config API. '
            'Expected Map<String, dynamic>. The server may have returned an HTML page.',
          );
        }
      }
    }

    return _configModel;
  }

  Future<void> _onConfigAction(
    BuildContext context,
    bool fromNotification,
  ) async {
    if (_configModel != null) {
      if (context.mounted) {
        Provider.of<CurrencyProvider>(context, listen: false).initCurrency(_configModel);
      }
      if (!MaintenanceHelper.isMaintenanceModeEnable(configModel)) {
        if (MaintenanceHelper.checkWebMaintenanceMode(configModel) ||
            MaintenanceHelper.checkCustomerMaintenanceMode(configModel)) {
          if (MaintenanceHelper.isCustomizeMaintenance(configModel)) {
            DateTime now = DateTime.now();
            DateTime specifiedDateTime = DateTime.parse(
              _configModel!
                  .maintenanceMode!
                  .maintenanceTypeAndDuration!
                  .startDate!,
            );

            Duration difference = specifiedDateTime.difference(now);

            if (difference.inMinutes > 0 &&
                (difference.inMinutes < 60 || difference.inMinutes == 60)) {
              _startTimer(specifiedDateTime);
            }
          }
        }
      }

      if (fromNotification) {
        if (MaintenanceHelper.isMaintenanceModeEnable(configModel) &&
            (MaintenanceHelper.checkCustomerMaintenanceMode(configModel) ||
                MaintenanceHelper.checkWebMaintenanceMode(configModel))) {
          RouteHelper.getMaintenanceRoute(
            action: RouteAction.pushNamedAndRemoveUntil,
          );
        } else if (!MaintenanceHelper.isMaintenanceModeEnable(configModel) &&
            ModalRoute.of(context)?.settings.name == RouteHelper.maintenance) {
          RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
        }
      }

      final AuthProvider authProvider = Provider.of<AuthProvider>(
        context,
        listen: false,
      );

      if (authProvider.getGuestId() == null && !authProvider.isLoggedIn()) {
        unawaited(authProvider.addOrUpdateGuest().catchError((_) {}));
      }

      if (!kIsWeb && !authProvider.isLoggedIn()) {
        // Do not block startup config completion on iOS APNs token polling.
        unawaited(authProvider.updateFirebaseToken().catchError((_) {}));
      }
      initializeScreenList();

      _safeNotifyListeners();
    }
  }

  void setFirstTimeConnectionCheck(bool isChecked) {
    _firstTimeConnectionCheck = isChecked;
  }

  void _safeNotifyListeners() {
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    } else {
      notifyListeners();
    }
  }

  final List<int> _pageHistory = [0];
  List<int> get pageHistory => _pageHistory;

  void setPageIndex(int index) {
    if (index == 0) {
      _pageHistory.clear();
      _pageHistory.add(0);
      _pageIndex = 0;
      _safeNotifyListeners();
      return;
    }

    _pageIndex = index;
    if (_pageHistory.isEmpty || _pageHistory.last != index) {
      _pageHistory.add(index);
    }
    _safeNotifyListeners();
  }

  bool popPageIndex() {
    if (_pageHistory.length > 1) {
      _pageHistory.removeLast();
      _pageIndex = _pageHistory.last;
      _safeNotifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> initSharedData() {
    return splashRepo!.initSharedData();
  }

  Future<bool> removeSharedData() {
    return splashRepo!.removeSharedData();
  }

  void setFromSetting(bool isSetting) {
    _fromSetting = isSetting;
  }

  String? getLanguageCode() {
    return splashRepo!.sharedPreferences!.getString(AppConstants.languageCode);
  }

  bool showIntro() {
    return splashRepo!.showIntro();
  }

  void disableIntro() {
    splashRepo!.disableIntro();
  }

  void cookiesStatusChange(String? data) {
    if (data != null) {
      splashRepo!.sharedPreferences!.setString(
        AppConstants.cookingManagement,
        data,
      );
    }
    _cookiesShow = false;
    notifyListeners();
  }

  bool getAcceptCookiesStatus(String? data) =>
      splashRepo!.sharedPreferences!.getString(
            AppConstants.cookingManagement,
          ) !=
          null &&
      splashRepo!.sharedPreferences!.getString(
            AppConstants.cookingManagement,
          ) ==
          data;

  Future<void> getOfflinePaymentMethod(bool isReload) async {
    if (_offlinePaymentModelList == null || isReload) {
      ApiResponseModel apiResponse = await splashRepo!
          .getOfflinePaymentMethod();
      if (apiResponse.response != null &&
          apiResponse.response!.statusCode == 200) {
        final List<OfflinePaymentModel?> loadedList = [];

        apiResponse.response?.data.forEach((v) {
          loadedList.add(OfflinePaymentModel.fromJson(v));
        });
        _offlinePaymentModelList = loadedList;
      } else {
        _offlinePaymentModelList ??= [];
        ApiCheckerHelper.checkApi(apiResponse);
      }
      notifyListeners();
    }
  }

  Future<void> getDeliveryInfo() async {
    DataSyncHelper.fetchAndSyncData(
      fetchFromLocal: () => splashRepo!.getDeliveryInfo<CacheResponseData>(
        source: DataSourceEnum.local,
      ),
      fetchFromClient: () =>
          splashRepo!.getDeliveryInfo(source: DataSourceEnum.client),
      onResponse: (data, _) {
        _deliveryInfoModelList = [];

        data.forEach((deliveryInfo) {
          _deliveryInfoModelList?.add(DeliveryInfoModel.fromJson(deliveryInfo));
        });
        _safeNotifyListeners();
      },
    );
  }

  void initializeScreenList() {
    _screenList = [
      MainScreenModel(const HomeScreen(), 'home', Images.home, true),
      MainScreenModel(
        const AllCategoriesScreen(),
        'all_categories',
        Images.list,
        true,
      ),
      MainScreenModel(
        const CartScreen(),
        'shopping_bag',
        Images.orderBag,
        true,
      ),
      MainScreenModel(
        const WishListScreen(),
        'favourite',
        Images.favouriteIcon,
        true,
      ),
      MainScreenModel(
        const OrderListScreen(),
        'my_order',
        Images.orderList,
        true,
      ),
      MainScreenModel(
        const OrderSearchScreen(),
        'order_track',
        Images.orderDetails,
        true,
      ),
      MainScreenModel(
        const AddressListScreen(),
        'address',
        Images.location,
        true,
      ),
      MainScreenModel(const CouponScreen(), 'coupon', Images.coupon, true),
      MainScreenModel(
        const ChatScreen(
          orderId: "",
          profileImage: "",
          userName: "",
          senderType: "admin",
        ),
        'live_chat',
        Images.chat,
        true,
      ),
      MainScreenModel(
        const WalletScreen(),
        'wallet',
        Images.wallet,
        _configModel?.walletStatus ?? false,
      ),
      MainScreenModel(
        const LoyaltyScreen(),
        'loyalty_point',
        Images.loyaltyIcon,
        _configModel?.loyaltyPointStatus ?? false,
      ),

      MainScreenModel(
        const ReferAndEarnScreen(),
        'referAndEarn',
        Images.referralIcon,
        _configModel?.referEarnStatus ?? false,
      ),
      MainScreenModel(
        const SettingsScreen(),
        'my_account',
        Images.settings,
        true,
      ),
      MainScreenModel(
        const HtmlViewerScreen(htmlType: HtmlType.termsAndCondition),
        'terms_and_condition',
        Images.termsAndConditions,
        true,
      ),
      MainScreenModel(
        const HtmlViewerScreen(htmlType: HtmlType.privacyPolicy),
        'privacy_policy',
        Images.privacyPolicy,
        true,
      ),
      MainScreenModel(
        const HtmlViewerScreen(htmlType: HtmlType.aboutUs),
        'about_us',
        Images.aboutUs,
        true,
      ),

      MainScreenModel(
        const HtmlViewerScreen(htmlType: HtmlType.returnPolicy),
        'return_policy',
        Images.returnPolicy,
        _configModel?.returnPolicyStatus ?? false,
      ),
      MainScreenModel(
        const HtmlViewerScreen(htmlType: HtmlType.refundPolicy),
        'refund_policy',
        Images.refundPolicy,
        _configModel?.refundPolicyStatus ?? false,
      ),
      MainScreenModel(
        const HtmlViewerScreen(htmlType: HtmlType.cancellationPolicy),
        'cancellation_policy',
        Images.cancellationPolicy,
        _configModel?.cancellationPolicyStatus ?? false,
      ),
      MainScreenModel(
        const HtmlViewerScreen(htmlType: HtmlType.faq),
        'faq',
        Images.faq,
        true,
      ),
      MainScreenModel(const GameScreen(), 'game_point', Images.game, true),
    ];
  }
}
