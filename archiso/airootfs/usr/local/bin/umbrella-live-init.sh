#!/usr/bin/env bash
# ==============================================================================
# Umbrella OS - Live User Session Initialization Script
# ==============================================================================
set -euo pipefail

if ! account=$(getent -s files passwd umbrella); then
    useradd --no-create-home --user-group --shell /usr/bin/zsh \
        --comment "Umbrella Corporation Live User" umbrella
    account=$(getent -s files passwd umbrella)
fi
IFS=: read -r _ _ uid gid _ home _ <<< "$account"

if [[ -d "$home" ]]; then
    exit 0
fi

# Publish the home after seeding succeeds so a restart can retry a failed copy.
stage=$(mktemp -d "${home%/*}/.umbrella.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
cp -aT -- /etc/skel "$stage"
chmod 0750 -- "$stage"
chown -hR -- "$uid:$gid" "$stage"
mv -T --update=none-fail -- "$stage" "$home"
