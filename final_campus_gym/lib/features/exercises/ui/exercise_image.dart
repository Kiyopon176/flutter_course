import 'package:flutter/material.dart';

/// The exercise picture, or an icon when wger has none or it fails to load.
class ExerciseImage extends StatelessWidget {
  const ExerciseImage({super.key, required this.url, this.size = 56});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: size,
      height: size,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(Icons.fitness_center, size: size * 0.45),
    );
    return switch (url) {
      final String src => Image.network(
        src,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => placeholder,
      ),
      null => placeholder,
    };
  }
}
