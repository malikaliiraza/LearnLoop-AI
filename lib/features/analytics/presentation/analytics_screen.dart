import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/app_theme.dart';
import '../../notes/data/models/study_note.dart';
import '../../notes/data/repositories/note_repository.dart';
import '../../quiz/presentation/quiz_screen.dart';
import '../data/topic_stats_repository.dart';
import '../domain/topic_stats.dart';

/// Weak-topic analytics: every topic the student has answered, weakest
/// first, with accuracy, attempts and a Practice button that opens a
/// short quiz on that topic alone.
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  List<TopicStat> _stats = [];
  List<StudyNote> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _stats = sortWeakestFirst(TopicStatsRepository(prefs).loadStats());
      _notes = NoteRepository(prefs).loadNotes();
      _loading = false;
    });
  }

  StudyNote? _noteForTopic(String topic) {
    for (final note in _notes) {
      if (note.content.toLowerCase().contains(topic.toLowerCase())) {
        return note;
      }
    }
    return null;
  }

  String _dateLabel(DateTime date) => '${date.day}/${date.month}/${date.year}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = AnalyticsSummary(_stats);
    return Scaffold(
      appBar: AppBar(title: const Text('Weak topics')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _stats.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No answers yet. Finish a quiz and this page will '
                      'show which topics you keep missing, weakest first.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${summary.overallAccuracyPercent}% overall accuracy',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontFeatures: AppTheme.tabular,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${summary.totalCorrect} right out of '
                              '${summary.totalAttempts} answers across '
                              '${summary.topicCount} '
                              'topic${summary.topicCount == 1 ? '' : 's'} · '
                              '${summary.weakCount} weak · '
                              '${summary.masteredCount} mastered',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textSecondary,
                                fontFeatures: AppTheme.tabular,
                              ),
                            ),
                            if (summary.weakest != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Start with “${summary.weakest!.topic}” — '
                                'your weakest topic right now.',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final stat in _stats)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        stat.topic,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ),
                                    if (stat.isMastered)
                                      const Chip(
                                        label: Text('Mastered'),
                                        visualDensity: VisualDensity.compact,
                                      )
                                    else if (stat.isWeak)
                                      const Chip(
                                        label: Text('Weak'),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${stat.accuracyPercent}%',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        fontFeatures: AppTheme.tabular,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    minHeight: 6,
                                    value: stat.accuracy,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${stat.correct} right · '
                                        '${stat.wrong} wrong · '
                                        'last practised '
                                        '${_dateLabel(stat.lastPractised)}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: AppTheme.textSecondary,
                                          fontFeatures: AppTheme.tabular,
                                        ),
                                      ),
                                    ),
                                    Builder(
                                      builder: (context) {
                                        final note =
                                            _noteForTopic(stat.topic);
                                        return OutlinedButton(
                                          onPressed: note == null
                                              ? null
                                              : () async {
                                                  await Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute<void>(
                                                      builder: (_) =>
                                                          QuizScreen(
                                                        note: note,
                                                        topic: stat.topic,
                                                      ),
                                                    ),
                                                  );
                                                  _load();
                                                },
                                          child: const Text('Practice'),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
