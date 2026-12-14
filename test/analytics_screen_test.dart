import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learnloop_ai/core/app_constants.dart';
import 'package:learnloop_ai/features/analytics/domain/topic_stats.dart';
import 'package:learnloop_ai/features/analytics/presentation/analytics_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('empty state explains how analytics fills up', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const MaterialApp(home: AnalyticsScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Weak topics'), findsOneWidget);
    expect(find.textContaining('No answers yet'), findsOneWidget);
  });

  testWidgets('shows weakest topic first with accuracy and practice',
      (tester) async {
    final stats = [
      TopicStat(topic: 'strong', attempts: 5, correct: 5),
      TopicStat(topic: 'osmosis', attempts: 4, correct: 1),
    ];
    SharedPreferences.setMockInitialValues({
      AppConstants.topicStatsStorageKey:
          jsonEncode(stats.map((s) => s.toJson()).toList()),
    });
    await tester.pumpWidget(
      const MaterialApp(home: AnalyticsScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('overall accuracy'), findsOneWidget);
    expect(find.text('osmosis'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    expect(find.text('Weak'), findsOneWidget);
    expect(find.text('Practice'), findsWidgets);
    // Weakest card sits above the strong one.
    expect(
      tester.getTopLeft(find.text('osmosis')).dy,
      lessThan(tester.getTopLeft(find.text('strong')).dy),
    );
  });
}
