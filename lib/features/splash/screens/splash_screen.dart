import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../../common/enums/data_source_enum.dart';
import '../../../common/enums/notification_type.dart';
import '../../../common/models/config_model.dart';
import '../../../common/models/notification_body.dart';
import '../../../common/widgets/custom_pop_scope_handel_deep_link_widget.dart';
import '../../../helper/app_version_helper.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/maintenance_helper.dart';
import '../../../helper/notification_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../common/providers/cart_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../main.dart';
import 'package:provider/provider.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  StreamSubscription<List<ConnectivityResult>>? subscription;
  NotificationBody? notificationBody;
  bool isNotLoaded = true;

  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  final Completer<void> _videoCompleted = Completer<void>();
  final DateTime _splashStartTime = DateTime.now();

  @override
  void dispose() {
    subscription?.cancel();
    _videoController?.removeListener(_onVideoTick);
    _videoController?.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });

    _initSplashVideo();
    triggerFirebaseNotification();
    _checkConnectivity();
    Provider.of<SplashProvider>(context, listen: false).initSharedData();
    Provider.of<CartProvider>(context, listen: false).getCartData();
    _route();
  }

  Future<void> _initSplashVideo() async {
    try {
      final controller = VideoPlayerController.asset(
        'assets/video/splash_intro.mp4',
      );
      _videoController = controller;
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      await controller.setVolume(0.0);
      await controller.setLooping(false);
      controller.addListener(_onVideoTick);
      setState(() {
        _isVideoInitialized = true;
      });
      await controller.play();
    } catch (e) {
      if (kDebugMode) {
        print('Splash video init error: $e');
      }
      try {
        await _videoController?.dispose();
      } catch (_) {}
      _videoController = null;
      if (!_videoCompleted.isCompleted) {
        _videoCompleted.complete();
      }
    }
  }

  void _onVideoTick() {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) return;
    final duration = controller.value.duration;
    final position = controller.value.position;
    final Duration maxPlay = const Duration(seconds: 5);
    final Duration targetEnd =
        (duration > Duration.zero && duration < maxPlay) ? duration : maxPlay;
    if (position >= targetEnd - const Duration(milliseconds: 120)) {
      if (!_videoCompleted.isCompleted) {
        _videoCompleted.complete();
      }
    }
  }

  Future<void> triggerFirebaseNotification() async {
    try {
      final RemoteMessage? remoteMessage = await FirebaseMessaging.instance
          .getInitialMessage();
      if (remoteMessage != null) {
        notificationBody = NotificationHelper.convertNotification(
          remoteMessage.data,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
  }

  Future<void> _route() async {
    final SplashProvider splashProvider = Provider.of<SplashProvider>(
      context,
      listen: false,
    );
    final Future<String> versionFuture = AppVersionHelper.getInstalledVersion();
    ConfigModel? configModel;
    try {
      // Fetch fresh config first so min_version changes take effect immediately
      configModel = await splashProvider
          .initConfig(context, source: DataSourceEnum.client)
          .timeout(const Duration(seconds: 4), onTimeout: () => null);
      configModel ??= splashProvider.configModel;
      if (configModel == null && mounted) {
        configModel = await splashProvider.initConfig(
          context,
          source: DataSourceEnum.local,
          allowRemoteFallback: false,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading config during splash: $e');
      }
      configModel ??= splashProvider.configModel;
      if (mounted && configModel == null) {
        try {
          configModel = await splashProvider.initConfig(
            context,
            source: DataSourceEnum.local,
            allowRemoteFallback: false,
          );
        } catch (_) {}
      }
    }

    final String installedVersion = await versionFuture;
    if (mounted) {
      _onConfigAction(
        configModel,
        splashProvider,
        context,
        installedVersion: installedVersion,
      );
    }
  }

  Future<void> _onConfigAction(
    ConfigModel? configModel,
    SplashProvider splashProvider,
    BuildContext context, {
    required String installedVersion,
  }) async {
    if (configModel != null) {
      splashProvider.getDeliveryInfo();
      splashProvider.initializeScreenList();
    }

    // Play the splash video for 5 seconds max from splash start
    final int elapsedMs =
        DateTime.now().difference(_splashStartTime).inMilliseconds;
    final int remainingMs = (5000 - elapsedMs).clamp(0, 5000);
    if (remainingMs > 0) {
      await Future.any([
        _videoCompleted.future,
        Future.delayed(Duration(milliseconds: remainingMs)),
      ]);
    }
    try {
      await _videoController?.pause();
    } catch (_) {}

    if (!mounted) return;

      if (AppVersionHelper.isForceUpdateRequired(
            configModel: configModel,
            currentVersion: installedVersion,
            platform: defaultTargetPlatform,
          ) &&
          !ResponsiveHelper.isWeb()) {
        RouteHelper.getUpdateRoute(
          action: RouteAction.pushNamedAndRemoveUntil,
        );
      } else if (configModel != null &&
          MaintenanceHelper.isMaintenanceModeEnable(configModel) &&
          MaintenanceHelper.isCustomerMaintenanceEnable(configModel)) {
        RouteHelper.getMaintenanceRoute(
          action: RouteAction.pushNamedAndRemoveUntil,
        );
      } else if (notificationBody != null) {
        notificationRoute();
      } else if (Provider.of<AuthProvider>(
        Get.context!,
        listen: false,
      ).isLoggedIn()) {
        Provider.of<AuthProvider>(
          Get.context!,
          listen: false,
        ).updateToken();
        RouteHelper.getMainRoute(
          action: RouteAction.pushNamedAndRemoveUntil,
        );
      } else {
        if (Provider.of<SplashProvider>(
          Get.context!,
          listen: false,
        ).showIntro()) {
          RouteHelper.getOnboardingScreen(
            action: RouteAction.pushNamedAndRemoveUntil,
          );
        } else {
          RouteHelper.getMainRoute(
            action: RouteAction.pushNamedAndRemoveUntil,
          );
        }
      }
  }

  void _checkConnectivity() {
    bool isFirst = true;
    bool? previousConnectionStatus;

    subscription = Connectivity().onConnectivityChanged.listen((
      List<ConnectivityResult> result,
    ) async {
      bool isConnected = result.any((r) => r != ConnectivityResult.none);

      if (isFirst) {
        isFirst = false;
        previousConnectionStatus = isConnected;
        if (!isConnected) {
          // Grace period: allow OS network callback to bind or re-check
          await Future.delayed(const Duration(milliseconds: 1500));
          try {
            final current = await Connectivity().checkConnectivity();
            isConnected = current.any((r) => r != ConnectivityResult.none);
          } catch (_) {}
          previousConnectionStatus = isConnected;
          if (!isConnected && mounted) {
            showCustomSnackBarHelper(
              getTranslated('no_connection', Get.context!),
              isError: true,
            );
          }
        }
        return;
      }

      if (previousConnectionStatus == isConnected) {
        return;
      }
      previousConnectionStatus = isConnected;

      if (mounted) {
        showCustomSnackBarHelper(
          getTranslated(
            isConnected ? 'connected' : 'no_connection',
            Get.context!,
          ),
          isError: !isConnected,
        );

        if (isConnected &&
            ModalRoute.of(Get.context!)?.settings.name == RouteHelper.splash) {
          _route();
        }
      }
    });
  }

  void notificationRoute() {
    if (notificationBody?.type?.isNotEmpty ?? false) {
      NotificationType? notificationType = getNotificationTypeEnum(
        notificationBody?.type,
      );

      switch (notificationType) {
        case NotificationType.order:
          RouteHelper.getOrderDetailsRoute(
            notificationBody?.orderId.toString(),
            action: RouteAction.pushNamedAndRemoveUntil,
          );
          break;
        case NotificationType.message:
          RouteHelper.getChatRoute(
            orderId: notificationBody?.orderId.toString() ?? "",
            senderType: notificationBody?.senderType ?? "admin",
            userName: notificationBody?.userName ?? "",
            profileImage: notificationBody?.userImage ?? "",
            isAppBar: true,
            action: RouteAction.pushNamedAndRemoveUntil,
          );
          break;
        case NotificationType.general:
          RouteHelper.getNotificationScreen(
            action: RouteAction.pushNamedAndRemoveUntil,
          );
          break;
        case NotificationType.wallet:
          RouteHelper.getWalletRoute(
            status: '',
            action: RouteAction.pushNamedAndRemoveUntil,
          );
          break;
        case null:
          debugPrint(
            '==============Notification type does not exist============${notificationBody?.type}',
          );
          RouteHelper.getMainRoute(action: RouteAction.pushNamedAndRemoveUntil);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomPopScopeHandelDeepLinkWidget(
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F1F4),
        body: SizedBox.expand(
          child: _isVideoInitialized &&
                  _videoController != null &&
                  _videoController!.value.isInitialized
              ? FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: _videoController!.value.size.width,
                    height: _videoController!.value.size.height,
                    child: VideoPlayer(_videoController!),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}
