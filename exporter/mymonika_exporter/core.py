"""
MyMonika Exporter - core logic.

Builds a personal "Monika pack" from the user's OWN Monika After Story
install. No art ships with MyMonika: Team Salvato's fan guidelines say
official assets must come from the player's local install.

GPL-3.0 - part of MyMonika (https://github.com/dtk-dev03/MyMonika)
"""

from __future__ import annotations

import datetime as _dt
import hashlib
import io
import json
import os
import pickle
import re
import string
import struct
import zipfile
import zlib
from dataclasses import dataclass, field
from pathlib import Path
from typing import Callable, Iterable, Optional

EXPORTER_VERSION = "0.1.5"
PACK_FORMAT = 1

# Folders (relative to the DDLC folder) that go into the pack.
PACK_DIRS = [
    "game/mod_assets/monika",            # all Monika layers + installed sprite packs
    "game/mod_assets/location/spaceroom",  # classroom: day/night/sunset, weather, decorations
]
PACK_FILES = [
    "game/mod_assets/sprite_map.json",   # expression code dictionary
]
OPTIONAL_DIRS = [
    "game/Submods/location_selector",    # extra rooms (Room Selection Pack), if installed
]
IMAGE_EXT = {".png", ".jpg", ".jpeg", ".webp"}
DATA_EXT = {".json"}

Progress = Callable[[str, float], None]


# --------------------------------------------------------------------------
# Finding and checking MAS
# --------------------------------------------------------------------------

def is_mas_folder(path: Path) -> bool:
    """True if `path` looks like a DDLC folder with Monika After Story installed."""
    path = Path(path)
    return (
        (path / "game" / "mod_assets" / "sprite_map.json").is_file()
        and (path / "game" / "mod_assets" / "monika").is_dir()
    )


def _candidate_roots() -> list[Path]:
    home = Path.home()
    roots = [
        home / "Documents", home / "Downloads", home / "Desktop",
        home / "OneDrive" / "Documents", home / "OneDrive" / "Dokumente",
        home / "OneDrive" / "Desktop",
        home / "Games", home,
    ]
    for drive in string.ascii_uppercase[2:8]:  # C: .. H:
        base = Path(f"{drive}:/")
        roots += [
            base / "Program Files (x86)" / "Steam" / "steamapps" / "common",
            base / "Program Files" / "Steam" / "steamapps" / "common",
            base / "SteamLibrary" / "steamapps" / "common",
            base / "Games",
        ]
    # Linux / macOS Steam
    roots += [
        home / ".steam" / "steam" / "steamapps" / "common",
        home / ".local" / "share" / "Steam" / "steamapps" / "common",
        home / "Library" / "Application Support" / "Steam" / "steamapps" / "common",
    ]
    return [r for r in roots if r.is_dir()]


def find_mas_installs(max_depth: int = 4) -> list[Path]:
    """Search the usual places for MAS installs. Returns a list (may be empty)."""
    found: list[Path] = []
    seen: set[str] = set()
    skip = {"node_modules", "AppData", "$Recycle.Bin", "Windows", ".git", "Library"}

    def walk(p: Path, depth: int) -> None:
        key = str(p).lower()
        if key in seen:
            return
        seen.add(key)
        if is_mas_folder(p):
            found.append(p)
            return
        if depth >= max_depth:
            return
        try:
            for child in p.iterdir():
                if child.is_dir() and child.name not in skip and not child.name.startswith("."):
                    walk(child, depth + 1)
        except (PermissionError, OSError):
            pass

    for root in _candidate_roots():
        walk(root, 0)
    return found


def mas_version(ddlc: Path) -> Optional[str]:
    """Read the MAS version from MAS's own log, if available."""
    log = Path(ddlc) / "log" / "mas_log.log"
    try:
        hits = re.findall(r"VERSION:\s*([0-9][0-9.]+)", log.read_text(errors="ignore"))
        return hits[-1] if hits else None
    except OSError:
        return None


# --------------------------------------------------------------------------
# Expression codes (port of MAS's sprite decoder)
# --------------------------------------------------------------------------

