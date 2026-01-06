#!/bin/bash

# COLORS - RED THEME
R="\e[1;31m"  # Bright Red
G="\e[1;32m"  # Green
Y="\e[1;33m"  # Yellow
B="\e[1;34m"  # Blue
C="\e[1;36m"  # Cyan
M="\e[1;35m"  # Magenta
W="\e[1;37m"  # White
N="\e[0m"     # Reset

# REB NETWORK ASCII ART
print_logo() {
    echo -e "\n${R}╔══════════════════════════════════════════════════════╗${N}"
    echo -e "${R}║${W}      ██████╗ ███████╗██████╗ ██╗███████╗      ${R}║${N}"
    echo -e "${R}║${W}      ██╔══██╗██╔════╝██╔══██╗██║██╔════╝      ${R}║${N}"
    echo -e "${R}║${W}      ██████╔╝█████╗  ██████╔╝██║███████╗      ${R}║${N}"
    echo -e "${R}║${W}      ██╔══██╗██╔══╝  ██╔══██╗██║╚════██║      ${R}║${N}"
    echo -e "${R}║${W}      ██║  ██║███████╗██████╔╝██║███████║      ${R}║${N}"
    echo -e "${R}║${W}      ╚═╝  ╚═╝╚══════╝╚═════╝ ╚═╝╚══════╝      ${R}║${N}"
    echo -e "${R}║${Y}               VPS MAKER CONSOLE               ${R}║${N}"
    echo -e "${R}╚══════════════════════════════════════════════════════╝${N}"
    echo -e "${Y}                    Made by Reb                       ${N}\n"
}

