#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

cat > "$tmp/qemu-system-x86_64" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$QEMU_TEST_ARGS"
EOF
chmod +x "$tmp/qemu-system-x86_64"
export PATH="$tmp:$PATH"
export QEMU_TEST_ARGS="$tmp/args"
export OVMF_CODE="$tmp/OVMF_CODE.fd" OVMF_VARS="$tmp/OVMF_VARS.fd"
iso="$tmp/live.iso"
disk="$tmp/install,disk.qcow2"
touch "$iso" "$disk"
runner="$root/scripts/run-qemu.sh"

if "$runner" typo "$iso" > "$tmp/output" 2>&1; then
    echo 'An invalid firmware mode reached QEMU' >&2
    exit 1
fi
if "$runner" uefi "$iso" > "$tmp/output" 2>&1; then
    echo 'UEFI boot continued without the firmware files' >&2
    exit 1
fi

printf 'firmware' > "$OVMF_CODE"
printf 'variables' > "$OVMF_VARS"
"$runner" uefi "$iso" "$disk" > "$tmp/output"
grep -Fx -- 'q35,accel=kvm:tcg' "$QEMU_TEST_ARGS"
grep -Fx -- 'once=d' "$QEMU_TEST_ARGS"
grep -Fx -- 'hda-output' "$QEMU_TEST_ARGS"
grep -Fx -- "if=pflash,unit=0,format=raw,readonly=on,file=$OVMF_CODE" "$QEMU_TEST_ARGS"
grep -Fx -- "if=pflash,unit=1,format=raw,file=$tmp/install,,disk.qcow2.ovmf-vars.fd" "$QEMU_TEST_ARGS"
grep -Fx -- "if=virtio,format=qcow2,file=$tmp/install,,disk.qcow2" "$QEMU_TEST_ARGS"
cmp -- "$OVMF_VARS" "$disk.ovmf-vars.fd"

printf 'modified by firmware' > "$disk.ovmf-vars.fd"
"$runner" uefi - "$disk" > "$tmp/output"
test "$(cat -- "$disk.ovmf-vars.fd")" = 'modified by firmware'
if grep -Fx -- '-cdrom' "$QEMU_TEST_ARGS"; then
    echo 'Disk-only boot attached an ISO' >&2
    exit 1
fi

"$runner" bios "$iso" > "$tmp/output"
if grep -F -- 'if=pflash' "$QEMU_TEST_ARGS"; then
    echo 'BIOS boot attached UEFI firmware' >&2
    exit 1
fi
printf '%s\n' 'QEMU launcher checks passed'
