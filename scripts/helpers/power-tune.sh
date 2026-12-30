#!/usr/bin/env bash
# ===========================================================================
# Vitrum OS — Zero-Visual-Loss Laptop Battery & Power Optimizer
# Installs and configures TLP (0 MB resident RAM, event-driven), Intel thermald,
# hdparm HDD spindown, PCIe Runtime PM, ASPM, Intel i915 FBC/PSR & kernel knobs.
# Visual effects (Liquid Glass blur, animations, scaling) remain 100% untouched.
# ===========================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

TLP_CONF="/etc/tlp.d/99-vitrum-laptop.conf"
SYSCTL_CONF="/etc/sysctl.d/99-vitrum-laptop-power.conf"
I915_CONF="/etc/modprobe.d/i915-vitrum.conf"

show_battery_report() {
    local bat=""
    for bat in /sys/class/power_supply/BAT*; do
        [[ -d "$bat" ]] && break
    done
    if [[ -z "$bat" || ! -d "$bat" ]]; then
        log_info "No laptop battery detected."
        return 0
    fi

    local status cap_pct c_full c_design c_now cur vol e_full e_design e_now p_now
    status="$(cat "$bat/status" 2>/dev/null || echo Unknown)"
    cap_pct="$(cat "$bat/capacity" 2>/dev/null || echo 0)"
    vol="$(cat "$bat/voltage_now" 2>/dev/null || echo 0)"

    if [[ -r "$bat/charge_full" ]]; then
        c_full="$(cat "$bat/charge_full")"
        c_design="$(cat "$bat/charge_full_design" 2>/dev/null || echo "$c_full")"
        c_now="$(cat "$bat/charge_now" 2>/dev/null || echo 0)"
        cur="$(cat "$bat/current_now" 2>/dev/null || echo 0)"
        awk -v st="$status" -v pct="$cap_pct" -v cf="$c_full" -v cd="$c_design" -v cn="$c_now" -v cur="$cur" -v vol="$vol" '
        BEGIN {
            v = (vol > 0 ? vol / 1e6 : 11.4)
            wh_full = (cf / 1e6) * v
            wh_design = (cd / 1e6) * v
            health = (cd > 0 ? (cf * 100.0) / cd : 100.0)
            watts = (cur / 1e6) * v
            printf "  Status      : %s (%s%%)\n", st, pct
            printf "  Capacity    : %.1f Wh / %.1f Wh design (Health: %.1f%%)\n", wh_full, wh_design, health
            if (cur > 0) {
                printf "  Power Draw  : %.2f W (%d mA @ %.2f V)\n", watts, cur / 1000, v
                if (st == "Discharging") {
                    h_full = cf / cur
                    h_rem  = cn / cur
                    printf "  Est. 100%%->0: %dh %02dm  (remaining: %dh %02dm)\n", int(h_full), int((h_full - int(h_full)) * 60), int(h_rem), int((h_rem - int(h_rem)) * 60)
                }
            }
        }'
    elif [[ -r "$bat/energy_full" ]]; then
        e_full="$(cat "$bat/energy_full")"
        e_design="$(cat "$bat/energy_full_design" 2>/dev/null || echo "$e_full")"
        e_now="$(cat "$bat/energy_now" 2>/dev/null || echo 0)"
        p_now="$(cat "$bat/power_now" 2>/dev/null || echo 0)"
        awk -v st="$status" -v pct="$cap_pct" -v ef="$e_full" -v ed="$e_design" -v en="$e_now" -v pn="$p_now" '
        BEGIN {
            health = (ed > 0 ? (ef * 100.0) / ed : 100.0)
            watts = pn / 1e6
            printf "  Status      : %s (%s%%)\n", st, pct
            printf "  Capacity    : %.1f Wh / %.1f Wh design (Health: %.1f%%)\n", ef / 1e6, ed / 1e6, health
            if (pn > 0) {
                printf "  Power Draw  : %.2f W\n", watts
                if (st == "Discharging") {
                    h_full = ef / pn
                    h_rem  = en / pn
                    printf "  Est. 100%%->0: %dh %02dm  (remaining: %dh %02dm)\n", int(h_full), int((h_full - int(h_full)) * 60), int(h_rem), int((h_rem - int(h_rem)) * 60)
                }
            }
        }'
    fi
}

