# Project Status — secret-garden

This document tracks the **current architectural state**, known issues, and intentional decisions.
It is meant to be honest, even when things are unfinished.

---

## Current State (Checkpoint)

- Repository structure is clean and intentional
- All runtime and first-run generated files are excluded from Git
- Docker resources are namespaced cleanly after cleanup
- Stack does not fully come up yet due to a **known Tailscale auth detection issue**
- This failure is expected and understood

---

## First-Run Generated Files (by setup.sh)

The following files and directories are **created automatically on first run** and are intentionally **not tracked** in Git:

- `.env`  
  Created by `setup.sh` with placeholders for secrets

- `botamusique/`  
  Created by `setup.sh`, contains:
  - `config.ini` (generated template)
  - Mutable, environment-specific state

- Docker volumes and runtime directories:
  - `tailscale-state`
  - `music/`, `cache/`, `data/`, `downloads/`

A fresh clone followed by:

```bash
./setup.sh --deploy
