#!/usr/bin/env bash
# Repair the stock Arch udev preset used by this Vitrum installation.
set -euo pipefail
export PATH=/usr/bin
cfg=/etc/mkinitcpio.conf
preset=/etc/mkinitcpio.d/linux.preset
image=/boot/EFI/Linux/arch-linux.efi
recovery=/boot/EFI/Vitrum/previous.efi
backup=/var/backups/vitrum-initrd
splash=/usr/local/share/vitrum/splash.bmp
fail() { echo "$*" >&2; exit 1; }
[[ $EUID == 0 ]] || fail "Run with sudo."
mountpoint -q /boot && [[ -s $image ]] || fail "Arch UKI not found on mounted /boot."
[[ ! -e /var/lib/pacman/db.lck ]] || fail "A package transaction is running."
if [[ ${1:-} == --restore ]]; then
    [[ -s $backup/previous.efi && -s $backup/mkinitcpio.conf ]] &&
        cmp -s "$backup/vmlinuz-linux" /boot/vmlinuz-linux &&
        cmp -s "$backup/repaired.conf" "$cfg" ||
        fail "Missing backup or kernel/configuration changed. Review manually."
    cp "$backup/previous.efi" "$image.restore"
    cmp "$image.restore" "$backup/previous.efi"
    install -m644 "$backup/mkinitcpio.conf" "$cfg.new"
    mv "$cfg.new" "$cfg"
    mv "$image.restore" "$image"
    echo "Previous image and mkinitcpio configuration restored."
    exit 0
fi
[[ $# == 0 ]] || fail "Only --restore is supported."
[[ ! -e $backup && ! -e $recovery ]] || fail "A previous recovery copy exists."
[[ "$(findmnt -n -o FSTYPE /)" == ext4 && "$(findmnt -n -o SOURCE /)" == /dev/nvme0n1p2 ]] ||
    fail "Unexpected root filesystem."
[[ "$(grep '^HOOKS=' "$cfg")" == 'HOOKS=(base udev autodetect microcode modconf kms keyboard keymap consolefont block filesystems fsck)' ]] &&
    ! compgen -G '/etc/mkinitcpio.conf.d/*.conf' >/dev/null &&
    grep -Fxq "PRESETS=('default')" "$preset" &&
    grep -Fxq "default_uki=\"$image\"" "$preset" &&
    grep -Fxq "default_options=\"--splash $splash\"" "$preset" ||
    fail "Unexpected boot configuration. No changes made."
work=$(mktemp -d /var/tmp/vitrum-initrd.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
cd "$work"
sed '/^HOOKS=/s/base udev/base systemd/; /^HOOKS=/s/keyboard keymap consolefont/keyboard sd-vconsole/' "$cfg" > repaired.conf
mkinitcpio -c "$work/repaired.conf" -k /boot/vmlinuz-linux -U "$work/new.efi" --splash "$splash"
for section in linux cmdline splash; do
    objcopy --dump-section ".$section=old-$section" "$image" copy.efi
    objcopy --dump-section ".$section=new-$section" new.efi copy.efi
    [[ -s old-$section ]] && cmp "old-$section" "new-$section" || fail "Changed .$section"
done
objcopy --dump-section .initrd=initrd.img new.efi copy.efi
lsinitcpio -l initrd.img > contents
for item in usr/lib/systemd/systemd usr/lib/systemd/systemd-tpm2-setup \
    usr/lib/systemd/system/sysinit.target.wants/systemd-tpm2-setup-early.service \
    usr/lib/systemd/system/systemd-tpm2-setup-early.service \
    usr/lib/systemd/system/initrd-switch-root.service usr/lib/nvpcr/{login,hardware,cryptsetup,verity}.nvpcr; do
    grep -Fxq "$item" contents || fail "Missing $item"
done
grep -E 'tpm2-setup|lib/nvpcr/|/nvme[.]ko|/ext4[.]ko|/libtss2-esys' contents
# Leave a GRUB-chainloadable image on the ESP and another copy on the root disk.
install -d -m700 "$backup"
cp "$image" "$backup/previous.efi"
cp "$cfg" /boot/vmlinuz-linux repaired.conf "$backup/"
install -D -m600 "$image" "$recovery"
cmp "$image" "$recovery"
cmp "$image" "$backup/previous.efi"
cp new.efi "$image.new"
cmp new.efi "$image.new"
install -m644 repaired.conf "$cfg.new"
mv "$cfg.new" "$cfg"
mv "$image.new" "$image"
sync -f /boot
cmp "$image" new.efi
echo "Verified systemd initrd installed. Recovery image: $recovery"
