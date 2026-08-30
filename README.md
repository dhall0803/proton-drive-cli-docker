# proton-drive-cli-docker

Docker image for the [Proton Drive CLI](https://proton.me/download/drive/cli/index.html), built for hosting on a NAS or homelab server.

- Based on `ubuntu:24.04`
- Uses the prebuilt **`linux/x64-baseline`** binary (avoids AVX2, safe for NAS/embedded CPUs that otherwise crash with `Illegal instruction`)
- All state (cache, app data, logs, credentials) lives in a single `/data` volume
- Rebuilt weekly via GitHub Actions to pick up new CLI releases, pushed to GHCR

## Usage

Pull the image:

```bash
docker pull ghcr.io/dhall0803/proton-drive-cli-docker:latest
```

### First-time login

Sign-in uses a browser flow. Run login interactively with the persistent volume mounted:

```bash
docker run -it --rm -v proton-drive-data:/data \
  ghcr.io/dhall0803/proton-drive-cli-docker:latest auth login
```

Follow the URL printed by the CLI in a browser on any machine. The session is persisted to the `/data` volume, so subsequent runs that mount the same volume stay logged in.

### Running commands

List files:

```bash
docker run --rm -v proton-drive-data:/data \
  ghcr.io/dhall0803/proton-drive-cli-docker:latest filesystem list /my-files
```

Upload a local folder (mount it into the container):

```bash
docker run --rm -v proton-drive-data:/data -v /path/on/nas:/backup:ro \
  ghcr.io/dhall0803/proton-drive-cli-docker:latest filesystem upload /backup /my-files/backups
```

Use `--json` for machine-readable output in scripts:

```bash
docker run --rm -v proton-drive-data:/data \
  ghcr.io/dhall0803/proton-drive-cli-docker:latest --json filesystem list /my-files
```

### Interactive shell

Run without arguments to enter the CLI's interactive shell mode:

```bash
docker run -it --rm -v proton-drive-data:/data \
  ghcr.io/dhall0803/proton-drive-cli-docker:latest
```

## Configuration

| Environment variable | Image default | Notes |
|----------------------|---------------|-------|
| `PROTON_DRIVE_CACHE_DIR` | `/data` | Single directory for cache, app data, and logs |
| `PROTON_DRIVE_CREDENTIALS_STORE` | `unsafe_file` | OS keychains aren't available in containers; the session is stored as plaintext `auth-session.json` in `/data` |
| `PROTON_DRIVE_LOG_LEVEL` | `INFO` | `DEBUG`, `INFO`, `WARNING`, or `ERROR` |

## Security note

`unsafe_file` stores your session **unencrypted** in the `/data` volume. Restrict access to the volume/host accordingly. To reset local state, remove the contents of the volume.

## Building locally

```bash
docker build -t proton-drive-cli .
```

> **Note:** The download URL used in the Dockerfile
> (`https://proton.me/download/drive/cli/linux/x64-baseline/proton-drive.tar.gz`)
> is a best guess based on Proton's download page structure and could not be
> verified from the build environment. If the build fails at the download step,
> check the current URL and archive format at
> [proton.me/download/drive/cli](https://proton.me/download/drive/cli/index.html)
> and adjust the Dockerfile accordingly.
