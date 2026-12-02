# CoAuthor Authoring Container

An **optional**, ready-made Docker environment for authoring courses with [CoAuthor Kit](https://github.com/coauthor-ed/coauthor-kit) — works on **Linux (Ubuntu, etc.), macOS, and Windows (via WSL2)** so you do not have to install and configure Node.js, Python, Playwright/Chromium, poppler, ImageMagick, ffmpeg, and fonts one by one on your host machine.

> **Prefer a native setup on Ubuntu/Linux or WSL?** You do not need this container — you can install the prerequisites directly and use `coauthor-ed/coauthor-kit` natively.

Prebuilt image: `ghcr.io/coauthor-ed/coauthor-container:v1`

---

## Quickstart (Ubuntu / Linux / macOS / WSL2)

Make sure Docker (with Compose v2) is running, then run in your terminal (on Windows, use your **Ubuntu WSL2 terminal**):

```bash
curl -fsSL https://coauthor-ed.github.io/v1/install | bash
```

Prefer to inspect the script before running it?

```bash
curl -fsSL https://coauthor-ed.github.io/v1/install -o install.sh
less install.sh
bash install.sh
```

The installer:
1. Checks your host environment (Docker, Compose v2, filesystem, disk space, memory, UID).
2. Creates `~/coauthor/home` and `~/coauthor/work` and pulls `ghcr.io/coauthor-ed/coauthor-container:v1`.
3. Verifies volume mount permissions, host-to-container port forwarding (`9050`, `1455`), and headless Chromium.
4. Clones `coauthor-ed/coauthor` (engine) and `coauthor-ed/coauthor-kit` (agent kit) into `~/coauthor/work/`.
5. Lets you choose and install AI coding harnesses (`opencode`, `claude`, `codex`, `antigravity`).

### Installer options

```bash
bash install.sh \
  --dir ~/coauthor \
  --harnesses opencode \
  --image ghcr.io/coauthor-ed/coauthor-container:v1
```

Run `bash install.sh --help` for all flags (`--no-pull`, `--skip-clone`, `--yes`, etc.).

---

## What is inside vs. on your machine

| Location | Contents | Notes |
|---|---|---|
| **Docker image** (`ghcr.io/coauthor-ed/coauthor-container:v1`) | Ubuntu 24.04, Node 22, Python 3 (Pillow, NumPy, venv), Playwright (Chromium), poppler, ImageMagick, ffmpeg, ripgrep, jq, gh, Noto fonts | Read-only base; no AI harnesses or credentials baked in |
| **`~/coauthor/home`** (`/home/ubuntu`) | AI tool binaries & logins (`opencode`, `claude`, `codex`, `agy`), shell history, `.gitconfig` | **Keep private** — never commit or share |
| **`~/coauthor/work`** (`/workspace`) | `coauthor` engine, `coauthor-kit`, your course repositories | Persisted on your machine |

Ports `9050` (preview dashboard) and `1455` (Codex login callback) are bound to **`127.0.0.1` only** (not exposed to your local network).

---

## Daily commands

```bash
# Enter the container
cd ~/coauthor && docker compose exec author bash

# Stop the container (files in ./home and ./work stay safe)
cd ~/coauthor && docker compose down

# Start it again next day (no rebuild, no reinstall)
cd ~/coauthor && docker compose up -d

# Update to the latest v1 image
cd ~/coauthor && docker compose pull && docker compose up -d
```

Inside the container, run `author-help` anytime for the built-in helpers (`author-start`, `author-preview`, `author-update`, `author-selftest`, `setup-harnesses`).

---

## Platform notes

* **Ubuntu / Linux:** Standard Docker Engine (`docker.io` or official `docker-ce` + `docker-compose-v2`) works natively with no Desktop app needed. Make sure your user is in the `docker` group (`sudo usermod -aG docker $USER`, then log out and back in).
* **Windows:** Keep `~/coauthor` inside WSL2 (never on `C:\` / `/mnt/c`). Docker Desktop is free for personal use, education, non-commercial open source, and small businesses; on work or large-institution Windows PCs where Docker Desktop requires a commercial license, you can use **Rancher Desktop** (Apache 2.0, WSL2 integration) or **Docker Engine directly inside WSL2 Ubuntu** with this exact same image and `compose.yml`.

---

## For maintainers: building & publishing

```bash
# Build locally (linux/amd64)
docker build -t ghcr.io/coauthor-ed/coauthor-container:v1 .

# Or multi-arch build & push to GHCR (requires PAT with write:packages)
echo "$GHCR_PAT" | docker login ghcr.io -u <github-username> --password-stdin
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  -t ghcr.io/coauthor-ed/coauthor-container:v1 \
  -t ghcr.io/coauthor-ed/coauthor-container:v1.0.0 \
  --push .
```

After pushing the first time, set the package visibility to **Public** in GitHub (`github.com/orgs/coauthor-ed/packages`) and link it to `coauthor-ed/coauthor-container`.
