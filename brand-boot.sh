#!/usr/bin/env bash
# Brand the active GRUB -> UKI -> SDDM boot path on the Acer laptop.
set -euo pipefail
cd "$(dirname "$0")"
[[ $EUID == 0 ]] || { echo 'Run as root.' >&2; exit 1; }

uki=/boot/EFI/Linux/arch-linux.efi
theme_dir=/boot/grub/themes/vitrum
dropin=/etc/default/grub.d/95-vitrum-brand.cfg
cmdline=/etc/kernel/cmdline
splash=/usr/local/share/vitrum/splash.bmp
backup=/var/backups/vitrum-grub-brand
[[ -s $uki && -s $splash && -s /boot/vmlinuz-linux ]] || { echo 'Expected Vitrum UKI, splash or kernel missing.' >&2; exit 1; }
mountpoint -q /boot || { echo '/boot is not mounted.' >&2; exit 1; }
if [[ ${1:-} == --restore ]]; then
    [[ -f $backup/ready ]] && cmp -s /boot/vmlinuz-linux "$backup/vmlinuz-linux" || {
        echo 'Backup missing or kernel changed; review before restoring the old image.' >&2
        exit 1
    }
    cp "$backup/original.efi" "$uki.restore"
    cp "$backup/grub.cfg" /boot/grub/grub.cfg.restore
    mv -f "$uki.restore" "$uki"
    mv -f /boot/grub/grub.cfg.restore /boot/grub/grub.cfg
    install -m 644 "$backup/cmdline" "$cmdline"
    rm -f "$dropin"
    mv "$backup" "${backup}.restored.$(date +%Y%m%d-%H%M%S)"
    echo 'Previous GRUB menu, UKI and kernel command line restored.'
    exit 0
fi
[[ $# == 0 ]] || { echo 'Usage: brand-boot.sh [--restore]' >&2; exit 1; }
[[ ! -e $backup/ready ]] || { echo "Already installed. Backup: $backup"; exit 0; }

work=$(mktemp -d /var/tmp/vitrum-brand.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
tr -d '\r\n' < "$cmdline" > "$work/cmdline"
for option in quiet loglevel=3 systemd.show_status=auto rd.systemd.show_status=auto vt.global_cursor_default=0 splash; do
    if ! grep -Eq "(^|[[:space:]])${option}([[:space:]]|$)" "$work/cmdline"; then
        printf ' %s' "$option" >> "$work/cmdline"
    fi
done
printf '\n' >> "$work/cmdline"

mkinitcpio -c /etc/mkinitcpio.conf -k /boot/vmlinuz-linux -U "$work/new.efi" \
    --cmdline "$work/cmdline" --splash "$splash"
for section in linux splash osrel; do
    objcopy --dump-section ".$section=$work/old-$section" "$uki" "$work/check.efi"
    objcopy --dump-section ".$section=$work/new-$section" "$work/new.efi" "$work/check.efi"
    cmp "$work/old-$section" "$work/new-$section"
done
objcopy --dump-section ".cmdline=$work/embedded-cmdline" "$work/new.efi" "$work/check.efi"
python3 - "$work/cmdline" "$work/embedded-cmdline" <<'PY'
import pathlib, sys
expected = pathlib.Path(sys.argv[1]).read_bytes().replace(b'\0', b'').split()
actual = pathlib.Path(sys.argv[2]).read_bytes().replace(b'\0', b'').split()
if expected != actual:
    raise SystemExit('Embedded UKI command line differs from requested kernel arguments')
PY

install -d -m 755 "$theme_dir" /etc/default/grub.d
install -m 644 assets/boot/twilight.png "$theme_dir/twilight.png"
install -m 644 assets/boot/grub-theme.txt "$theme_dir/theme.txt"
cat > "$dropin" <<EOF
GRUB_DISTRIBUTOR="Vitrum"
GRUB_THEME="$theme_dir/theme.txt"
GRUB_TIMEOUT_STYLE=menu
GRUB_TIMEOUT=2
EOF
grub-mkconfig -o "$work/grub.cfg"
grub-script-check "$work/grub.cfg"
grep -Fq 'grub/themes/vitrum/theme.txt' "$work/grub.cfg"
grep -Fq '  uki' "$work/grub.cfg"

install -d -m 700 "$backup"
cp -a "$uki" "$backup/original.efi"
cp -a /boot/vmlinuz-linux "$backup/vmlinuz-linux"
cp -a /boot/grub/grub.cfg "$backup/grub.cfg"
cp -a "$cmdline" "$backup/cmdline"
cp -a /etc/default/grub "$backup/grub-default"
cp "$work/new.efi" "$uki.new"
cmp "$work/new.efi" "$uki.new"
cp "$work/grub.cfg" /boot/grub/grub.cfg.new
cmp "$work/grub.cfg" /boot/grub/grub.cfg.new
install -m 644 "$work/cmdline" "$cmdline"
mv -f "$uki.new" "$uki"
mv -f /boot/grub/grub.cfg.new /boot/grub/grub.cfg
touch "$backup/ready"
sync -f /boot
echo "Vitrum GRUB theme and quiet UKI installed. Backup: $backup"
