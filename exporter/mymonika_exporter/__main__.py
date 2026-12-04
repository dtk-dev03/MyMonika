"""
MyMonika Exporter entry point.

  Double-click / no arguments  -> opens the window
  --cli                        -> command line, e.g. for testing:
      python -m mymonika_exporter --cli --mas "C:/Games/DDLC" --out pack.zip

GPL-3.0 - part of MyMonika (https://github.com/dtk-dev03/MyMonika)
"""

import argparse
import sys
from pathlib import Path


def cli(argv: list[str]) -> int:
    from . import core

    ap = argparse.ArgumentParser(prog="mymonika-exporter")
    ap.add_argument("--cli", action="store_true")
    ap.add_argument("--mas", help="DDLC folder with MAS (default: search)")
    ap.add_argument("--out", default="monika-pack.zip")
    ap.add_argument("--persistent", help="MAS save file to read name/birthday from")
    ap.add_argument("--no-player", action="store_true", help="don't import name/birthday")
    a = ap.parse_args(argv)

    mas = Path(a.mas) if a.mas else None
    if mas is None:
        found = core.find_mas_installs()
        if not found:
            print("Couldn't find Monika After Story. Use --mas <folder>.")
            return 1
        mas = found[0]
    print(f"MAS folder: {mas} (version {core.mas_version(mas) or 'unknown'})")

    player = None
    if not a.no_player:
        cands = [Path(a.persistent)] if a.persistent else core.persistent_candidates()
        for c in cands:
            try:
                player = core.read_player_info(c)
                break
            except Exception as e:
                print(f"Couldn't read {c}: {e}")

    res = core.build_pack(mas, Path(a.out), player=player,
                          progress=lambda m, f: print(f"[{f:4.0%}] {m}"))
    print(f"Pack: {res.path}  files={res.files}  MB={res.bytes / 1e6:.1f}  "
          f"codes={res.codes}  sprite_items={res.sprite_items}")
    print(f"Creators: {', '.join(res.creators) or '-'}")
    print(f"Player: {res.player}")
    return 0


def main() -> None:
    if "--cli" in sys.argv[1:]:
        sys.exit(cli(sys.argv[1:]))
    from .gui import main as gui_main
    gui_main()


if __name__ == "__main__":
    main()
