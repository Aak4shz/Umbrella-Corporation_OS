# Verify an Umbrella OS release

Run the checks on an updated x86-64 Arch host. Use separate disposable VM disks for BIOS and UEFI.

The installer fixture can also run on an Arch host with Bubblewrap, mkinitcpio, and PyYAML. The QML tests use the Qt 6 test runner.

```bash
python scripts/test-live-install.py
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software /usr/lib/qt6/bin/qmltestrunner -input scripts/tests
```

## Build and check the media

```bash
bash tests/run-qemu.sh
./scripts/build-iso.sh
sha256sum out/umbrella-os-1.0.0-x86_64.iso
```

Record the Git revision, ISO hash, and included `/arch/pkglist.x86_64.txt` for the artifact you test. Check reported package advisories against that inventory before publishing.

## Boot and install in each firmware mode

Run these commands once with `mode=uefi` and once with `mode=bios`. Install on the only writable guest disk. Shut down the guest after installation, then run the disk-only command.

```bash
mode=uefi
vm_dir=$(mktemp -d "$PWD/work/verify-$mode.XXXXXXXX")
qemu-img create -f qcow2 "$vm_dir/system.qcow2" 32G
./scripts/run-qemu.sh "$mode" out/umbrella-os-1.0.0-x86_64.iso "$vm_dir/system.qcow2"
./scripts/run-qemu.sh "$mode" - "$vm_dir/system.qcow2"
```

- In the live VM, confirm that the firmware mode matches your request, Plasma signs in locally, the speech boot option starts its console screen reader, and the installer opens.
- Install with a username other than `umbrella` in one VM. In the other VM, choose `umbrella` to check that the former live name is available for installation.
- In each installed VM, sign in using the password chosen in Calamares. Check that a wrong password shows a message, the desktop can lock and unlock, and `sudo -k; sudo -n true` fails until normal password authentication. In the VM with a different username, confirm that `getent passwd umbrella` finds no account.
- In the installed VM, check that `/boot/vmlinuz-linux` and `/boot/initramfs-linux.img` exist. Confirm that `systemctl get-default` returns `graphical.target` and that NetworkManager, SDDM, Ollama, and Docker are running. The live account initialization and Pacman keyring units should be absent.
- Run `sudo pacman-key --list-keys` and check that the Arch signing keys are available. Reboot and confirm that `journalctl -b -1` can read the preceding boot.
- Run `ollama pull llama3.2`, then launch `opencode` and send a short prompt using the configured local model.

Record the result for each mode and the hardware used. The release check is complete after both guests boot from disk and pass the installed-system checks.
