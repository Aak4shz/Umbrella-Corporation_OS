# Live account and autologin

The ISO creates the temporary `umbrella` user during live boot. The account initialization service runs before SDDM and the first console login, and seeds the user's home from `/etc/skel` when it first creates the home.

- SDDM signs the live account into Plasma. The speech boot option opens a console session.
- Password login is disabled for the live account and root. The live sudo policy grants one command to start Calamares.
- The installed system starts from the read-only ISO filesystem, before the live account has been added. Calamares removes live-only settings, then creates the user and password selected during installation.
- The installed administrator uses password-based sudo. Plasma uses its standard lock screen.

See the [release verification checklist](RELEASE_VERIFICATION.md) for the live and installed login checks.
