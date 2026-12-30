import 'package:flutter/services.dart';

/// Available Finovo launcher icon variants backed by Android activity-aliases
/// and bundled preview images under `assets/icons/`.
enum FinovoAppIcon {
  dark(
    key: 'dark',
    label: 'Dark',
    assetPath: 'assets/icons/dark.png',
  ),
  light(
    key: 'light',
    label: 'Light',
    assetPath: 'assets/icons/light.png',
  ),
  darkMono(
    key: 'dark_mono',
    label: 'Dark Mono',
    assetPath: 'assets/icons/dark_monochrome.png',
  ),
  lightMono(
    key: 'light_mono',
    label: 'Light Mono',
    assetPath: 'assets/icons/light_monochrome.png',
  );

  const FinovoAppIcon({
    required this.key,
    required this.label,
    required this.assetPath,
  });

  final String key;
  final String label;
  final String assetPath;

  static FinovoAppIcon fromKey(String? key) {
    return FinovoAppIcon.values.firstWhere(
      (icon) => icon.key == key,
      orElse: () => FinovoAppIcon.dark,
    );
  }
}

/// Bridges Flutter Settings to the native Android launcher icon switcher.
abstract final class FinovoAppIconService {
  static const MethodChannel _channel = MethodChannel('com.finovo.app_icon');

  static Future<FinovoAppIcon> getCurrentIcon() async {
    try {
      final result = await _channel.invokeMethod<String>('getAppIcon');
      return FinovoAppIcon.fromKey(result);
    } on PlatformException {
      return FinovoAppIcon.dark;
    } on MissingPluginException {
      return FinovoAppIcon.dark;
    }
  }

  static Future<bool> setIcon(FinovoAppIcon icon) async {
    try {
      final ok = await _channel.invokeMethod<bool>(
        'setAppIcon',
        <String, dynamic>{'icon': icon.key},
      );
      return ok ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
