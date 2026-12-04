"""
MyMonika Exporter - simple window for beginners.

GPL-3.0 - part of MyMonika (https://github.com/dtk-dev03/MyMonika)
"""

from __future__ import annotations

import threading
import tkinter as tk
import webbrowser
from pathlib import Path
from tkinter import filedialog, messagebox, ttk

from . import core

PINK = "#ffbde1"
DARK = "#b3216e"
NOTICE = ("MyMonika is an unofficial DDLC fan project, not affiliated with Team Salvato.\n"
          "Please play and finish the original game first.")


def real_desktop() -> Path | None:
    """The desktop folder Windows really shows (also when it lives in OneDrive)."""
    try:
        import ctypes
        from ctypes import wintypes
        buf = ctypes.create_unicode_buffer(wintypes.MAX_PATH)
        # CSIDL_DESKTOPDIRECTORY = 0x10
        if ctypes.windll.shell32.SHGetFolderPathW(None, 0x10, None, 0, buf) == 0 and buf.value:
            return Path(buf.value)
    except Exception:
        pass
    return None


def default_output() -> Path:
    for base in (real_desktop(), Path.home() / "OneDrive" / "Desktop", Path.home() / "Desktop",
                 Path.home() / "Documents", Path.home()):
        if base and base.is_dir():
            return base / "monika-pack.zip"
    return Path("monika-pack.zip").resolve()


