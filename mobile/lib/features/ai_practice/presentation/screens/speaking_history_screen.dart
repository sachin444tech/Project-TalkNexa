import 'package:flutter/material.dart';

import 'package:mobile/features/ai_practice/data/repositories/ai_practice_repository_provider.dart';
import 'package:mobile/features/ai_practice/domain/models/speaking_session_result.dart';
import 'package:mobile/features/ai_practice/domain/models/speaking_history_filter.dart';
import 'package:mobile/features/ai_practice/domain/repositories/speaking_session_repository.dart';
import 'package:mobile/features/ai_practice/presentation/screens/speaking_session_details_screen.dart';
import 'package:mobile/features/ai_practice/presentation/widgets/speakig_goal_achievement_card.dart';
import 'package:mobile/features/ai_practice/presentation/widgets/speaking_progress_chart.dart';
import 'package:mobile/features/ai_practice/presentation/widgets/speaking_progress_insights.dart';
import 'package:mobile/features/ai_practice/presentation/widgets/speaking_streak_card.dart';
import 'package:mobile/features/ai_practice/presentation/widgets/speaking_activity_calendar.dart';
import 'package:mobile/features/ai_practice/presentation/widgets/speaking_achievements_card.dart';
import 'package:mobile/features/ai_practice/presentation/widgets/speaking_challenges_card.dart';
import 'package:mobile/features/ai_practice/presentation/widgets/scenario_progress_card.dart';
import 'package:mobile/features/ai_practice/presentation/widgets/scenario_recommendations_card.dart';
import 'package:mobile/features/ai_practice/domain/services/speaking_history_filter_service.dart';
import 'package:mobile/features/ai_practice/presentation/widgets/speaking_history_filter_bar.dart';
import 'package:mobile/features/ai_practice/domain/models/speaking_history_sort.dart';
import 'package:mobile/features/ai_practice/domain/services/speaking_history_sort_service.dart';
import 'package:mobile/features/ai_practice/presentation/widgets/speaking_history_sort_menu.dart';
import 'package:mobile/features/ai_practice/domain/models/speaking_history_search.dart';
import 'package:mobile/features/ai_practice/presentation/widgets/speaking_history_search_bar.dart';
import 'package:mobile/features/ai_practice/presentation/screens/speaking_session_comparison_setup_screen.dart';
import 'package:mobile/features/ai_practice/domain/models/speaking_goal_settings.dart';
import 'package:mobile/features/ai_practice/presentation/screens/speaking_goal_settings_screen.dart';
import 'package:mobile/features/ai_practice/data/services/speaking_goal_storage_service.dart';
import 'package:mobile/features/ai_practice/domain/models/speaking_goal_achievement.dart';
import 'package:mobile/features/ai_practice/domain/services/speaking_challenge_service.dart';
import 'package:mobile/features/ai_practice/domain/services/speaking_goal_achievement_service.dart';
import 'package:mobile/features/ai_practice/data/services/speaking_goal_achievement_storage_service.dart';

class SpeakingHistoryScreen extends StatefulWidget {
  const SpeakingHistoryScreen({super.key});

  @override
  State<SpeakingHistoryScreen> createState() => _SpeakingHistoryScreenState();
}

class _SpeakingHistoryScreenState extends State<SpeakingHistoryScreen> {
  SpeakingGoalSettings _goalSettings = const SpeakingGoalSettings();
  final SpeakingGoalStorageService _goalStorageService =
      SpeakingGoalStorageService();

  final SpeakingGoalAchievementStorageService _achievementStorageService =
      SpeakingGoalAchievementStorageService();

  bool _isLoadingGoalSettings = true;

  SpeakingHistoryFilter _selectedFilter = SpeakingHistoryFilter.all;

  SpeakingHistorySort _selectedSort = SpeakingHistorySort.newestFirst;

  String _searchQuery = '';

  final SpeakingHistorySearch _searchService = const SpeakingHistorySearch();

  final SpeakingHistorySortService _sortService =
      const SpeakingHistorySortService();

  final SpeakingHistoryFilterService _filterService =
      const SpeakingHistoryFilterService();

  final SpeakingSessionRepository _repository =
      AiPracticeRepositoryProvider.speakingSessionRepository;

  late Future<List<SpeakingSessionResult>> _sessionsFuture;

  final SpeakingChallengeService _challengeService =
      const SpeakingChallengeService();

  final SpeakingGoalAchievementService _goalAchievementService =
      const SpeakingGoalAchievementService();

  List<SpeakingGoalAchievement> _goalAchievements = [];

  bool _isCheckingGoalAchievements = false;

  void _showGoalMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void initState() {
    super.initState();
    _sessionsFuture = _repository.getSessions();
    _loadGoalSettings();
  }

