
enum SpeakingHistorySort {
  newestFirst,
  oldestFirst,
  highestScore,
  lowestScore,
  longestSession,
  mostWords,
}

extension SpeakingHistorySortExtension on SpeakingHistorySort {
  String get label {
    switch (this) {
      case SpeakingHistorySort.newestFirst:
        return 'Newest First';
      case SpeakingHistorySort.oldestFirst:
        return 'Oldest First';
      case SpeakingHistorySort.highestScore:
        return 'Highest Score';
      case SpeakingHistorySort.lowestScore:
        return 'Lowest Score';
      case SpeakingHistorySort.longestSession:
        return 'Longest Session';
      case SpeakingHistorySort.mostWords:
        return 'Most Words';
    }
  }
}
