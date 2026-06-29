# Umbrella OS

**Custom Arch-Based Developer & Local AI Workstation**

| Specification | Details |
| :--- | :--- |
| **System Architecture** | x86_64 (AMD64) |
| **Base Distribution** | Arch Linux (Rolling Base) |
| **Build Framework** | Archiso (Declarative Bootstrap & SquashFS Compression) |
| **Target Version** | `1.0.0-RELEASE` |
| **Desktop Environment** | KDE Plasma 6 on Wayland |
| **Visual Architecture** | Red Queen Dark Theme (`#0A0A0A` Canvas / `#CC0000` Accent) |
| **Default Live User** | `umbrella`, local autologin with password login disabled |
| **ISO Output** | `out/umbrella-os-1.0.0-x86_64.iso` |

---

## 1. Executive Summary

Umbrella OS is an autonomous, bootable Linux workstation distribution engineered for software developers, systems engineers, and artificial intelligence researchers. Compiled using the `archiso` pipeline, the operating system delivers a complete, zero-configuration runtime out-of-the-box, eliminating the setup friction associated with vanilla Linux installations.

The operating system combines a dark aesthetic inspired by the fictional Umbrella Corporation and the Red Queen AI with Java 21 LTS, Python, Docker, Ollama, OpenCode, and Code - OSS.

```mermaid
flowchart TD
    subgraph Build Pipeline
        A[Declarative Manifests: packages.x86_64] --> B[Archiso Compiler Engine]
        C[airootfs Configuration Tree] --> B
        D[profiledef.sh Permission Matrix] --> B
        B --> E[Bootable ISO Image: out/umbrella-os-1.0.0-x86_64.iso]
    end

    subgraph Runtime Execution
        E --> F[GRUB Bootloader: Tactical Banner]
        F --> G[Plymouth Splash: 36-Frame Hexagonal Radar]
        G --> H[SDDM Greeter: Autologin Service]
        H --> I[KDE Plasma 6: Red Queen Desktop]
    end

    subgraph Integrated Developer Workstation
        I --> J[Zsh Shell + Fastfetch HUD]
        I --> K[Java 21 LTS + Python ML Stack + Docker]
        I --> L[Local Ollama Engine + OpenCode]
    end
```

---

## 2. Quick Start and Installation

### 2.1 Compiling the ISO from Source

Build as a regular user with sudo access on a fully updated x86-64 Arch Linux host.

```bash
# 1. Install prerequisites on host
sudo pacman -Syu --needed archiso base-devel devtools edk2-ovmf git gnupg grub qemu-desktop

# 2. Clone repository
git clone https://github.com/Aak4shz/Umbrella-Corporation_OS.git
cd Umbrella-Corporation_OS

# 3. Build the ISO image
./scripts/build-iso.sh
```

The build compiles the pinned Calamares and ckbcomp sources in a clean Arch chroot. It signs both packages for a temporary build repository and uses a separate Pacman keyring. Allow disk space for the chroot, package cache, and ISO workspace under `work/`.

### 2.2 Virtual Machine Testing

Test the generated ISO immediately using the included pre-flight QEMU runner:

```bash
# Launch in UEFI mode (recommended)
./scripts/run-qemu.sh uefi

# Launch in BIOS legacy mode
./scripts/run-qemu.sh bios
```

For release verification, follow the [install and reboot checklist](docs/RELEASE_VERIFICATION.md).

### 2.3 Flashing to Physical USB Storage

```bash
# Write directly to a USB drive (replace /dev/sdX with your target drive)
sudo dd bs=4M if=./out/umbrella-os-1.0.0-x86_64.iso of=/dev/sdX status=progress oflag=sync
```

---

## 3. Master Documentation Index

Umbrella OS features a modular documentation suite. Refer to the specialized documents below for comprehensive technical details:

| Document | Primary Focus & Description |
| :--- | :--- |
| **[DESIGN.md](DESIGN.md)** | **Complete A-Z Design System Specification:** Color tokens (`#CC0000`, `#0A0A0A`), typography scale (Roboto / JetBrains Mono), spatial grid, KWin blur compositing, SDDM greeter, Plymouth boot splash, Konsole ANSI matrix, and WCAG accessibility standards. |
| **[MEMORY.md](MEMORY.md)** | **Project State Ledger & Command Center:** Master project memory, quick context restoration, deterministic command log, file tracking, troubleshooting gotchas, and rebuild protocols. |
| **[PHASES.md](PHASES.md)** | **Engineering Lifecycle Roadmap:** 8-phase execution roadmap from architecture to final ISO release packaging and verification. |
| **[docs/prd.md](docs/prd.md)** | **Product Requirements Document (PRD):** Persona definitions (Java Developer, AI Researcher, Viva Evaluator), functional scope, and user stories. |
| **[docs/architecture.md](docs/architecture.md)** | **System Architecture Specification:** Build-time pipelines, boot sequence, `/etc/skel` provisioning engine, and service dependency graphs. |
| **[docs/rules.md](docs/rules.md)** | **Engineering Standards & Anti-Patterns:** Declarative build rules, package hygiene, and anti-patterns for deterministic systems engineering. |
| **[docs/USER_GUIDE.md](docs/USER_GUIDE.md)** | **End-User Manual & Shortcuts:** Desktop shortcuts, shell aliases (`ai`, `aider`, `venv`, `jrun`), privacy apps, and AI pairing instructions. |
| **[docs/VIVA_PREPARATION.md](docs/VIVA_PREPARATION.md)** | **Academic Viva Voce Defense Guide:** Technical Q&A defense handbook mapping Umbrella OS features to core Operating System concepts. |
| **[docs/LIVE_USER_AUTOLOGIN_PLAN.md](docs/LIVE_USER_AUTOLOGIN_PLAN.md)** | **Live User Autologin Architecture:** Technical specification for live account initialization, groups assignment, and SDDM autologin orchestration. |

