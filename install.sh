#!/usr/bin/env bash
# ===========================================================================
# Vitrum — One-Command Fresh Arch Linux Liquid Glass Installer
# Ultra-lightweight (~100–135 MB idle RAM), 15 rich themes, HyDE-grade UX,
# zero AUR bloat, safe self-updating architecture.
# ===========================================================================
set -euo pipefail

INSTALL_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export VITRUM_SOURCE_ROOT="$INSTALL_SCRIPT_DIR"

# shellcheck source=scripts/lib/common.sh
source "$INSTALL_SCRIPT_DIR/scripts/lib/common.sh"
# shellcheck source=scripts/lib/theme-engine.sh
source "$INSTALL_SCRIPT_DIR/scripts/lib/theme-engine.sh"

# Default Installer Options
DRY_RUN=0
MINIMAL=0
INSTALL_GREETER=1
ENABLE_ZRAM=1
ENABLE_TUNE=1
WALLPAPER_RES_FLAG=""
AUTO_YES=0
SELECTED_THEME="liquid-glass"
SELECTED_PERF="glass"
MODE="install"

print_banner() {
    cat <<EOF
${C_CYAN}${C_BOLD}
   ██╗   ██╗██╗████████╗██████╗ ██╗   ██╗███╗   ███╗
   ██║   ██║██║╚══██╔══╝██╔══██╗██║   ██║████╗ ████║
   ██║   ██║██║   ██║   ██████╔╝██║   ██║██╔████╔██║
   ╚██╗ ██╔╝██║   ██║   ██╔══██╗██║   ██║██║╚██╔╝██║
    ╚████╔╝ ██║   ██║   ██║  ██║╚██████╔╝██║ ╚═╝ ██║
     ╚═══╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝ ╚═════╝ ╚═╝     ╚═╝
${C_RESET}${C_DIM}   Ultra-Light Liquid Glass Hyprland Environment for Arch Linux (v${VITRUM_VERSION})${C_RESET}
EOF
}

show_help() {
    cat <<EOF
Usage: ./install.sh [options]

Options:
  --theme <name>       Initial theme (default: liquid-glass)
                       Available (15): liquid-glass, liquid-glass-light, obsidian-aurora,
                                       catppuccin-glass, tokyo-crystal, rose-velvet,
                                       nordic-frost, ember-obsidian, cyber-sakura,
                                       emerald-jade, midnight-cobalt, solar-prism,
                                       alpine-ember, cloud-grove, pacific-silk
  --perf <mode>        Initial performance tier: ultra-glass | glass | balanced | eco (default: glass)
  --minimal            Core packages only (skip extras like yazi/fastfetch)
  --no-greeter         Skip installing greetd + tuigreet login manager
  --no-zram            Skip configuring zram-generator compressed swap
  --no-tune            Skip Arch kernel/ZRAM/BBR low-latency sysctl tuning
  --4k                 Cache wallpaper downloads at 3840x2160 instead of 1920x1080
  --update             Run safe update instead of fresh install
  --dry-run            Preview every action without modifying the system
  -y, --yes            Non-interactive mode (accept defaults)
  -h, --help           Show this help message
EOF
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --theme)       SELECTED_THEME="${2:?Missing theme name}"; shift 2 ;;
            --perf)        SELECTED_PERF="${2:?Missing perf mode}"; shift 2 ;;
            --minimal)     MINIMAL=1; shift ;;
            --no-greeter)  INSTALL_GREETER=0; shift ;;
            --no-zram)     ENABLE_ZRAM=0; shift ;;
            --no-tune)     ENABLE_TUNE=0; shift ;;
            --4k)          WALLPAPER_RES_FLAG="--4k"; shift ;;
            --update|-r)   MODE="update"; shift ;;
            --dry-run)     DRY_RUN=1; shift ;;
            -y|--yes)      AUTO_YES=1; shift ;;
            -h|--help)     show_help; exit 0 ;;
            *)             die "Unknown option: $1 (use --help)" ;;
        esac
    done
}

