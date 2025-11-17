#!/usr/bin/env bash
set -euo pipefail

# Base directories
export WORKDIR="$HOME/lfn"
export LFN="$WORKDIR/root"
mkdir -p "$LFN"

# Number of CPU cores for make jobs
JOBS=7

# Install host dependencies required for build (run once)
sudo apt update
sudo apt install -y \
        bc binutils bison flex gcc git gnupg2 gzip libelf-dev libncurses5-dev libssl-dev make openssl \
        pahole perl-base rsync tar xz-utils autoconf gperf autopoint texinfo gettext gawk bzip2 qemu-system-x86 \
        libtool wget nano curl grub-pc-bin libncursesw5-dev

cd "$WORKDIR"

# Symlink common dirs to usr equivalents in rootfs, skip if correct
ensure_symlink_usr_dirs() {
        pushd "$LFN"
        for dir in lib lib64 bin sbin; do
                target="usr/$dir"
                if [ -L "$dir" ]; then
                        echo "Symlink $dir exists, skipping"
                elif [ -e "$dir" ]; then
                        echo "Warning: $dir exists but is not symlink, removing and recreating"
                        rm -rf "$dir"
                        ln -s "$target" "$dir"
                else

                        ln -s "$target" "$dir"
                fi

        done
        popd
}
ensure_symlink_usr_dirs

# Download helper
fetch_and_extract() {
        local url=$1
        local tar_opts=${2:-"xf"}
        local name=$(basename "${url%%\?*}")

        if [ ! -f "$name" ]; then
                wget "$url"
        else

                echo "$name already downloaded, skipping"
        fi

        if [ ! -d "${name%.tar*}" ]; then

                tar "$tar_opts" "$name"
        else
                echo "${name%.tar*} source already extracted, skipping"
        fi
}

# Build check: skip if target file exists
build_component() {
        local name=$1
        local build_func=$2

        local check_file=$3

        if [ -e "$check_file" ]; then
                echo "$name already built, skipping"
        else
                "$build_func"

        fi
}

build_kernel() {

        echo "Building Linux Kernel"

        fetch_and_extract [https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.1.40.tar.xz](https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.1.40.tar.xz)
        pushd linux-6.1.40
        make mrproper
        make defconfig
        scripts/config --enable CONFIG_PRINTK
        scripts/config --set-val CONFIG_64BIT y
        scripts/config --enable CONFIG_BLOCK
        scripts/config --enable CONFIG_ELF_CORE
        scripts/config --enable CONFIG_BINFMT_SCRIPT
        scripts/config --enable CONFIG_PCI
        scripts/config --enable CONFIG_DEVTMPFS
        scripts/config --enable CONFIG_DEVTMPFS_MOUNT
        scripts/config --enable CONFIG_SCSI

        scripts/config --enable CONFIG_ATA
        scripts/config --enable CONFIG_EXT4_FS
        scripts/config --enable CONFIG_PROC_FS

        scripts/config --enable CONFIG_SYSFS
        scripts/config --enable CONFIG_SERIAL_8250
        scripts/config --enable CONFIG_SERIAL_8250_CONSOLE
        make olddefconfig
        make -j"$JOBS"
        cp arch/x86/boot/bzImage "$LFN/boot/"
        make headers_install INSTALL_HDR_PATH="$WORKDIR/kernel-headers"
        popd

}

