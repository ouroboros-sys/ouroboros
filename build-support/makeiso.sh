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
    IMAGE_NAME=ouroboros-${ARCH}.img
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

"${source_dir}"/jinx update -b host:easyboot


rm -rf easyboot-tmp
mkdir easyboot-tmp
( cd easyboot-tmp && tar -xf $(ls -1 ../host-pkgs/easyboot-*.xbps | sort -Vr | head -1) )


$SUDO mkdir -p iso_root/easyboot
$SUDO mkdir -p iso_root/boot

$SUDO cp -rp sysroot/* iso_root/
$SUDO cp -rp sysroot/usr/local/share/kernel/kernel iso_root/boot/kernel

CONFIG_TEMP="$(mktemp)"
cat << 'EOF' > "$CONFIG_TEMP"
menuentry ouroboros smp {
    bootsplash #ffffff easyboot/ouroboros.tga
    kernel boot/kernel
    multicore
}
menuentry ouroboros no-smp {
    bootsplash #ffffff easyboot/ouroboros.tga
    kernel boot/kernel
}
EOF

$SUDO cp "$CONFIG_TEMP" iso_root/easyboot/menu.cfg
rm "$CONFIG_TEMP"

$SUDO cp "${source_dir}"/build-support/unifont.sfn iso_root/easyboot/font.sfn
$SUDO cp "${source_dir}"/build-support/ouroboros.tga iso_root/easyboot/ouroboros.tga

$SUDO easyboot-tmp/bin/easyboot -vv -e -c iso_root "$IMAGE_NAME"