optimize_pacman() {
    log_step "Optimizing pacman (Color & ParallelDownloads)"
    if [[ "$DRY_RUN" -eq 1 ]]; then
        log_info "[dry-run] Would enable Color and ParallelDownloads = 8 in /etc/pacman.conf"
        return 0
    fi
    sudo sed -i 's/^#Color/Color/' /etc/pacman.conf
    if grep -q '^#ParallelDownloads' /etc/pacman.conf; then
        sudo sed -i 's/^#ParallelDownloads.*/ParallelDownloads = 8/' /etc/pacman.conf
    fi
    log_ok "pacman optimized"
}

install_packages() {
    log_step "Installing Official Arch Linux Packages (Zero AUR Bloat)"

    # Ensure pciutils is available on minimal fresh Arch before GPU auto-detection
    if [[ "$DRY_RUN" -eq 0 ]] && ! command -v lspci >/dev/null 2>&1; then
        sudo pacman -Sy --needed --noconfirm pciutils
    fi

    local pkgs
    pkgs="$(read_pkg_list "$INSTALL_SCRIPT_DIR/packages/core.txt") $(read_pkg_list "$INSTALL_SCRIPT_DIR/packages/fonts.txt")"
    if [[ "$MINIMAL" -eq 0 ]]; then
        pkgs+=" $(read_pkg_list "$INSTALL_SCRIPT_DIR/packages/extras.txt")"
    fi

    # Detect GPU and add clean official Wayland drivers if needed
    local gpu
    gpu="$(detect_gpu)"
    log_info "Detected GPU profile: $gpu"
    case "$gpu" in
        amd)   pkgs+=" mesa vulkan-radeon libva-mesa-driver" ;;
        intel) pkgs+=" mesa vulkan-intel intel-media-driver" ;;
        nvidia)
            log_info "NVIDIA GPU detected — ensuring nvidia-utils, egl-wayland & DRM modeset are configured."
            pkgs+=" nvidia-utils egl-wayland libva-nvidia-driver"
            ;;
    esac

    if [[ "$INSTALL_GREETER" -eq 1 ]]; then
        pkgs+=" greetd greetd-tuigreet"
    fi

    if [[ "$ENABLE_ZRAM" -eq 1 ]]; then
        pkgs+=" zram-generator"
    fi

    if [[ "$ENABLE_TUNE" -eq 1 ]] && is_laptop; then
        pkgs+=" tlp hdparm"
        if grep -qi 'GenuineIntel' /proc/cpuinfo 2>/dev/null; then
            pkgs+=" thermald"
        fi
    fi

    if [[ "$DRY_RUN" -eq 1 ]]; then
        log_info "[dry-run] Would run: sudo pacman -Syu --needed --noconfirm $pkgs"
        return 0
    fi

    # shellcheck disable=SC2086
    sudo pacman -Syu --needed --noconfirm $pkgs
    log_ok "All packages installed cleanly"
}

