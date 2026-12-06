// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/ddlc_button.dart';
import '../widgets/polka_dots.dart';

/// Saved outfits, as many as you like. The clothes themselves are added
/// once Monika's sprites can be used.
class OutfitsScreen extends StatefulWidget {
  const OutfitsScreen({super.key, required this.state});
  final AppState state;

  @override
  State<OutfitsScreen> createState() => _OutfitsScreenState();
}

class _OutfitsScreenState extends State<OutfitsScreen> {
  AppState get s => widget.state;

  Future<String?> _askName(String initial) async {
    final t = AppLocalizations.of(context);
    final c = TextEditingController(text: initial);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.outfitName),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, c.text), child: Text(t.save)),
        ],
      ),
    );
    c.dispose();
    return (name == null || name.trim().isEmpty) ? null : name;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = MmPalette.of(context);
    final list = s.outfits;
    return Scaffold(
      appBar: AppBar(title: Text(t.outfits)),
      extendBodyBehindAppBar: true,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: p.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(t.newOutfit),
        onPressed: () async {
          final n = await _askName('${t.outfits} ${list.length + 1}');
          if (n != null) {
            await s.addOutfit(n);
            setState(() {});
          }
        },
      ),
      body: PolkaDotBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              if (list.isEmpty)
                MmCard(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(t.noOutfits, style: TextStyle(color: p.muted)),
                  ),
                ),
              for (var i = 0; i < list.length; i++)
                Card(
                  color: p.panel,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(Icons.checkroom, color: p.accent),
                    title: Text(list[i]),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) async {
                        if (v == 'rename') {
                          final n = await _askName(list[i]);
                          if (n != null) await s.renameOutfit(i, n);
                        } else {
                          await s.deleteOutfit(i);
                        }
                        setState(() {});
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'rename', child: Text(t.rename)),
                        PopupMenuItem(value: 'delete', child: Text(t.delete)),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Text(t.outfitsLater,
                  style: TextStyle(fontSize: 13, color: p.muted)),
            ],
          ),
        ),
      ),
    );
  }
}
