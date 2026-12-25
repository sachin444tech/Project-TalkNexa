import 'package:shared_preferences/shared_preferences.dart';

class SpeakingGoalAchievementStorageService {
  static const String _storageKey = 'shown_speaking_goal_achievements';

  Future<Set<String>> loadShownAchievements() async {
    final preferences = await SharedPreferences.getInstance();

    return (preferences.getStringList(_storageKey) ?? []).toSet();
  }

  Future<bool> markAchievementsAsShown(List<String> achievementKeys) async {
    final preferences = await SharedPreferences.getInstance();

    final existingKeys = preferences.getStringList(_storageKey) ?? [];

    final updatedKeys = <String>{...existingKeys, ...achievementKeys}.toList();

    return preferences.setStringList(_storageKey, updatedKeys);
  }
}
