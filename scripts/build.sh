#!/bin/bash
renice -n 19 $$ >/dev/null; ionice -c3 -p $$
source /workspace/n910u-port/env.sh
lunch lineage_trhpltexx-userdebug 2>&1 | tail -5
NINJA_ARGS="${NINJA_ARGS:--k 0}" m ${TARGETS:-bacon} -j${JOBS:-4} 2>&1
echo "BUILD_EXIT=$?"
