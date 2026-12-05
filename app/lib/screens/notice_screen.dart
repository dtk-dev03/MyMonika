// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/ddlc_button.dart';
import '../widgets/polka_dots.dart';

/// Shown on first start, as asked by Team Salvato's fan guidelines.
class NoticeScreen extends StatelessWidget {
  const NoticeScreen({super.key, required this.onAccept});
  final VoidCallback onAccept;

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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.asset('assets/logo.png', width: 120),
                  ),
                  const SizedBox(height: 12),
                  OutlinedLabel(t.appTitle, size: 34),
                  Text(t.tagline,
                      style: const TextStyle(
                          color: MmColors.pink, fontStyle: FontStyle.italic)),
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
                    icon: const Icon(Icons.open_in_new, color: MmColors.pink),
                    label: Text(t.noticeLink,
                        style: const TextStyle(
                            color: MmColors.pink,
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
