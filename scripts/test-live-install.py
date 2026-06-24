#!/usr/bin/env python3
"""Check live/target isolation on Arch using bubblewrap, mkinitcpio and PyYAML."""

from pathlib import Path
import shutil
import subprocess
import tempfile

import yaml

OVERLAY = Path(__file__).resolve().parents[1] / "archiso/airootfs"
MODULES = OVERLAY / "etc/calamares/modules"


def load(path):
    return yaml.safe_load(path.read_text())


def run_in_fixture(root, *command, check=True):
    result = subprocess.run(
        ["bwrap", "--unshare-user", "--unshare-pid", "--unshare-ipc", "--die-with-parent",
         "--uid", "0", "--gid", "0",
         "--bind", str(root), "/", "--ro-bind", "/usr", "/usr",
         "--bind", str(root / "usr/local"), "/usr/local",
         "--bind", str(root / "usr/lib/modules"), "/usr/lib/modules",
         "--bind", str(root / "usr/lib/systemd/system"), "/usr/lib/systemd/system",
         "--bind", str(root / "usr/share/applications"), "/usr/share/applications",
         "--proc", "/proc", "--dev", "/dev", "--chdir", "/", "--clearenv",
         "--setenv", "PATH", "/usr/bin", "--setenv", "HOME", "/root", *command],
        text=True, capture_output=True,
    )
    if check and result.returncode:
        raise AssertionError(f"{' '.join(command)} failed:\n{result.stdout}{result.stderr}")
    return result


settings = load(OVERLAY / "etc/calamares/settings.conf")
jobs = next(step["exec"] for step in settings["sequence"] if "exec" in step)
assert jobs.index("unpackfs") < jobs.index("shellprocess@archisocleanup") < jobs.index("users")
assert jobs.index("shellprocess@archisocleanup") < jobs.index("initcpio")
assert jobs.index("services-systemd") < jobs.index("umount")

unpack = load(MODULES / "unpackfs.conf")["unpack"][0]
assert unpack["source"] == "/run/archiso/airootfs" and unpack["sourcefs"] == "file"
mounts = {entry["mountPoint"]: entry for entry in load(MODULES / "mount.conf")["extraMounts"]}
for mount_point in ("/dev", "/run/udev"):
    assert ",".join(mounts[mount_point]["options"]) == "bind", mount_point

cleanup = load(MODULES / "shellprocess-archisocleanup.conf")
assert not cleanup["dontChroot"]
users = load(MODULES / "users.conf")
assert users["sudoersGroup"] == "wheel" and "wheel" in users["defaultGroups"]
assert not {"docker", "input"} & set(users["defaultGroups"])
assert users["user"]["shell"] == "/usr/bin/zsh"

