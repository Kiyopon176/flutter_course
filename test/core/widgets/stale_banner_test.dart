import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/widgets/stale_banner.dart';

void main() {
  final now = DateTime(2026, 11, 25, 12);

  test('says how old the cache is', () {
    expect(StaleBanner.ago(now, now), 'just now');
    expect(
      StaleBanner.ago(now.subtract(const Duration(minutes: 5)), now),
      '5 min ago',
    );
    expect(
      StaleBanner.ago(now.subtract(const Duration(hours: 2)), now),
      '2 h ago',
    );
    expect(
      StaleBanner.ago(now.subtract(const Duration(days: 3)), now),
      '3 d ago',
    );
  });

  testWidgets('renders the age in the banner', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: StaleBanner(
          savedAt: now.subtract(const Duration(hours: 2)),
          now: now,
        ),
      ),
    );
    expect(find.textContaining('saved 2 h ago'), findsOneWidget);
  });
}
