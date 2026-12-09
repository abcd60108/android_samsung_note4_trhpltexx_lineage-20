#!/bin/bash
# wait.sh LOG TIMEOUT_SEC : wait until BUILD_EXIT appears
end=$((SECONDS+${2:-700}))
until grep -q "BUILD_EXIT=" "$1" 2>/dev/null || [ $SECONDS -ge $end ]; do sleep 10; done
tail -3 "$1"; grep -nE "^error:|error: |FAILED:" "$1" | head -${3:-30}
