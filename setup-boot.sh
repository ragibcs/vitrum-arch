#!/usr/bin/env bash
# Vitrum for Arch's linux UKI preset and SDDM 6.
set -euo pipefail
cd "$(dirname "$0")"
preset=/etc/mkinitcpio.d/linux.preset
uki=/boot/EFI/Linux/arch-linux.efi
theme=/usr/share/sddm/themes/vitrum
greeter=/etc/sddm.conf.d/99-vitrum.conf
splash=/usr/local/share/vitrum/splash.bmp
backup=/var/backups/vitrum-boot
fail() { echo "$*" >&2; exit 1; }

render() {
    cp assets/boot/twilight.png "$1/"
    rsvg-convert assets/boot/vitrum.svg |
        ffmpeg -v error -y -i pipe:0 -frames:v 1 -pix_fmt bgr24 "$1/splash.bmp"
    cp configs/sddm/{Main.qml,metadata.desktop} "$1/"
}

if [[ ${1:-} == --preview ]]; then
    preview=$(mktemp -d)
    trap 'rm -rf "$preview"' EXIT
    render "$preview"
    sddm-greeter-qt6 --test-mode --theme "$preview"
    exit
fi
(( EUID == 0 )) || fail 'Run sudo ./setup-boot.sh or preview with ./setup-boot.sh --preview'
mountpoint -q /boot && [[ -s $uki ]] || fail 'Expected a mounted /boot with the Arch Linux UKI.'
if [[ ${1:-} == --restore ]]; then
    [[ -f $backup/ready ]] || fail 'No complete Vitrum backup.'
    cmp -s "$backup/vmlinuz-linux" /boot/vmlinuz-linux || fail 'Kernel changed. Restore the preset manually and rebuild with mkinitcpio -p linux.'
    cp "$backup/original.efi" "$uki.restore"
    mv -f "$uki.restore" "$uki"
    cp "$backup/linux.preset" "$preset"
    rm -f "$greeter"
    mv "$backup" "$backup.restored.$(date +%s)"
    echo 'Original boot image, preset and SDDM selection restored.'
    exit
fi
[[ $# == 0 ]] || fail 'Options: --preview or --restore'
[[ $(readlink -f /etc/systemd/system/display-manager.service) == */sddm.service ]] || fail 'SDDM is not enabled.'
# Keep the first pre-Vitrum image intact when refreshing the artwork.
current=/usr/share/systemd/bootctl/splash-arch.bmp
if [[ -e $backup || -e $greeter ]]; then
    [[ -f $backup/ready && -s $backup/original.efi && -s $backup/linux.preset &&
       -s $splash && -s $theme/Main.qml && -f $greeter ]] &&
        grep -Fxq 'Current=vitrum' "$greeter" ||
        fail 'Incomplete previous installation. Check the original backup and SDDM configuration.'
    current=$splash
fi
grep -Fxq "PRESETS=('default')" "$preset" &&
grep -Fxq "default_uki=\"$uki\"" "$preset" &&
grep -Fxq "default_options=\"--splash $current\"" "$preset" ||
    fail 'Unsupported preset. No changes made.'
work=$(mktemp -d /var/tmp/vitrum.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
render "$work"
sed "s|/usr/share/systemd/bootctl/splash-arch.bmp|$splash|" "$preset" > "$work/linux.preset"
sed -e "s|$uki|$work/test.efi|" -e "s|$splash|$work/splash.bmp|" "$work/linux.preset" > "$work/test.preset"
mkinitcpio -p "$work/test.preset"
objcopy --dump-section .splash="$work/check.bmp" --dump-section .cmdline="$work/new" "$work/test.efi" "$work/check.efi"
objcopy --dump-section .cmdline="$work/old" "$uki" "$work/check.efi"
[[ -s $work/old ]] && cmp "$work/new" "$work/old" && cmp "$work/check.bmp" "$work/splash.bmp" ||
    fail 'Boot arguments or splash verification failed. Original image retained.'
cp "$work/test.efi" "$uki.new"
cmp "$work/test.efi" "$uki.new"
if [[ $current == "$splash" ]]; then
    previous=$(mktemp -d "$backup/previous.XXXXXX")
    cp -a "$theme" "$splash" "$previous/"
    cp "$uki" "$previous/previous.efi"
    echo "Previous appearance saved under $previous"
else
    install -d -m700 "$backup"
    cp "$uki" "$backup/original.efi"
    cp /boot/vmlinuz-linux "$preset" "$backup/"
    touch "$backup/ready"
fi
install -Dm644 "$work/splash.bmp" "$splash"
install -Dm644 -t "$theme" "$work"/{twilight.png,metadata.desktop}
install -m644 "$work/Main.qml" "$theme/Main.qml.new"
mv -f "$theme/Main.qml.new" "$theme/Main.qml"
if [[ $current != "$splash" ]]; then
    install -m644 "$work/linux.preset" "$preset"
    printf '[Theme]\nCurrent=vitrum\n' > "$work/greeter.conf"
    install -Dm644 "$work/greeter.conf" "$greeter"
fi
mv -f "$uki.new" "$uki"
echo 'Vitrum splash and SDDM theme installed for the next boot.'
