#!/bin/bash

sudo apt-get install dos2unix -y

REAL_USER=${SUDO_USER:-$(whoami)}
HOME_DIR=$(getent passwd "$REAL_USER" | cut -d: -f6)

SCRIPT_DIR="$HOME_DIR/init-script"

git clone --depth 1 https://github.com/PromotezCitizen/OrangePiZero2WInit.git "$SCRIPT_DIR"

find "$SCRIPT_DIR" -type f -name "*.sh" \
  -exec dos2unix {} + \
  -exec chmod +x {} +

chown -R "$REAL_USER:$REAL_USER" "$SCRIPT_DIR"