  Future<void> _loadGoalSettings() async {
    try {
      final settings = await _goalStorageService.loadSettings();

      if (!mounted) return;

      setState(() {
        _goalSettings = settings;
        _isLoadingGoalSettings = false;
      });
      await _checkGoalAchievements();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoadingGoalSettings = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load saved speaking goals.')),
      );
    }
  }

  String _getAchievementStorageKey(String challengeId, DateTime date) {
    const dailyChallenges = {'daily_speaker', 'word_builder'};

    late final DateTime periodStart;

    if (dailyChallenges.contains(challengeId)) {
      periodStart = DateTime(date.year, date.month, date.day);
    } else {
      final today = DateTime(date.year, date.month, date.day);
      periodStart = today.subtract(Duration(days: today.weekday - 1));
    }

    final dateKey =
        '${periodStart.year}-${periodStart.month.toString().padLeft(2, '0')}-${periodStart.day.toString().padLeft(2, '0')}';

    return '${challengeId}_$dateKey';
  }

  Future<void> _checkGoalAchievements() async {
    if (_isCheckingGoalAchievements) return;

    setState(() {
      _isCheckingGoalAchievements = true;
    });

    try {
      final sessions = await _sessionsFuture;
      final shownKeys = await _achievementStorageService
          .loadShownAchievements();

      final currentChallenges = _challengeService.calculateChallenges(
        sessions,
        settings: _goalSettings,
      );

      final completedChallenges = _goalAchievementService
          .findNewlyCompletedChallenges(
            previousChallenges: const [],
            currentChallenges: currentChallenges,
          );

      final now = DateTime.now();

      final newAchievements = completedChallenges.where((challenge) {
        final key = _getAchievementStorageKey(challenge.id, now);
        return !shownKeys.contains(key);
      }).toList();

      final achievements = newAchievements.map((challenge) {
        return SpeakingGoalAchievement(
          challengeId: challenge.id,
          title: challenge.title,
          description: challenge.description,
          celebrationMessage:
              'Amazing! You have completed your ${challenge.title} goal!',
          achievedAt: now,
        );
      }).toList();

      final keysToSave = newAchievements
          .map((challenge) => _getAchievementStorageKey(challenge.id, now))
          .toList();

      if (keysToSave.isNotEmpty) {
        await _achievementStorageService.markAchievementsAsShown(keysToSave);
      }

      if (!mounted) return;

      setState(() {
        _goalAchievements = achievements;
      });
    } catch (error) {
      debugPrint('Goal achievement check failed: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingGoalAchievements = false;
        });
      }
    }
  }

  Future<void> _refreshSessions() async {
    try {
      final updatedSessions = await _repository.getSessions();

      if (!mounted) return;

      setState(() {
        _sessionsFuture = Future.value(updatedSessions);
      });

      await _checkGoalAchievements();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _sessionsFuture = _repository.getSessions();
      });

      _showGoalMessage('Could not refresh speaking history.');
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;

    if (minutes == 0) {
      return '${remainingSeconds}s';
    }

    return '${minutes}m ${remainingSeconds}s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Speaking History',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: const Color(0xFFF8FAFC),
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
      ),
      body: FutureBuilder<List<SpeakingSessionResult>>(
        future: _sessionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _buildErrorState();
          }

          final sessions = snapshot.data ?? [];

          final filteredSessions = _filterService.filterSessions(
            sessions: sessions,
            filter: _selectedFilter,
          );

          final searchedSessions = _searchService
              .searchSessions<SpeakingSessionResult>(
                sessions: filteredSessions,
                query: _searchQuery,
                getScenario: (session) => session.scenario,
              );

          final sortedSessions = _sortService.sortSessions(
            sessions: searchedSessions,
            sort: _selectedSort,
          );

          if (sessions.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: _refreshSessions,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _buildHeader(sessions.length),
                const SizedBox(height: 24),

                _buildProgressOverview(sessions),
                const SizedBox(height: 24),

                SpeakingProgressChart(sessions: sessions),
                const SizedBox(height: 24),

                SpeakingProgressInsights(sessions: sessions),
                const SizedBox(height: 24),

                SpeakingStreakCard(sessions: sessions),
                const SizedBox(height: 24),

                SpeakingActivityCalendar(sessions: sessions),
                const SizedBox(height: 24),

                SpeakingAchievementsCard(sessions: sessions),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Speaking Challenges',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Customize speaking goals',
                      onPressed: _isLoadingGoalSettings
                          ? null
                          : () async {
                              final updatedSettings =
                                  await Navigator.push<SpeakingGoalSettings>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          SpeakingGoalSettingsScreen(
                                            initialSettings: _goalSettings,
                                          ),
                                    ),
                                  );

                              if (!mounted || updatedSettings == null) return;

                              try {
                                final saved = await _goalStorageService
                                    .saveSettings(updatedSettings);

                                if (!mounted) return;

                                if (!saved) {
                                  _showGoalMessage(
                                    'Could not save speaking goals. Please try again.',
                                  );
                                }

                                setState(() {
                                  _goalSettings = updatedSettings;
                                });

                                _showGoalMessage(
                                  'Speaking goals saved successfully!',
                                );
                              } catch (error) {
                                if (!mounted) return;

                                _showGoalMessage(
                                  'Something went wrong while saving your goals.',
                                );
                              }
                            },
                      icon: const Icon(
                        Icons.tune_rounded,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),

                ..._goalAchievements.map(
                  (achievement) => Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: SpeakingGoalAchievementCard(
                      achievement: achievement,
                      onDismiss: () {
                        setState(() {
                          _goalAchievements.removeWhere(
                            (item) =>
                                item.challengeId == achievement.challengeId,
                          );
                        });
                      },
                    ),
                  ),
                ),

                SpeakingChallengesCard(
                  sessions: sessions,
                  settings: _goalSettings,
                ),
                const SizedBox(height: 24),

                ScenarioProgressCard(sessions: sessions),
                const SizedBox(height: 24),

                ScenarioRecommendationsCard(sessions: sessions),
                const SizedBox(height: 24),

                const SizedBox(height: 8),

                const Text(
                  'Your Sessions',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),

                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: sessions.length < 2
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const SpeakingSessionComparisonSetupScreen(),
                              ),
                            );
                          },
                    icon: const Icon(Icons.compare_arrows_rounded),
                    label: const Text('Compare Speaking Sessions'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2563EB),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Color(0xFF2563EB)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                SpeakingHistorySearchBar(
                  onSearchChanged: (query) {
                    setState(() {
                      _searchQuery = query;
                    });
                  },
                ),

                const SizedBox(height: 16),

                SpeakingHistoryFilterBar(
                  selectedFilter: _selectedFilter,
                  onFilterChanged: (filter) {
                    setState(() {
                      _selectedFilter = filter;
                    });
                  },
                ),

                const SizedBox(height: 16),

                SpeakingHistorySortMenu(
                  selectedSort: _selectedSort,
                  onSortChanged: (sort) {
                    setState(() {
                      _selectedSort = sort;
                    });
                  },
                ),

                const SizedBox(height: 18),

                const SizedBox(height: 18),

                if (sortedSessions.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Text(
                      'No sessions found for this scenario yet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                    ),
                  )
                else
                  ...sortedSessions.map(
                    (session) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _buildSessionCard(session),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(int sessionCount) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 30),
          const SizedBox(height: 12),
          const Text(
            'Your speaking journey',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$sessionCount completed ${sessionCount == 1 ? 'session' : 'sessions'}',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressOverview(List<SpeakingSessionResult> sessions) {
    final totalWords = sessions.fold<int>(
      0,
      (total, session) => total + session.metrics.spokenWordCount,
    );

    final totalDuration = sessions.fold<int>(
      0,
      (total, session) => total + session.metrics.durationSeconds,
    );

    final totalScore = sessions.fold<double>(
      0,
      (total, session) => total + session.metrics.practiceScore,
    );

    final averageScore = totalScore / sessions.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Overall Progress',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 14),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.65,
          children: [
            _buildProgressStat(
              Icons.forum_rounded,
              'Sessions',
              '${sessions.length}',
              const Color(0xFF2563EB),
            ),
            _buildProgressStat(
              Icons.timer_rounded,
              'Practice Time',
              _formatTotalDuration(totalDuration),
              const Color(0xFF7C3AED),
            ),
            _buildProgressStat(
              Icons.record_voice_over_rounded,
              'Words Spoken',
              totalWords.toString(),
              const Color(0xFF0891B2),
            ),
            _buildProgressStat(
              Icons.trending_up_rounded,
              'Average Score',
              '${averageScore.toStringAsFixed(0)}/100',
              const Color(0xFF16A34A),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressStat(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 22),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTotalDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }

    return '${minutes}m';
  }

  Widget _buildSessionCard(SpeakingSessionResult session) {
    final score = session.metrics.practiceScore;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SpeakingSessionDetailsScreen(session: session),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      session.scenario,
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${score.toStringAsFixed(0)}/100',
                      style: const TextStyle(
                        color: Color(0xFF2563EB),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                '${session.difficulty} • ${_formatDate(session.completedAt)}',
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  _buildMetric(
                    Icons.timer_outlined,
                    _formatDuration(session.metrics.durationSeconds),
                    'Duration',
                  ),
                  const SizedBox(width: 20),
                  _buildMetric(
                    Icons.record_voice_over_rounded,
                    '${session.metrics.spokenWordCount}',
                    'Words spoken',
                  ),
                  const SizedBox(width: 20),
                  _buildMetric(
                    Icons.chat_bubble_outline_rounded,
                    '${session.metrics.spokenTurnCount}',
                    'Turns',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetric(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF64748B), size: 19),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.history_rounded,
              size: 64,
              color: Color(0xFF94A3B8),
            ),
            const SizedBox(height: 18),
            const Text(
              'No speaking sessions yet',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Complete your first AI speaking session '
              'and your progress will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 56,
              color: Color(0xFFEF4444),
            ),
            const SizedBox(height: 16),
            const Text(
              'Unable to load speaking history',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _sessionsFuture = _repository.getSessions();
                });
              },
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
