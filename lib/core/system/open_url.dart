import 'dart:developer' as developer;

import 'package:url_launcher/url_launcher.dart';

import '../constants/app_info.dart';

/// Открывает внешнюю ссылку в системном браузере или почтовом клиенте.
/// Как в соседних проектах: LaunchMode.externalApplication.
Future<bool> openExternalUrl(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) {
    return false;
  }
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object catch (error, stack) {
    developer.log(
      'Не удалось открыть ссылку',
      name: 'home_flow.url',
      error: error,
      stackTrace: stack,
    );
    return false;
  }
}

/// Публичная политика для RuStore — всегда во внешнем браузере.
Future<bool> openPrivacyPolicyInBrowser() {
  return openExternalUrl(AppInfo.privacyPolicyUrl);
}
