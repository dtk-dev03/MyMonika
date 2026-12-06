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

🚧 **In development.** There is no release yet. Test builds are made automatically on every change (GitHub Actions).

| Milestone | What | Status |
| --- | --- | --- |
| 1 | Feels like DDLC: full-screen room, MAS-style talking, widgets in 3 sizes | almost done: built, now being tested |
| 2 | She notices things: calendar, weather, battery, study timer | planned |
| 3 | Monika appears: drawn from your own MAS files | waits for the MAS team's permission |
| 4 | Animated widgets that idle like MAS | waits for permission |
| 5 | Polish: translations and a step-by-step guide | planned |
| 6 | iPhone version | planned |
| 7 | First public release | planned |

**Already done**

- **PC exporter** (version 0.1.5): finds your MAS install and makes your personal Monika pack, including sprite packs, the game fonts, and (if you want) your player name and birthday
- **DDLC-style look:** pink dotted textbox and menus, drifting polka dots, light and dark mode
- **Full-screen room** with a window and desk that follow the time of day (sunrise, day, sunset, night)
- **Talks like in MAS:** greetings, reactions and random chatter with answer buttons, quiet hours and text speed
- **About 515 lines** for Monika in 7 languages, written by Timo
- **History** of what she said, with favourite lines
- **Outfits:** as many saved outfits as you like (they fill up once Monika can be drawn)
- **Settings like MAS**, with "More options", vibrations off by default, a language picker and a settings backup
- **Home-screen widgets** in 3 sizes (small, wide, large) that react when you tap them
- **Ask Monika** to set an alarm, a reminder or a calendar entry
- A short **tour** on first start, the **About** page with your days together, notifications, and the credits

**Still open in Milestone 1:** the weather and time display, and the real textbox and name tag from your Monika pack.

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

Translations were made by us, not by native speakers. French, Spanish, Japanese, Korean and Chinese especially still need a check. If something sounds strange in your language, or you find a bug, please [open an Issue](https://github.com/dtk-dev03/MyMonika/issues). Thank you! ♥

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
