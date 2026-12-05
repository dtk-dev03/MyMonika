// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/ddlc_button.dart';
import '../widgets/polka_dots.dart';

/// Outfit slots and expression presets. The slots can already be named;
/// the actual clothes and expressions are added with Monika's sprites.
class OutfitsScreen extends StatefulWidget {
  const OutfitsScreen({super.key, required this.state});
  final AppState state;

  @override
  State<OutfitsScreen> createState() => _OutfitsScreenState();
}

class _OutfitsScreenState extends State<OutfitsScreen> {
  AppState get s => widget.state;

  Future<void> _editSlot(int i) async {
    final t = AppLocalizations.of(context);
    final c = TextEditingController(text: s.outfitSlots[i]);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.saveOutfit),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: InputDecoration(labelText: t.outfitName),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, ''), child: Text(t.clear)),
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(t.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, c.text), child: Text(t.save)),
        ],
      ),
    );
    c.dispose();
    if (name != null) {
      await s.setOutfitSlot(i, name);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final slots = s.outfitSlots;
    final presets = s.presets;
    return Scaffold(
      appBar: AppBar(title: Text(t.outfits)),
      extendBodyBehindAppBar: true,
      body: PolkaDotBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              MmCard(
                title: t.outfitSlots,
                child: Column(children: [
                  for (var i = 0; i < slots.length; i++)
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: MmPalette.of(context).accentSoft,
                        child: Text('${i + 1}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900)),
                      ),
                      title: Text(slots[i].isEmpty ? t.emptySlot : slots[i],
                          style: TextStyle(
                              color: slots[i].isEmpty ? MmPalette.of(context).muted : null)),
                      trailing:
                          Icon(Icons.edit_outlined, color: MmPalette.of(context).accent),
                      onTap: () => _editSlot(i),
                    ),
                ]),
              ),
              MmCard(
                title: t.presets,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (presets.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Text(t.noPresets,
                            style: TextStyle(color: MmPalette.of(context).muted)),
                      ),
                    for (final e in presets.entries)
                      ListTile(
                        title: Text(e.key),
                        subtitle: Text(e.value),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            await s.deletePreset(e.key);
                            setState(() {});
                          },
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(t.presetsLater,
                          style: const TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
