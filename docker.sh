#!/bin/sh

# Set colors for pretty output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Add Docker's official GPG key and repository for Ubuntu
install_ubuntu() {
    echo -e "${GREEN}Detected Ubuntu. Installing Docker and dependencies...${NC}"

    # Remove old versions of Docker
    sudo apt-get remove -y docker docker-engine docker.io containerd runc

    # Update package list and install prerequisites
    sudo apt-get update
    sudo apt-get install -y \
        ca-certificates \
        curl \
        gnupg

    # Add Docker's GPG key
    sudo mkdir -m 0755 -p /etc/apt/keyrings
    if ! curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg; then
    echo -e "${RED}Failed to add Docker's GPG key${NC}"
    exit 1
fi
    # Set up the Docker repository
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

    # Update package list again
    sudo apt-get update

    # Install Docker packages
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

    # Enable Docker service
    sudo systemctl enable docker
    sudo systemctl start docker

    echo "${GREEN}Docker installation completed on Ubuntu.${NC}"

    sudo usermod -aG docker $USER
    echo -e "${GREEN}Added user to docker group.${NC}"
    echo -e "${BLUE}System will logout in 10 seconds to apply changes...${NC}"
    echo -e "${RED}Please log in with your new user afterwards!${NC}"
    sleep 10
    kill -9 -1
}


# ALPINE
install_alpine() {
    . /etc/os-release 2>/dev/null || true
    echo -e "${BLUE}Detected Alpine ${VERSION_ID:-unknown}. Installing dependencies...${NC}"

    if [ "$(id -u)" -eq 0 ]; then
        SUDO=""
    else
        SUDO="sudo"
    fi

    # Docker, the Compose plugin and GitHub CLI all live in the community
    # repository. Minimal/newer Alpine images sometimes only enable main.
    if [ -f /etc/apk/repositories ] && ! grep -qE '^[[:space:]]*[^#].*/community' /etc/apk/repositories; then
        base=$(grep -m1 -E '^[[:space:]]*[^#].*/main' /etc/apk/repositories | sed -E 's#/main.*$##')
        if [ -z "$base" ]; then
            ver="${VERSION_ID:-latest-stable}"
            case "$ver" in
                3.*) base="https://dl-cdn.alpinelinux.org/alpine/v$ver" ;;
                *)   base="https://dl-cdn.alpinelinux.org/alpine/latest-stable" ;;
            esac
            echo "$base/main" | $SUDO tee -a /etc/apk/repositories > /dev/null
        fi
        echo -e "${BLUE}Enabling community repository: $base/community${NC}"
        echo "$base/community" | $SUDO tee -a /etc/apk/repositories > /dev/null
    fi

    # Retry once: transient DNS errors are common on home connections.
    if ! $SUDO apk update; then
        echo -e "${BLUE}apk update failed; retrying once...${NC}"
        if ! $SUDO apk update; then
            echo -e "${RED}Failed to update apk indexes${NC}"
            exit 1
        fi
    fi

    # Since Alpine 3.18 the modern Compose package is docker-cli-compose.
    # It installs the `docker compose` plugin and a /usr/bin/docker-compose
    # compatibility symlink, so older helper scripts keep working too.
    if ! $SUDO apk add \
        curl bash nano git docker docker-cli-compose github-cli python3 py3-pip; then
        echo -e "${RED}Failed to install packages with apk${NC}"
        exit 1
    fi

    # Keep the legacy `docker-compose` command available even if a future
    # Alpine release stops shipping the compatibility symlink.
    if ! command -v docker-compose > /dev/null 2>&1; then
        plugin=$(find /usr/libexec/docker/cli-plugins /usr/local/lib/docker/cli-plugins \
            -name docker-compose -type f 2>/dev/null | head -n 1)
        if [ -n "$plugin" ]; then
            $SUDO ln -sf "$plugin" /usr/bin/docker-compose
            echo -e "${BLUE}Added docker-compose compatibility symlink${NC}"
        fi
    fi

    # Enable and start the Docker service (OpenRC).
    $SUDO rc-update add docker default > /dev/null 2>&1 || true
    if ! $SUDO rc-service docker status > /dev/null 2>&1; then
        if ! $SUDO rc-service docker start; then
            echo -e "${RED}Failed to start the Docker service${NC}"
            exit 1
        fi
    fi

    # Verify that everything the scripts rely on is actually available.
    echo -e "${BLUE}Verifying installation...${NC}"
    for cmd in docker docker-compose gh git python3 pip3; do
        if ! command -v "$cmd" > /dev/null 2>&1; then
            echo -e "${RED}Missing command after install: $cmd${NC}"
            exit 1
        fi
    done
    docker --version
    docker compose version || docker-compose version
    gh --version | head -n 1

    echo -e "${GREEN}Installation completed for Alpine ${VERSION_ID:-unknown}.${NC}"
    echo -e "${BLUE}Use 'docker compose' (plugin); 'docker-compose' is kept as an alias.${NC}"
}

# Detect the OS
if [ -f /etc/os-release ]; then
    . /etc/os-release
    case "$ID" in
        ubuntu)
            install_ubuntu
            ;;
        alpine)
            install_alpine
            ;;
        *)
            echo "${RED}Unsupported operating system: $ID ${NC}"
            exit 1
            ;;
    esac
else
    echo "${RED}Unable to detect the operating system.${NC}"
    exit 1
fi
