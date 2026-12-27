import 'dart:io';

import 'package:flutter/services.dart';

/// Quita cualquier red fija del proceso (Android). Las peticiones ya no
/// necesitan una red fija: cada una elige la suya (ver MainActivity.kt).
class NetworkBinder {
  static const _channel = MethodChannel('agrogestion/network');

  static Future<void> unbind() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<bool>('unbindProcess');
    } on PlatformException {
      // no es crítico
    } on MissingPluginException {
      // no es crítico
    }
  }
}