@dataclass
class SpriteMap:
    eyes: dict
    eyebrows: dict
    mouth: dict
    arms: dict
    sides: dict
    single: dict
    head: dict
    blush: dict
    tears: dict
    sweat: dict
    mod_map: dict

    @classmethod
    def load(cls, path: Path) -> "SpriteMap":
        j = json.loads(Path(path).read_text(encoding="utf-8"))
        return cls(j["eyes"], j["eyebrows"], j["mouth"], j["arms"], j["sides"],
                   j["single"], j["head"], j["blush"], j["tears"], j["sweat"],
                   j.get("MOD_MAP", {}))

    def decode(self, code: str) -> Optional[dict]:
        """Decode an expression code like '1eua' into its parts, or None if invalid.

        Mirrors MAS's parse_exp_to_kwargs: pose, eyes, eyebrows, then optional
        blush (b?), tears (t?) and sweat (sd?) parts, then the mouth.
        """
        code = code.replace("_static", "")
        if len(code) < 4:
            return None
        try:
            parts = {
                "pose": code[0],
                "arms": self.arms[code[0]],
                "eyes": self.eyes[code[1]],
                "eyebrows": self.eyebrows[code[2]],
                "mouth": self.mouth[code[-1]],
            }
        except KeyError:
            return None
        mid = code[3:-1]
        i = 0
        while i < len(mid):
            p = mid[i]
            if p == "b" and i + 1 < len(mid) and ("b" + mid[i + 1]) in self.blush:
                parts["blush"] = self.blush["b" + mid[i + 1]]
                i += 2
            elif p == "t" and i + 1 < len(mid) and ("t" + mid[i + 1]) in self.tears:
                parts["tears"] = self.tears["t" + mid[i + 1]]
                i += 2
            elif p == "s" and i + 2 < len(mid) and mid[i + 1] == "d" and ("sd" + mid[i + 2]) in self.sweat:
                parts["sweat"] = self.sweat["sd" + mid[i + 2]]
                i += 3
            else:
                return None
        return parts


_CODE_RE = re.compile(rb"(?<![A-Za-z0-9_])([1-7][a-z]{3,12})(?![A-Za-z0-9_])")


def _rpyc_payload(data: bytes) -> bytes:
    """Return the decompressed script data of a Ren'Py .rpyc file."""
    if data.startswith(b"RENPY RPC2"):
        pos = 10
        while pos + 12 <= len(data):
            slot, start, length = struct.unpack("<III", data[pos:pos + 12])
            pos += 12
            if slot == 0:
                break
            if slot == 1:
                return zlib.decompress(data[start:start + length])
        return b""
    try:
        return zlib.decompress(data)
    except zlib.error:
        return b""


def collect_expression_codes(ddlc: Path, smap: SpriteMap) -> dict[str, int]:
    """Find every expression code MAS and its submods use, with how often.

    Reads the user's own compiled MAS scripts (.rpyc) and submod scripts (.rpy).
    Only codes that MAS's own decoder rules accept are kept.
    """
    counts: dict[str, int] = {}
    game = Path(ddlc) / "game"
    files = list(game.glob("*.rpyc")) + list((game / "Submods").rglob("*.rpy")) if (game / "Submods").is_dir() else list(game.glob("*.rpyc"))
    for f in files:
        try:
            raw = f.read_bytes()
        except OSError:
            continue
        blob = _rpyc_payload(raw) if f.suffix == ".rpyc" else raw
        for m in _CODE_RE.finditer(blob):
            code = m.group(1).decode("ascii")
            if smap.decode(code):
                counts[code] = counts.get(code, 0) + 1
    return dict(sorted(counts.items(), key=lambda kv: (-kv[1], kv[0])))


# --------------------------------------------------------------------------
# Sprite packs and credits
# --------------------------------------------------------------------------

# Creator name guessed from the sprite id prefix when the JSON names nobody.
KNOWN_CREATORS = {
    "briaryoung": "briaryoung", "orcaramelo": "Orcaramelo", "finale": "Finale",
    "velius94": "Velius94", "multimokia": "multimokia", "mayjay": "mayday-mayjay",
    "hatana": "Hatana", "mocca": "Mocca_bun", "sirnimblybottoms": "Sirnimblybottoms",
    "anonymioo": "Anonymioo", "bellmandi86": "bellmandi86", "lanvallime": "LanvalLime",
    "retro": "retrolovania", "echo": "Echo", "jmo": "JMO", "trilasent": "Trilasent",
    "historyvariety": "HistoryVariety", "gt": "geneTechnician",
}


@dataclass
class SpriteItem:
    id: str
    type: str          # "acs" | "hair" | "clothes"
    name: str
    creator: Optional[str]
    json_file: str


def read_sprite_items(ddlc: Path) -> list[SpriteItem]:
    """Read the sprite JSON files MAS uses for installed sprite packs."""
    items: list[SpriteItem] = []
    jdir = Path(ddlc) / "game" / "mod_assets" / "monika" / "j"
    types = {0: "acs", 1: "hair", 2: "clothes"}
    for f in sorted(jdir.glob("*.json")):
        try:
            j = json.loads(f.read_text(encoding="utf-8", errors="ignore"))
        except (OSError, ValueError):
            continue
        sid = j.get("name") or f.stem
        creator = j.get("author") or j.get("creator")
        if not creator:
            prefix = sid.split("_", 1)[0].lower()
            creator = KNOWN_CREATORS.get(prefix)
        items.append(SpriteItem(
            id=sid,
            type=types.get(j.get("type"), "unknown"),
            name=j.get("select_info", {}).get("display_name") or sid.replace("_", " "),
            creator=creator,
            json_file=f"game/mod_assets/monika/j/{f.name}",
        ))
    return items


