# FRP Manager for Linux

[Persian guide](README.md) · [Project](https://github.com/aliisudo/frp-manager) · [Contact](https://t.me/ali_sudo_of)

Version 1.1.0 installs the manager and verified FRP 0.72.1 archives from this account. Requires root, Bash, a running systemd, Python 3.8+ and standard Linux tools. Online installation also requires curl and CA certificates.

~~~bash
curl -fsSL https://raw.githubusercontent.com/aliisudo/frp-manager/v1.1.0/frp-setup.sh -o frp-setup.sh && bash frp-setup.sh
~~~

Select 1 in the interactive menu to install or upgrade. A managed 1.0.0 installation retains its configuration and running processes. Tested with Ubuntu 20.04, 22.04 and 24.04 on systemd 245, 249 and 255. Before systemd 250 the service copies its private standard input into a per-instance runtime directory. Newer hosts use LoadCredential.

For offline installation extract the [offline package](https://github.com/aliisudo/frp-manager/releases/tag/v1.1.0) and run `bash frp-setup.sh --offline .` inside it. Add `--no-menu` for unattended installation. No listener starts at install. An existing unmanaged installation blocks setup.

Use `frp-manager` to configure named server and client instances. Choose matching transport, mux, control port and random token. Menu listeners default to all interfaces (:: or 0.0.0.0). Use the CLI to bind to loopback for local tests. For QUIC, choose server transport 2 and client transport 3. KCP automatically enables mux. A running process does not confirm that traffic passes. TLS is required but peer identity verification needs separate certificate configuration. Use `frp-manager server --help` or `frp-manager client --help` for command options.

Configs are in `/etc/frp-manager`. Run `frp-manager backup` to create a private config archive in `/var/backups`. It includes secrets. Run `frp-manager uninstall --yes` to delete managed instances, configs, units, binaries and the manager. Explicit backups remain. No automatic import or restore. Kernel settings, cron and host logging are left alone.

Run `python3 -I tests/verify.py` for offline checks. The manager retains the history and [MIT license](LICENSE) of [the original project](https://github.com/mikeesierrah/frp-script). Unmodified [FRP 0.72.1](https://github.com/fatedier/frp/releases/tag/v0.72.1) binaries and source are [mirrored here](https://github.com/aliisudo/frp-manager/releases/tag/core-v0.72.1) under [Apache 2.0](core/LICENSE).
