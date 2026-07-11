# Umbrella OS - User Guide & Installation Manual

## 1. System Overview

**Umbrella OS** is an academic-grade, specialized developer distribution based on Arch Linux. Tailored for software engineers, machine learning practitioners, and AI security researchers, Umbrella OS pairs zero-configuration workstation aesthetics (Red Queen Crimson Palette) with pre-bundled local AI runtimes and containerized development stacks.

---

## 2. Key System Features

* **Desktop Environment**: Custom KDE Plasma 6 setup with translucent dark-red panel, Red Queen Konsole profile, and JetBrains Mono Nerd Font.
* **Local AI Inference Engine**: The installed system enables Ollama. Download a model once to use it offline.
* **AI Coding Workflows**: OpenCode is configured to use local Ollama at `http://127.0.0.1:11434/v1`.
* **Developer Runtimes**: Out-of-the-box support for Java 21 LTS (`JAVA_HOME`), Python 3 ML stack (`numpy`, `pandas`, `pytorch`, `fastapi`, `uvicorn`), Node.js, Docker, and Git tooling.
* **Encrypted Messaging**: Signal Desktop and Element (Matrix).
* **Branded Terminal & System Info**: A Zsh prompt with bundled completion, autosuggestions, syntax highlighting, and a Fastfetch banner.

---

## 3. Installation & Live Session Guide

### Live Boot and Installation

1. The ISO starts a local `umbrella` session automatically. Password login is disabled for the live user and root, and live sudo grants access to the graphical installer.

2. Flash `umbrella-os-1.0.0-x86_64.iso` to a USB drive using `dd` or Ventoy:
   ```bash
   sudo dd if=umbrella-os-1.0.0-x86_64.iso of=/dev/sdX bs=4M status=progress conv=fsync
   ```
3. Boot from USB in UEFI or BIOS mode.
4. Open **Install Umbrella OS** from the live desktop. Choose your installed username and password. The installed desktop uses that account and the standard Plasma lock screen.

### Post-Installation & AI Model Provisioning
1. Launch terminal (Konsole or shortcut `Ctrl+Alt+T`).
2. The installer enables Ollama. To enable or start it manually on the installed system, run:
   ```bash
   umbrella-post-install.sh
   ```
3. Pull the model configured as OpenCode's default:
   ```bash
   ollama pull llama3.2
   ```
4. Start OpenCode:
   ```bash
   opencode
   ```

Aider is an optional user-installed tool. Follow its installation guide if you want to use it. [Aider installation](https://aider.chat/docs/install.html)

---

## 4. Useful Command Cheat Sheet

| Command | Action |
| :--- | :--- |
| `ai` | Launch interactive local Ollama shell (`ollama run llama3.2`) |
| `opencode` | Start OpenCode AI autonomous coding agent CLI |
| `jrun <file.jar>` | Run Java executable JAR file |
| `mci` / `mcp` | Maven clean install / package shortcuts |
| `venv` | Create Python virtual environment (`python3 -m venv venv`) |
| `activate` | Source current python virtual environment (`source ./venv/bin/activate`) |
| `cls` / `ll` / `la` | Modern shell aliases (`clear`, `eza -lh`, `eza -la`) |
