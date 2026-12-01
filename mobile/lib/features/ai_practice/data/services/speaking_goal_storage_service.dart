
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile/features/ai_practice/domain/models/speaking_goal_settings.dart';

class SpeakingGoalStorageService {
  static const String _dailySessionKey = 'daily_session_target';
  static const String _dailyWordKey = 'daily_word_target';
  static const String _weeklySessionKey = 'weekly_session_target';
  static const String _weeklyWordKey = 'weekly_word_target';
  static const String _weeklyActiveDayKey = 'weekly_active_day_target';

  Future<SpeakingGoalSettings> loadSettings() async {
    final preferences = await SharedPreferences.getInstance();

    return SpeakingGoalSettings(
      dailySessionTarget: preferences.getInt(_dailySessionKey) ?? 1,
      dailyWordTarget: preferences.getInt(_dailyWordKey) ?? 100,
      weeklySessionTarget: preferences.getInt(_weeklySessionKey) ?? 5,
      weeklyWordTarget: preferences.getInt(_weeklyWordKey) ?? 500,
      weeklyActiveDayTarget:
          preferences.getInt(_weeklyActiveDayKey) ?? 3,
    );
  }

  
  Future<bool> saveSettings(SpeakingGoalSettings settings) async {
    final preferences = await SharedPreferences.getInstance();

    final results = await Future.wait<bool>([
      preferences.setInt(_dailySessionKey, settings.dailySessionTarget),
      preferences.setInt(_dailyWordKey, settings.dailyWordTarget),
      preferences.setInt(_weeklySessionKey, settings.weeklySessionTarget),
      preferences.setInt(_weeklyWordKey, settings.weeklyWordTarget),
      preferences.setInt(
        _weeklyActiveDayKey,
        settings.weeklyActiveDayTarget,
      ),
    ]);

    return results.every((saved) => saved);
  }
}
