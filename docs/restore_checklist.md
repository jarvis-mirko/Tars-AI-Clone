# Restore-Checkliste (Raspberry Pi)

1) OS flashen, booten, SSH aktivieren.
2) Pakete: `sudo apt update && sudo apt install -y git gpg git-lfs python3-venv python3-pip`
3) Repo: `git clone git@github.com:jarvis-mirko/Tars-AI-Clone.git ~/TARS-AI && cd ~/TARS-AI && git lfs install`
4) Python: `python3 -m venv .venv && . .venv/bin/activate && [ -f requirements.txt ] && pip install -r requirements.txt || true`
5) Configs (selektiv):
   - `sudo cp -a snapshot/run-*/etc/systemd/system/*.service /etc/systemd/system/ 2>/dev/null || true`
   - `sudo cp -a snapshot/run-*/etc/{hostname,hosts} /etc/ 2>/dev/null || true`
   - `sudo cp -a snapshot/run-*/etc/udev/rules.d/* /etc/udev/rules.d/ 2>/dev/null || true`
   - `sudo systemctl daemon-reload`
6) Cron (optional):
   - `crontab snapshot/run-*/home/crontab-user.txt` (falls vorhanden)
   - `sudo crontab snapshot/run-*/home/crontab-root.txt` (falls vorhanden)
7) Voll-Backup (nur selektiv):
   - `gpg --output /tmp/full.tar.gz --decrypt backups/<datei>.tar.gz.gpg`
   - `mkdir -p /tmp/restore && tar -xzf /tmp/full.tar.gz -C /tmp/restore`
   - Gewünschte Files aus `/tmp/restore` zurückkopieren.
