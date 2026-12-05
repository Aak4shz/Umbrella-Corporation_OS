#!/usr/bin/env bash
set -euo pipefail

if getent -s files passwd umbrella >/dev/null; then
    echo "The copied image contains the live account." >&2
    exit 1
fi

live_units=(
    umbrella-live-init.service choose-mirror.service livecd-talk.service
    livecd-alsa-unmuter.service pacman-init.service etc-pacman.d-gnupg.mount
)
systemctl --root=/ disable "${live_units[@]}"
for unit in "${live_units[@]}"; do
    rm -f -- "/etc/systemd/system/$unit"
done

rm -f -- /etc/mkinitcpio.conf.d/archiso.conf \
    /etc/sddm.conf.d/autologin.conf \
    /etc/ssh/sshd_config.d/10-archiso.conf \
    /etc/sudoers.d/umbrella \
    /etc/systemd/journald.conf.d/volatile-storage.conf \
    /etc/systemd/logind.conf.d/do-not-suspend.conf \
    /etc/systemd/system/getty@tty1.service.d/autologin.conf \
    /etc/xdg/kdeglobals /etc/xdg/kscreenlockerrc \
    /etc/skel/Desktop/install-umbrella.desktop \
    /usr/share/applications/install-umbrella.desktop \
    /usr/local/bin/umbrella-installer /usr/local/bin/umbrella-live-init.sh \
    /root/.automated_script.sh /root/.zlogin

# Archiso empties /boot before making the SquashFS.
kernel=$(pacman -Qlq linux | grep -Ex '/usr/lib/modules/[^/]+/vmlinuz')
install -Dm644 -- "$kernel" /boot/vmlinuz-linux
sed 's/%PKGBASE%/linux/g' /usr/share/mkinitcpio/hook.preset \
    | install -Dm644 /dev/stdin /etc/mkinitcpio.d/linux.preset
