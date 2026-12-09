#!/bin/bash
renice -n 19 $$ >/dev/null; ionice -c3 -p $$
export PATH=/workspace/note4-port/gcc-arm/bin:$PATH
cd /workspace/n910u-src/kernel/samsung/universal5433
mkdir -p /var/tmp/n910u-kout; find . -path ./.git -prune -o -type d -print | (cd /var/tmp/n910u-kout && xargs mkdir -p)
make O=/var/tmp/n910u-kout ARCH=arm CROSS_COMPILE=arm-linux-androideabi- lineage_trhpltexx_defconfig >/dev/null
make O=/var/tmp/n910u-kout ARCH=arm CROSS_COMPILE=arm-linux-androideabi- -j${J:-4} ${KT:-zImage} 2>&1
echo "KBUILD_EXIT=$?"
