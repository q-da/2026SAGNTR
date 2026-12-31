"""Check the byte identity of local MAT files without loading their contents."""
from pathlib import Path
import hashlib
import sys

root = Path(__file__).resolve().parents[1]
data = Path(sys.argv[1]) if len(sys.argv) > 1 else root / "data"
failed = []
for entry in (root / "protocol/files.sha256").read_text().splitlines():
    expected, name = entry.split("  ", 1)
    path = data / name
    if not path.is_file():
        failed.append("Missing " + name)
        continue
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    if digest.hexdigest() != expected:
        failed.append("Different file " + name)
if failed:
    sys.exit("\n".join(failed))
print("All source files match the reference manifest.")
