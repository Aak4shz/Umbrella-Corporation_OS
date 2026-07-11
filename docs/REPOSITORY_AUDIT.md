# Umbrella OS repository audit

## What this repo does

Umbrella OS builds an x86-64 Arch Linux live image with KDE Plasma, a Calamares disk installer, and developer and local AI tools. The audit assumes one person at a time on a VM or workstation, with the built image potentially shared with other users.

Reviewed the tree at `f3be790` on December 4, 2026. The inventory covered 317 tracked paths. Graphify mapped the main flows, and the audit checked the files those flows use, including system configuration and QML omitted from the graph.

## Must fix

### 1. The documented clean build has no Calamares package source

- **What this is.** The ISO package manifest asks Pacman to install Calamares. [Package list](../archiso/packages.x86_64#L12) · [Build instructions](../README.md#L51)
- **Problem.** The Arch sync databases available on the audit host lacked `calamares`, and the project's configured EndeavourOS mirror listed `ckbcomp` but no Calamares package. EndeavourOS documents building its Calamares package separately. A clean builder using the documented repositories has nowhere to get the installer. [Mirror configuration](../archiso/pacman.conf#L102) · [Mirror index](https://mirror.alpix.eu/endeavouros/repo/endeavouros/x86_64/) · [EndeavourOS build documentation](https://github.com/endeavouros-team/EndeavourOS-ISO/blob/main/README.md)
- **Fix.** Build or obtain a versioned, signed Calamares package and put it in a trusted repository the profile can resolve. Record that package as a documented build input.
- **If skipped.** The package transaction can stop before it creates the ISO.

### 2. The installed system retains the live account and passwordless root access

- **What this is.** Calamares copies the live filesystem to disk, adds the chosen account, and runs a cleanup job. [Image source](../archiso/airootfs/etc/calamares/modules/unpackfs.conf#L6) · [Job order](../archiso/airootfs/etc/calamares/settings.conf#L25)
- **Problem.** The cleanup removes console autologin but leaves the live account, its fixed password hash, SDDM autologin, and passwordless sudo for both the live user and `wheel`. The installer adds the chosen account to `wheel`. Choosing a different username leaves the bundled account in the target alongside the new account. [Cleanup](../archiso/airootfs/etc/calamares/modules/shellprocess-archisocleanup.conf#L11) · [Live accounts](../archiso/airootfs/etc/passwd#L9) · [SDDM autologin](../archiso/airootfs/etc/sddm.conf.d/autologin.conf#L1) · [Sudo policy](../archiso/airootfs/etc/sudoers.d/umbrella#L1) · [Installed user groups](../archiso/airootfs/etc/calamares/modules/users.conf#L5)
- **Fix.** Separate the SDDM theme from autologin. Remove live-only account access, autologin, and sudo policy from the target. Give the installed administrator a password-required policy, and preserve the chosen account if its name matches the live account. Make this cleanup fail the installation if it cannot complete.
- **If skipped.** A machine installed for a different owner can open a session with the live account and retain both the live and installed users' passwordless admin access.

### 3. The installer package repository bypasses the normal signing policy

- **What this is.** Pacman verifies the packages used to build the filesystem that ships to users. [Build package policy](../archiso/pacman.conf#L44)
- **Problem.** The EndeavourOS section uses `Optional TrustAll`. Packages can be accepted without signatures, and signatures from keys present in the keyring do not need the normal trust level. HTTPS does not establish that an accepted package was signed by the intended maintainer. [Repository override](../archiso/pacman.conf#L102) · [Pacman signature documentation](https://man.archlinux.org/man/pacman.conf.5.en#PACKAGE_AND_DATABASE_SIGNATURE_CHECKING)
- **Fix.** Import and verify the expected signing key through a trusted source and require trusted package signatures. Use that same policy for the Calamares package in finding 1.
- **If skipped.** A compromised package source can put unverified code into the image every user installs.

### 4. The installed kernel preset still points at the live configuration that cleanup deletes

- **What this is.** An initramfs is the early filesystem the kernel uses before it can mount the installed root disk. The `linux` preset tells mkinitcpio how to build it. [Live kernel preset](../archiso/airootfs/etc/mkinitcpio.d/linux.preset#L3)
- **Problem.** Cleanup deletes the live config. The copied preset still passes that exact file to mkinitcpio, and Calamares runs initramfs generation immediately afterward. The `initcpiocfg` module configures the normal mkinitcpio file, which does not repair the preset's explicit path. Every cleanup command also suppresses errors using a leading minus. [Cleanup](../archiso/airootfs/etc/calamares/modules/shellprocess-archisocleanup.conf#L11) · [Installer sequence](../archiso/airootfs/etc/calamares/settings.conf#L36) · [Calamares initcpio job](https://github.com/calamares/calamares/blob/calamares/src/modules/initcpio/InitcpioJob.cpp) · [mkinitcpio manual](https://man.archlinux.org/man/mkinitcpio.8.en) · [Shellprocess error handling](https://github.com/calamares/calamares/blob/calamares/src/modules/shellprocess/shellprocess.conf)
- **Fix.** Install the standard target `linux` preset before the initcpio job. Make this transition mandatory and verify the resulting image boots from disk without the ISO.
- **If skipped.** The partitioning and filesystem copy can succeed before initramfs generation aborts or leaves a machine that cannot boot.

### 5. Calamares silently skips the installed service configuration

- **What this is.** This module should enable installed services and disable units used only by the live environment. [Installer service config](../archiso/airootfs/etc/calamares/modules/services-systemd.conf#L5)
- **Problem.** Upstream Calamares reads a `units` list. This file sets `services`, `disable`, and `targets`, so the upstream module runs an empty list. The copied `pacman-init.service` enable link can remain even though its required keyring mount was removed. Ollama and Docker have no separate enablement in the live overlay. [Upstream module](https://github.com/calamares/calamares/blob/calamares/src/modules/services-systemd/main.py#L67) · [Keyring service](../archiso/airootfs/etc/systemd/system/pacman-init.service#L1) · [Mount cleanup](../archiso/airootfs/etc/calamares/modules/shellprocess-archisocleanup.conf#L14)
- **Fix.** Express each service action using the supported schema. Set the default target using `systemctl set-default` where needed, remove live-only enable links, and check the target's unit state before unmount.
- **If skipped.** Calamares can appear to configure services while the installed machine boots with a broken live unit and without expected developer services.

### 6. Opening the installer can loosen X11 access for all local users

- **What this is.** The graphical installer wrapper grants display access before launching a privileged process. [Installer launcher](../archiso/airootfs/usr/local/bin/umbrella-installer#L13)
- **Problem.** When `DISPLAY` and `xhost` are available, the wrapper uses the X11 `local` access family. That family covers local connections generally. The script also keeps the grant after exit and preserves a broad environment through sudo. [X.Org xhost manual](https://man.archlinux.org/man/xorg-xhost/xhost.1#NAMES) · [Launch command](../archiso/airootfs/usr/local/bin/umbrella-installer#L23)
- **Fix.** Use the installer's supported privileged-launch path with only the display credentials it requires. If an X11 access grant is unavoidable, scope it to the privileged identity and revoke it on exit.
- **If skipped.** On an X11 session with another local account or service, it is easier for unrelated processes to access the desktop after the installer opens.

### 7. The QEMU runner can report UEFI while starting BIOS and cannot install to a disk

- **What this is.** The README uses this runner to validate both supported firmware modes. [VM instructions](../README.md#L67)
- **Problem.** The runner looks for old OVMF filenames, falls back to BIOS, forces hardware acceleration, and attaches only the ISO. A harmless QEMU substitute confirmed that a UEFI request and an invalid mode both reached QEMU without UEFI firmware or a writable disk. The standard OVMF files were present under their current names, while `/dev/kvm` was absent on the audit host. [VM launcher](../scripts/run-qemu.sh#L9) · [Arch OVMF file list](https://archlinux.org/packages/extra/any/edk2-ovmf/files/)
- **Fix.** Validate the mode, fail a UEFI request if firmware is unavailable, use a disposable writable UEFI variable store, and allow software acceleration. Provide an explicit install-and-reboot check using a disposable virtual disk.
- **If skipped.** A BIOS run can be mistaken for UEFI validation, and a live desktop smoke test can miss installation failures.

### 8. The documented post-install helper executes moving downloads and reports partial setup as complete

- **What this is.** The user guide asks users to run the helper before pulling an AI model. [User guide](USER_GUIDE.md#L37)
- **Problem.** The helper builds the current AUR checkout without review, streams remote installers into a shell, and installs an unpinned Python package with `--break-system-packages`. If the package batch, Python install, or initramfs rebuild fails, it can still print “setup complete.” The Ollama step enables a unit without starting it for the next command. [Setup helper](../archiso/airootfs/usr/local/bin/umbrella-post-install.sh#L15)
- **Fix.** Use signed OS packages for the base setup. Make extra downloads optional and versioned, use the existing `pipx` package for Aider, and report each failed operation with a failing exit status. Start Ollama when the user chooses immediate setup.
- **If skipped.** A new workstation can be left partly configured while users are told to proceed, or it can run changed third-party code they have never reviewed.

### 9. The SSH overlay allows passwords for a publicly documented admin-capable account

- **What this is.** The image ships OpenSSH and an Archiso SSH drop-in. [Package list](../archiso/packages.x86_64#L83) · [SSH policy](../archiso/airootfs/etc/ssh/sshd_config.d/10-archiso.conf#L1)
- **Problem.** The drop-in explicitly enables password authentication. The live account uses a documented shared password and can run any command with sudo. This network risk is conditional on starting SSH. The tree does not enable the daemon by default. [Live account policy](LIVE_USER_AUTOLOGIN_PLAN.md#L24) · [Sudo policy](../archiso/airootfs/etc/sudoers.d/umbrella#L1)
- **Fix.** Disable SSH password authentication for the live image and remove the live-only drop-in from the installed target. Use individually provisioned keys for optional remote administration.
- **If skipped.** A user who enables SSH to administer the live image can expose administrator access to others on the network.

### 10. The live initialization service overwrites existing profile files

- **What this is.** A root service seeds the live user's desktop and shell settings from `/etc/skel`. [Live service](../archiso/airootfs/etc/systemd/system/umbrella-live-init.service#L1)
- **Problem.** The script copies the entire skeleton into the home on every service execution, recursively changes ownership to a hardcoded UID/GID, and ignores ownership failures. Restarting it after changing a bundled file, such as `.zshrc`, replaces the user's edit. [Live initialization](../archiso/airootfs/usr/local/bin/umbrella-live-init.sh#L7)
- **Fix.** Seed the home only on first creation, resolve the account's actual IDs, and surface ownership failures. Remove the live seeding service from the installed target.
- **If skipped.** A service restart or future persistent live session can silently reset user settings.

### 11. New desktop users get root-equivalent Docker access and raw input access

- **What this is.** The user module assigns extra groups to every administrator it creates. [User groups](../archiso/airootfs/etc/calamares/modules/users.conf#L5)
- **Problem.** Membership in `docker` gives root-level access whenever the system Docker daemon runs, even after passwordless sudo is fixed. On systems with the default input device rules, `input` membership also gives user processes direct access to input devices. The normal desktop needs neither grant for every user. [Docker privilege documentation](https://docs.docker.com/engine/install/linux-postinstall/#manage-docker-as-a-non-root-user)
- **Fix.** Remove both groups from the default assignment. Make privileged Docker membership an informed opt-in, or offer rootless Docker.
- **If skipped.** Ordinary applications under the user's account inherit access well beyond the usual desktop permissions.

## Should fix

### 12. OpenCode ignores the bundled configuration

- **What this is.** The skeleton is supposed to configure OpenCode to use a local Ollama model. [Bundled configuration](../archiso/airootfs/etc/skel/.config/opencode/config.json#L1)
- **Problem.** The file is named `config.json` instead of the documented `opencode.json` or `opencode.jsonc`. The flat `provider` object also does not match the documented provider model. A clean user's OpenCode launch therefore does not get the advertised local configuration. [OpenCode config discovery](https://opencode.ai/docs/config/) · [Ollama provider configuration](https://opencode.ai/docs/providers/#ollama)
- **Fix.** Use the documented filename and schema for the version shipped in the image. Verify model discovery and one response in a fresh user profile.
- **If skipped.** The first-run OpenCode workflow requires manual provider setup even after Ollama and the model are ready.

### 13. The BIOS menu offers tools the package set does not provide

- **What this is.** The BIOS menu offers a memory test and a screen-reader boot option. [Memory test item](../archiso/syslinux/archiso_tail.cfg#L10) · [Screen-reader item](../archiso/syslinux/archiso_sys-linux.cfg#L11)
- **Problem.** The resolved Arch package set did not include Memtest86+, `alsa-utils`, or `espeakup`. The sound helper calls ALSA utilities, and the speech service calls `espeakup`. The tree also contains no enable link for its speech service. [Package list](../archiso/packages.x86_64) · [Speech service](../archiso/airootfs/etc/systemd/system/livecd-talk.service#L1) · [Sound helper](../archiso/airootfs/usr/local/bin/livecd-sound#L177)
- **Fix.** Keep the screen-reader option and supply its tools and service wiring. Ship the memory test files or remove that menu item.
- **If skipped.** A user can select a menu item that fails, including the option intended to make installation accessible.

### 14. The custom lock screen is installed in a package the screen locker does not load

- **What this is.** The theme ships an unlock interface under the global Look and Feel package. [Custom locker](../archiso/airootfs/usr/share/plasma/look-and-feel/org.umbrella.redqueen.desktop/contents/lockscreen/LockScreenUi.qml#L1)
- **Problem.** Current Plasma's screen locker loads its main QML from the selected `Plasma/Shell` package. The repository selects a global theme and provides no matching shell package. The standalone password preview does not exercise Plasma's real unlock path. [Theme selection](../archiso/airootfs/etc/skel/.config/kdeglobals#L7) · [Upstream screen locker](https://github.com/KDE/kscreenlocker/blob/master/greeter/greeterapp.cpp#L459)
- **Fix.** Document the stock locker as the shipped behavior. If the custom locker is required, package it using the supported shell entry point and verify actual lock, failed authentication, and unlock in a VM.
- **If skipped.** The desktop can load a stock lock screen while reviews and screenshots approval are based on a simulator.

### 15. The SDDM login screen hides authentication failures and forces the first session

- **What this is.** This is the real login greeter shown after logout and on installed systems. [Greeter form](../archiso/airootfs/usr/share/sddm/themes/umbrella-sddm/Main.qml#L204)
- **Problem.** Both submit paths always pass session index `0`. The file has no authentication failure handler. A user with more than one session cannot choose it, and entering a wrong password leaves no visible explanation. [Login button](../archiso/airootfs/usr/share/sddm/themes/umbrella-sddm/Main.qml#L222) · [Upstream SDDM theme contract](https://github.com/sddm/sddm/blob/develop/docs/THEMING.md) · [Upstream failure handling example](https://github.com/sddm/sddm/blob/develop/data/themes/maldives/Main.qml#L40)
- **Fix.** Add a session selector defaulting to the last successful session, and show a failure message while clearing the password field.
- **If skipped.** Users may repeatedly retry a failed login or be unable to switch to a session that works on their hardware.

### 16. The installed system loses logs on reboot

- **What this is.** The live overlay asks journald to store logs only in memory. [Journal config](../archiso/airootfs/etc/systemd/journald.conf.d/volatile-storage.conf#L1)
- **Problem.** The target cleanup leaves that live-specific setting in place. An installed system that fails to start the desktop or a service can lose the previous boot's diagnostic evidence on the next reboot. [Target cleanup](../archiso/airootfs/etc/calamares/modules/shellprocess-archisocleanup.conf#L11)
- **Fix.** Remove the volatile-journal override from the target, allowing the installed system's standard journal policy.
- **If skipped.** Boot and service failures are harder to diagnose after the first restart.

### 17. The advertised offline developer setup omits applications and shell components

- **What this is.** The README and user guide describe Aider, an Aider config, and a ready-to-use Oh My Zsh and Powerlevel10k environment. [Bundled tooling claims](../README.md#L151) · [User guide](USER_GUIDE.md#L9)
- **Problem.** The package list and overlay contain no Aider executable or Aider config. The Zsh config sources Oh My Zsh only if it already exists under the new user's home. Those components depend on a separate online helper. The shell also hardcodes a Python 3.12 module path even though the ISO manifest takes the rolling `python` package. [Package list](../archiso/packages.x86_64#L94) · [Shell setup](../archiso/airootfs/etc/skel/.zshrc#L3) · [Optional installations](../archiso/airootfs/usr/local/bin/umbrella-post-install.sh#L44)
- **Fix.** Align the docs with the packages that actually boot offline. Remove the hardcoded `PYTHONPATH` and only claim bundled tools that the build installs and tests.
- **If skipped.** A first-time user following the offline instructions encounters missing commands or settings.

### 18. The release has no repeatable end-to-end verification

- **What this is.** The project requirements call for BIOS and UEFI boot, correct theming, and a working developer and AI stack. [Acceptance criteria](prd.md#L166)
- **Problem.** The tree has visual previews and a live-boot helper but no tracked automated release tests or build workflow. The manifest pulls from rolling repositories, and there is no shipped package-version inventory to tie verification to an ISO. A preview reaching its finished screen cannot validate partitioning, account cleanup, or a reboot from disk. [Build input](../archiso/packages.x86_64) · [Simulated progress](../scripts/preview-installer.qml#L675) · [Release checklist](../PHASES.md#L245)
- **Fix.** Keep a small release checklist or smoke test that builds from verified inputs, records the package inventory, boots both modes, installs onto a disposable disk, and reboots without the ISO. Check target accounts, sudo policy, and key services before calling the release complete.
- **If skipped.** A dependency change or installer regression can reach users despite passing the visual previews.

## Nice to have

### 19. The installer preview gives the wrong city time during daylight saving time

- **What this is.** The location preview displays a live clock for the selected city. [Clock calculation](../scripts/preview-installer.qml#L180)
- **Problem.** It applies a fixed offset from its city table. Selecting New York in July shows a time one hour behind local time because the table uses the winter offset year-round. This is a preview issue. Calamares runs a separate locale module. [New York entry](../scripts/preview-installer.qml#L106) · [Real installer sequence](../archiso/airootfs/etc/calamares/settings.conf#L19)
- **Fix.** Use each city's IANA time zone and a date-aware formatter, or label the displayed value as a standard-time preview.
- **If skipped.** The demo gives a wrong time for part of the year.

### 20. The image ships duplicate assets and an unused splash backup

- **What this is.** The overlay contains both runtime assets and spare copies. [SDDM image directory](../archiso/airootfs/usr/share/sddm/themes/umbrella-sddm/images/) · [Splash asset directory](../archiso/airootfs/usr/share/plasma/look-and-feel/org.umbrella.redqueen.desktop/contents/splash/)
- **Problem.** File hashing found 20 redundant image or font copies inside the ISO overlay, totaling 7,238,595 raw bytes. For example, the SDDM background and its alternate filename contain the same data as the desktop welcome wallpaper. The production splash backup has 163 lines and no tracked reference. [Greeter background setting](../archiso/airootfs/usr/share/sddm/themes/umbrella-sddm/theme.conf#L1) · [Splash backup](../archiso/airootfs/usr/share/plasma/look-and-feel/org.umbrella.redqueen.desktop/contents/splash/Splash.qml.bak)
- **Fix.** Remove the backup from the overlay. Share identical files where their consumers can use a common path, and verify theme assets after consolidating them.
- **If skipped.** Maintainers keep updating multiple copies of the same assets. The raw duplicate size does not measure the savings after SquashFS compression.

## Verification and limits

- Bash parsed 15 scripts. Zsh parsed its three startup files. The two installer launchers passed desktop-entry validation. The sudoers fragment parsed, with a host ownership warning unrelated to the repository file.
- All six tracked strict JSON files and 18 Calamares YAML and branding descriptors parsed. YAML parsing checked syntax. Upstream module source supplied the semantic checks.
- The six standalone QML previews, the production splash component, and the SDDM Qt 6 test greeter started offscreen. Qt's linter flagged layout assignments, unqualified references, and conflicting opacity initialization in the production splash. Those warnings did not prevent startup in the short local smoke checks.
- The package check used the host's Arch sync databases and the configured mirror index. It resolved the Arch portion without installing packages. The package database recognizes `p7zip` and `ttf-font-awesome` as provided names.
- One smaller finding was left outside the ranked list. The README and user guide give conflicting root credentials. Removing the shared credentials and aligning the docs are covered by findings 2 and 9.

**Verdict.** Fix the signed build inputs and the installed account, initramfs, and service setup before distributing a new ISO.

**Lean.** Remove 163 backup lines and consolidate up to 20 duplicate copies in the overlay.

**Verification limits.** This was a source audit with focused local checks. Full ISO compilation, live boot, disk install and reboot, actual Plasma authentication, Plymouth rendering, hardware compatibility, binary provenance, and package-version CVE coverage remain unverified.
