# Start with the official Fedora 44 base image
FROM fedora:44

# Metadata labels
LABEL org.opencontainers.image.source="https://github.com/eltifi/sak" \
    org.opencontainers.image.description="SAK (Swiss Army Knife) - A versatile Fedora-based utility container with essential tools for administration, networking, and development." \
    org.opencontainers.image.licenses="MIT"

# Set build-time variables with defaults, which are then exported as environment variables
ARG USER=admin
ARG UID=1000
ARG GID=1000
ARG TZ=America/New_York

ENV USER=${USER} \
    UID=${UID} \
    GID=${GID} \
    TZ=${TZ} \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

# Install basic tools and create a non-root user
# Opting out of weak dependencies and docs, and cleaning caches reduces image size.
# Running as a non-root user is a security best practice.
RUN dnf upgrade -y --setopt=install_weak_deps=false --nodocs \
    && dnf install -y --setopt=install_weak_deps=false --nodocs \
    bash         \
    bind-utils   \
    curl         \
    fzf          \
    git          \
    htop         \
    iputils      \
    jq           \
    nano         \
    ncdu         \
    net-tools    \
    nodejs       \
    npm          \
    openssh      \
    python3      \
    rsync        \
    tcpdump      \
    tmux         \
    wget         \
    # Install pnpm globally and clean up npm caches
    && npm install -g pnpm \
    && npm cache clean --force \
    # Clean dnf cache completely to keep image size small
    && dnf clean all \
    && rm -rf /var/cache/dnf/* \
    # Set timezone
    && ln -snf /usr/share/zoneinfo/${TZ} /etc/localtime && echo ${TZ} > /etc/timezone \
    # Create admin group and user using env variables
    && groupadd -g ${GID} ${USER} \
    && useradd --uid ${UID} --gid ${GID} --create-home --shell /bin/bash ${USER}

# Switch to the non-root user
USER ${USER}
WORKDIR /home/${USER}

# Set the default shell to bash
CMD ["/bin/bash"]
