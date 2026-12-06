// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/ddlc_button.dart';
import '../widgets/polka_dots.dart';

/// Shown on first start, as asked by Team Salvato's fan guidelines.
class NoticeScreen extends StatelessWidget {
  const NoticeScreen({
    super.key,
    required this.onAccept,
    required this.onLanguage,
  });
  final VoidCallback onAccept;

  /// The user picked a language (first screen asks right away).
  final ValueChanged<String> onLanguage;

  static const languageNames = {
    'en': 'English',
    'de': 'Deutsch',
    'zh': '中文',
    'ja': '日本語',
    'ko': '한국어',
    'es': 'Español',
    'fr': 'Français',
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: PolkaDotBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final e in languageNames.entries)
                        ChoiceChip(
                          label: Text(e.value),
                          selected:
                              Localizations.localeOf(context).languageCode ==
                                  e.key,
                          selectedColor: MmPalette.of(context).accentSoft,
                          onSelected: (_) => onLanguage(e.key),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.asset('assets/logo.png', width: 120),
                  ),
                  const SizedBox(height: 12),
                  OutlinedLabel(t.appTitle, size: 34),
                  Text(t.tagline,
                      style: TextStyle(
                          color: MmPalette.of(context).accent, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 24),
                  MmCard(
                    title: t.noticeTitle,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(t.noticeBody,
                          style: const TextStyle(height: 1.4)),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => launchUrl(Uri.parse('https://ddlc.moe'),
                        mode: LaunchMode.externalApplication),
                    icon: Icon(Icons.open_in_new, color: MmPalette.of(context).accent),
                    label: Text(t.noticeLink,
                        style: TextStyle(
                            color: MmPalette.of(context).accent,
                            decoration: TextDecoration.underline)),
                  ),
                  const SizedBox(height: 16),
                  MmButton(
                      label: t.noticeContinue, filled: true, onPressed: onAccept),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