configure_services() {
    log_step "Enabling Essential System Services"
    if [[ "$DRY_RUN" -eq 1 ]]; then
        log_info "[dry-run] Would enable NetworkManager, bluetooth, PipeWire user services, zram, earlyoom, greetd"
        return 0
    fi

    sudo systemctl enable --now NetworkManager.service >/dev/null 2>&1 || true
    sudo systemctl enable --now bluetooth.service >/dev/null 2>&1 || true

    # Kill a runaway application before exhausted RAM and zram stall the desktop.
    if command -v earlyoom >/dev/null 2>&1; then
        sudo install -Dm644 "$INSTALL_SCRIPT_DIR/configs/systemd/earlyoom.service.d/10-vitrum.conf" \
            /etc/systemd/system/earlyoom.service.d/10-vitrum.conf
        sudo systemctl daemon-reload
        sudo systemctl enable --now earlyoom.service
    fi

    # Ensure user belongs to video & input groups (enables rootless brightnessctl on laptops)
    sudo usermod -aG video,input "$USER" >/dev/null 2>&1 || true

    # Standard XDG folders (~/Pictures, ~/Videos, ~/Downloads, etc.)
    command -v xdg-user-dirs-update >/dev/null 2>&1 && xdg-user-dirs-update >/dev/null 2>&1 || true

    # NVIDIA DRM modeset + fbdev auto-fix for fresh Arch installs
    if [[ "$(detect_gpu)" == "nvidia" ]] && [[ ! -f /etc/modprobe.d/nvidia-vitrum.conf ]]; then
        sudo tee /etc/modprobe.d/nvidia-vitrum.conf >/dev/null <<'EOF'
# Vitrum OS — Required for smooth NVIDIA Wayland/Hyprland compositing
options nvidia_drm modeset=1 fbdev=1
EOF
        log_ok "Configured NVIDIA DRM modeset=1 & fbdev=1 in /etc/modprobe.d/nvidia-vitrum.conf"
    fi

    # PipeWire audio (user services)
    systemctl --user enable --now pipewire.service pipewire-pulse.service wireplumber.service >/dev/null 2>&1 || true

    # zram-generator for snappy low-RAM performance
    if [[ "$ENABLE_ZRAM" -eq 1 ]] && [[ ! -f /etc/systemd/zram-generator.conf ]]; then
        sudo tee /etc/systemd/zram-generator.conf >/dev/null <<'EOF'
[zram0]
zram-size = min(ram / 2, 4096)
compression-algorithm = zstd
swap-priority = 100
EOF
        sudo systemctl daemon-reload
        sudo systemctl start systemd-zram-setup@zram0.service >/dev/null 2>&1 || true
        log_ok "Enabled zstd compressed ZRAM swap (up to 4 GB)"
    fi

    # Ultra-light greetd + tuigreet login manager (~2 MB RAM)
    if [[ "$INSTALL_GREETER" -eq 1 ]] && command -v tuigreet >/dev/null 2>&1; then
        if ! systemctl is-enabled sddm.service gdm.service lightdm.service ly.service >/dev/null 2>&1; then
            local hypr_cmd="Hyprland"
            command -v start-hyprland >/dev/null 2>&1 && hypr_cmd="start-hyprland"
            sudo mkdir -p /etc/greetd
            sudo tee /etc/greetd/config.toml >/dev/null <<EOF
[terminal]
vt = 1

[default_session]
command = "tuigreet --time --remember --remember-session --asterisks --theme 'border=cyan;text=white;prompt=cyan;time=blue;action=magenta;button=cyan;container=black;input=white' --greeting '✦  Vitrum OS · Arch Linux  ✦' --cmd ${hypr_cmd}"
user = "greeter"
EOF
            sudo systemctl enable greetd.service >/dev/null 2>&1 || true
            log_ok "Configured luxury greetd + tuigreet Vitrum OS greeter (~2 MB RAM)"
        else
            log_info "Existing display manager detected — keeping it active."
        fi
    fi

    # Kernel & Low-Latency Desktop Sysctl Tuning (0 MB RAM overhead!)
    if [[ "$ENABLE_TUNE" -eq 1 ]]; then
        log_step "Applying Arch Kernel Low-Latency & ZRAM Tuning"
        if [[ "$ENABLE_ZRAM" -eq 1 ]]; then
            sudo tee /etc/sysctl.d/99-vitrum-perf.conf >/dev/null <<'EOF'
# Vitrum OS — Arch Wiki ZRAM-Optimal & Low-Latency Desktop Tuning
vm.swappiness = 180
vm.watermark_boost_factor = 0
vm.watermark_scale_factor = 125
vm.page-cluster = 0
fs.inotify.max_user_watches = 524288
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
EOF
        else
            sudo tee /etc/sysctl.d/99-vitrum-perf.conf >/dev/null <<'EOF'
# Vitrum OS — Low-Latency Desktop Tuning
vm.swappiness = 10
fs.inotify.max_user_watches = 524288
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
EOF
        fi
        sudo sysctl --system >/dev/null 2>&1 || true
        sudo systemctl enable fstrim.timer >/dev/null 2>&1 || true
        log_ok "Applied kernel low-latency VM/BBR tuning & enabled weekly SSD fstrim"

        if is_laptop && [[ -x "$INSTALL_SCRIPT_DIR/scripts/helpers/power-tune.sh" ]]; then
            sudo "$INSTALL_SCRIPT_DIR/scripts/helpers/power-tune.sh" apply || log_warn "Laptop power tuning skipped."
        fi
    fi
}

