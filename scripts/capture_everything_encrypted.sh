#!/usr/bin/env bash
set -euo pipefail

BASE="$(cd "$(dirname "$0")/.."; pwd)"
HOST="$(hostname)"
STAMP="$(date +%Y%m%d-%H%M%S)"

# 1) Leichter Snapshot (Whitelist, unkritisch)
SNAP_DIR="$BASE/snapshot/run-$STAMP"
mkdir -p "$SNAP_DIR"

copy() { [ -e "$1" ] && sudo cp -a --parents "$1" "$SNAP_DIR" || true; }

# /etc – Whitelist
for f in \
 /etc/hostname /etc/hosts /etc/dhcpcd.conf \
 /etc/wpa_supplicant/wpa_supplicant.conf \
 /etc/udev/rules.d \
 /etc/mosquitto/mosquitto.conf \
 /etc/ssh/sshd_config \
 /etc/systemd/system/*.service /etc/systemd/system/*.timer \
 /etc/nginx/nginx.conf /etc/nginx/sites-available/* \
 /etc/supervisor/conf.d/* \
; do copy "$f"; done

# User-Configs & Cron
mkdir -p "$SNAP_DIR/home"
[ -f "$HOME/.bashrc" ]  && cp -a "$HOME/.bashrc"  "$SNAP_DIR/home/" || true
[ -f "$HOME/.profile" ] && cp -a "$HOME/.profile" "$SNAP_DIR/home/" || true
crontab -l > "$SNAP_DIR/home/crontab-user.txt" 2>/dev/null || true
sudo crontab -l > "$SNAP_DIR/home/crontab-root.txt" 2>/dev/null || true

# Paketlisten
mkdir -p "$SNAP_DIR/packages"
command -v dpkg     >/dev/null && dpkg --get-selections > "$SNAP_DIR/packages/dpkg-selections.txt" || true
command -v apt-mark >/dev/null && apt-mark showmanual   > "$SNAP_DIR/packages/apt-manual.txt"      || true
command -v pip3     >/dev/null && pip3 freeze           > "$SNAP_DIR/packages/pip3-freeze.txt"     || true
command -v npm      >/dev/null && npm list -g --depth=0 > "$SNAP_DIR/packages/npm-global.txt"      || true

echo "Snapshot (klartext, unkritisch) in: $SNAP_DIR"

# 2) Voll-Backup (inkl. Keys, venv, secrets) → TAR → GPG
TMP_ROOT="$(mktemp -d)"
FULL_DIR="$TMP_ROOT/full"
mkdir -p "$FULL_DIR"

# Pfade, die wir sichern wollen (breit gefasst)
# Achtung: Große Verzeichnisse (Medien) hier ggf. rausnehmen oder separat sichern.
INCLUDE_LIST=(
  "$HOME"
  "/etc"
  "/var/www"
  "/opt"
  "/usr/local"
)

# Excludes (Mist & Caches, spart Platz)
EXCLUDES=(
  "--exclude=.cache"
  "--exclude=.local/share/Trash"
  "--exclude=.Trash*"
  "--exclude=node_modules"
  "--exclude=__pycache__"
  "--exclude=*.log"
  "--exclude=/proc"
  "--exclude=/sys"
  "--exclude=/dev"
  "--exclude=/run"
  "--exclude=/tmp"
  "--exclude=/var/tmp"
)

# Liste schreiben (Inventar)
mkdir -p "$FULL_DIR"
printf "%s\n" "${INCLUDE_LIST[@]}" > "$FULL_DIR/include_paths.txt"

# TAR erstellen
TAR_PATH="$TMP_ROOT/${HOST}-full-${STAMP}.tar.gz"
sudo tar -czf "$TAR_PATH" "${EXCLUDES[@]}" "${INCLUDE_LIST[@]}" 2>/dev/null || true

# GPG verschlüsseln (Passphrase wird interaktiv abgefragt)
OUT_DIR="$BASE/backups"
mkdir -p "$OUT_DIR"
GPG_PATH="$OUT_DIR/${HOST}-full-${STAMP}.tar.gz.gpg"
echo "Jetzt wird ein Passwort für die Verschlüsselung abgefragt (GPG symmetric, AES256)."
gpg --symmetric --cipher-algo AES256 --output "$GPG_PATH" "$TAR_PATH"

# Aufräumen
rm -rf "$TMP_ROOT"

echo "Verschlüsseltes Voll-Backup geschrieben: $GPG_PATH"
echo "Fertig."

# fix ownership for committed snapshots
sudo chown -R "$USER:$USER" "$SNAP_DIR" 2>/dev/null || true
