"""Plays both days, the market and the album in a browser.

    python tools/play_web.py GODOT [folder for pictures]

Exports the web version together with the automatic player from play_export.py and opens it in
a separate Chrome with an empty profile and no window. Needs Node 22 or newer and Chrome.
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from play_export import ROOT, write_player


def main() -> None:
    godot = Path(sys.argv[1]).resolve()
    pictures = Path(sys.argv[2]).resolve() if len(sys.argv) > 2 else None
    if pictures:
        pictures.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as name:
        folder = Path(name).resolve()
        game, web = folder / "game", folder / "web"
        web.mkdir()
        shutil.copytree(ROOT / "game", game)
        write_player(game / "automat", "res://automat", "web" if pictures else "")
        with open(game / "project.godot", "a", encoding="utf-8") as project:
            project.write('\n[autoload]\n\nPlayer="*res://automat/player.gd"\n')
        for step in (["--import"], ["--export-release", "Web", str(web / "index.html")]):
            done = subprocess.run([godot, "--headless", "--path", game, *step], capture_output=True, text=True, encoding="utf-8", errors="replace")
        problems = [line for line in (done.stdout + done.stderr).splitlines() if "ERROR" in line]
        if done.returncode or problems or not (web / "index.wasm").exists():
            sys.exit("Eksport się nie udał:\n" + "\n".join(problems[:10]))
        sys.exit(subprocess.run(["node", ROOT / "tools/play_web.mjs", web, pictures or "", *sys.argv[3:]]).returncode)


if __name__ == "__main__":
    main()
