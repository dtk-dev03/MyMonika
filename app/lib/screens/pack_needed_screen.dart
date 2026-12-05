// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/ddlc_button.dart';
import '../widgets/polka_dots.dart';

/// Shown in the normal app until the user's Monika pack is imported.
/// Uses the phone's own font, because the game's fonts come from the pack.
class PackNeededScreen extends StatelessWidget {
  const PackNeededScreen({super.key});

  static const exporterUrl = 'https://github.com/dtk-dev03/MyMonika#how-it-works';

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = MmPalette.of(context);
    Widget step(int n, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: p.accent,
                child: Text('$n',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(text, style: TextStyle(color: p.text, fontSize: 16)),
              )),
            ],
          ),
        );

    return Scaffold(
      body: PolkaDotBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.asset('assets/logo.png', width: 110),
                  ),
                  const SizedBox(height: 16),
                  OutlinedLabel(t.gateTitle, size: 28),
                  const SizedBox(height: 16),
                  MmCard(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.gateBody,
                              style: TextStyle(
                                  color: p.text, fontSize: 16, height: 1.4)),
                          const SizedBox(height: 14),
                          step(1, t.gateStep1),
                          step(2, t.gateStep2),
                          step(3, t.gateStep3),
                        ],
                      ),
                    ),
                  ),
                  MmButton(
                    label: t.gateImport,
                    icon: Icons.folder_zip_outlined,
                    filled: true,
                    onPressed: () => ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(t.gateSoon))),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => launchUrl(Uri.parse(exporterUrl),
                        mode: LaunchMode.externalApplication),
                    icon: Icon(Icons.open_in_new, color: p.accent),
                    label: Text(t.gateExporterLink,
                        style: TextStyle(
                            color: p.accent,
                            decoration: TextDecoration.underline)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
