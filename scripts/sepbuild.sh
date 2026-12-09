#!/bin/bash
renice -n 19 $$ >/dev/null; ionice -c3 -p $$
export PATH=~/bin:$PATH LC_ALL=C SOONG_UI_NO_COLOR=1 OUT_DIR=/var/tmp/n910u-out-sep
cd /workspace/n910u-src; source build/envsetup.sh >/dev/null
lunch lineage_trhpltexx-userdebug >/dev/null 2>&1
m ${TARGETS:-selinux_policy} -j2 2>&1
echo "BUILD_EXIT=$?"
