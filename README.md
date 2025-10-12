# Tars-AI-Clone (Raspberry Pi)

**Kurzfassung**
- Verschlüsseltes Voll-Backup (`backups/*.gpg`)
- Leichtgewichtige Snapshots (`snapshot/run-.../`)
- Große Artefakte via **Git LFS** (`*.onnx`, `*.step`)
- Restore-Checkliste: siehe `docs/restore_checklist.md`

## Restore (Kurz)
1. `git clone`, `git lfs install`, `python3 -m venv .venv && . .venv/bin/activate`
2. Aus `snapshot/run-.../etc/...` gewünschte Konfigs zurückspielen
3. (Optional) Vollbackup entschlüsseln und selektiv nutzen

## Credits
Teile basieren auf dem Originalprojekt — siehe `docs/legacy/README_original.md`.