---

## 4. Live Session and Installed Accounts

When booted into the live environment, Umbrella OS automatically signs into the desktop session:

| Parameter | Value / Setting |
| :--- | :--- |
| **Live Username** | `umbrella` |
| **Password Login** | Disabled for the live `umbrella` and root accounts |
| **Live Sudo** | Limited to launching the graphical installer |
| **Display Session** | KDE Plasma 6 on Wayland |
| **Audio Subsystem** | PipeWire + WirePlumber (Low-latency audio) |
| **Default Shell** | Zsh with completion, autosuggestions, and syntax highlighting |
| **Default Terminal** | Konsole (`Red Queen` profile with 88% opacity blur) |

The installer creates the account you choose. The installed administrator uses their own password for sudo. The installed session uses Plasma's standard lock screen.

---

## 5. Technology Stack and Bundled Tooling

```mermaid
graph LR
    subgraph Core Operating System
        OS1[Arch Linux Kernel]
        OS2[Systemd Init]
        OS3[PipeWire Audio]
        OS4[NetworkManager / iwd]
    end

    subgraph Graphical User Interface
        GUI1[SDDM Greeter - Umbrella Theme]
        GUI2[KDE Plasma 6 Desktop]
        GUI3[KWin Compositor with Gaussian Blur]
        GUI4[Papirus-Dark Icon Set]
    end

    subgraph Developer & AI Runtime
        DEV1[OpenJDK 21 LTS + Maven + Gradle]
        DEV2[Python + ML Libraries]
        DEV3[Docker Container Engine]
        DEV4[Ollama Local AI on Port 11434]
        DEV5[OpenCode]
        DEV6[Code OSS]
    end
```

### 5.1 Software Engineering Tooling
* **Java Stack:** OpenJDK 21 LTS pre-configured with `JAVA_HOME`, Maven (`mvn`), and Gradle.
* **Python Stack:** Arch's current Python with `pip`, `virtualenv`, NumPy, pandas, PyTorch, FastAPI, and Uvicorn.
* **Containerization:** Docker with Compose and Buildx. Use sudo for system Docker administration or configure rootless Docker.
* **Code Editor:** Code - OSS with JetBrains Mono ligatures and editor preferences.

### 5.2 Local Artificial Intelligence Engine
* **Ollama:** The installed system enables `ollama.service` on `127.0.0.1:11434`. Download a model before first use.
* **OpenCode:** The user configuration at `~/.config/opencode/opencode.json` selects Ollama's `llama3.2:latest` model.

### 5.3 Privacy and Secure Communication
* **Encrypted Communication Tools:** Signal Desktop and Element (Matrix).

---

## 6. Directory Structure

```text
Umbrella-Corporation_OS/
|-- DESIGN.md                          # Master A-Z Design System Specification
|-- MEMORY.md                          # Master Project Memory & State Ledger
|-- PHASES.md                          # 8-Phase Engineering Lifecycle Roadmap
|-- README.md                          # Executive Project Overview & Navigation Hub
|-- archiso/                           # Archiso Build Directory
|   |-- pacman.conf                    # Pacman Repositories & Parallel Downloads
|   |-- packages.x86_64                # Complete Declarative Package Manifest
|   |-- profiledef.sh                  # Archiso Profile Definition & Permissions
|   \-- airootfs/                      # Root Filesystem Overlay Tree
|       |-- etc/                       # System Configurations & Skeletons (/etc/skel)
|       \-- usr/                       # System Themes, SDDM, Plymouth, Wallpapers
|-- assets/                            # Raw Source Media, GRUB Banners & Wallpapers
|-- docs/                              # Project Technical Documentation Suite
|   |-- LIVE_USER_AUTOLOGIN_PLAN.md    # Live User Autologin Architecture
|   |-- USER_GUIDE.md                  # End-User Manual & Shortcuts
|   |-- VIVA_PREPARATION.md            # Academic Viva Voce Defense Guide
|   |-- architecture.md                # System Architecture Specification
|   |-- prd.md                         # Product Requirements Document
|   \-- rules.md                       # Engineering Standards & Anti-Patterns
|-- out/                               # Compiled Distribution Output
|   \-- umbrella-os-1.0.0-x86_64.iso   # Bootable ISO
|-- scripts/                           # Automation & Verification Scripts
|   \-- run-qemu.sh                    # QEMU Virtual Machine Test Script
\-- work/                              # Archiso Temporary Build Cache
```

---

## 7. License and Credits

* **Base Framework:** Built on [Arch Linux](https://archlinux.org/) using the `archiso` tooling.
* **Desktop Environment:** [KDE Plasma](https://kde.org/plasma-desktop/) and [KWin](https://invent.kde.org/plasma/kwin).
* **Terminal & Shell:** [Zsh](https://www.zsh.org/) and [Fastfetch](https://github.com/fastfetch-cli/fastfetch).
* **Typography:** [JetBrains Mono](https://www.jetbrains.com/lp/mono/) and [Roboto](https://fonts.google.com/specimen/Roboto).
* **Design Theme:** Red Queen Interface inspired by the Umbrella Corporation aesthetic from the *Resident Evil* universe.