install_repo_locally() {
    log_step "Setting Up Local Vitrum Repository ($VITRUM_REPO_DIR)"
    if [[ "$DRY_RUN" -eq 1 ]]; then
        log_info "[dry-run] Would mirror/link $INSTALL_SCRIPT_DIR -> $VITRUM_REPO_DIR"
        return 0
    fi

    ensure_vitrum_dirs
    local src_real dst_real=""
    src_real="$(readlink -f "$INSTALL_SCRIPT_DIR")"
    [[ -e "$VITRUM_REPO_DIR" ]] && dst_real="$(readlink -f "$VITRUM_REPO_DIR")"

    if [[ "$src_real" != "$dst_real" ]]; then
        rm -rf "$VITRUM_REPO_DIR"
        cp -a "$src_real" "$VITRUM_REPO_DIR"
    fi
    chmod +x "$VITRUM_REPO_DIR/bootstrap.sh" "$VITRUM_REPO_DIR/install.sh" "$VITRUM_REPO_DIR/update.sh" \
             "$VITRUM_REPO_DIR/scripts/vitrum" \
             "$VITRUM_REPO_DIR/scripts/helpers/"*.sh \
             "$VITRUM_REPO_DIR/scripts/lib/"*.sh
    log_ok "Vitrum installed at $VITRUM_REPO_DIR (supports 'vitrum update')"
}

configure_shell() {
    log_step "Configuring Shell Prompt & PATH"
    if [[ "$DRY_RUN" -eq 1 ]]; then
        log_info "[dry-run] Would append ~/.local/bin PATH and Starship init to ~/.bashrc and ~/.zshrc"
        return 0
    fi

    local marker="# >>> vitrum shell integration >>>"
    local rc
    for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
        touch "$rc"
        if ! grep -Fq "$marker" "$rc"; then
            local shell_name="bash"
            [[ "$rc" == *".zshrc" ]] && shell_name="zsh"
            cat >> "$rc" <<EOF

$marker
export PATH="\$HOME/.local/bin:\$PATH"
if command -v starship >/dev/null 2>&1; then
    eval "\$(starship init $shell_name)"
fi
if command -v zoxide >/dev/null 2>&1; then
    eval "\$(zoxide init $shell_name)"
fi
# <<< vitrum shell integration <<<
EOF
        fi
    done
    log_ok "Shell PATH & Starship prompt configured"
}

