#!/bin/sh
set -eu

if ! command -v python3 >/dev/null 2>&1; then
    echo "neocat: Python 3.10+ is required" >&2
    exit 1
fi

source_dir=$(CDPATH= cd "$(dirname "$0")" && pwd)
python3 - "$source_dir" <<'PY'
import os
import shlex
import shutil
import subprocess
import sys
import tempfile
import venv
from pathlib import Path

if sys.version_info < (3, 10):
    sys.exit("neocat: Python 3.10+ is required")

source = Path(sys.argv[1]) / "neocat.py"
if not source.is_file():
    sys.exit("neocat: neocat.py must be next to install.sh")

prefix = Path(os.environ.get("NEOCAT_PREFIX", str(Path.home() / ".local"))).expanduser().resolve()
app_dir = prefix / "share" / "neocat"
bin_dir = prefix / "bin"
app_dir.mkdir(parents=True, exist_ok=True)
bin_dir.mkdir(parents=True, exist_ok=True)
venv.EnvBuilder(with_pip=True).create(app_dir / "venv")
python = app_dir / "venv" / "bin" / "python"
subprocess.run(
    [str(python), "-m", "pip", "install", "Pygments>=2.18,<3", "wcwidth>=0.2.13,<1"],
    check=True,
)
target = app_dir / "neocat.py"
if source.resolve() != target.resolve():
    shutil.copy2(source, target)
launcher = app_dir / "launcher"
launcher.write_text(
    f'#!/bin/sh\nexec {shlex.quote(str(python))} {shlex.quote(str(target))} "$@"\n',
    encoding="utf-8",
)
launcher.chmod(0o755)
with tempfile.TemporaryDirectory(prefix=".neocat-install-", dir=bin_dir) as directory:
    link = Path(directory) / "neocat"
    link.symlink_to(launcher)
    os.replace(link, bin_dir / "neocat")

print(f"Installed neocat: {bin_dir / 'neocat'}")
if str(bin_dir) not in os.environ.get("PATH", "").split(os.pathsep):
    print("Add this line to your shell configuration:")
    print(f'export PATH={shlex.quote(str(bin_dir))}:"$PATH"')
PY
