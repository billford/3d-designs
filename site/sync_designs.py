"""Make or refresh a page for every design in ../3D Designs.

    python3 site/sync_designs.py

Each design gets content/designs/<slug>/index.md. The front matter (title,
cover, MakerWorld link, summary, date) is refreshed from the design's README
on every run; the body below it is the owner's story and is never touched.
New designs start with an empty story, which the site shows as "coming soon".
"""
import json
import re
import subprocess
from pathlib import Path

SITE = Path(__file__).resolve().parent
DESIGNS = SITE.parent / "3D Designs"
OUT = SITE / "content" / "designs"

CATEGORY = {
    "Wolf Fidget": "Fidget", "Twisty Cookies": "Fidget",
    "Sherlock Switch Plate": "Switch plate", "Sherlock Double Switch Plate": "Switch plate",
    "Poe Switch Plate": "Switch plate",
    "Cthulhu Self-Watering Planter": "Planter", "Dracula Self-Watering Planter": "Planter",
    "Haunted Tree Self-Watering Planter": "Planter", "Gift Box Planter Shell": "Planter",
    "Pumpkin Sign": "Yard sign", "Thanksgiving Sign": "Yard sign", "Thanksgiving Pumpkins": "Yard sign",
    "Tiered Christmas Trees": "Holiday decor", "Christmas Picture Frame": "Holiday decor",
    "Dragon Egg Box": "Gift box", "Halloween Bookmarks": "Bookmark", "Sci-Fi Visor Bookmark": "Bookmark",
    "Flushed Bathroom Switch Plate": "Switch plate", "Falling Knight": "Figurine", "Creepy ESP32 Case": "Electronics case", "Scarlet B Pendant": "Jewelry",
}
DEFAULT_CATEGORY = "Photo prop"


def slug(name):
    return re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")


def first_added(folder):
    """Date the design first appeared in this repo, for ordering newest first."""
    r = subprocess.run(["git", "log", "--diff-filter=A", "--follow", "--format=%cI", "--", f"3D Designs/{folder}/README.md"],
                       cwd=SITE.parent, capture_output=True, text=True)
    dates = r.stdout.split()
    return dates[-1] if dates else "2026-12-01T00:00:00Z"


def parse(readme):
    text = readme.read_text()
    title = re.search(r"^# (.+)$", text, re.M).group(1).strip()
    mw = re.search(r"\*\*Also on MakerWorld:\*\* \[([^\]]+)\]\((https://makerworld\.com/[^)]+)\)", text)
    cover = re.search(r"!\[[^\]]*\]\(images/([^)]+)\)", text)
    # the first plain paragraph after the title, image and MakerWorld lines
    paras = [p.strip() for p in re.split(r"\n\s*\n", text)]
    summary = next((p for p in paras if p and not p.startswith(("#", "!", "**Also", "<", "|", "-", "```"))), "")
    summary = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", summary)     # drop link markup
    summary = re.sub(r"[*_`]", "", " ".join(summary.split()))
    return dict(title=mw.group(1) if mw else title, short=title, makerworld=mw.group(2) if mw else "",
                cover=cover.group(1) if cover else "", summary=summary)


def hook(summary, limit=110):
    """The card line: the summary's first sentence, cut at a word."""
    s = re.split(r"(?<=[.!?:])\s", summary)[0].rstrip(".:")
    return s if len(s) <= limit else s[:limit].rsplit(" ", 1)[0] + "..."


def main():
    seen = 0
    for d in sorted(p for p in DESIGNS.iterdir() if (p / "README.md").exists()):
        info = parse(d / "README.md")
        if not info["cover"]:
            photos = sorted((d / "images").glob("*.jpg")) + sorted((d / "images").glob("*.png"))
            info["cover"] = photos[0].name if photos else ""
        page = OUT / slug(d.name) / "index.md"
        story = ""
        if page.exists():
            parts = page.read_text().split("\n---\n", 1)
            story = parts[1] if len(parts) == 2 else ""
        fm = {"title": info["title"], "date": first_added(d.name), "folder": d.name,
              "category": CATEGORY.get(d.name, DEFAULT_CATEGORY), "cover": info["cover"],
              "makerworld": info["makerworld"], "summary": info["summary"], "hook": hook(info["summary"])}
        page.parent.mkdir(parents=True, exist_ok=True)
        page.write_text("---\n" + "".join(f"{k}: {json.dumps(v)}\n" for k, v in fm.items()) + "---\n" + story)
        seen += 1
    print(f"{seen} design pages in {OUT.relative_to(SITE)}")


if __name__ == "__main__":
    main()