apply_power_tune() {
    if [[ "$EUID" -ne 0 ]]; then
        exec sudo "$0" apply
    fi

    if ! is_arch_linux; then
        die "vitrum power-tune targets Arch Linux."
    fi

    log_step "Installing Official Arch Laptop Power Packages (Zero AUR)"
    local pkgs=(tlp hdparm)
    if grep -qi 'GenuineIntel' /proc/cpuinfo 2>/dev/null; then
        pkgs+=(thermald)
    fi
    pacman -S --needed --noconfirm "${pkgs[@]}"

    # Avoid conflicts with power-profiles-daemon or tuned if previously enabled
    systemctl disable --now power-profiles-daemon.service tuned.service auto-cpufreq.service >/dev/null 2>&1 || true

    log_step "Writing TLP Zero-Visual-Loss Laptop Profile ($TLP_CONF)"
    mkdir -p /etc/tlp.d
    cat > "$TLP_CONF" <<'EOF'
# Vitrum OS — Zero-Visual-Loss Laptop Battery Profile
# Full responsiveness on AC; deep hardware power saving on battery (visual effects untouched).

CPU_SCALING_GOVERNOR_ON_AC=powersave
CPU_SCALING_GOVERNOR_ON_BAT=powersave

# Smooth UI & browser responsiveness while allowing deep idle C-states on battery
CPU_ENERGY_PERF_POLICY_ON_AC=balance_performance
CPU_ENERGY_PERF_POLICY_ON_BAT=balance_power
CPU_BOOST_ON_AC=1
CPU_BOOST_ON_BAT=1
CPU_HWP_DYN_BOOST_ON_AC=1
CPU_HWP_DYN_BOOST_ON_BAT=1

# PCIe Active State Power Management & Runtime PM (fixes devices stuck 'on')
PCIE_ASPM_ON_AC=default
PCIE_ASPM_ON_BAT=powersupersave
RUNTIME_PM_ON_AC=auto
RUNTIME_PM_ON_BAT=auto

# SATA Link PM + spin down idle mechanical HDD after 60s on battery (~1-1.5W saved)
SATA_LINKPWR_ON_AC=med_power_with_dipm
SATA_LINKPWR_ON_BAT=min_power
DISK_APM_LEVEL_ON_AC="254 254"
DISK_APM_LEVEL_ON_BAT="128 128"
DISK_SPINDOWN_TIMEOUT_ON_AC="0 0"
DISK_SPINDOWN_TIMEOUT_ON_BAT="12 12"

# Network, Audio & USB power saving (keeps USB audio devices awake)
WIFI_PWR_ON_AC=off
WIFI_PWR_ON_BAT=on
WOL_DISABLE=Y
SOUND_POWER_SAVE_ON_AC=0
SOUND_POWER_SAVE_ON_BAT=1
SOUND_POWER_SAVE_CONTROLLER=Y
USB_AUTOSUSPEND=1
USB_EXCLUDE_AUDIO=1
USB_EXCLUDE_BTUSB=0

# Reduce periodic hardware watchdog wakeups
NMI_WATCHDOG=0
EOF

    log_step "Applying Laptop Kernel Power Sysctls ($SYSCTL_CONF)"
    cat > "$SYSCTL_CONF" <<'EOF'
# Vitrum OS — Low-Wakeup Laptop Power Sysctls
kernel.nmi_watchdog = 0
vm.dirty_writeback_centisecs = 6000
vm.laptop_mode = 5
EOF
    sysctl --system >/dev/null 2>&1 || true

    # Intel i915 Framebuffer Compression (FBC) & Panel Self Refresh (PSR) — zero visual loss
    if [[ "$(detect_gpu)" == "intel" ]]; then
        cat > "$I915_CONF" <<'EOF'
# Vitrum OS — Intel Display Power Saving (FBC + PSR, zero visual quality loss)
options i915 enable_fbc=1 enable_psr=1
EOF
        log_ok "Configured Intel i915 FBC + PSR ($I915_CONF — active after next reboot)"
    fi

    log_step "Enabling TLP & Thermal Services"
    systemctl enable --now tlp.service
    systemctl mask systemd-rfkill.service systemd-rfkill.socket >/dev/null 2>&1 || true
    if systemctl list-unit-files thermald.service >/dev/null 2>&1; then
        systemctl enable --now thermald.service >/dev/null 2>&1 || true
    fi
    tlp start >/dev/null 2>&1 || true

    log_ok "Laptop power optimization active!"
    echo ""
    log_step "Current Battery Telemetry"
    show_battery_report
}

restore_power_tune() {
    if [[ "$EUID" -ne 0 ]]; then
        exec sudo "$0" --restore
    fi
    rm -f "$TLP_CONF" "$SYSCTL_CONF" "$I915_CONF"
    systemctl disable --now tlp.service >/dev/null 2>&1 || true
    systemctl unmask systemd-rfkill.service systemd-rfkill.socket >/dev/null 2>&1 || true
    sysctl --system >/dev/null 2>&1 || true
    log_ok "Removed Vitrum laptop power tuning drop-ins and disabled TLP."
}

case "${1:-status}" in
    apply|enable|--apply)     apply_power_tune ;;
    restore|--restore|off)    restore_power_tune ;;
    status|report)            show_battery_report ;;
    *)
        cat <<EOF
Usage: power-tune.sh [status|apply|--restore]
  status     Show live battery health, wattage draw, and estimated 100%->0% runtime
  apply      Install & enable TLP + thermald + hdparm + PCIe/SATA/Intel power saving (needs sudo)
  --restore  Remove Vitrum power drop-in configs and disable TLP (needs sudo)
EOF
        ;;
esac
