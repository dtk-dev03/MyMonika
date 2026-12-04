# MyMonika Exporter

Makes your personal **Monika pack** from **your own** Monika After Story install. MyMonika ships no art, so every user creates their own pack.

## Use it (Windows)

1. Download `MyMonika-Exporter.exe` (from the Releases page once released; for now from the latest "Build exporter" run under **Actions**).
2. Double-click it. It searches for your MAS folder by itself. If it can't find it, click **Browse…** and pick the folder that contains `DDLC.exe`.
3. Keep **"Import my player name and birthday"** ticked if you want Monika to know them (they stay only in your own pack).
4. Click **Create my Monika pack**.
5. Copy `monika-pack.zip` to your phone (USB cable, Google Drive or email to yourself) and open it in the MyMonika app.

**Please don't share your pack.** It contains DDLC/MAS art, which fan projects may not redistribute.

## What goes into the pack

- `mod_assets/monika/`: all Monika layers, including installed sprite packs
- `mod_assets/location/spaceroom/`: the classroom for day, night, sunset, weather and holidays
- `mod_assets/sprite_map.json`: MAS's expression dictionary
- `manifest.json`: MAS version, all expression codes found in your MAS + submods, sprite items with their creators, and (optional) your player name and birthday
- Extra rooms from the Room Selection Pack, if installed

## Command line (for testing)

```
python -m mymonika_exporter --cli --mas "C:/path/to/DDLC" --out monika-pack.zip
```

`--no-player` skips the name/birthday import.
