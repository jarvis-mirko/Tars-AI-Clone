#!/usr/bin/env bash
set -Eeuo pipefail

# ---- Settings ----
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd -P)"
cd "$ROOT_DIR"
PY="${PYTHON_BIN:-python3}"
PIP_OPTS=${PIP_OPTS:-}
BASE_REQS=(python-dotenv requests google-generativeai)

echo "== TARS-AI installer =="
echo "Project: $ROOT_DIR"

# 0) Sanity: python3-venv vorhanden?
if ! "$PY" -c "import venv" 2>/dev/null; then
  echo "⚠️  python3-venv ist nicht installiert. Bitte einmalig ausführen:"
  echo "    sudo apt-get update && sudo apt-get install -y python3-venv"
  exit 1
fi

# 1) Projektstruktur & Gitignore
mkdir -p src
if [[ ! -f .gitignore ]]; then
  cat > .gitignore <<'EOF'
.venv/
__pycache__/
*.pyc
.env
.DS_Store
EOF
fi

# 2) .env (nur anlegen, wenn fehlt)
if [[ ! -f .env ]]; then
  cat > .env <<'EOF'
PYTHONPATH=src
# Google AI Studio key:
GOOGLE_API_KEY=
GOOGLE_MODEL=gemini-1.5-pro
# GOOGLE_LOCATION=us-central1
EOF
  chmod 600 .env || true
fi

# 3) Venv
if [[ ! -d .venv ]]; then
  echo ">> creating venv"
  "$PY" -m venv .venv
fi

VENV_PY="./.venv/bin/python"
VENV_PIP="./.venv/bin/pip"

echo ">> upgrading pip/setuptools/wheel"
$VENV_PIP install -U pip setuptools wheel $PIP_OPTS

# 4) requirements.txt: existierende zuerst installieren
touch requirements.txt
if [[ -s requirements.txt ]]; then
  echo ">> installing requirements.txt"
  $VENV_PIP install -r requirements.txt $PIP_OPTS
fi

# 5) Basis-Abhängigkeiten sicherstellen
echo ">> ensuring base deps: ${BASE_REQS[*]}"
$VENV_PIP install "${BASE_REQS[@]}" $PIP_OPTS
for pkg in "${BASE_REQS[@]}"; do
  grep -qiE "^${pkg}([=<>!]|$)" requirements.txt || echo "$pkg" >> requirements.txt
done

# 6) Externe Imports in src scannen → nachinstallieren (best effort)
EXTRA_PKGS="$("$VENV_PY" - <<'PY'
import ast, pathlib, sys
root = pathlib.Path("src")
stdlib = getattr(sys, "stdlib_module_names", set())
mods=set()
for p in root.rglob("*.py"):
    try: tree=ast.parse(p.read_text(encoding="utf-8"))
    except Exception: continue
    for n in ast.walk(tree):
        if isinstance(n,(ast.Import,ast.ImportFrom)) and n.module:
            top=n.module.split('.')[0]
            mods.add(top)
local={p.name for p in root.iterdir() if p.is_dir()}
ext=sorted(m for m in mods if m not in stdlib and m not in local and m!="modules")
# grobe Mapping-Tabelle Import→Pip-Paket
mapping={'dotenv':'python-dotenv','google':'google-generativeai'}
pkgs=[mapping.get(m,m) for m in ext]
print(" ".join(pkgs))
PY
)"
if [[ -n "${EXTRA_PKGS// }" ]]; then
  echo ">> installing scanned deps: $EXTRA_PKGS"
  $VENV_PIP install $EXTRA_PKGS $PIP_OPTS || true
  for pkg in $EXTRA_PKGS; do
    grep -qiE "^${pkg}([=<>!]|$)" requirements.txt || echo "$pkg" >> requirements.txt
  done
fi

echo "✅ Install finished."
echo "   Aktivieren:  source .venv/bin/activate"
echo "   Starten:     python src/app.py  (oder dein App-Start.py)"
