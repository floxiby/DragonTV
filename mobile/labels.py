"""Preserve upstream credits, plugin names, paths, translation keys and placeholders."""
import json
from pathlib import Path

labels = {
    "loadingAnimationImageMoonfinLogo", "screensaverComponentMoonfinLogo",
    "loadingAnimationDescription", "loadingAnimationImageMoonfinPhases",
    "screensaverBackdropMoonfin", "themeMoonfin","themeMoonfinSubtitle","mediaBarModeMoonfin",
    "appTitle", "appVersionFooter", "secureStorageUnavailableMessage",
    "exitApp", "playInMoonfin", "itemNotFoundInLibrary", "welcomeToMoonfin",
    "openInMoonfin", "signInToMoonfin", "aboutMoonfin", "notSetMpvConf"
}
count = 0
for arb in Path('lib/l10n').glob('app_*.arb'):
    strings = json.loads(arb.read_text(encoding="utf-8-sig"))
    changed = False
    for key in labels.intersection(strings):
        value = strings[key]
        if not isinstance(value, str):
            continue
        replacement = "Dragon Stream" if key == "appTitle" else value.replace("Moonfin", "Dragon Stream")
        if value != replacement:
            strings[key] = replacement
            changed = True
    if changed:
        arb.write_text(json.dumps(strings, ensure_ascii=False, indent=4) + "\n", encoding="utf-8")
        count += 1
if not count:
    raise SystemExit("Aucun catalogue de traduction détecté")
print(f"{count} catalogues adaptés")