# --------------------------------------------------------------------------
# Player name + birthday from MAS's save (opt-in)
# --------------------------------------------------------------------------

def persistent_candidates() -> list[Path]:
    out = []
    appdata = os.environ.get("APPDATA")
    if appdata:
        out.append(Path(appdata) / "RenPy" / "Monika After Story" / "persistent")
    home = Path.home()
    out += [
        home / ".renpy" / "Monika After Story" / "persistent",
        home / "Library" / "RenPy" / "Monika After Story" / "persistent",
    ]
    return [p for p in out if p.is_file()]


class _Stub:
    """Stand-in for Ren'Py classes so a save can be read without Ren'Py."""
    def __init__(self, *a, **k):
        pass

    def __setstate__(self, state):
        if isinstance(state, tuple) and len(state) == 2:
            state = {**(state[0] or {}), **(state[1] or {})}
        if isinstance(state, dict):
            self.__dict__.update({(k.decode() if isinstance(k, bytes) else k): v for k, v in state.items()})


class _StubDict(dict):
    def __setstate__(self, state):
        if isinstance(state, dict):
            self.__dict__.update(state)


class _StubList(list):
    def __setstate__(self, state):
        pass


class _StubSet(set):
    def __setstate__(self, state):
        pass


class _SafeUnpickler(pickle.Unpickler):
    """Only builds plain data: never runs code from the save file."""
    SAFE = {
        ("datetime", "date"), ("datetime", "datetime"), ("datetime", "time"),
        ("datetime", "timedelta"), ("__builtin__", "set"), ("builtins", "set"),
        ("__builtin__", "frozenset"), ("builtins", "frozenset"),
        ("collections", "OrderedDict"), ("collections", "defaultdict"),
        ("copy_reg", "_reconstructor"), ("copyreg", "_reconstructor"),
        ("__builtin__", "object"), ("builtins", "object"),
    }

    def find_class(self, module, name):
        if (module, name) in self.SAFE:
            mod = {"__builtin__": "builtins", "copy_reg": "copyreg"}.get(module, module)
            return getattr(__import__(mod), name)
        lname = name.lower()
        if "dict" in lname:
            return type(name, (_StubDict,), {})
        if "list" in lname:
            return type(name, (_StubList,), {})
        if "set" in lname:
            return type(name, (_StubSet,), {})
        return type(name, (_Stub,), {})


def read_player_info(persistent_file: Path) -> dict:
    """Return {'name': str|None, 'birthday': 'YYYY-MM-DD'|None} from a MAS save."""
    data = zlib.decompress(Path(persistent_file).read_bytes())
    obj = _SafeUnpickler(io.BytesIO(data), encoding="latin1").load()
    d = getattr(obj, "__dict__", {}) or {}
    name = d.get("playername") or None
    bday = d.get("_mas_player_bday")
    if isinstance(bday, (_dt.date, _dt.datetime)):
        bday = bday.strftime("%Y-%m-%d")
    else:
        bday = None
    if isinstance(name, bytes):
        name = name.decode("utf-8", "ignore")
    return {"name": name, "birthday": bday}


# --------------------------------------------------------------------------
# Building the pack
# --------------------------------------------------------------------------

@dataclass
class PackResult:
    path: Path
    files: int
    bytes: int
    codes: int
    sprite_items: int
    creators: list[str] = field(default_factory=list)
    player: Optional[dict] = None


# The three interface fonts the game uses. They live inside DDLC's own
# fonts.rpa archive; we copy them from the user's own install into their
# personal pack, the same way MAS uses them from the user's DDLC copy.
GAME_FONTS = {
    "gui/font/RifficFree-Bold.ttf": "title",   # menus and name tags
    "gui/font/Aller_Rg.ttf": "text",           # dialogue
    "gui/font/Halogen.ttf": "hand",            # settings options
}


class _IndexUnpickler(pickle.Unpickler):
    """An RPA index only holds dicts, lists, tuples, strings and numbers."""

    _ALLOWED = {("__builtin__", "bytes"), ("builtins", "bytes"), ("_codecs", "encode")}

    def find_class(self, module, name):
        if (module, name) in self._ALLOWED:
            return super().find_class(module, name)
        raise pickle.UnpicklingError(f"unexpected object in archive index: {module}.{name}")


