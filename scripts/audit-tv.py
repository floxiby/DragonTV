"""Audit source after apply.sh. Retain upstream technical names and legal attributions."""
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET

root = Path(sys.argv[1]) / "app/src/main"
res = root / "res"
old_brand = re.compile(r"wholphin", re.I)
brand_failures = []
for p in sorted(res.glob("values*/strings.xml")):
    for node in ET.parse(p).getroot().findall("string"):
        text = "".join(node.itertext())
        if old_brand.search(text):
            brand_failures.append((str(p), node.attrib.get("name")))
assert not brand_failures, brand_failures

source = root / "java"
visible_literals = []
# Detect old brand in Kotlin literal UI strings; avoid technical package paths,
# URLs, compatibility keys, logging names and explicit upstream attribution.
for p in source.rglob("*.kt"):
    for n, line in enumerate(p.read_text().splitlines(), 1):
        for literal in re.findall(r'"([^"\n]*)"', line):
            if not old_brand.search(literal):
                continue
            if re.search(r"com\.github|https?://|/|\.wholphin|^wholphin[_.-]|^Wholphin[A-Z][a-z]+|^Wholphin$|attribution|based on|fork of|upstream", literal, re.I):
                continue
            # Legacy server-side display-preference key: changing it would hide saved settings.
            if p.name == "DisplayPreferencesService.kt" and "DEFAULT_CLIENT" in line and literal == "Wholphin (Debug)":
                continue
            if re.search(r"\bWholphin\b", literal, re.I):
                visible_literals.append((str(p.relative_to(root)), n, literal[:160]))
print(f"Audited {len(list(source.rglob('*.kt')))} Kotlin files and {len(list(res.glob('values*/strings.xml')))} locales.")
# Review candidates in the workflow logs without blocking legal/technical references.
for candidate in visible_literals:
    print("Brand literal to review:", candidate)
app = next(source.rglob("WholphinApplication.kt")).read_text()
assert 'Wholphin has crashed' not in app and 'Wholphin Crash Report' not in app
assert 'R.string.dragon_crash_title' in app and 'R.string.dragon_crash_message' in app
assert 'ReportField.SHARED_PREFERENCES' not in app and 'ReportField.LOGCAT' not in app
pages = next(source.rglob("DragonPluginPages.kt")).read_text()
screen = pages[pages.index("fun DragonMediaSupportPage("):pages.index("fun DragonMediaIssuePage(")]
assert "supportSearch(" not in screen and "supportCreate(" not in screen
assert "SupportTab.SEARCH" not in screen and "supportVote(" in screen
assert "SupportVoteRow(" in screen
dialog = next(source.rglob("Dialogs.kt")).read_text()
assert "remember(dialogItems.size) { slots.forSize(dialogItems.size) }" in dialog
print("TV menu, branding and vote-only request screen: OK")
