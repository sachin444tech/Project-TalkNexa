
enum SpeakingHistoryFilter {
  all,
  jobInterview,
  travel,
  college,
  dailyLife,
  rolePlay,
}

extension SpeakingHistoryFilterExtension on SpeakingHistoryFilter {
  String get label {
    switch (this) {
      case SpeakingHistoryFilter.all:
        return 'All';
      case SpeakingHistoryFilter.jobInterview:
        return 'Job Interview';
      case SpeakingHistoryFilter.travel:
        return 'Travel';
      case SpeakingHistoryFilter.college:
        return 'College';
      case SpeakingHistoryFilter.dailyLife:
        return 'Daily Life';
      case SpeakingHistoryFilter.rolePlay:
        return 'Role Play';
    }
  }

  String? get scenario {
    switch (this) {
      case SpeakingHistoryFilter.all:
        return null;
      case SpeakingHistoryFilter.jobInterview:
        return 'Job Interview';
      case SpeakingHistoryFilter.travel:
        return 'Travel';
      case SpeakingHistoryFilter.college:
        return 'College';
      case SpeakingHistoryFilter.dailyLife:
        return 'Daily Life';
      case SpeakingHistoryFilter.rolePlay:
        return 'Role Play';
    }
  }
}
