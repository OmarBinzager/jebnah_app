import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jebnah/common/models/config_model.dart';
import 'package:jebnah/helper/app_version_helper.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  group('AppVersionHelper & Force Update Logic', () {
    test('getInstalledVersion reads live binary version from PackageInfo', () async {
      PackageInfo.setMockInitialValues(
        appName: 'Jebnah',
        packageName: 'com.canarywebs.jebnah',
        version: '1.1.2',
        buildNumber: '24',
        buildSignature: '',
      );

      final installed = await AppVersionHelper.getInstalledVersion(fallback: '1.0.0');
      expect(installed, '1.1.2');
    });

    test('isVersionBelow allows updated and equal versions and blocks older versions', () {
      // Exact production case: updated users (1.1.1, 1.1.2) vs min_version '1.1.1'
      expect(AppVersionHelper.isVersionBelow(currentVersion: '1.1.2', minVersion: '1.1.1'), isFalse);
      expect(AppVersionHelper.isVersionBelow(currentVersion: '1.1.1', minVersion: '1.1.1'), isFalse);
      expect(AppVersionHelper.isVersionBelow(currentVersion: '1.1', minVersion: '1.1.0'), isFalse);
      expect(AppVersionHelper.isVersionBelow(currentVersion: 'v1.1.2+24', minVersion: '1.1.2'), isFalse);
      expect(AppVersionHelper.isVersionBelow(currentVersion: '2.0.0', minVersion: '1.9.9'), isFalse);

      // Older users must be prompted to update
      expect(AppVersionHelper.isVersionBelow(currentVersion: '1.0.8', minVersion: '1.1.1'), isTrue);
      expect(AppVersionHelper.isVersionBelow(currentVersion: '1.1.0', minVersion: '1.1.1'), isTrue);
      expect(AppVersionHelper.isVersionBelow(currentVersion: '1.1.1', minVersion: '1.1.2'), isTrue);

      // Zero / blank min_version disables force update
      expect(AppVersionHelper.isVersionBelow(currentVersion: '1.0.0', minVersion: '0'), isFalse);
      expect(AppVersionHelper.isVersionBelow(currentVersion: '1.0.0', minVersion: '0.0.0'), isFalse);
      expect(AppVersionHelper.isVersionBelow(currentVersion: '1.0.0', minVersion: ''), isFalse);
      expect(AppVersionHelper.isVersionBelow(currentVersion: '1.0.0', minVersion: null), isFalse);
    });

    test('isForceUpdateRequired evaluates platform-specific minVersion cleanly', () {
      final config = ConfigModel(
        playStoreConfig: PlayStoreConfig(status: true, link: 'https://play.google.com', minVersion: '1.1.1'),
        appStoreConfig: AppStoreConfig(status: true, link: 'https://apps.apple.com', minVersion: '1.2.0'),
      );

      // Android user on 1.1.2 >= 1.1.1 -> NOT forced
      expect(
        AppVersionHelper.isForceUpdateRequired(
          configModel: config,
          currentVersion: '1.1.2',
          platform: TargetPlatform.android,
          isWeb: false,
        ),
        isFalse,
      );

      // Android user on 1.0.8 < 1.1.1 -> forced
      expect(
        AppVersionHelper.isForceUpdateRequired(
          configModel: config,
          currentVersion: '1.0.8',
          platform: TargetPlatform.android,
          isWeb: false,
        ),
        isTrue,
      );

      // iOS user on 1.1.2 < 1.2.0 -> forced
      expect(
        AppVersionHelper.isForceUpdateRequired(
          configModel: config,
          currentVersion: '1.1.2',
          platform: TargetPlatform.iOS,
          isWeb: false,
        ),
        isTrue,
      );

      // Web skips force update
      expect(
        AppVersionHelper.isForceUpdateRequired(
          configModel: config,
          currentVersion: '1.0.0',
          platform: TargetPlatform.android,
          isWeb: true,
        ),
        isFalse,
      );
    });

    test('ConfigModel.toJson preserves both play_store_config and app_store_config separately', () {
      final config = ConfigModel(
        playStoreConfig: PlayStoreConfig(status: true, link: 'https://play.google.com/a', minVersion: '1.1.1'),
        appStoreConfig: AppStoreConfig(status: false, link: 'https://apps.apple.com/b', minVersion: '2.0.0'),
      );

      final jsonMap = config.toJson();
      expect(jsonMap['play_store_config'], isNotNull);
      expect(jsonMap['app_store_config'], isNotNull);

      final playParsed = PlayStoreConfig.fromJson(jsonMap['play_store_config'] as Map<String, dynamic>);
      final appParsed = AppStoreConfig.fromJson(jsonMap['app_store_config'] as Map<String, dynamic>);
      expect(playParsed.minVersion, '1.1.1');
      expect(playParsed.link, 'https://play.google.com/a');
      expect(appParsed.minVersion, '2.0.0');
      expect(appParsed.link, 'https://apps.apple.com/b');
    });
  });
}
