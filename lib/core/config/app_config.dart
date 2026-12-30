// App configuration. API base URL comes from --dart-define=API_BASE_URL=...
import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig._();

  static const String appName = 'Vocalhive';
  static const String appTagline = '…unmute the future';
  static const String appVersion = '1.0.0';

  /// The only place in the app that holds an API base URL.
  /// Allowed by tool/asset_audit.dart.
  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_definedBaseUrl.isNotEmpty) return _definedBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:4000';
    }
    return 'http://localhost:4000';
  }

  static const String apiPrefix = '/api/v1/admin';

  /// Endpoints wired to the real backend (see flutter.md section 7.1).
  static const String loginPath = '$apiPrefix/auth/login';
  static const String refreshPath = '$apiPrefix/auth/refresh';
  static const String mePath = '$apiPrefix/auth/me';
  static const String logoutPath = '$apiPrefix/auth/logout';
  static const String acceptInvitationPath =
      '$apiPrefix/admins/invitations/accept';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
