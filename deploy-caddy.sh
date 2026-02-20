#!/bin/bash
set -e

REAL_USER=${SUDO_USER:-$(whoami)}
HOME_DIR=$(getent passwd "$REAL_USER" | cut -d: -f6)

SOURCE="$HOME_DIR/caddy/Caddyfile"
TARGET="/etc/caddy/Caddyfile"
BACKUP="/etc/caddy/Caddyfile.bak"

echo "Deploying Caddyfile..."

# 1. source exists?
if [ ! -f "$SOURCE" ]; then
    echo "Source Caddyfile not found: $SOURCE"
    exit 1
fi

# 2. config file is valid?
sudo caddy validate --config "$SOURCE"

# 3. backup existing config
if [ -f "$TARGET" ]; then
    sudo cp "$TARGET" "$BACKUP"
    echo "Backup created at $BACKUP"
fi

# 4. copy and set permission
sudo cp "$SOURCE" "$TARGET"
sudo chown root:root "$TARGET"
sudo chmod 644 "$TARGET"

# 5. reload
sudo systemctl reload caddy

echo "Caddy deployed successfully."