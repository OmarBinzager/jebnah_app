import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jebnah/common/enums/data_source_enum.dart';
import 'package:jebnah/common/models/api_response_model.dart';
import 'package:jebnah/common/providers/currency_provider.dart';
import 'package:jebnah/data/datasource/remote/dio/dio_client.dart';
import 'package:jebnah/features/auth/domain/reposotories/auth_repo.dart';
import 'package:jebnah/features/auth/providers/auth_provider.dart';
import 'package:jebnah/features/splash/domain/reposotories/splash_repo.dart';
import 'package:jebnah/features/splash/providers/splash_provider.dart';
import 'package:jebnah/utill/app_constants.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubDioClient implements DioClient {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #updateHeader) {
      return Future<void>.value();
    }
    return super.noSuchMethod(invocation);
  }
}

class _CountingSplashRepo extends SplashRepo {
  int localCalls = 0;
  int clientCalls = 0;
  final Map<String, dynamic> configPayload;

  _CountingSplashRepo({
    required SharedPreferences prefs,
    required DioClient dio,
    required this.configPayload,
  }) : super(sharedPreferences: prefs, dioClient: dio);

  @override
  Future<ApiResponseModel<T>> getConfig<T>({
    required DataSourceEnum source,
  }) async {
    if (source == DataSourceEnum.local) {
      localCalls++;
      return ApiResponseModel.withError('No local data found');
    }
    clientCalls++;
    await Future<void>.microtask(() {});
    final response = Response(
      requestOptions: RequestOptions(path: AppConstants.configUri),
      statusCode: 200,
      data: configPayload,
    );
    return ApiResponseModel.withSuccess(response as T);
  }
}

class _SlowApnsAuthRepo extends AuthRepo {
  int guestCalls = 0;
  int tokenUpdateCalls = 0;
  final Completer<void> tokenCompleter = Completer<void>();

  _SlowApnsAuthRepo({
    required SharedPreferences prefs,
    required DioClient dio,
  }) : super(sharedPreferences: prefs, dioClient: dio);

  @override
  Future<String?> getDeviceToken() async => 'mock_fcm_token';

  @override
  Future<ApiResponseModel> updateToken([String? token]) async {
    tokenUpdateCalls++;
    await tokenCompleter.future;
    return ApiResponseModel.withSuccess(
      Response(
        requestOptions: RequestOptions(path: AppConstants.tokenUri),
        statusCode: 200,
        data: {},
      ),
    );
  }

  @override
  Future<ApiResponseModel> addOrUpdateGuest(String? fcmToken) async {
    guestCalls++;
    await Future<void>.microtask(() {});
    return ApiResponseModel.withSuccess(
      Response(
        requestOptions: RequestOptions(path: AppConstants.addGuest),
        statusCode: 200,
        data: {
          'guest': {'id': 4242},
        },
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final minimalConfig = <String, dynamic>{
    'ecommerce_name': 'Jebnah',
    'minimum_order_value': 1000,
    'delivery_charge': 100,
    'cash_on_delivery': 'true',
    'currency_symbol': 'ر.ي',
    'currency_symbol_position': 'right',
    'decimal_point_settings': '0',
    'social_login': {'google': 0, 'facebook': 0},
    'customer_verification': {'status': 0, 'phone': 0, 'email': 0, 'firebase': 0},
    'apple_login': {'login_medium': 'apple', 'status': 0, 'client_id': ''},
    'play_store_config': {'status': true, 'link': '', 'min_version': ''},
    'app_store_config': {'status': true, 'link': '', 'min_version': ''},
  };

  group('iOS UIScene & Startup Hardening', () {
    test('iOS Info.plist, AppDelegate.swift, PrivacyInfo.xcprivacy & pbxproj are configured', () {
      final infoPlist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(infoPlist, contains('UIApplicationSceneManifest'));
      expect(infoPlist, contains('FlutterSceneDelegate'));
      expect(infoPlist, contains('NSUserTrackingUsageDescription'));
      expect(infoPlist, contains('LSApplicationQueriesSchemes'));

      final appDelegate = File('ios/Runner/AppDelegate.swift').readAsStringSync();
      expect(appDelegate, contains('FlutterImplicitEngineDelegate'));
      expect(appDelegate, contains('didInitializeImplicitFlutterEngine'));
      expect(appDelegate, contains('engineBridge.pluginRegistry'));
      expect(appDelegate, isNot(contains('GeneratedPluginRegistrant.register(with: self)')));

      final privacy = File('ios/Runner/PrivacyInfo.xcprivacy').readAsStringSync();
      expect(privacy, contains('NSPrivacyAccessedAPICategoryUserDefaults'));
      expect(privacy, contains('CA92.1'));

      final pbxproj = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
      expect(pbxproj, contains('PrivacyInfo.xcprivacy in Resources'));
    });

    testWidgets('SplashProvider coalesces concurrent cold-start config fetches and does not block on APNs token', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dio = _StubDioClient();
      final splashRepo = _CountingSplashRepo(
        prefs: prefs,
        dio: dio,
        configPayload: minimalConfig,
      );
      final authRepo = _SlowApnsAuthRepo(prefs: prefs, dio: dio);
      final splashProvider = SplashProvider(splashRepo: splashRepo);
      final currencyProvider = CurrencyProvider(
        dioClient: dio,
        sharedPreferences: prefs,
      );
      final authProvider = AuthProvider(authRepo: authRepo);

      late BuildContext capturedContext;
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<SplashProvider>.value(value: splashProvider),
            ChangeNotifierProvider<CurrencyProvider>.value(value: currencyProvider),
            ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                capturedContext = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      // Fire local + client concurrently as MyApp + SplashScreen do on fresh install.
      // tokenCompleter never completes yet, proving initConfig returns without blocking on APNs.
      final future = Future.wait([
        splashProvider.initConfig(capturedContext, source: DataSourceEnum.local),
        splashProvider.initConfig(capturedContext, source: DataSourceEnum.client),
      ]);
      await tester.pump();
      await tester.pump();
      final results = await future.timeout(const Duration(seconds: 2));

      expect(results[0]?.ecommerceName, 'Jebnah');
      expect(results[1]?.ecommerceName, 'Jebnah');
      expect(splashRepo.clientCalls, 1);

      // Timeout fallback with allowRemoteFallback: false must not re-hit client.
      await splashProvider.initConfig(
        capturedContext,
        source: DataSourceEnum.local,
        allowRemoteFallback: false,
      );
      expect(splashRepo.clientCalls, 1);

      // Wait briefly for unawaited guest init + release tokenCompleter
      await tester.pump(const Duration(milliseconds: 50));
      authRepo.tokenCompleter.complete();
      await tester.pump(const Duration(milliseconds: 50));
      expect(authRepo.guestCalls, 1);
    });

    test('AuthProvider coalesces concurrent addOrUpdateGuest calls', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dio = _StubDioClient();
      final authRepo = _SlowApnsAuthRepo(prefs: prefs, dio: dio);
      final authProvider = AuthProvider(authRepo: authRepo);

      await Future.wait([
        authProvider.addOrUpdateGuest(),
        authProvider.addOrUpdateGuest(),
        authProvider.addOrUpdateGuest(),
      ]);

      expect(authRepo.guestCalls, 1);
      expect(authProvider.getGuestId(), '4242');
    });
  });
}
