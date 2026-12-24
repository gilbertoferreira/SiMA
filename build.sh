#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
python3 - <<'PY'
import json
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
root = Path.cwd()
version = json.loads((root / "metadata.json").read_text())["KPlugin"]["Version"]
out = root / "dist" / f"sima-{version}.plasmoid"
out.parent.mkdir(exist_ok=True)
with ZipFile(out, "w", ZIP_DEFLATED) as package:
    for name in ("metadata.json", "README.md", "README.pt-BR.md", "COPYING"):
        package.write(root / name, name)
    for path in sorted((root / "contents").rglob("*")):
        if path.is_file():
            package.write(path, path.relative_to(root))
with ZipFile(out) as package:
    assert package.testzip() is None
    assert "contents/ui/main.qml" in package.namelist()
print(out)
PY
