#!/usr/bin/env bash
# Usage: ./scripts/run-qemu.sh [uefi|bios] [ISO or -] [QCOW2 disk]
set -euo pipefail

MODE="${1:-uefi}"
ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
ISO_PATH="${2:-$ROOT_DIR/out/umbrella-os-1.0.0-x86_64.iso}"
DISK="${3:-}"

if [[ $# -gt 3 || ( "$MODE" != uefi && "$MODE" != bios ) ]]; then
    printf 'Usage: %s [uefi|bios] [ISO or -] [QCOW2 disk]\n' "$0" >&2
    exit 2
fi
if [[ "$ISO_PATH" != - && ! -f "$ISO_PATH" ]]; then
    printf 'ISO image not found: %s\n' "$ISO_PATH" >&2
    exit 1
fi
if [[ ( "$ISO_PATH" == - || -n "$DISK" ) && ! -f "$DISK" ]]; then
    printf 'An existing QCOW2 disk image is required: %s\n' "$DISK" >&2
    exit 1
fi

qemu_args=(
    -machine q35,accel=kvm:tcg
    -m 4096
    -smp 4
    -device ich9-intel-hda
    -device hda-output
)

if [[ "$ISO_PATH" != - ]]; then
    qemu_args+=(-cdrom "$ISO_PATH" -boot once=d)
fi
if [[ -n "$DISK" ]]; then
    qemu_args+=(-drive "if=virtio,format=qcow2,file=${DISK//,/,,}")
fi

if [[ "$MODE" == uefi ]]; then
    OVMF_CODE="${OVMF_CODE:-/usr/share/edk2/x64/OVMF_CODE.4m.fd}"
    OVMF_VARS="${OVMF_VARS:-/usr/share/edk2/x64/OVMF_VARS.4m.fd}"
    if [[ ! -r "$OVMF_CODE" || ! -r "$OVMF_VARS" ]]; then
        printf 'UEFI requires both OVMF firmware files. Install edk2-ovmf or set OVMF_CODE and OVMF_VARS.\n' >&2
        exit 1
    fi

    if [[ -n "$DISK" ]]; then
        vars_file="$DISK.ovmf-vars.fd"
        if [[ ! -e "$vars_file" && ! -L "$vars_file" ]]; then
            temp_vars=$(mktemp -- "${DISK}.ovmf.XXXXXXXX")
            trap 'rm -f -- "$temp_vars"' EXIT
            cp -- "$OVMF_VARS" "$temp_vars"
            ln -T -- "$temp_vars" "$vars_file"
        fi
        if [[ ! -f "$vars_file" || -L "$vars_file" ]]; then
            printf 'Invalid UEFI variable store: %s\n' "$vars_file" >&2
            exit 1
        fi
    else
        temp_vars=$(mktemp)
        trap 'rm -f -- "$temp_vars"' EXIT
        cp -- "$OVMF_VARS" "$temp_vars"
        vars_file="$temp_vars"
    fi
    qemu_args+=(
        -drive "if=pflash,unit=0,format=raw,readonly=on,file=${OVMF_CODE//,/,,}"
        -drive "if=pflash,unit=1,format=raw,file=${vars_file//,/,,}"
    )
fi

printf 'Launching Umbrella OS in %s mode\n' "$MODE"
qemu-system-x86_64 "${qemu_args[@]}"
