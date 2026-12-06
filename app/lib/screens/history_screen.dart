// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/polka_dots.dart';

/// Everything Monika said, newest first. A small heart keeps a line.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.state});
  final AppState state;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _onlyFavourites = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = MmPalette.of(context);
    final lang = Localizations.localeOf(context).toString();
    final all = widget.state.history;
    final shown = [
      for (var i = all.length - 1; i >= 0; i--)
        if (!_onlyFavourites || all[i].favourite) i,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(t.history),
        actions: [
          IconButton(
            tooltip: t.favourites,
            icon: Icon(_onlyFavourites ? Icons.favorite : Icons.favorite_border),
            onPressed: () => setState(() => _onlyFavourites = !_onlyFavourites),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: PolkaDotBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(t.daysTogether(widget.state.daysTogether + 1),
                  style: TextStyle(color: p.muted, fontSize: 13)),
            ),
            Expanded(
              child: shown.isEmpty
                  ? Center(
                      child: Text(
                          _onlyFavourites ? t.noFavourites : t.historyEmpty,
                          style: TextStyle(color: p.muted)))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                      itemCount: shown.length,
                      itemBuilder: (_, k) {
                        final i = shown[k];
                        final e = all[i];
                        return Card(
                          color: p.panel,
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(e.text),
                            subtitle: Text(
                                DateFormat.MMMd(lang).add_Hm().format(e.at),
                                style: TextStyle(color: p.muted, fontSize: 12)),
                            trailing: IconButton(
                              tooltip: t.favourites,
                              icon: Icon(
                                  e.favourite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: p.accent),
                              onPressed: () async {
                                await widget.state.toggleFavourite(i);
                                setState(() {});
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ]),
        ),
      ),
    );
  }
}