main() {
    parse_args "$@"
    print_banner

    if [[ "$EUID" -eq 0 ]]; then
        die "Do not run install.sh as root! Run as your regular Arch user (sudo will be prompted when needed)."
    fi

    if [[ "$MODE" == "update" ]]; then
        exec "$INSTALL_SCRIPT_DIR/scripts/vitrum" update --with-pkgs
    fi

    if ! is_arch_linux && [[ "$DRY_RUN" -eq 0 ]]; then
        die "This installer targets Arch Linux (missing /etc/arch-release). Use --dry-run to preview."
    fi

    # Validate selected theme & perf tier early
    find_theme_file "$SELECTED_THEME" >/dev/null || die "Unknown theme '$SELECTED_THEME'. Check themes/ directory."
    case "$SELECTED_PERF" in
        ultra-glass|glass|balanced|eco) ;;
        *) die "Unknown performance tier '$SELECTED_PERF' (use: ultra-glass | glass | balanced | eco)" ;;
    esac

    log_info "Install Plan:"
    printf "  • Theme        : %s\n" "$SELECTED_THEME"
    printf "  • Perf Tier    : %s\n" "$SELECTED_PERF"
    printf "  • Profile      : %s\n" "$([[ "$MINIMAL" -eq 1 ]] && echo "Minimal Core" || echo "Full Rich UX")"
    printf "  • Greeter      : %s\n" "$([[ "$INSTALL_GREETER" -eq 1 ]] && echo "greetd + tuigreet" || echo "Skipped (TTY)")"
    printf "  • ZRAM Swap    : %s\n" "$([[ "$ENABLE_ZRAM" -eq 1 ]] && echo "Enabled (zstd)" || echo "Skipped")"
    printf "  • Dry Run      : %s\n" "$([[ "$DRY_RUN" -eq 1 ]] && echo "Yes" || echo "No")"

    if [[ "$AUTO_YES" -eq 0 && "$DRY_RUN" -eq 0 ]]; then
        echo ""
        read -r -p "Proceed with Vitrum installation? [Y/n]: " confirm
        [[ -z "$confirm" || "${confirm,,}" == "y" ]] || exit 0
    fi

    optimize_pacman
    install_packages
    configure_services

    if [[ "$DRY_RUN" -eq 0 ]]; then
        backup_existing_configs
    fi

    install_repo_locally

    log_step "Deploying Core Configs, Wallpapers & Theme"
    if [[ "$DRY_RUN" -eq 1 ]]; then
        log_info "[dry-run] Would deploy managed configs, detect GPU, download HD wallpapers, and apply theme '$SELECTED_THEME'"
    else
        export VITRUM_SOURCE_ROOT="$VITRUM_REPO_DIR"
        "$VITRUM_REPO_DIR/scripts/vitrum" deploy-core
        "$VITRUM_REPO_DIR/scripts/vitrum" gpu-detect
        "$VITRUM_REPO_DIR/scripts/helpers/render-wallpapers.sh" ${WALLPAPER_RES_FLAG:-0} || true
        apply_theme "$SELECTED_THEME" 1 1
        set_state "wallpaper" "$VITRUM_WALLPAPER_DIR/${THEME_WALLPAPER}.jpg"
        set_state "perf_mode" "$SELECTED_PERF"
        fc-cache -f >/dev/null 2>&1 || true
    fi

    configure_shell

    log_step "Installation Complete!"
    cat <<EOF
${C_GREEN}${C_BOLD}Vitrum OS v${VITRUM_VERSION} (Liquid Glass) is ready!${C_RESET}

  • Reboot or run ${C_CYAN}Hyprland${C_RESET} from TTY to launch your new desktop.
  • Press ${C_CYAN}Super + /${C_RESET} or ${C_CYAN}Super + Ctrl + K${C_RESET} for the interactive keybindings cheatsheet.
  • Press ${C_CYAN}Super + D${C_RESET} for the Liquid Glass Control Center (Wi-Fi / BT / Audio / Themes).
  • Press ${C_CYAN}Super + K${C_RESET} for the Spotlight Command Palette & Calculator.
  • Press ${C_CYAN}Super + Shift + T${C_RESET} to browse all 15 Liquid Glass themes visually.
  • Press ${C_CYAN}Super + Shift + P${C_RESET} to cycle Ultra-Glass / Glass / Balanced / Eco performance.
  • Run ${C_CYAN}vitrum update${C_RESET} (or ${C_CYAN}Super + Shift + U${C_RESET}) anytime to update safely!
  • Put personal tweaks in ${C_CYAN}~/.config/vitrum/user/${C_RESET} — they survive all updates.
EOF
}

main "$@"
