"""Builds the public page of the game and, with --push, sends it to the gh-pages branch.

    python tools/publish_web.py GODOT [--push]

The page goes to build/strona. The branch always holds a single commit, because every build
weighs over 40 MB. It never touches the branch you are working on.
"""
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAGE = ROOT / "build" / "strona"
LINK = '<p><a href="licencje.txt" style="color:inherit">Godot Engine i licencje</a></p>\n\t\t\t'
LICENCES = '''extends SceneTree


func _init() -> void:
	var out := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	out.store_string("Sportowa Babcia korzysta z silnika Godot Engine (https://godotengine.org/license).\\n\\n")
	out.store_string(Engine.get_license_text() + "\\n\\nSkładniki silnika\\n\\n")
	for item in Engine.get_copyright_info():
		for part in item.parts:
			out.store_string("%s\\n  %s\\n  %s\\n\\n" % [item.name, "\\n  ".join(part.copyright), part.license])
	var texts := Engine.get_license_info()
	for title in texts:
		out.store_string("=== %s ===\\n\\n%s\\n\\n" % [title, texts[title]])
	out.close()
	quit()
'''


def run(*command, folder: Path = ROOT) -> str:
    done = subprocess.run(command, cwd=folder, capture_output=True, text=True, encoding="utf-8", errors="replace")
    if done.returncode or "ERROR" in done.stdout + done.stderr:
        sys.exit(f"Nie udało się: {' '.join(map(str, command[:4]))}\n{done.stdout}{done.stderr}")
    return done.stdout.strip()


def build(godot: Path) -> None:
    shutil.rmtree(PAGE, ignore_errors=True)
    PAGE.mkdir(parents=True)
    run(godot, "--headless", "--path", ROOT / "game", "--import")
    run(godot, "--headless", "--path", ROOT / "game", "--export-release", "Web", PAGE / "index.html")
    with tempfile.TemporaryDirectory() as name:
        script = Path(name) / "licencje.gd"
        script.write_text(LICENCES, encoding="utf-8", newline="\n")
        run(godot, "--headless", "--path", name, "--script", script, "--", PAGE / "licencje.txt")
    index = PAGE / "index.html"
    html = index.read_text(encoding="utf-8")
    assert html.count('<p id="touch">') == 1
    index.write_text(html.replace('<p id="touch">', LINK + '<p id="touch">'), encoding="utf-8", newline="\n")
    (PAGE / ".nojekyll").touch()  # GitHub then serves the files exactly as they are.


def push() -> None:
    source = run("git", "rev-parse", "--short", "HEAD")
    if run("git", "status", "--porcelain", "game"):
        sys.exit("Katalog game ma niezapisane zmiany. Najpierw je zatwierdź, żeby strona zgadzała się z repozytorium.")
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as name:
        git = ("git", f"--git-dir={run('git', 'rev-parse', '--absolute-git-dir')}", f"--work-tree={PAGE}")
        os.environ["GIT_INDEX_FILE"] = str(Path(name) / "index")  # Leaves your own staged files alone.
        run(*git, "-c", "core.autocrlf=false", "add", "--all", "--force", ".", folder=PAGE)
        tree = run(*git, "write-tree", folder=PAGE)
        del os.environ["GIT_INDEX_FILE"]
    commit = run("git", "commit-tree", tree, "-m", f"Strona z grą z wersji {source}")
    run("git", "push", "--force", "origin", f"{commit}:refs/heads/gh-pages")
    print(f"Wysłano stronę z wersji {source} jako {commit[:7]}")


if __name__ == "__main__":
    build(Path(sys.argv[1]).resolve())
    print(f"{PAGE}: {sum(f.stat().st_size for f in PAGE.iterdir()) / 1e6:.0f} MB")
    if "--push" in sys.argv:
        push()
