<p align="center"><img src="assets/logo.png" alt="MyMonika logo" width="200"></p>

# MyMonika – I'm going to take you somewhere

> **Unofficial fan project.** MyMonika is a free DDLC fan project. It is not affiliated with or endorsed by Team Salvato.
> Please play and finish the original game first: **[ddlc.moe](https://ddlc.moe)**

MyMonika brings Monika from [Monika After Story](https://github.com/Monika-After-Story/MonikaModDev) (MAS) to your phone. She sits at her desk on your home screen and idles like in MAS: blinking, changing expressions and poses, and saying something now and then.

## What it will do

- **Home-screen widgets** in three sizes, from a small one with just Monika to a big one with her room and textbox
- **An app that feels like DDLC:** her room fills the screen, with the familiar pink textbox and menus
- **Talks like in MAS:** greetings, reactions, random chatter (you choose how often) and quiet hours
- **Notices your day:** time of day, birthdays, holidays, and later your calendar, weather and battery
- **Outfits and expressions** from your own MAS install, including your sprite packs (creators are credited automatically)
- **Light and dark mode**, 7 languages, and a privacy promise: nothing leaves your phone

## Status

🚧 **In development.** Nothing is ready to install yet.

| Milestone | What | Status |
| --- | --- | --- |
| 1 | Feels like DDLC: full-screen room, MAS-style talking, widgets in 3 sizes | in progress |
| 2 | She notices things: calendar, weather, battery, study timer | planned |
| 3 | Monika appears: drawn from your own MAS files | waits for the MAS team's permission |
| 4 | Animated widgets that idle like MAS | waits for permission |
| 5 | Polish: translations and a step-by-step guide | planned |
| 6 | iPhone version | planned |
| 7 | First public release | planned |

Already done: the PC exporter (makes your personal Monika pack), the app frame with DDLC-style look, light/dark mode, Monika's lines, notifications and 7 languages.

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
