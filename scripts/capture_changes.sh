#!/usr/bin/env bash
set -euo pipefail
BASE="$(cd "$(dirname "$0")/.."; pwd)"
OUT="$BASE/snapshot"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT_RUN="$OUT/run-$STAMP"
mkdir -p "$OUT_RUN"

copy() { [ -e "$1" ] && sudo cp -a --parents "$1" "$OUT_RUN" || true; }

# /etc – Whitelist
for f in \
 /etc/hostname /etc/hosts /etc/dhcpcd.conf \
 /etc/wpa_supplicant/wpa_supplicant.conf \
 /etc/udev/rules.d \
 /etc/mosquitto/mosquitto.conf \
 /etc/ssh/sshd_config \
 /etc/systemd/system/*.service /etc/systemd/system/*.timer \
 ; do copy "$f"; done

# User-Configs & Cron
mkdir -p "$OUT_RUN/home"
[ -f "$HOME/.bashrc" ]  && cp -a "$HOME/.bashrc"  "$OUT_RUN/home/" || true
[ -f "$HOME/.profile" ] && cp -a "$HOME/.profile" "$OUT_RUN/home/" || true
crontab -l > "$OUT_RUN/home/crontab-user.txt" 2>/dev/null || true
sudo crontab -l > "$OUT_RUN/home/crontab-root.txt" 2>/dev/null || true

# Paketlisten
mkdir -p "$OUT_RUN/packages"
command -v dpkg     >/dev/null && dpkg --get-selections > "$OUT_RUN/packages/dpkg-selections.txt" || true
command -v apt-mark >/dev/null && apt-mark showmanual   > "$OUT_RUN/packages/apt-manual.txt"      || true
command -v pip3     >/dev/null && pip3 freeze           > "$OUT_RUN/packages/pip3-freeze.txt"     || true

# Rechte fixen (damit Git alles lesen kann)
sudo chown -R "$USER:$USER" "$OUT_RUN" 2>/dev/null || true
echo "Snapshot: $OUT_RUN"