def read_game_fonts(ddlc: Path) -> dict[str, bytes]:
    """Return {pack path: font bytes} for the game's interface fonts.

    Reads DDLC's fonts.rpa (Ren'Py archive, RPA-3.0) without extracting
    anything else. Missing archive or fonts are skipped quietly.
    """
    rpa = Path(ddlc) / "game" / "fonts.rpa"
    out: dict[str, bytes] = {}
    if not rpa.is_file():
        return out
    try:
        with rpa.open("rb") as f:
            header = f.readline().decode("ascii", "replace").split()
            if not header or header[0] != "RPA-3.0":
                return out
            offset, key = int(header[1], 16), int(header[2], 16)
            f.seek(offset)
            index = _IndexUnpickler(io.BytesIO(zlib.decompress(f.read())),
                                   encoding="bytes").load()
            for name, entries in index.items():
                name = name.decode() if isinstance(name, bytes) else name
                if name not in GAME_FONTS:
                    continue
                start, length = entries[0][0] ^ key, entries[0][1] ^ key
                prefix = entries[0][2] if len(entries[0]) > 2 else b""
                prefix = prefix.encode("latin-1") if isinstance(prefix, str) else prefix
                f.seek(start)
                data = prefix + f.read(length - len(prefix))
                out["assets/fonts/" + Path(name).name] = data
    except Exception:
        return {}
    return out


def _iter_pack_files(ddlc: Path) -> Iterable[tuple[Path, str]]:
    ddlc = Path(ddlc)
    for rel in PACK_FILES:
        p = ddlc / rel
        if p.is_file():
            yield p, rel
    for rel in PACK_DIRS + OPTIONAL_DIRS:
        base = ddlc / rel
        if not base.is_dir():
            continue
        for p in sorted(base.rglob("*")):
            if p.is_file() and p.suffix.lower() in IMAGE_EXT | DATA_EXT:
                yield p, p.relative_to(ddlc).as_posix()


def build_pack(ddlc: Path, out_file: Path, player: Optional[dict] = None,
               progress: Optional[Progress] = None) -> PackResult:
    """Create the personal Monika pack zip from the user's own MAS install."""
    ddlc = Path(ddlc)
    if not is_mas_folder(ddlc):
        raise ValueError("This folder does not contain Monika After Story.")
    report = progress or (lambda msg, frac: None)

    report("Reading the expression dictionary…", 0.02)
    smap = SpriteMap.load(ddlc / "game" / "mod_assets" / "sprite_map.json")
    report("Finding Monika's expressions…", 0.05)
    codes = collect_expression_codes(ddlc, smap)
    report("Reading sprite packs…", 0.10)
    items = read_sprite_items(ddlc)
    creators = sorted({i.creator for i in items if i.creator}, key=str.lower)

    files = list(_iter_pack_files(ddlc))
    out_file = Path(out_file)
    out_file.parent.mkdir(parents=True, exist_ok=True)
    tmp = out_file.with_suffix(out_file.suffix + ".part")
    total_bytes = 0
    index = []
    with zipfile.ZipFile(tmp, "w", compression=zipfile.ZIP_STORED) as z:
        for n, (src, rel) in enumerate(files, 1):
            data = src.read_bytes()
            total_bytes += len(data)
            arc = "assets/" + rel.removeprefix("game/")
            # PNGs are already compressed; JSON gets deflated.
            ctype = zipfile.ZIP_DEFLATED if src.suffix.lower() in DATA_EXT else zipfile.ZIP_STORED
            z.writestr(arc, data, compress_type=ctype)
            index.append({"path": arc, "size": len(data),
                          "sha1": hashlib.sha1(data).hexdigest()})
            if n % 50 == 0 or n == len(files):
                report(f"Packing files… {n}/{len(files)}", 0.10 + 0.85 * n / max(1, len(files)))

        report("Copying the game's fonts…", 0.96)
        fonts = read_game_fonts(ddlc)
        for arc, data in fonts.items():
            z.writestr(arc, data, compress_type=zipfile.ZIP_DEFLATED)
            index.append({"path": arc, "size": len(data),
                          "sha1": hashlib.sha1(data).hexdigest()})

        manifest = {
            "format": PACK_FORMAT,
            "fonts": {Path(a).name: GAME_FONTS["gui/font/" + Path(a).name] for a in fonts},
            "exporter": EXPORTER_VERSION,
            "created": _dt.datetime.now().isoformat(timespec="seconds"),
            "mas_version": mas_version(ddlc),
            "notice": ("Personal pack made from the user's own Monika After Story install. "
                       "Do not share: it contains Team Salvato / MAS art."),
            "expression_codes": codes,
            "sprite_items": [i.__dict__ for i in items],
            "creators": creators,
            "player": player,
            "files": index,
        }
        z.writestr("manifest.json", json.dumps(manifest, indent=1, ensure_ascii=False),
                   compress_type=zipfile.ZIP_DEFLATED)
    os.replace(tmp, out_file)
    report("Done!", 1.0)
    return PackResult(out_file, len(files), total_bytes, len(codes), len(items), creators, player)
