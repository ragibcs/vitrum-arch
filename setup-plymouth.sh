#!/usr/bin/env bash
# Add a Vitrum Plymouth splash to the already working systemd-based UKI.
set -euo pipefail
cd "$(dirname "$0")"
[[ $EUID == 0 ]] || { echo 'Run as root.' >&2; exit 1; }
uki=/boot/EFI/Linux/arch-linux.efi
cfg=/etc/mkinitcpio.conf
splash=/usr/local/share/vitrum/splash.bmp
theme=/usr/share/plymouth/themes/vitrum
backup=/var/backups/vitrum-plymouth
[[ -s $uki && -s $splash && -s /etc/kernel/cmdline ]] || { echo 'Working Vitrum UKI, splash or command line missing.' >&2; exit 1; }
mountpoint -q /boot || { echo '/boot is not mounted.' >&2; exit 1; }
if [[ ${1:-} == --restore ]]; then
    [[ -f $backup/ready ]] && cmp -s /boot/vmlinuz-linux "$backup/vmlinuz-linux" || {
        echo 'Backup missing or kernel changed; review before restoring the old image.' >&2
        exit 1
    }
    cp "$backup/original.efi" "$uki.restore"
    install -m 644 "$backup/mkinitcpio.conf" "$cfg.restore"
    install -m 644 "$backup/plymouthd.conf" /etc/plymouth/plymouthd.conf.restore
    mv -f "$uki.restore" "$uki"
    mv -f "$cfg.restore" "$cfg"
    mv -f /etc/plymouth/plymouthd.conf.restore /etc/plymouth/plymouthd.conf
    mv "$backup" "${backup}.restored.$(date +%Y%m%d-%H%M%S)"
    echo 'Previous UKI, mkinitcpio hooks and Plymouth selection restored.'
    exit 0
fi
[[ $# == 0 ]] || { echo 'Usage: setup-plymouth.sh [--restore]' >&2; exit 1; }
command -v plymouth-set-default-theme >/dev/null || { echo 'Install plymouth first.' >&2; exit 1; }
[[ ! -e $backup/ready ]] || { echo "Already installed. Backup: $backup"; exit 0; }
grep -Fq 'kms keyboard' "$cfg" || { echo 'Unexpected mkinitcpio HOOKS order.' >&2; exit 1; }
! grep -Eq '^HOOKS=.*\bplymouth\b' "$cfg" || { echo 'Plymouth hook already configured.' >&2; exit 1; }

work=$(mktemp -d /var/tmp/vitrum-plymouth.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
cp -a /etc/plymouth/plymouthd.conf "$work/plymouthd.conf"
sed '/^HOOKS=/s/kms keyboard/kms plymouth keyboard/' "$cfg" > "$work/mkinitcpio.conf"
install -d -m 755 "$theme"
install -m 644 assets/boot/twilight.png "$theme/twilight.png"
install -m 644 assets/boot/plymouth/{vitrum.plymouth,vitrum.script} "$theme/"
plymouth-set-default-theme vitrum
mkinitcpio -c "$work/mkinitcpio.conf" -k /boot/vmlinuz-linux \
    -U "$work/new.efi" --cmdline /etc/kernel/cmdline --splash "$splash"
for section in linux cmdline splash osrel; do
    objcopy --dump-section ".$section=$work/old-$section" "$uki" "$work/check.efi"
    objcopy --dump-section ".$section=$work/new-$section" "$work/new.efi" "$work/check.efi"
    cmp "$work/old-$section" "$work/new-$section"
done
objcopy --dump-section ".initrd=$work/initrd.img" "$work/new.efi" "$work/check.efi"
lsinitcpio -l "$work/initrd.img" | grep -q 'usr/bin/plymouthd' || {
    echo 'Plymouth missing from staged initramfs.' >&2; exit 1;
}

install -d -m 700 "$backup"
cp -a "$uki" "$backup/original.efi"
cp -a /boot/vmlinuz-linux "$backup/vmlinuz-linux"
cp -a "$cfg" "$backup/mkinitcpio.conf"
cp -a "$work/plymouthd.conf" "$backup/plymouthd.conf"
cp "$work/new.efi" "$uki.new"
cmp "$work/new.efi" "$uki.new"
install -m 644 "$work/mkinitcpio.conf" "$cfg.new"
mv -f "$cfg.new" "$cfg"
mv -f "$uki.new" "$uki"
touch "$backup/ready"
sync -f /boot
echo "Vitrum Plymouth splash installed. Backup: $backup"