class App(tk.Tk):
    def __init__(self) -> None:
        super().__init__()
        self.title(f"MyMonika Exporter {core.EXPORTER_VERSION}")
        self.geometry("640x640")
        self.minsize(580, 600)
        self.configure(bg="white")

        self.mas_path = tk.StringVar()
        self.out_path = tk.StringVar(value=str(default_output()))
        self.import_player = tk.BooleanVar(value=True)
        self.status = tk.StringVar(value="")

        header = tk.Frame(self, bg=PINK)
        header.pack(fill="x")
        tk.Label(header, text="MyMonika", font=("Segoe UI", 20, "bold"),
                 bg=PINK, fg=DARK).pack(anchor="w", padx=16, pady=(12, 0))
        tk.Label(header, text="I'm going to take you somewhere.", font=("Segoe UI", 11, "italic"),
                 bg=PINK, fg=DARK).pack(anchor="w", padx=16, pady=(0, 12))

        body = self.body = tk.Frame(self, bg="white")
        body.pack(fill="both", expand=True, padx=16, pady=12)

        notice = tk.Label(body, text=NOTICE, justify="left", bg="white", fg="#555")
        notice.pack(anchor="w")
        link = tk.Label(body, text="ddlc.moe", fg="#1a5fb4", bg="white", cursor="hand2",
                        font=("Segoe UI", 9, "underline"))
        link.pack(anchor="w", pady=(0, 12))
        link.bind("<Button-1>", lambda e: webbrowser.open("https://ddlc.moe"))

        # Step 1
        tk.Label(body, text="1. Your Monika After Story folder", font=("Segoe UI", 11, "bold"),
                 bg="white").pack(anchor="w")
        row = tk.Frame(body, bg="white")
        row.pack(fill="x", pady=4)
        ttk.Entry(row, textvariable=self.mas_path).pack(side="left", fill="x", expand=True)
        ttk.Button(row, text="Browse…", command=self.browse_mas).pack(side="left", padx=4)
        self.mas_check = tk.Label(body, text="Searching…", bg="white", fg="#555")
        self.mas_check.pack(anchor="w", pady=(0, 10))

        # Step 2
        tk.Label(body, text="2. Options", font=("Segoe UI", 11, "bold"), bg="white").pack(anchor="w")
        ttk.Checkbutton(body, variable=self.import_player,
                        text="Import my player name and birthday from MAS "
                             "(stays only in your own pack)").pack(anchor="w", pady=4)

        # Step 3
        tk.Label(body, text="3. Where to save the pack", font=("Segoe UI", 11, "bold"),
                 bg="white").pack(anchor="w", pady=(8, 0))
        row2 = tk.Frame(body, bg="white")
        row2.pack(fill="x", pady=4)
        ttk.Entry(row2, textvariable=self.out_path).pack(side="left", fill="x", expand=True)
        ttk.Button(row2, text="Change…", command=self.browse_out).pack(side="left", padx=4)

        self.go = ttk.Button(body, text="Create my Monika pack", command=self.start)
        self.go.pack(pady=(14, 6), ipadx=12, ipady=4)
        self.bar = ttk.Progressbar(body, mode="determinate", maximum=1.0)
        self.bar.pack(fill="x")
        tk.Label(body, textvariable=self.status, bg="white", fg="#333", justify="left",
                 wraplength=580).pack(anchor="w", pady=6)
        self.open_btn = ttk.Button(body, text="Show the pack in its folder", command=self.show_pack)
        # Close button: only shown once the pack is done
        self.close_bar = tk.Frame(self, bg="white")
        self.close_btn = ttk.Button(self.close_bar, text="Close", command=self.destroy)
        self.close_btn.pack(side="right", padx=16, pady=12, ipadx=16, ipady=2)

        self.after(100, self.auto_find)

    # -- finding MAS -------------------------------------------------------
    def auto_find(self) -> None:
        def work():
            found = core.find_mas_installs()
            self.after(0, lambda: self.found(found))
        threading.Thread(target=work, daemon=True).start()

    def found(self, found: list[Path]) -> None:
        if found:
            self.mas_path.set(str(found[0]))
            self.check_mas()
        else:
            self.mas_check.config(text="✗ Couldn't find MAS automatically. Click \"Browse…\" and "
                                       "pick the folder that contains DDLC.exe.", fg="#b00")

    def browse_mas(self) -> None:
        d = filedialog.askdirectory(title="Pick the folder that contains DDLC.exe")
        if d:
            self.mas_path.set(d)
            self.check_mas()

    def check_mas(self) -> bool:
        p = Path(self.mas_path.get())
        if core.is_mas_folder(p):
            v = core.mas_version(p)
            self.mas_check.config(text=f"✓ Monika found" + (f" (MAS {v})" if v else ""), fg="#1b7f3b")
            return True
        self.mas_check.config(text="✗ This folder doesn't contain Monika After Story. "
                                   "Pick the folder that contains DDLC.exe.", fg="#b00")
        return False

    def browse_out(self) -> None:
        f = filedialog.asksaveasfilename(title="Save the Monika pack as", defaultextension=".zip",
                                         initialfile="monika-pack.zip",
                                         filetypes=[("Monika pack", "*.zip")])
        if f:
            self.out_path.set(f)

    # -- building ----------------------------------------------------------
    def start(self) -> None:
        if not self.check_mas():
            return
        self.go.state(["disabled"])
        mas, out, want_player = Path(self.mas_path.get()), Path(self.out_path.get()), self.import_player.get()

        def progress(msg: str, frac: float) -> None:
            self.after(0, lambda: (self.status.set(msg), self.bar.configure(value=frac)))

        def work():
            try:
                player = None
                if want_player:
                    for cand in core.persistent_candidates():
                        try:
                            player = core.read_player_info(cand)
                            break
                        except Exception:
                            continue
                res = core.build_pack(mas, out, player=player, progress=progress)
                self.after(0, lambda: self.done(res, want_player))
            except Exception as e:  # show any problem in plain words
                self.after(0, lambda: self.failed(e))

        threading.Thread(target=work, daemon=True).start()

    def done(self, res: core.PackResult, wanted_player: bool) -> None:
        self.go.state(["!disabled"])
        mb = res.bytes / 1_000_000
        lines = [f"✓ All done! You can close this window now. Your pack: {res.path}",
                 f"{res.files} files ({mb:.0f} MB), {res.codes} expressions, "
                 f"{res.sprite_items} outfits/hairstyles/accessories."]
        if wanted_player:
            p = res.player or {}
            if p.get("name") or p.get("birthday"):
                lines.append(f"Imported: name {p.get('name') or '—'}, birthday {p.get('birthday') or '—'}.")
            else:
                lines.append("Couldn't find your name/birthday in MAS. You can enter them in the app.")
        lines.append("Next: copy the file to your phone (USB cable, Google Drive or email to "
                     "yourself) and open it in the MyMonika app. Please don't share the pack: "
                     "it contains DDLC/MAS art.")
        self.status.set("\n".join(lines))
        self.bar.configure(value=1.0)
        self.open_btn.pack(pady=(4, 0))
        self.close_bar.pack(side="bottom", fill="x", before=self.body)
        messagebox.showinfo("MyMonika Exporter",
                            "All done! Your Monika pack is ready.\n\n" + str(res.path) +
                            "\n\nCopy it to your phone and open it in the MyMonika app.\n\nYou can close this window now.")

    def show_pack(self) -> None:
        import os, subprocess, sys
        p = Path(self.out_path.get())
        if sys.platform.startswith("win"):
            subprocess.Popen(["explorer", "/select,", str(p)])
        elif sys.platform == "darwin":
            subprocess.Popen(["open", "-R", str(p)])
        else:
            subprocess.Popen(["xdg-open", str(p.parent)])

    def failed(self, e: Exception) -> None:
        self.go.state(["!disabled"])
        self.status.set(f"✗ Something went wrong: {e}")
        messagebox.showerror("MyMonika Exporter",
                             f"Something went wrong:\n\n{e}\n\nPlease report it as an Issue on GitHub.")


def main() -> None:
    App().mainloop()


if __name__ == "__main__":
    main()
