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

Copy the example configuration over `vars.sh`:

```bash
cp vars.example vars.sh
```

Edit `vars.sh` before installing. Set `GITEA_DOMAIN` to your server's
domain, choose an `APP_NAME`, and replace the example database password
with a strong one. To create an initial Gitea administrator, set all three
of `APP_ADMINUSER`, `APP_ADMINEMAIL`, and `APP_ADMINPASS`.

`vars.example` contains the complete set of defaults and example values.
It is included in the distribution archive. The installer also supports an
optional `vars.user.sh` file next to `install.sh`; that file is sourced
after the values in `vars.sh`.

Quote values containing spaces or shell-special characters. Binary
signature verification is enabled by default; set `GITEA_BINFILE_VERIFY=no`
to disable it. If `GITEA_DOMAIN` or `APP_NAME` is unset, the installer asks
for it. The admin account is created only when all three admin values are
provided.

Other defaults include the `git` system account, database name
`gitea`, and data/configuration directories under `/home/git`. Change these
in `vars.sh` if needed. Since `vars.sh` is tracked, avoid committing local
passwords or other private settings.

If `GITEA_DBPASS` is empty, the generated Gitea config omits `PASSWD` and
connects over the local PostgreSQL socket at `/run/postgresql/`. The installer
creates the `git` database role without a password. PostgreSQL must allow this
local connection through peer authentication in `pg_hba.conf`; Gitea does not
select PostgreSQL's authentication method. PostgreSQL treats `ident` on a
local socket as peer authentication.

## Install

Run the installer from the repository directory as root (or with `sudo`):

```bash
sudo make install
```

The installer asks whether to enable Gitea Bash completion, write the Gitea
configuration, create the PostgreSQL role and database, create and start the
systemd service, and install/configure Nginx. If Nginx is enabled, it
separately asks whether to install Certbot and request a certificate for
`GITEA_DOMAIN`. Before requesting one, the installer checks for an existing
Let's Encrypt certificate covering the main domain. For example, with
`GITEA_DOMAIN=git.dobisel.com`, a certificate covering `dobisel.com` causes
Certbot issuance to be skipped.

The generated Gitea configuration uses PostgreSQL over the local socket,
disables public registration, and sets the public URL to
`https://GITEA_DOMAIN/`. If you decline configuration creation, database
setup, or service creation, later steps may not be usable until you complete
that setup yourself.

## Installed layout

With the default values from `vars.sh`, the installer creates this layout
under the `git` system account's home directory:

```text
/home/git/
├── .config/
│   ├── gitea.ini  (if configuration setup is selected)
│   └── systemd/
│       └── user/
│           └── gitea.service  (if service setup is selected)
├── .local/share/bash-completion/completions/gitea  (if selected)
├── .var/
│   ├── custom/
│   ├── data/
│   │   ├── lfs/
│   │   └── repositories/
│   ├── log/
│   └── gitea.sock  (created while Gitea runs)
└── bin/
    └── gitea
```

If Nginx setup is selected, the site config is written to
`/etc/nginx/sites-available/GITEA_DOMAIN` and linked from
`/etc/nginx/sites-enabled/GITEA_DOMAIN`. PostgreSQL stores its database in
the system PostgreSQL data directory. Override the paths by editing
`vars.sh` before installation.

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
- `Makefile` — `make install`, `make uninstall`, `make dist`, and `make clean`
  entry points

Run `make dist` to create `dist/gitea-install-<version>.tar.gz`, using the
version declared in `install.sh` (currently `0.3.0`). The archive includes the
project files and excludes the Git metadata, downloaded files in `dl/`,
`vars.sh`, and local `vars.*.sh` overrides. `vars.example` is included. Run
`make clean` to remove the generated `dist/` directory.

## License

MIT; see [LICENSE](LICENSE).
