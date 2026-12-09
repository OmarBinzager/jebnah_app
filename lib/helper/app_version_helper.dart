import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../common/models/config_model.dart';
import '../utill/app_constants.dart';

/// Resolves the installed binary version and compares semantic versions for force-update checks.
class AppVersionHelper {
  /// Returns the installed app version string from the OS package metadata,
  /// falling back to [fallback] if platform package info is unavailable.
  static Future<String> getInstalledVersion({
    String fallback = AppConstants.appVersion,
  }) async {
    try {
      final info = await PackageInfo.fromPlatform();
      final raw = info.version.trim();
      if (raw.isNotEmpty) {
        return raw;
      }
    } catch (_) {}
    return fallback;
  }

  /// Parses dotted numeric segments from a version string (ignoring leading 'v' and '+build').
  static List<int> parseVersionParts(String version) {
    final clean = version
        .split('+')
        .first
        .split('-')
        .first
        .trim()
        .replaceFirst(RegExp(r'^[vV]+'), '');
    if (clean.isEmpty) return const [0];
    return clean
        .split('.')
        .map((part) => int.tryParse(part.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
  }

  /// Returns true strictly when [minVersion] is a non-zero version greater than [currentVersion].
  static bool isVersionBelow({
    required String currentVersion,
    required String? minVersion,
  }) {
    if (minVersion == null || minVersion.trim().isEmpty) return false;

    final minParts = parseVersionParts(minVersion);
    if (minParts.every((part) => part == 0)) return false;

    final currentParts = parseVersionParts(currentVersion);
    final maxLength = currentParts.length > minParts.length
        ? currentParts.length
        : minParts.length;

    for (int i = 0; i < maxLength; i++) {
      final currentPart = i < currentParts.length ? currentParts[i] : 0;
      final minPart = i < minParts.length ? minParts[i] : 0;
      if (currentPart < minPart) return true;
      if (currentPart > minPart) return false;
    }
    return false;
  }

  /// Evaluates whether the running platform requires a mandatory update based on server config.
  static bool isForceUpdateRequired({
    required ConfigModel? configModel,
    required String currentVersion,
    required TargetPlatform platform,
    bool isWeb = kIsWeb,
  }) {
    if (isWeb || configModel == null) return false;

    String? minimumVersion;
    if (platform == TargetPlatform.android) {
      minimumVersion = configModel.playStoreConfig?.minVersion;
    } else if (platform == TargetPlatform.iOS) {
      minimumVersion = configModel.appStoreConfig?.minVersion;
    }

    return isVersionBelow(
      currentVersion: currentVersion,
      minVersion: minimumVersion,
    );
  }
}
