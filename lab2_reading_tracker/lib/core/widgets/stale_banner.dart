import 'package:flutter/material.dart';

/// Shown above data that came from the cache because the network failed.
/// Only then — fresh data never shows it (R30).
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.savedAt, this.now});

  final DateTime savedAt;

  /// Injectable for tests; defaults to the clock.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(Icons.cloud_off, size: 18, color: scheme.onTertiaryContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Offline — showing results saved '
                '${ago(savedAt, now ?? DateTime.now())}',
                style: TextStyle(color: scheme.onTertiaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "just now", "5 min ago", "2 h ago", "3 d ago".
  static String ago(DateTime then, DateTime now) {
    final diff = now.difference(then);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes} min ago';
    if (diff.inDays < 1) return '${diff.inHours} h ago';
    return '${diff.inDays} d ago';
  }
}