build_bash() {
        echo "Building Bash"
        fetch_and_extract [https://ftp.gnu.org/gnu/bash/bash-5.2.tar.gz](https://ftp.gnu.org/gnu/bash/bash-5.2.tar.gz)
        pushd bash-5.2
        ./configure --prefix=/usr
        make -j"$JOBS"
        make DESTDIR="$LFN" install
        popd
        ln -sf /usr/bin/bash "$LFN/bin/sh"
}

build_coreutils() {

        echo "Building coreutils"
        fetch_and_extract [https://ftp.gnu.org/gnu/coreutils/coreutils-9.1.tar.xz](https://ftp.gnu.org/gnu/coreutils/coreutils-9.1.tar.xz)
        pushd coreutils-9.1
        ./configure --prefix=/usr --without-selinux --disable-libcap
        make -j"$JOBS"
        make DESTDIR="$LFN" install
        popd

}

build_util_linux() {
        echo "Building util-linux"

        fetch_and_extract [https://mirrors.edge.kernel.org/pub/linux/utils/util-linux/v2.40/util-linux-2.40.tar.xz](https://mirrors.edge.kernel.org/pub/linux/utils/util-linux/v2.40/util-linux-2.40.tar.xz)
        pushd util-linux-2.40
        ./autogen.sh
        ./configure --prefix=/usr --disable-liblastlog2 --without-wall --without-chgrp
        make -j"$JOBS"
        make DESTDIR="$LFN" install || true
        popd
}

build_nano() {
        echo "Building nano"
        fetch_and_extract [https://nano-editor.org/dist/v7/nano-7.2.tar.xz](https://nano-editor.org/dist/v7/nano-7.2.tar.xz)
        pushd nano-7.2
        ./configure --prefix=/usr
        make -j"$JOBS"
        make DESTDIR="$LFN" install
        popd

}

build_glibc() {
        echo "Building glibc"
        fetch_and_extract [https://ftp.gnu.org/gnu/libc/glibc-2.41.tar.xz](https://ftp.gnu.org/gnu/libc/glibc-2.41.tar.xz)
        pushd glibc-2.41
        mkdir -p build
        cd build
        ../configure --prefix=/usr --libdir=/lib --disable-werror --with-headers="$WORKDIR/kernel-headers/include"
        make -j"$JOBS"
        make DESTDIR="$LFN" install

        popd
}

build_ncurses() {
        echo "Building ncurses"
        fetch_and_extract [https://ftp.gnu.org/gnu/ncurses/ncurses-6.5.tar.gz](https://ftp.gnu.org/gnu/ncurses/ncurses-6.5.tar.gz)
        pushd ncurses-6.5
        mkdir -p build
        cd build
        ../configure --prefix=/usr --with-shared --with-termlib --enable-widec --with-versioned-syms
        make -j"$JOBS"
        make DESTDIR="$LFN" install
        popd
        pushd "$LFN"

        ln -sf libncursesw.so.6 lib/libncurses.so.6
        ln -sf libtinfow.so.6 lib/libtinfo.so.6

        popd
}

create_init() {
        cat >"$LFN/sbin/init" <<'EOF'
#!/bin/bash
mount -t proc none /proc
mount -t sysfs none /sys
exec /bin/bash

EOF
        chmod +x "$LFN/sbin/init"

}

prepare_disk_image() {
        IMAGE="$WORKDIR/disk.img"
        SIZE_MB=512
        echo "Creating disk image $IMAGE (${SIZE_MB}MB)"
        dd if=/dev/zero of="$IMAGE" bs=1M count=$SIZE_MB

        LOOPDEV=$(sudo losetup -fP --show "$IMAGE")
        echo "Partitioning disk $LOOPDEV"

        sudo parted --script "$LOOPDEV" mklabel msdos
        sudo parted --script "$LOOPDEV" mkpart primary ext4 1MiB 100%
        sudo parted --script "$LOOPDEV" set 1 boot on
        sudo partprobe "$LOOPDEV"

        # Wait for partition device
        for i in {1..10}; do
                if [ -b "${LOOPDEV}p1" ]; then break; fi
                sleep 0.5
        done
        if ! [ -b "${LOOPDEV}p1" ]; then
                echo "Partition ${LOOPDEV}p1 did not appear!" >&2
                sudo losetup -d "$LOOPDEV"

                exit 1
        fi

        sudo mkfs.ext4 "${LOOPDEV}p1"

        mkdir -p "$WORKDIR/mnt"

        sudo mount "${LOOPDEV}p1" "$WORKDIR/mnt"
        echo "Copying rootfs to image"
        sudo cp -a "$LFN/." "$WORKDIR/mnt/"
        sudo umount "$WORKDIR/mnt"
        sudo losetup -d "$LOOPDEV"
}

install_grub() {
        IMAGE="$WORKDIR/disk.img"
        LOOPDEV=$(sudo losetup -fP --show "$IMAGE")

        # Wait for partition device with timeout
        for i in {1..10}; do
                if [ -b "${LOOPDEV}p1" ]; then break; fi

                sleep 0.5
        done
        if ! [ -b "${LOOPDEV}p1" ]; then
                echo "Partition ${LOOPDEV}p1 did not appear!" >&2
                sudo losetup -d "$LOOPDEV"
                exit 1
        fi

        sudo mount "${LOOPDEV}p1" "$WORKDIR/mnt"

        echo "Installing GRUB bootloader"
        sudo grub-install --target=i386-pc --boot-directory="$WORKDIR/mnt/boot" --modules="normal part_msdos ext2 multiboot" --no-floppy --root-directory="$WORKDIR/mnt" "$LOOPDEV"
        echo "Creating grub.cfg"
        sudo tee "$WORKDIR/mnt/boot/grub/grub.cfg" >/dev/null <<EOF

        menuentry "ZFL" {
    set root=(hd0,1)
    linux /boot/bzImage root=/dev/sda1 rootfstype=ext4 rw

}
EOF
        sudo umount "$WORKDIR/mnt"

        sudo losetup -d "$LOOPDEV"
}

main() {
        build_component "Linux Kernel" build_kernel "$LFN/boot/bzImage"
        build_component "Bash shell" build_bash "$LFN/usr/bin/bash"
        build_component "Coreutils" build_coreutils "$LFN/usr/bin/ls"
        build_component "Util-linux" build_util_linux "$LFN/usr/bin/mount"
        build_component "Nano editor" build_nano "$LFN/usr/bin/nano"
        build_component "glibc" build_glibc "$LFN/lib/libc.so.6"
        build_component "Ncurses" build_ncurses "$LFN/lib/libncursesw.so.6"
        create_init
        prepare_disk_image
        install_grub

        echo "Zero Fugazi Linux (ZFL) build finished."
        echo "Use 'qemu-system-x86_64 -hda $WORKDIR/disk.img -smp $JOBS -m 2G -enable-kvm' to run your system."

}

main "$@"
