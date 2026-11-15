
class SpeakingHistorySearch {
  const SpeakingHistorySearch();

  List<T> searchSessions<T>({
    required List<T> sessions,
    required String query,
    required String Function(T session) getScenario,
  }) {
    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return sessions;
    }

    return sessions.where((session) {
      final scenario = getScenario(session).toLowerCase();
      return scenario.contains(normalizedQuery);
    }).toList();
  }
}
