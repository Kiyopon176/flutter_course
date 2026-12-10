import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens https:, mailto: or tel: outside the app. launchUrl returns false
/// when nothing can handle the link — that bool is checked, never ignored
/// (R27).
Future<void> openLink(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened) {
    messenger.showSnackBar(
      SnackBar(content: Text('No app on this phone can open $uri')),
    );
  }
}
