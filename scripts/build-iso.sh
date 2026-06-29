#!/usr/bin/env bash
set -euo pipefail

if (( EUID == 0 )) || (( $# != 0 )); then
    printf 'Run %s without arguments as a regular user on x86_64 Arch Linux.\n' "$0" >&2
    exit 1
fi
for tool in gpg gpgconf grub-mkstandalone makechrootpkg mkarchiso mkarchroot pacman-key repo-add sudo; do
    if ! command -v "$tool" >/dev/null; then
        printf 'Required build tool is missing: %s\n' "$tool" >&2
        exit 1
    fi
done

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
mkdir -p -- "$root/work" "$root/out"
work=$(mktemp -d -- "$root/work/iso.XXXXXXXX")
temporary=$(mktemp -d /tmp/umbrella-build.XXXXXXXX)
export GNUPGHOME="$temporary/signing"
keyring="$temporary/pacman-keys"
trap 'gpgconf --kill gpg-agent || true
      rm -rf -- "$GNUPGHOME"
      if [[ -d "$keyring" ]]; then
          sudo gpgconf --homedir "$keyring" --kill gpg-agent || true
          sudo rm -rf -- "$keyring"
      fi
      rm -rf -- "$temporary"' EXIT
mkdir -m 700 -- "$GNUPGHOME"
mkdir -- "$temporary/repo" "$work/cache" "$work/chroot" "$work/out"
ln -s -- "$work/cache" "$temporary/cache"
printf 'Build workspace: %s\n' "$work"

sudo mkarchroot -C "$root/archiso/pacman.conf" "$work/chroot/root" base-devel
for package in calamares ckbcomp; do
    mkdir -- "$work/$package"
    cp -- "$root/packaging/$package/PKGBUILD" "$work/$package/"
    (cd -- "$work/$package" && PKGDEST="$temporary/repo" makechrootpkg -c -r "$work/chroot")
done

gpg --batch --passphrase '' --quick-generate-key 'Umbrella OS ISO build' ed25519 sign 1d
fingerprint=$(gpg --batch --with-colons --list-secret-keys | awk -F: '$1 == "fpr" { print $10 }')
for package in "$temporary/repo/"*.pkg.tar.zst; do
    gpg --batch --local-user "$fingerprint" --detach-sign "$package"
done
repo-add --include-sigs -s -k "$fingerprint" "$temporary/repo/umbrella-build.db.tar.gz" \
    "$temporary/repo/"*.pkg.tar.zst

sudo pacman-key --gpgdir "$keyring" --init
sudo pacman-key --gpgdir "$keyring" --populate archlinux
gpg --batch --export "$fingerprint" | sudo pacman-key --gpgdir "$keyring" --add -
sudo pacman-key --gpgdir "$keyring" --lsign-key "$fingerprint"

sed -e "/^\[options\]$/a GPGDir = $keyring\nCacheDir = $temporary/cache" \
    -e "/^\[core\]$/i [umbrella-build]\nSigLevel = Required TrustedOnly\nServer = file://$temporary/repo\n" \
    "$root/archiso/pacman.conf" \
    > "$temporary/pacman.conf"
sudo mkarchiso -v -r -C "$temporary/pacman.conf" -w "$work/image" -o "$work/out" "$root/archiso"
mv -- "$work/out/"*.iso "$root/out/"
