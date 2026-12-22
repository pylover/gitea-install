# Gitea installer for Ubuntu and Debian

This repository contains Bash scripts that install a self-hosted Gitea
instance on a Debian-family Linux server. The installer downloads the Gitea
binary, prepares its files and PostgreSQL database, and can configure a
systemd service and an Nginx reverse proxy. Nginx and Certbot are optional
interactive steps.

The scripts currently pin Gitea to **28.4.0**. Review `vars.sh` before
installing if you want to change the version or any of the default paths and
database settings.

## Requirements

- Ubuntu or another Debian-derived distribution, running as root
- Bash and systemd
- A domain name pointing to this server if you want to use the generated
  Nginx configuration or request a TLS certificate
- The packages used by the scripts:

  ```bash
  apt update
  apt install make dpkg-dev postgresql wget git gnupg curl
  ```

The installer can install Nginx and Certbot itself when you select those
prompts. It needs network access to download the Gitea binary and, with
signature verification enabled (the default), its signature and public key.

## Configure

From a checkout of this repository, create `vars.user.sh` next to `install.sh`:

```bash
GITEA_DOMAIN=git.example.com
APP_NAME="Example Git"
GITEA_DBPASS='replace-with-a-strong-database-password'

# Optional: create the initial Gitea administrator when all three are set.
APP_ADMINUSER=admin
APP_ADMINEMAIL=admin@example.com
APP_ADMINPASS='use-a-strong-password'

# Optional: SOCKS5 proxy host and port, for example localhost:1080.
SOCKS5_PROXY=

# Binary signature verification is enabled by default. Set to no to disable it.
# GITEA_BINFILE_VERIFY=no
```

`vars.user.sh` is sourced as a shell script, so quote values containing
spaces or shell-special characters. Keep this file private because it can
contain the administrator password. If `GITEA_DOMAIN` or `APP_NAME` is
unset, the installer asks for it. The admin account is created only when
username, email, and password are all provided.

Other defaults in `vars.sh` include the `git` system account, database name
`gitea`, and data/configuration directories under `/home/git`. Change these
in `vars.user.sh` if needed; the file is loaded after the defaults. Set a
strong `GITEA_DBPASS` as shown above instead of keeping the built-in default.

## Install

Run the installer from the repository directory as root (or with `sudo`):

```bash
sudo make install
```

The installer asks whether to enable Gitea Bash completion, write the Gitea
configuration, create the PostgreSQL role and database, create and start the
systemd service, and install/configure Nginx. If Nginx is enabled, it
separately asks whether to install Certbot and request a certificate for
`GITEA_DOMAIN`.

The generated Gitea configuration uses PostgreSQL over the local socket,
disables public registration, and sets the public URL to
`https://GITEA_DOMAIN/`. If you decline configuration creation, database
setup, or service creation, later steps may not be usable until you complete
that setup yourself.

## Uninstall

```bash
sudo make uninstall
```

**Uninstall is destructive.** It drops the configured PostgreSQL database
and role, removes Gitea data and configuration directories, deletes the
binary and service file, and removes the matching Nginx site and Certbot
certificate. The script does not make backups. Back up repositories,
attachments, database contents, and configuration before running it.

## Files

- `install.sh` — interactive installation flow
- `uninstall.sh` — removal flow
- `vars.sh` — version and default settings
- `config.sh` — Gitea configuration generation
- `download.sh` — binary download and optional GPG signature verification
- `systemd.sh` — service unit generation
- `nginx.sh` — reverse proxy site generation
- `Makefile` — `make install` and `make uninstall` entry points

## License

MIT; see [LICENSE](LICENSE).
