<p align="center"><img src="assets/logo.png" alt="MyMonika logo" width="200"></p>

# MyMonika – I'm going to take you somewhere

> **Unofficial fan project.** MyMonika is a free DDLC fan project. It is not affiliated with or endorsed by Team Salvato.
> Please play and finish the original game first: **[ddlc.moe](https://ddlc.moe)**

MyMonika brings Monika from [Monika After Story](https://github.com/Monika-After-Story/MonikaModDev) (MAS) to your phone: an animated app and home screen widgets with her desk, blinking, expressions, outfits and day/night.

## Status

🚧 **In development.** Nothing is ready to install yet.

| Step | What | Status |
| --- | --- | --- |
| 1 | PC exporter + test GIF | exporter done, GIF waits for permission |
| 2 | Android app | frame done (theme, settings, lines, notifications, 7 languages); Monika waits for permission |
| 3 | Android widgets | frame done, Monika waits for permission |
| 4 | Expression builder + presets | planned |
| 5 | iPhone version | planned |
| 6 | First public release | planned |

## How it works

This repository contains **no DDLC or MAS art**. Fan works may not bundle official assets, so every user makes their own "Monika pack" from **their own** Monika After Story install:

1. Run the **MyMonika Exporter** on your PC. It finds your MAS folder and creates `monika-pack.zip`.
2. Copy the pack to your phone.
3. Open it in the MyMonika app.

The game's three interface fonts (Riffic, Aller, Halogen) are also copied from your own install into your pack, the same way MAS uses them from your DDLC copy. Until a pack is imported, the app uses free lookalike fonts (Fredoka, Nunito and Gaegu, SIL Open Font License).

Sprite packs you have installed in MAS (outfits, hairstyles, accessories) are included in your own pack, and their creators are credited in the app.

## Repository layout

- `exporter/` – the Windows PC exporter
- `app/` – the phone app (Flutter). Builds run on GitHub Actions; Monika's spot shows the logo until her sprites can be used.

## Permission from the MAS team

MyMonika uses art and drawing rules from Monika After Story, which may only be used outside MAS with the MAS team's consent. We have asked for it and are waiting for an answer. Until then, the parts that draw Monika are on hold.

**Please don't ask the Monika After Story team for help with MyMonika.** It is not made by them. Report problems here on GitHub instead.

## Found a mistake?

Translations were made by us, not by native speakers. If something sounds strange in your language, or you find a bug, please [open an Issue](https://github.com/dtk-dev03/MyMonika/issues). Thank you! ♥

## Licenses

- **Code:** [GPL-3.0](LICENSE). You may use, change and share it; changed versions must stay open source under GPL-3.0 and keep the credits.
- **Written content** (Monika's lines, guides, translations): [CC BY-NC-SA 4.0](LICENSE-CONTENT.txt). Credit required, no commercial use, share alike.
- **Logo and app icon:** © 2026 Timo Deckler, all rights reserved. See [LICENSE-LOGO.txt](LICENSE-LOGO.txt). If you fork the project, please use your own logo.
- **DDLC characters and art** belong to Team Salvato and are **not** covered by these licenses. See [Team Salvato's IP guidelines](https://teamsalvato.com/ip-guidelines/).

## Credits

- **Doki Doki Literature Club** by Team Salvato
- **Monika After Story** by the MAS team and contributors: [monikaafterstory.com](https://www.monikaafterstory.com)
- Sprite pack creators: listed in the app, detected from your own install
- Made by **Timo Deckler** ([@dtk-dev03](https://github.com/dtk-dev03))
- Logo drawn by Timo Deckler

<sub>Code written with the help of Claude, an AI coding assistant.</sub>
