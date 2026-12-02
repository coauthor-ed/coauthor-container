# CoAuthor authoring container: pre-packaged environment for authoring courses
# with CoAuthor Kit on Linux (Ubuntu, etc.), macOS, and Windows (WSL2).
#
# Public image: ghcr.io/coauthor-ed/coauthor-container:v1
# Public repo:  https://github.com/coauthor-ed/coauthor-container
#
# The AI agent harnesses (OpenCode, Claude Code, Codex, Antigravity CLI) are NOT
# baked into this image. `setup-harnesses` installs them on first use into the
# mounted /home/ubuntu folder from each vendor's own installer. That keeps the
# image free to redistribute and keeps logins/updates on the host in ./home.

FROM ubuntu:24.04

LABEL org.opencontainers.image.title="CoAuthor Authoring Container" \
      org.opencontainers.image.description="Pre-packaged environment for CoAuthor Kit (Node 22, Python 3, Playwright Chromium, poppler, ImageMagick, ffmpeg)." \
      org.opencontainers.image.source="https://github.com/coauthor-ed/coauthor-container" \
      org.opencontainers.image.url="https://coauthor-ed.github.io/contribute/" \
      org.opencontainers.image.licenses="MIT"

ARG NODE_MAJOR=22
# Override with --build-arg PLAYWRIGHT_VERSION=1.x.y to pin an exact release.
ARG PLAYWRIGHT_VERSION=1

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    TERM=xterm-256color \
    COLORTERM=truecolor \
    GEMINI_FORCE_FILE_STORAGE=true \
    PLAYWRIGHT_DIR=/usr/lib/node_modules \
    PLAYWRIGHT_BROWSERS_PATH=/opt/ms-playwright \
    COAUTHOR_ENGINE=/workspace/coauthor

# System tools required by CoAuthor Kit scripts, plus fonts for scene screenshots.
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git openssh-client sudo bash jq less nano tree file \
      procps unzip zip xz-utils ripgrep ffmpeg poppler-utils imagemagick gh \
      python3 python3-pil python3-numpy python3-pip python3-venv \
      fonts-noto-core fonts-noto-color-emoji fonts-liberation \
    && rm -rf /var/lib/apt/lists/*

# Node.js LTS
RUN curl -fsSL "https://deb.nodesource.com/setup_${NODE_MAJOR}.x" | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

# Playwright global install (Chromium only; installed into /usr/lib/node_modules
# before NPM_CONFIG_PREFIX is set, so mounted /home/ubuntu never shadows it).
RUN npm install -g "playwright@${PLAYWRIGHT_VERSION}" \
    && npx -y "playwright@${PLAYWRIGHT_VERSION}" install --with-deps chromium \
    && chmod -R a+rX "${PLAYWRIGHT_BROWSERS_PATH}" \
    && rm -rf /var/lib/apt/lists/* /root/.npm

COPY bin/ /opt/author/bin/
COPY compose.yml /opt/author/compose.yml
RUN chmod +x /opt/author/bin/entrypoint \
             /opt/author/bin/author-help \
             /opt/author/bin/author-preview \
             /opt/author/bin/author-selftest \
             /opt/author/bin/author-start \
             /opt/author/bin/author-update \
             /opt/author/bin/setup-harnesses

# Create mountpoints and user directories with ubuntu (uid 1000) ownership
# BEFORE switching USER. (WORKDIR creates missing directories as root:root.)
RUN mkdir -p /workspace /home/ubuntu/.local/bin /home/ubuntu/.local/share /home/ubuntu/.npm-global/bin \
    && chown -R ubuntu:ubuntu /home/ubuntu /workspace \
    && echo "ubuntu ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/ubuntu \
    && chmod 0440 /etc/sudoers.d/ubuntu

USER ubuntu
WORKDIR /workspace

ENV HOME=/home/ubuntu \
    NPM_CONFIG_PREFIX=/home/ubuntu/.npm-global \
    PATH=/home/ubuntu/.local/bin:/home/ubuntu/.opencode/bin:/home/ubuntu/.npm-global/bin:/opt/author/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

ENTRYPOINT ["/opt/author/bin/entrypoint"]
CMD ["sleep", "infinity"]
