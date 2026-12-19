#!/bin/sh

set -e

script_dir="$(dirname "$0")"
test -z "${script_dir}" && script_dir=.

source_dir="$(cd "${script_dir}"/.. && pwd -P)"
build_dir="$(pwd -P)"

case "$(basename "${build_dir}")" in
    build-x86_64) ARCH=x86_64 ;;
    *)
        echo "error: The build directory must be called 'build-<architecture>'." 1>&2
        exit 1
        ;;
esac

"${source_dir}"/jinx rebuild kernel


"${source_dir}"/build-support/makeiso.sh

qemu-system-x86_64 \
    -M q35 \
    -cdrom ouroboros-x86_64.iso \
    -boot d \
    -serial stdio \
    -smp 2  -m 128 -no-shutdown -no-reboot