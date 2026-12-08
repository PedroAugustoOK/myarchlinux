# Notebook DNS transition

The [accepted baseline](../decisions/0004-system-baseline.md) assigns network
profiles to NetworkManager, Wi-Fi authentication to `wpa_supplicant` and
DNS resolution to `systemd-resolved`.

On the notebook, run the read-only check from the repository root. Apply
from a local terminal with an administrator who can recover the connection
if DNS fails.

```sh
bash tools/configure_resolved.sh --check
sudo bash tools/configure_resolved.sh --apply
```

The script preserves the original resolver in the private directory it
prints, activates `systemd-resolved`, adds the MyArch DNS drop-in, and
reloads NetworkManager configuration. It verifies a public hostname through
both resolved and the system resolver. A failure restores the old resolver
and disables the newly enabled service. To restore a successful migration,
pass the printed backup directory to `--restore`.

```sh
sudo bash tools/configure_resolved.sh --restore /etc/.myarch-dns-before.SUFFIX
```

The migration supports the observed starting state with resolved inactive
and disabled. Verify the expected Wi-Fi and SSH hostnames after migration.
[NetworkManager reload and DNS settings](https://man.archlinux.org/man/NetworkManager.conf.5) ·
[systemd-resolved resolver modes](https://man.archlinux.org/man/systemd-resolved.8.en).
