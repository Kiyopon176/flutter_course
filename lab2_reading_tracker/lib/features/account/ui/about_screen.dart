import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/env.dart';

/// Version, build mode, environment and hosts, licences (R41).
///
/// The PackageInfo future is created once in State — never in build(),
/// where every rebuild would start a new one.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  static String get buildMode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final info = snapshot.data;
          return ListView(
            children: [
              ListTile(
                title: const Text('Version'),
                subtitle: Text(
                  info == null ? '…' : '${info.version} (${info.buildNumber})',
                ),
              ),
              ListTile(
                title: const Text('Build mode'),
                subtitle: Text(AboutScreen.buildMode),
              ),
              const ListTile(
                title: Text('Environment'),
                subtitle: Text(Env.name),
              ),
              const ListTile(
                title: Text('Catalogue host'),
                subtitle: Text(Env.catalogueHost),
              ),
              const ListTile(
                title: Text('Shelf host'),
                subtitle: Text(
                  Env.useFakes ? 'fakes (no network)' : Env.shelfHost,
                ),
              ),
              ListTile(
                title: const Text('Licences'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Shelf Life',
                  applicationVersion: info?.version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
