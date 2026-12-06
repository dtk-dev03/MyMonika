// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_state.dart';
import '../build_info.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/ddlc_button.dart';
import '../widgets/polka_dots.dart';

/// Version, days together, privacy promise and links.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.state});
  final AppState state;

  static const repo = 'https://github.com/dtk-dev03/MyMonika';

  void _go(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = MmPalette.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.about)),
      extendBodyBehindAppBar: true,
      body: PolkaDotBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset('assets/logo.png', width: 96),
                ),
              ),
              const SizedBox(height: 8),
              Center(child: OutlinedLabel(t.appTitle, size: 28)),
              FutureBuilder<PackageInfo>(
                future: PackageInfo.fromPlatform(),
                builder: (_, snap) => Text(
                  '${t.version} ${snap.data?.version ?? ''}${kTesting ? ' · Testing' : ''}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.muted),
                ),
              ),
              const SizedBox(height: 4),
              Text(t.daysTogether(state.daysTogether + 1),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.accent, fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),
              MmCard(
                title: t.privacyTitle,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(t.privacyBody, style: const TextStyle(height: 1.4)),
                ),
              ),
              MmCard(
                child: Column(children: [
                  ListTile(
                    leading: Icon(Icons.system_update_alt, color: p.accent),
                    title: Text(t.checkUpdates),
                    onTap: () => _go('$repo/releases'),
                  ),
                  ListTile(
                    leading: Icon(Icons.menu_book_outlined, color: p.accent),
                    title: Text(t.guide),
                    onTap: () => _go('$repo#readme'),
                  ),
                  ListTile(
                    leading: Icon(Icons.code, color: p.accent),
                    title: const Text('GitHub'),
                    onTap: () => _go(repo),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
