#!/bin/sh

set -e

script_dir="$(dirname "$0")"
test -z "${script_dir}" && script_dir=.

source_dir="$(cd "${script_dir}"/.. && pwd -P)"
build_dir="$(pwd -P)"

: "${SUDO:=sudo}"

case "$(basename "${build_dir}")" in
    build-x86_64) ARCH=x86_64 ;;
    *)
        echo "error: The build directory must be called 'build-<architecture>'." 1>&2
        exit 1
        ;;
esac

if [ -z "$IMAGE_NAME" ]; then
    IMAGE_NAME=ouroboros-${ARCH}.iso
fi


if [ -f .jinx-parameters ]; then
    if ! [ "${ARCH}" = "$(. ./.jinx-parameters && echo "${JINX_ARCH}")" ]; then
        echo "error: Jinx architecture and build dir derived architecture mismatch. Delete build dir." 1>&2
        exit 1
    fi
fi

set -f
$SUDO rm -rf sysroot

if ! [ -f .jinx-parameters ]; then
    "${source_dir}"/jinx init "${source_dir}" ARCH="${ARCH}"
fi

"${source_dir}"/jinx update -b base $PKGS_TO_INSTALL

$SUDO "${source_dir}"/jinx install "sysroot" base $PKGS_TO_INSTALL

set +f

"${source_dir}"/jinx update -b host:limine


rm -rf limine-tmp
mkdir limine-tmp
( cd limine-tmp && tar -xf $(ls -1 ../host-pkgs/limine-*.xbps | sort -Vr | head -1) )

case "$ARCH" in
    x86_64)
        $SUDO mkdir -p iso_root/boot/limine
        $SUDO mkdir -p iso_root/EFI/BOOT
        $SUDO cp limine-tmp/usr/local/share/limine/limine-bios.sys    iso_root/boot/limine/
        $SUDO cp limine-tmp/usr/local/share/limine/limine-bios-cd.bin iso_root/boot/limine/
        $SUDO cp limine-tmp/usr/local/share/limine/limine-uefi-cd.bin iso_root/boot/limine/
        $SUDO cp limine-tmp/usr/local/share/limine/BOOTX64.EFI        iso_root/EFI/BOOT/
        $SUDO cp limine-tmp/usr/local/share/limine/BOOTIA32.EFI       iso_root/EFI/BOOT/
        ;;
esac


$SUDO cp -rp sysroot/* iso_root/
$SUDO cp -rp sysroot/usr/local/share/kernel/kernel iso_root/boot/kernel

CONFIG_TEMP="$(mktemp)"
cat << 'EOF' > "$CONFIG_TEMP"
timeout: 5

${KERNEL_PATH}=boot():/boot/kernel
${PROTOCOL}=limine

/Ouroboros
    protocol: ${PROTOCOL}
    path: ${KERNEL_PATH}
EOF

$SUDO cp "$CONFIG_TEMP" iso_root/boot/limine.conf
rm "$CONFIG_TEMP"

if [ "$ARCH" = riscv64 ]; then
    $SUDO xorriso -as mkisofs -R -r -J \
        -hfsplus -apm-block-size 2048 \
        --efi-boot boot/limine/limine-uefi-cd.bin \
        -efi-boot-part --efi-boot-image --protective-msdos-label \
        iso_root -o "$IMAGE_NAME"
else
    $SUDO xorriso -as mkisofs -R -r -J -b boot/limine/limine-bios-cd.bin \
        -no-emul-boot -boot-load-size 4 -boot-info-table -hfsplus \
        -apm-block-size 2048 --efi-boot boot/limine/limine-uefi-cd.bin \
        -efi-boot-part --efi-boot-image --protective-msdos-label \
        iso_root -o "$IMAGE_NAME"

    $SUDO limine-tmp/usr/local/bin/limine bios-install "$IMAGE_NAME"
fi