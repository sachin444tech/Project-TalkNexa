
import 'package:flutter/material.dart';

import 'package:mobile/features/ai_practice/data/repositories/ai_practice_repository_provider.dart';
import 'package:mobile/features/ai_practice/domain/models/speaking_session_comparison.dart';
import 'package:mobile/features/ai_practice/domain/models/speaking_session_result.dart';
import 'package:mobile/features/ai_practice/presentation/screens/speaking_session_comparison_screen.dart';
import 'package:mobile/features/ai_practice/presentation/widgets/speaking_session_comparison_selector.dart';

class SpeakingSessionComparisonSetupScreen extends StatefulWidget {
  const SpeakingSessionComparisonSetupScreen({super.key});

  @override
  State<SpeakingSessionComparisonSetupScreen> createState() =>
      _SpeakingSessionComparisonSetupScreenState();
}

class _SpeakingSessionComparisonSetupScreenState
    extends State<SpeakingSessionComparisonSetupScreen> {
  late Future<List<SpeakingSessionResult>> _sessionsFuture;

  String? _selectedPreviousId;
  String? _selectedLatestId;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  void _loadSessions() {
    _sessionsFuture =
        AiPracticeRepositoryProvider.speakingSessionRepository.getSessions();
  }

  void _compareSessions(List<SpeakingSessionResult> sessions) {
    final previousSession = sessions
        .where((session) => session.id == _selectedPreviousId)
        .firstOrNull;

    final latestSession = sessions
        .where((session) => session.id == _selectedLatestId)
        .firstOrNull;

    if (previousSession == null || latestSession == null) {
      return;
    }

    final comparison = SpeakingSessionComparison(
      previousSession: previousSession,
      latestSession: latestSession,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SpeakingSessionComparisonScreen(
          comparison: comparison,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Sessions'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<SpeakingSessionResult>>(
        future: _sessionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load speaking sessions.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _loadSessions();
                        });
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final sessions = snapshot.data ?? [];

          if (sessions.length < 2) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.compare_arrows_rounded,
                      size: 56,
                      color: Color(0xFF2563EB),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Not Enough Speaking Sessions',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Complete at least two speaking sessions to compare your progress.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Track Your Improvement',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose two speaking sessions to see how your practice activity has changed.',
                  style: TextStyle(
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                SpeakingSessionComparisonSelector(
                  sessions: sessions,
                  selectedPreviousId: _selectedPreviousId,
                  selectedLatestId: _selectedLatestId,
                  onPreviousChanged: (value) {
                    setState(() {
                      _selectedPreviousId = value;
                    });
                  },
                  onLatestChanged: (value) {
                    setState(() {
                      _selectedLatestId = value;
                    });
                  },
                  onCompare: () => _compareSessions(sessions),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Your comparison includes practice engagement score, words spoken, speaking turns, and practice duration.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
