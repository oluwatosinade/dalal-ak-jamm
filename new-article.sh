#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

exec python3 - "$ROOT" <<'PY'
import sys
import os
import re
import json
import secrets
import subprocess
import unicodedata
from pathlib import Path
from datetime import datetime, timezone

root = Path(sys.argv[1])

def abort(message):
    print(f"\nERROR: {message}", file=sys.stderr)
    raise SystemExit(1)

def ask(label):
    test_keys = {
        "English article title": "DALAL_TEST_ENGLISH_TITLE",
        "French article title": "DALAL_TEST_FRENCH_TITLE",
        "Choose pillar (1-4)": "DALAL_TEST_PILLAR",
    }

    test_key = test_keys.get(label)
    value = os.environ.get(test_key) if test_key else None

    if value is None:
        try:
            with open("/dev/tty", "r", encoding="utf-8") as terminal:
                print(f"{label}: ", end="", flush=True)
                value = terminal.readline().strip()
        except OSError:
            abort("Interactive terminal unavailable.")

    value = value.strip()
    if not value:
        abort(f"{label} cannot be empty.")
    return value

def slugify(value):
    value = value.replace("'", "").replace("’", "")
    value = unicodedata.normalize("NFKD", value)
    value = value.encode("ascii", "ignore").decode("ascii")
    value = value.lower()
    value = re.sub(r"[^a-z0-9]+", "-", value)
    return value.strip("-")

def yaml_string(value):
    return json.dumps(value, ensure_ascii=False)

def update_frontmatter(path, values):
    text = path.read_text(encoding="utf-8")

    if not text.startswith("---\n"):
        abort(f"Unexpected front matter in {path}")

    end = text.find("\n---", 4)
    if end == -1:
        abort(f"Could not locate front matter closing delimiter in {path}")

    front = text[:end]
    body = text[end:]

    for key, value in values.items():
        pattern = rf"(?m)^{re.escape(key)}:.*$"
        replacement = f"{key}: {value}"

        if len(re.findall(pattern, front)) != 1:
            abort(f"Expected exactly one '{key}' field in {path}")

        front = re.sub(pattern, lambda _: replacement, front, count=1)

    path.write_text(front + body, encoding="utf-8")

# Confirm this is the expected Hugo project.
if not (root / "hugo.toml").is_file():
    abort("hugo.toml not found.")

if not (root / "archetypes/essays.md").is_file():
    abort("English essay archetype not found.")

if not (root / "archetypes/fr/essays.md").is_file():
    abort("French essay archetype not found.")

english_title = ask("English article title")
french_title = ask("French article title")

print("\nEditorial pillars:")
pillars = {
    "1": "economics",
    "2": "trade",
    "3": "industry",
    "4": "political-economy",
}

for number, pillar in pillars.items():
    print(f"  {number}. {pillar}")

choice = ask("Choose pillar (1-4)")
if choice not in pillars:
    abort("Invalid editorial pillar selection.")

pillar = pillars[choice]

english_slug = slugify(english_title)
french_slug = slugify(french_title)

if not english_slug or not french_slug:
    abort("Could not generate valid article slugs from the titles.")

english_file = root / "content/essays" / f"{english_slug}.md"
french_file = root / "content/fr/essays" / f"{english_slug}.md"

# Pages CMS translation pairing requires the same filename.
if english_file.exists():
    abort(f"English article already exists: {english_file}")

if french_file.exists():
    abort(f"French translation already exists: {french_file}")

# Check all existing content URLs for six-digit ID collisions.
used_ids = set()
content_root = root / "content"

for file in content_root.rglob("*.md"):
    try:
        text = file.read_text(encoding="utf-8")
    except (OSError, UnicodeError):
        continue

    for match in re.finditer(r"/(?:fr/)?([0-9]{6})/", text):
        if match.group(1) != "000000":
            used_ids.add(match.group(1))

# Generate a random six-digit ID and verify uniqueness.
for _ in range(10000):
    article_id = str(secrets.randbelow(900000) + 100000)
    if article_id not in used_ids:
        break
else:
    abort("Unable to generate a unique article ID.")

# Use one publication timestamp for both translations.
date = datetime.now(timezone.utc).replace(
    microsecond=0
).isoformat().replace("+00:00", "Z")

hugo = Path.home() / ".local/bin/hugo"
if not hugo.is_file():
    abort(f"Hugo executable not found at {hugo}")

created = []

try:
    print("\nGenerating English article...")
    subprocess.run(
        [
            str(hugo), "new", "content",
            f"content/essays/{english_slug}.md"
        ],
        cwd=root,
        check=True
    )
    created.append(english_file)

    print("\nGenerating French translation...")
    subprocess.run(
        [
            str(hugo), "new", "content",
            "--kind", "fr/essays",
            f"content/fr/essays/{english_slug}.md"
        ],
        cwd=root,
        check=True
    )
    created.append(french_file)

    common = {
        "translationKey": english_slug,
        "date": date,
        "draft": "true",
        "pillar": yaml_string(pillar),
        "categories": "[]",
    }

    update_frontmatter(
        english_file,
        {
            **common,
            "title": yaml_string(english_title),
            "url": f"/{article_id}/{english_slug}/",
        }
    )

    update_frontmatter(
        french_file,
        {
            **common,
            "title": yaml_string(french_title),
            "url": f"/fr/{article_id}/{french_slug}/",
        }
    )

except Exception:
    for file in created:
        if file.exists():
            file.unlink()
    abort("Article generation failed. Newly created files were rolled back.")

print("\n========================================")
print("BILINGUAL ARTICLES CREATED SUCCESSFULLY")
print("========================================")
print(f"Article ID:       {article_id}")
print(f"Translation key:  {english_slug}")
print(f"Editorial pillar: {pillar}")
print()
print(f"English file: {english_file.relative_to(root)}")
print(f"English URL:  /{article_id}/{english_slug}/")
print()
print(f"French file:  {french_file.relative_to(root)}")
print(f"French URL:   /fr/{article_id}/{french_slug}/")
print()
print("Both articles are drafts.")
print("Both files share a filename for Pages CMS localisation.")
print("========================================")
PY
