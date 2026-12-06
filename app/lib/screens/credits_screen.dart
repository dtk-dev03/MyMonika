// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/ddlc_button.dart';
import '../widgets/polka_dots.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  Widget _link(BuildContext context, String text, String url) => ListTile(
        title: Text(text),
        trailing: Icon(Icons.open_in_new, color: MmPalette.of(context).accent, size: 20),
        onTap: () =>
            launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.credits)),
      extendBodyBehindAppBar: true,
      body: PolkaDotBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              MmCard(
                child: ListTile(
                  title: Text(t.creditsMadeBy,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(t.creditsMadeBySub),
                  trailing: Icon(Icons.open_in_new,
                      color: MmPalette.of(context).accent, size: 20),
                  onTap: () => launchUrl(Uri.parse('https://github.com/dtk-dev03'),
                      mode: LaunchMode.externalApplication),
                ),
              ),
              MmCard(
                child: Column(children: [
                  _link(context, t.creditsGame, 'https://ddlc.moe'),
                  _link(context, t.creditsMas, 'https://www.monikaafterstory.com'),
                ]),
              ),
              MmCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(t.creditsSpritePacks),
                ),
              ),
              Center(
                child: MmButton(
                  label: t.licenses,
                  icon: Icons.description_outlined,
                  onPressed: () => showLicensePage(
                    context: context,
                    applicationName: t.appTitle,
                    applicationLegalese:
                        '© 2026 Timo Deckler. Code: GPL-3.0. '
                        "Monika's lines: CC BY-NC-SA 4.0. Logo: all rights reserved.",
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
