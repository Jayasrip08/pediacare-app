import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/subscription_model.dart';

/// Switches the native Android launcher icon (<activity-alias>) when the
/// user's SaaS subscription tier changes.
class AppIconService {
  AppIconService._();

  static const _channel = MethodChannel('com.example.pediacare/app_icon');

  static Future<void> applyTierIcon(SubscriptionTier tier) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<void>('setIcon', {'tier': tier.key});
    } catch (e) {
      debugPrint('AppIconService.applyTierIcon skipped: $e');
    }
  }
}
