#!/bin/bash
renice -n 19 $$ >/dev/null; ionice -c3 -p $$
export PATH=~/bin:$PATH
cd /workspace/n910u-src
if [ ! -d .repo/manifests ]; then
  repo init -u https://github.com/LineageOS/android.git -b lineage-20.0 --depth=1 --git-lfs -g default,-darwin,-mips,-notdefault --no-clone-bundle </dev/null || exit 1
fi
for i in 1 2 3; do
  repo sync -c -j6 --no-tags --no-clone-bundle --optimized-fetch && { echo SYNC_OK; break; }
  echo "retry $i"
done
echo "SYNC_DONE"