# UI FUNCTIONS
print_box() {
    local text="$1"
    local color="$2"
    local width=52
    local padding=$(( (width - ${#text} - 2) / 2 ))
    
    echo -e "${color}╔$(printf '═%.0s' $(seq 1 $((width-2))))╗${N}"
    printf "${color}║%*s${W}%s${color}%*s║${N}\n" $padding "" "$text" $((padding - ((${#text} % 2) ? 1 : 0))) ""
    echo -e "${color}╚$(printf '═%.0s' $(seq 1 $((width-2))))╝${N}"
}

print_header() {
    clear
    print_logo
    echo -e "${R}════════════════════════════════════════════════════════${N}"
    echo -e "${W}            DEVELOPMENT MANAGEMENT CONSOLE             ${N}"
    echo -e "${R}════════════════════════════════════════════════════════${N}\n"
}

print_option() {
    local num="$1"
    local text="$2"
    local color="$3"
    
    echo -e "  ${color}╔════════════════════════════════════════════════╗${N}"
    echo -e "  ${color}║${W}  [${R}$num${W}]  ${Y}$text$(printf '%*s' $((34 - ${#text} - 6)))${color}║${N}"
    echo -e "  ${color}╚════════════════════════════════════════════════╝${N}\n"
}

print_status() {
    local text="$1"
    local color="$2"
    echo -e "\n${R}▶▶${color} ${text}${N}\n"
}

print_divider() {
    echo -e "${R}════════════════════════════════════════════════════════${N}"
}

print_footer() {
    echo -e "${R}┌──────────────────────────────────────────────────────┐${N}"
    echo -e "${R}│${W}           Reb's Network © 2024 - All Rights Reserved ${R}│${N}"
    echo -e "${R}└──────────────────────────────────────────────────────┘${N}\n"
}

# MAIN MENU LOOP
while true; do
    print_header
    
    echo -e "${R}╔══════════════════════════════════════════════════════╗${N}"
    echo -e "${R}║${Y}                    MAIN OPTIONS                      ${R}║${N}"
    echo -e "${R}╚══════════════════════════════════════════════════════╝${N}\n"
    
    print_option "1" "🚀 GitHub VPS Maker" "$R"
    print_option "2" "🔧 IDX Tool Setup" "$R"
    print_option "3" "⚡ IDX VPS Maker" "$R"
    print_option "4" "❌ Exit" "$R"
    
    print_divider
    echo -ne "${R}▶▶${W} Select Option [${R}1-4${W}] : ${Y}"
    read -p "" op
    echo -ne "${N}"
    
    case $op in
    
    # =========================================================
    # (1) GITHUB VPS MAKER
    # =========================================================
    1)
        clear
        print_logo
        print_status "🚀 GITHUB VPS MAKER" "$R"
        print_divider
        echo
        
        RAM=15000
        CPU=4
        DISK_SIZE=100G
        CONTAINER_NAME=reb-vps
        # Fixed spelling: debain -> debian
        IMAGE_NAME=hopingboyz/debian12
        VMDATA_DIR="$PWD/vmdata"
        
        echo -e "${R}╔══════════════════════════════════════════════════════╗${N}"
        echo -e "${R}║${W}               GITHUB VPS CONFIGURATION               ${R}║${N}"
        echo -e "${R}╚══════════════════════════════════════════════════════╝${N}\n"
        
        echo -e "${Y}📂 Creating VM data directory...${N}"
        mkdir -p "$VMDATA_DIR"
        
        echo -e "\n${R}┌──────────────────────────────────────────────────────┐${N}"
        echo -e "${R}│${W} ${G}RAM${W}        : ${Y}$RAM MB${W}                           ${R}│${N}"
        echo -e "${R}│${W} ${G}CPU${W}        : ${Y}$CPU Cores${W}                        ${R}│${N}"
        echo -e "${R}│${W} ${G}DISK SIZE${W}  : ${Y}$DISK_SIZE${W}                        ${R}│${N}"
        echo -e "${R}│${W} ${G}NAME${W}       : ${Y}$CONTAINER_NAME${W}                   ${R}│${N}"
        echo -e "${R}│${W} ${G}IMAGE${W}      : ${Y}$IMAGE_NAME${W}                       ${R}│${N}"
        echo -e "${R}│${W} ${G}TYPE${W}       : ${Y}GitHub Docker VPS${W}                 ${R}│${N}"
        echo -e "${R}└──────────────────────────────────────────────────────┘${N}\n"
        
        echo -e "${R}▶▶${W} Launching GitHub VPS...${N}"
        echo -e "${Y}──────────────────────────────────────────────────────${N}"
        
        docker run -it --rm \
          --name "$CONTAINER_NAME" \
          --device /dev/kvm \
          -v "$VMDATA_DIR":/vmdata \
          -e RAM="$RAM" \
          -e CPU="$CPU" \
          -e DISK_SIZE="$DISK_SIZE" \
          "$IMAGE_NAME"
        
        echo -e "\n${R}════════════════════════════════════════════════════════${N}"
        echo -e "${R}▶▶${W} GitHub VPS session ended.${N}"
        echo -ne "${R}▶▶${W} Press Enter to return to main menu...${N}"
        read -p ""
        ;;
    
    # =========================================================
    # (2) IDX TOOL SETUP
    # =========================================================
    2)
        clear
        print_logo
        print_status "🔧 IDX TOOL SETUP" "$R"
        print_divider
        echo
        
        echo -e "${R}╔══════════════════════════════════════════════════════╗${N}"
        echo -e "${R}║${W}              IDX DEVELOPMENT TOOL SETUP              ${R}║${N}"
        echo -e "${R}╚══════════════════════════════════════════════════════╝${N}\n"
        
        echo -e "${Y}🧹 Cleaning up old files...${N}"
        cd ~ || exit
        rm -rf myapp
        rm -rf flutter
        
        # Ensure directory exists before entering
        if [ ! -d "vps123" ]; then
             echo -e "${Y}📂 Creating base directory (vps123)...${N}"
             mkdir -p vps123
        fi
        
        cd vps123 || { echo -e "${R}❌ Failed to access directory.${N}"; sleep 2; continue; }
        
        if [ ! -d ".idx" ]; then
            echo -e "${G}📂 Creating .idx directory...${N}"
            mkdir .idx
            cd .idx
            
            echo -e "${C}📝 Creating dev.nix configuration...${N}"
            echo -e "${Y}──────────────────────────────────────────────────────${N}"
            
            cat <<EOF > dev.nix
{ pkgs, ... }: {
  channel = "stable-24.05";

  packages = with pkgs; [
    unzip
    openssh
    git
    qemu_kvm
    sudo
    cdrkit
    cloud-utils
    qemu
  ];

  env = {
    EDITOR = "nano";
  };

  idx = {
    extensions = [
      "Dart-Code.flutter"
      "Dart-Code.dart-code"
    ];

    workspace = {
      onCreate = { };
      onStart = { };
    };

    previews = {
      enable = false;
    };
  };
}
EOF
            
            echo -e "${Y}──────────────────────────────────────────────────────${N}"
            echo -e "\n${G}✅ IDX TOOL SETUP COMPLETE!${N}"
            echo -e "${R}┌──────────────────────────────────────────────────────┐${N}"
            echo -e "${R}│${W} ${G}Status${W}   : ${Y}Ready to use${W}                        ${R}│${N}"
            echo -e "${R}│${W} ${G}Location${W} : ${Y}~/vps123/.idx${W}                       ${R}│${N}"
            echo -e "${R}│${W} ${G}Tool${W}     : ${Y}IDX Development Environment${W}         ${R}│${N}"
            echo -e "${R}│${W} ${G}Version${W}  : ${Y}Stable 24.05${W}                        ${R}│${N}"
            echo -e "${R}└──────────────────────────────────────────────────────┘${N}"
        else
            echo -e "${R}┌──────────────────────────────────────────────────────┐${N}"
            echo -e "${R}│${Y} ⚠️  IDX Tool is already set up — skipping.${W}           ${R}│${N}"
            echo -e "${R}│${W} Location: ${Y}~/vps123/.idx${W}                          ${R}│${N}"
            echo -e "${R}└──────────────────────────────────────────────────────┘${N}"
        fi
        
        echo -e "\n${R}════════════════════════════════════════════════════════${N}"
        echo -ne "${R}▶▶${W} Press Enter to return to main menu...${N}"
        read -p ""
        ;;
    
    # =========================================================
    # (3) IDX VPS MAKER
    # =========================================================
    3)
        clear
        print_logo
        print_status "⚡ IDX VPS MAKER" "$R"
        print_divider
        echo
        
        echo -e "${R}╔══════════════════════════════════════════════════════╗${N}"
        echo -e "${R}║${W}              IDX VPS CREATION TOOL                   ${R}║${N}"
        echo -e "${R}╚══════════════════════════════════════════════════════╝${N}\n"
        
        echo -e "${C}📡 Connecting to Remote Repository...${N}"
        echo -e "${Y}──────────────────────────────────────────────────────${N}"
        
        echo -e "\n${R}▶▶${W} Executing IDX VPS Maker script...${N}"
        echo -e "${Y}──────────────────────────────────────────────────────${N}"
        
        # NOTE: REPLACE THE URL BELOW WITH YOUR OWN SCRIPT URL
        # The previous URL belonged to "jishnu". If you have your own worker/script, put it here.
        # If you don't have one, this option will fail or execute the old code.
        
        TARGET_URL="https://rough-hall-1486.jishnumondal32.workers.dev"
        
        if curl --output /dev/null --silent --head --fail "$TARGET_URL"; then
             bash <(curl -s "$TARGET_URL")
        else
             echo -e "${R}❌ Error: Could not connect to the script URL.${N}"
             echo -e "${W}Please update line 221 with your correct URL.${N}"
        fi
        
        echo -e "\n${R}════════════════════════════════════════════════════════${N}"
        echo -e "${R}▶▶${W} IDX VPS Maker execution completed.${N}"
        echo -ne "${R}▶▶${W} Press Enter to return to main menu...${N}"
        read -p ""
        ;;
    
    # =========================================================
    # (4) EXIT
    # =========================================================
    4)
        clear
        print_logo
        echo -e "${R}════════════════════════════════════════════════════════${N}"
        echo -e "${W}                  SESSION TERMINATED                   ${N}"
        echo -e "${R}════════════════════════════════════════════════════════${N}\n"
        
        echo -e "${R}┌──────────────────────────────────────────────────────┐${N}"
        echo -e "${R}│${W}     Thank you for using Reb's Network!            ${R}│${N}"
        echo -e "${R}│${Y}               Made with ❤️  by Reb                 ${R}│${N}"
        echo -e "${R}└──────────────────────────────────────────────────────┘${N}"
        
        echo -e "\n${Y}👋 Goodbye! Come back soon...${N}\n"
        print_footer
        sleep 2
        exit 0
        ;;
    
    *)
        echo -e "\n${R}╔══════════════════════════════════════════════════════╗${N}"
        echo -e "${R}║${W}                ❌ INVALID OPTION!                    ${R}║${N}"
        echo -e "${R}║${Y}          Please choose between 1-4 only              ${R}║${N}"
        echo -e "${R}╚══════════════════════════════════════════════════════╝${N}"
        sleep 2
        ;;
    esac
done