with tempfile.TemporaryDirectory() as temporary:
    root = Path(temporary)
    for path in ("etc", "root", "usr/local", "usr/share/applications"):
        shutil.copytree(OVERLAY / path, root / path, symlinks=True)
    (root / "root/.gnupg").chmod(0o700)
    (root / "tmp").mkdir()
    (root / "tmp").chmod(0o1777)
    (root / "run").mkdir()
    shutil.copy("/etc/login.defs", root / "etc/login.defs")
    for path in ("bin", "sbin", "lib", "lib64"):
        (root / path).symlink_to("usr/lib" if path.startswith("lib") else "usr/bin")

    accounts = {}
    for name in ("passwd", "shadow", "group", "gshadow"):
        path = root / "etc" / name
        accounts[path] = path.read_bytes()
        assert b"umbrella" not in accounts[path]
    assert (root / "etc/shadow").read_text().splitlines()[0].split(":")[1] == "!"

    # An already populated live home must survive startup and a later service restart.
    home = root / "home/umbrella"
    home.mkdir(parents=True)
    edited = home / ".zshrc"
    edited.write_text("# Local edit\n")

    unit_dir = root / "usr/lib/systemd/system"
    unit_dir.mkdir(parents=True)
    for name, target in (
        ("NetworkManager.service", "multi-user.target"), ("sddm.service", "graphical.target"),
        ("docker.service", "multi-user.target"), ("ollama.service", "multi-user.target"),
        ("fstrim.timer", "timers.target"),
    ):
        (unit_dir / name).write_text(f"[Install]\nWantedBy={target}\n")
    (unit_dir / "graphical.target").write_text("[Unit]\nDescription=Graphical Target\n")
    (root / "etc/pacman.conf").write_text("[options]\nArchitecture = auto\n")
    package = root / "var/lib/pacman/local/linux-1-1"
    package.mkdir(parents=True)
    shutil.copyfile("/var/lib/pacman/local/ALPM_DB_VERSION", package.parent / "ALPM_DB_VERSION")
    (package / "desc").write_text("%NAME%\nlinux\n\n%VERSION%\n1-1\n")
    (package / "files").write_text("%FILES%\nusr/lib/modules/1-arch/vmlinuz\n")
    kernel = root / "usr/lib/modules/1-arch/vmlinuz"
    kernel.parent.mkdir(parents=True)
    kernel.write_bytes(b"fixture kernel")

    run_in_fixture(root, "bash", "/usr/local/bin/umbrella-live-init.sh")
    live_user = run_in_fixture(root, "getent", "passwd", "umbrella").stdout.strip().split(":")
    assert live_user[5:] == ["/home/umbrella", "/usr/bin/zsh"]
    status = run_in_fixture(root, "getent", "shadow", "umbrella").stdout.split(":")[1]
    assert status == "!"
    run_in_fixture(root, "bash", "/usr/local/bin/umbrella-live-init.sh")
    assert edited.read_text() == "# Local edit\n"
    prepare = cleanup["script"][0]
    result = run_in_fixture(root, "bash", "-c", prepare, check=False)
    assert result.returncode != 0 and "contains the live account" in result.stderr
    for path, contents in accounts.items():
        path.write_bytes(contents)

    run_in_fixture(root, "bash", "-c", prepare)
    assert (root / "boot/vmlinuz-linux").read_bytes() == kernel.read_bytes()
    preset = (root / "etc/mkinitcpio.d/linux.preset").read_text()
    assert preset == Path("/usr/share/mkinitcpio/hook.preset").read_text().replace("%PKGBASE%", "linux")
    assert edited.read_text() == "# Local edit\n"
    assert (root / "etc/sddm.conf.d/theme.conf").is_file()
    assert (root / "etc/skel/.config/kdeglobals").is_file()
    for path in (
        "etc/mkinitcpio.conf.d/archiso.conf", "etc/sddm.conf.d/autologin.conf",
        "etc/ssh/sshd_config.d/10-archiso.conf", "etc/sudoers.d/umbrella",
        "etc/systemd/journald.conf.d/volatile-storage.conf",
        "etc/systemd/logind.conf.d/do-not-suspend.conf",
        "etc/systemd/system/getty@tty1.service.d/autologin.conf",
        "etc/systemd/system/multi-user.target.wants/pacman-init.service",
        "etc/systemd/system/multi-user.target.wants/umbrella-live-init.service",
        "etc/xdg/kdeglobals", "etc/xdg/kscreenlockerrc",
        "etc/skel/Desktop/install-umbrella.desktop",
    ):
        assert not (root / path).exists() and not (root / path).is_symlink(), path

    for entry in load(MODULES / "services-systemd.conf")["units"]:
        run_in_fixture(root, "systemctl", entry["action"], entry["name"])
    assert run_in_fixture(root, "systemctl", "get-default").stdout.strip() == "graphical.target"

    run_in_fixture(root, "bash", "-c", cleanup["script"][1]["command"])
    assert (root / "etc/pacman.d/gnupg/trustdb.gpg").is_file()

print("Live and target isolation checks passed.")
