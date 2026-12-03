<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://www.crushftp.com/assets/brand/crushmft27-light.svg">
  <source media="(prefers-color-scheme: light)" srcset="https://www.crushftp.com/assets/brand/crushmft27.svg">
  <img alt="CrushMFT 27 Logo" src="https://www.crushftp.com/assets/brand/crushmft27.svg" width="320">
</picture>

# CrushMFT 27 (Alpine)

Share your files securely with FTP, Implicit/Explicit FTPS, SFTP, HTTP, HTTPS, and WebDAV using CrushMFT 27 on Alpine Linux with full media preview tools bundled.

## Docker Features
* **Base:** Alpine Linux (`amazoncorretto:25-alpine-jdk`)
* **CrushMFT 27** (`https://crushftp.com/early27/CrushMFT27.zip`)
* **Bundled Preview & Media Tools:** `graphicsmagick`, `ghostscript`, `ffmpeg`, `exiftool`, `ttf-dejavu`, `fontconfig`
* **Non-root execution:** Configurable `PUID` / `PGID` via `su-exec`
* **Optional Migration:** Set `MIGRATE_FROM` to migrate an existing CrushFTP 8–11 directory on first boot

This container is distributed under the [MIT License](LICENSE).

## Docker Images
* Docker Hub: `lunarstarfurry/crushmft27-alpine`
* GHCR: `ghcr.io/lunarstarfurry/crushmft27-alpine`

## Volumes
| Volume | Required | Function | Example |
|--------|----------|----------|---------|
| `/var/opt/CrushMFT27` | Yes | Persistent storage for CrushMFT 27 config | `/mnt/user/appdata/MFT27:/var/opt/CrushMFT27` |
| `/ftproot` | No | Shared host folder for user files | `/mnt/user/CrushFTP:/ftproot` |

## Ports
| Port | Proto | Function | Example |
|------|-------|----------|---------|
| `21` | TCP | FTP Port | `21:21` |
| `443` | TCP | HTTPS Port | `443:443` |
| `2000-2100` | TCP | Passive FTP Ports | `2000-2100:2000-2100` |
| `2222` | TCP | SFTP Port | `2222:2222` |
| `8080` | TCP | HTTP Port | `8080:8080` |
| `9090` | TCP | HTTP Alt Port | `9090:9090` |

## Environment Variables
| Variable | Description | Default |
|----------|-------------|---------|
| `CRUSH_ADMIN_USER` | Initial admin username | `crushadmin` |
| `CRUSH_ADMIN_PASSWORD` | Initial admin password (auto-generated if omitted) | *(random)* |
| `CRUSH_ADMIN_PROTOCOL` | Protocol for health checks | `http` |
| `CRUSH_ADMIN_PORT` | Port for health checks | `8080` |
| `PUID` | User ID for CrushMFT process | `0` |
| `PGID` | Group ID for CrushMFT process | `0` |
| `MIGRATE_FROM` | Optional read-only mount path of legacy CrushFTP 8–11 folder to migrate on first boot | *(unset)* |

## Quick Start
```bash
docker run -d \
  --name CrushMFT27 \
  -p 21:21 -p 443:443 -p 2000-2100:2000-2100 -p 2222:2222 -p 8080:8080 -p 9090:9090 \
  -v /your/config/path:/var/opt/CrushMFT27 \
  lunarstarfurry/crushmft27-alpine:latest
```

## CrushMFT 27 Documentation
Visit the [CrushMFT 27 Wiki](https://www.crushftp.com/wiki/CrushMFT27/).
