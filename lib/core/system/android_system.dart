import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Спокойные переходы в системные экраны Android.
/// На iOS и в тестах методы просто возвращают false.
class AndroidSystem {
  AndroidSystem({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('home_flow/system');

  final MethodChannel _channel;

  /// Карточка приложения: оттуда обычно отключают оптимизацию батареи на оболочках.
  Future<bool> openAppSettings() => _invoke('openAppSettings');

  /// Список приложений без оптимизации батареи. Если система не дала — карточка приложения.
  Future<bool> openBatterySettings() => _invoke('openBatterySettings');

  Future<bool> _invoke(String method) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>(method);
      return result == true;
    } on Object catch (error, stack) {
      developer.log(
        'Не удалось открыть системный экран ($method)',
        name: 'home_flow.system',
        error: error,
        stackTrace: stack,
      );
      return false;
    }
  }
}

final androidSystem = AndroidSystem();
