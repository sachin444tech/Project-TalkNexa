class SpeakingGoalSettings {
  final int dailySessionTarget;
  final int dailyWordTarget;
  final int weeklySessionTarget;
  final int weeklyWordTarget;
  final int weeklyActiveDayTarget;

  const SpeakingGoalSettings({
    this.dailySessionTarget = 1,
    this.dailyWordTarget = 100,
    this.weeklySessionTarget = 5,
    this.weeklyWordTarget = 500,
    this.weeklyActiveDayTarget = 3,
  });
}
