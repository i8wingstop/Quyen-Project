// analytics_service.dart
import 'shared_preferences_helper.dart';

class AnalyticsService {
  static const _key = 'analytics_events';

  /// Log an event by incrementing a counter stored in SharedPreferences.
  static Future<void> logEvent(String name) async {
    final map = await SharedPreferencesHelper.getDictionary(_key);
    int current = map[name] ?? 0;
    map[name] = current + 1;
    await SharedPreferencesHelper.saveDictionary(_key, map);
  }

  /// Get analytics map
  static Future<Map<String, dynamic>> getAnalytics() async {
    return await SharedPreferencesHelper.getDictionary(_key);
  }
}
