#!/bin/bash

# ==============================================================================
#  REBS WINGS INSTALLER & CONFIGURATOR
#  Automated Node Deployment Utility
# ==============================================================================

# --- Visual Configuration ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\133[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
BOLD='\033[1m'
NC='\033[0m'

# --- Utils ---
draw_line() { echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"; }
log_info() { echo -e "${CYAN}ℹ️  $1${NC}"; }
log_process() { echo -e "${YELLOW}⏳ $1...${NC}"; }
log_success() { echo -e "${GREEN}✅ $1${NC}"; }
log_error() { echo -e "${RED}❌ $1${NC}"; }

# Header
clear
draw_line
echo -e "${PURPLE}"
cat << "EOF"
 __        __  _                     
 \ \      / / (_)  _ __    __ _  ___ 
  \ \ /\ / /  | | | '_ \  / _` |/ __|
   \ V  V /   | | | | | || (_| |\__ \
    \_/\_/    |_| |_| |_| \__, ||___/
                          |___/      
EOF
echo -e "${NC}"
echo -e "${CYAN}   ADVANCED NODE CONFIGURATOR${NC}"
draw_line
echo ""

# Root Check
if [[ $EUID -ne 0 ]]; then
   log_error "This script must be run as root."
   exit 1
fi

# 1. Docker Installation
log_process "Installing/Updating Docker Engine"
curl -sSL https://get.docker.com/ | CHANNEL=stable bash >/dev/null 2>&1
systemctl enable --now docker >/dev/null 2>&1
log_success "Docker is active"

# 2. Grub / Swap Configuration
log_process "Configuring Kernel Swap Memory"
GRUB_FILE="/etc/default/grub"
if [ -f "$GRUB_FILE" ]; then
    # Check if already configured to avoid duplicate entries
    if ! grep -q "swapaccount=1" "$GRUB_FILE"; then
        sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT="/&swapaccount=1 /' "$GRUB_FILE"
        update-grub > /dev/null 2>&1
        log_success "GRUB updated (Reboot required later)"
    else
        log_success "GRUB already configured"
    fi
fi

# 3. Install Wings Binary
log_process "Installing Wings Binary"
mkdir -p /etc/pterodactyl
curl -L -o /usr/local/bin/wings "https://github.com/pterodactyl/wings/releases/latest/download/wings_linux_$([[ "$(uname -m)" == "x86_64" ]] && echo "amd64" || echo "arm64")" >/dev/null 2>&1
chmod u+x /usr/local/bin/wings
log_success "Wings installed to /usr/local/bin/wings"

# 4. Systemd Service
log_process "Creating Systemd Service"
cat > /etc/systemd/system/wings.service <<EOF
[Unit]
Description=Pterodactyl Wings Daemon
After=docker.service
Requires=docker.service
PartOf=docker.service

[Service]
User=root
WorkingDirectory=/etc/pterodactyl
LimitNOFILE=4096
PIDFile=/var/run/wings/daemon.pid
ExecStart=/usr/local/bin/wings
Restart=on-failure
StartLimitInterval=180
StartLimitBurst=30
RestartSec=5s

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable wings >/dev/null 2>&1
log_success "Service registered"

# 5. SSL Generation (Self-Signed)
log_process "Generating Internal SSL Certificates"
mkdir -p /etc/certs/wing
if [ ! -f /etc/certs/wing/fullchain.pem ]; then
    openssl req -new -newkey rsa:4096 -days 3650 -nodes -x509 \
    -subj "/C=US/ST=Cloud/L=DataCenter/O=Node/CN=Generic SSL" \
    -keyout /etc/certs/wing/privkey.pem \
    -out /etc/certs/wing/fullchain.pem >/dev/null 2>&1
    log_success "SSL Certificates generated"
else
    log_success "SSL Certificates already exist"
fi

# 6. Helper Command
log_process "Creating 'wing' alias"
cat > /usr/local/bin/wing <<'EOF'
#!/bin/bash
echo -e "\033[1;36m --- WINGS CONTROL --- \033[0m"
echo -e " \033[1;32mStart:\033[0m   systemctl start wings"
echo -e " \033[1;32mStatus:\033[0m  systemctl status wings"
echo -e " \033[1;32mLogs:\033[0m    journalctl -u wings -f"
echo -e " \033[1;32mConfig:\033[0m  /etc/pterodactyl/config.yml"
EOF
chmod +x /usr/local/bin/wing
log_success "Alias 'wing' created"

echo ""
draw_line
echo -e "${WHITE}${BOLD}   CONFIGURATION WIZARD${NC}"
draw_line
echo -e "${YELLOW}Would you like to configure the node connection now?${NC}"
echo -e "${CYAN}You will need your Node details from the Panel.${NC}"
echo ""
read -p "Configure now? [y/N]: " CONFIRM

if [[ "$CONFIRM" =~ ^[Yy]$ ]]; then
    echo ""
    read -p "1. Enter Panel URL (e.g., https://panel.domain.com): " PANEL_URL
    read -p "2. Enter Node UUID: " UUID
    read -p "3. Enter Token ID: " TOKEN_ID
    read -p "4. Enter Token Secret: " TOKEN_SECRET
    
    # Remove trailing slash from URL if present
    PANEL_URL=${PANEL_URL%/}

    log_process "Writing Config.yml..."
    
    cat > /etc/pterodactyl/config.yml <<EOF
debug: false
uuid: $UUID
token_id: $TOKEN_ID
token: $TOKEN_SECRET
system:
  log_directory: /var/log/pterodactyl
  data: /var/lib/pterodactyl/volumes
  sftp:
    bind_port: 2022
allowed_mounts: []
remote: '$PANEL_URL'
api:
  host: 0.0.0.0
  port: 8080
  ssl:
    enabled: true
    cert: /etc/certs/wing/fullchain.pem
    key: /etc/certs/wing/privkey.pem
  upload_limit: 100
EOF

    log_success "Configuration saved."
    
    log_process "Starting Wings..."
    systemctl start wings
    
    # Simple check if running
    if systemctl is-active --quiet wings; then
        echo ""
        log_success "Wings is ONLINE and running!"
        echo -e "${CYAN}Note: Ensure Port 8080 and 2022 are open in your firewall.${NC}"
    else
        log_error "Wings failed to start. Check logs with 'journalctl -u wings -f'"
    fi

else
    echo ""
    log_info "Skipping configuration."
    echo -e "To configure manually, edit: ${WHITE}/etc/pterodactyl/config.yml${NC}"
    echo -e "Then run: ${WHITE}systemctl start wings${NC}"
fi

echo ""
draw_line
echo -e "${CYAN}   Installation Complete.${NC}"
draw_line
