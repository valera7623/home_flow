import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Мягкий конец круга: короткий тактильный отклик и тихий сигнал.
/// Если звук недоступен, остаётся системный щелчок — таймер всё равно понятен.
Future<void> playCompletionFeedback() async {
  try {
    // Два средних импульса: заметнее лёгкой отметки, без тяжёлого удара.
    await HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 160));
    await HapticFeedback.mediumImpact();
  } on Object {
    // На части окружений тактильный отклик просто недоступен.
  }

  try {
    if (await Vibration.hasVibrator()) {
      final hasAmplitude = await Vibration.hasAmplitudeControl();
      await Vibration.vibrate(duration: 150, amplitude: hasAmplitude ? 80 : -1);
      await Future<void>.delayed(const Duration(milliseconds: 130));
      await Vibration.vibrate(
        duration: 210,
        amplitude: hasAmplitude ? 140 : -1,
      );
    }
  } on Object {
    // Вибрация — дополнение, не обязательное условие конца таймера.
  }

  final player = AudioPlayer();
  var played = false;
  try {
    await player.play(AssetSource('sounds/chime.wav'), volume: 0.65);
    played = true;
    await player.onPlayerComplete.first.timeout(const Duration(seconds: 4));
  } on Object {
    if (!played) {
      try {
        await SystemSound.play(SystemSoundType.alert);
      } on Object {
        // Тишина лучше, чем падение экрана.
      }
    }
  } finally {
    await player.dispose();
  }
}
