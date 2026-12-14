/// How well the student knows one topic, from every quiz answer so far.
///
/// A topic is a key term from the student's own notes. Every answered
/// question adds one attempt, right or wrong, so the analytics screen can
/// show which topics keep being missed instead of only what is due today.
class TopicStat {
  TopicStat({
    required this.topic,
    this.attempts = 0,
    this.correct = 0,
    DateTime? lastPractised,
  }) : lastPractised = lastPractised ?? DateTime.now();

  factory TopicStat.fromJson(Map<String, dynamic> json) {
    return TopicStat(
      topic: json['topic'] as String,
      attempts: json['attempts'] as int,
      correct: json['correct'] as int,
      lastPractised: DateTime.parse(json['lastPractised'] as String),
    );
  }

  final String topic;
  final int attempts;
  final int correct;
  final DateTime lastPractised;

  int get wrong => attempts - correct;

  /// 0.0 to 1.0. A topic never attempted reports 0.
  double get accuracy => attempts == 0 ? 0 : correct / attempts;

  int get accuracyPercent => (accuracy * 100).round();

  /// Mastered means answered at least 3 times and right at least 80% of
  /// the time, so one lucky guess does not count as knowing a topic.
  bool get isMastered => attempts >= 3 && accuracy >= 0.8;

  /// Weak means missed more often than answered right.
  bool get isWeak => attempts > 0 && accuracy < 0.5;

  TopicStat record(bool wasCorrect, {DateTime? now}) {
    return TopicStat(
      topic: topic,
      attempts: attempts + 1,
      correct: correct + (wasCorrect ? 1 : 0),
      lastPractised: now ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'topic': topic,
      'attempts': attempts,
      'correct': correct,
      'lastPractised': lastPractised.toIso8601String(),
    };
  }
}

/// Weakest first: lowest accuracy, then most attempts (a topic missed
/// 4 times out of 5 needs work before one missed once), then name.
List<TopicStat> sortWeakestFirst(List<TopicStat> stats) {
  final sorted = [...stats];
  sorted.sort((a, b) {
    final byAccuracy = a.accuracy.compareTo(b.accuracy);
    if (byAccuracy != 0) return byAccuracy;
    final byAttempts = b.attempts.compareTo(a.attempts);
    if (byAttempts != 0) return byAttempts;
    return a.topic.toLowerCase().compareTo(b.topic.toLowerCase());
  });
  return sorted;
}

/// The headline numbers for the analytics screen.
class AnalyticsSummary {
  AnalyticsSummary(this.stats);

  final List<TopicStat> stats;

  int get topicCount => stats.length;
  int get totalAttempts => stats.fold(0, (sum, s) => sum + s.attempts);
  int get totalCorrect => stats.fold(0, (sum, s) => sum + s.correct);

  int get overallAccuracyPercent =>
      totalAttempts == 0 ? 0 : (totalCorrect / totalAttempts * 100).round();

  int get weakCount => stats.where((s) => s.isWeak).length;
  int get masteredCount => stats.where((s) => s.isMastered).length;

  TopicStat? get weakest =>
      stats.isEmpty ? null : sortWeakestFirst(stats).first;
}
