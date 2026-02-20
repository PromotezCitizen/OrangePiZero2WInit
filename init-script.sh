#!/bin/bash
set -e

SERVICE_NAME="http-date-sync"
SCRIPT_PATH="/usr/local/bin/${SERVICE_NAME}.sh"
SERVICE_PATH="/etc/systemd/system/${SERVICE_NAME}.service"
TIMER_PATH="/etc/systemd/system/${SERVICE_NAME}.timer"

# 1. Create sync script
sudo tee "$SCRIPT_PATH" > /dev/null <<'EOF'
#!/bin/bash

URLS=(
  "http://www.google.com"
  "http://cloudflare.com"
)

for url in "${URLS[@]}"; do
  DATE_STR=$(curl -fsI "$url" | awk -F': ' '/^Date:/ {print $2}')
  if [ -n "$DATE_STR" ]; then
    date -u -s "$DATE_STR"
    exit 0
  fi
done

exit 1
EOF

sudo chmod +x "$SCRIPT_PATH"

# 2. Create systemd service
sudo tee "$SERVICE_PATH" > /dev/null <<EOF
[Unit]
Description=HTTP Date time sync
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=$SCRIPT_PATH
User=root
EOF

# 3. Create systemd timer
sudo tee "$TIMER_PATH" > /dev/null <<EOF
[Unit]
Description=Run HTTP time sync on boot and every 6 hours

[Timer]
OnBootSec=1min
OnUnitActiveSec=6h
Persistent=true

[Install]
WantedBy=timers.target
EOF

# 4. Reload systemd + Start timer + Start service
sudo systemctl daemon-reload
sudo systemctl enable --now "${SERVICE_NAME}.timer"
sudo systemctl start "${SERVICE_NAME}.service"

# 5. Force HDMI 1080p console mode (Armbian H616)
if ! grep -q "video=HDMI-A-1:1920x1080@60" /boot/armbianEnv.txt; then
  if grep -q "^extraargs=" /boot/armbianEnv.txt; then
    sudo sed -i 's/^extraargs=.*/& video=HDMI-A-1:1920x1080@60/' /boot/armbianEnv.txt
  else
    echo "extraargs=video=HDMI-A-1:1920x1080@60" | sudo tee -a /boot/armbianEnv.txt > /dev/null
  fi
fi

sudo apt-get update

sudo DEBIAN_FRONTEND=noninteractive \
apt-get -y upgrade \
-o Dpkg::Options::="--force-confdef" \
-o Dpkg::Options::="--force-confold"

sudo apt install git -y

git config --global user.name "PromotezCitizen"
git config --global user.email "gkstkdgus821@gmail.com"
git config --global init.defaultBranch main
git config --global core.autocrlf input
git config --global color.ui auto