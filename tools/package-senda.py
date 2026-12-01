"""Pack the checked-in installable modules without regenerating game data."""
import hashlib
import json
import re
import sys
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

repo = Path(__file__).resolve().parents[1]
addon = repo / "addon"
meta = json.loads((addon / "SendaFH/RELEASE.json").read_text(encoding="utf-8"))
version = meta["version"]
modules = sorted(p.parent for p in addon.glob("SendaFH*/*.toc"))
tocs = sorted(p.relative_to(addon).as_posix() for p in addon.glob("SendaFH*/*.toc"))
if tocs != sorted(meta["toc_files"]):
    raise SystemExit("The module list differs from RELEASE.json.")
for toc in tocs:
    content = (addon / toc).read_text(encoding="utf-8")
    versions = re.findall(r"^## Version: ([^\r\n]+)", content, re.M)
    if toc == "SendaFH/SendaFH.toc" and re.findall(r"^## X-SendaFH-Version: ([^\r\n]+)", content, re.M) != [version]:
        raise SystemExit(f"X-SendaFH-Version mismatch in {toc}")
    if versions != [version]:
        raise SystemExit(f"Version mismatch in {toc}")

destination = Path(sys.argv[1]) if len(sys.argv) > 1 else repo / "dist"
destination.mkdir(parents=True, exist_ok=True)
archive = destination / f"SendaFH-{version}.zip"
files = sorted((p.relative_to(addon).as_posix(), p) for folder in modules for p in folder.rglob("*") if p.is_file())
with ZipFile(archive, "x") as package:
    for name, path in files:
        info = ZipInfo(name, (2026, 1, 1, 0, 0, 0))
        info.create_system = 3
        info.external_attr = 0o100644 << 16
        package.writestr(info, path.read_bytes(), compress_type=ZIP_DEFLATED, compresslevel=9)
with ZipFile(archive) as package:
    if package.testzip() is not None or any(package.read(n) != p.read_bytes() for n, p in files):
        raise SystemExit("ZIP verification failed.")
digest = hashlib.sha256(archive.read_bytes()).hexdigest()
(archive.parent / f"SendaFH-{version}.sha256.txt").write_text(f"{digest}  {archive.name}\n", encoding="ascii")
print(f"{archive.name}   {len(modules)} modules   {len(files)} files   SHA-256 {digest}")
