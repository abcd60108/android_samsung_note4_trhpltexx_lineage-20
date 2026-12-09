#!/bin/bash
# poll.sh LOG SECS : return early on BUILD_EXIT or FAILED
L=$1; T=${2:-560}; n0=$(grep -c "^FAILED" $L)
for i in $(seq 1 $((T/10))); do
  grep -q "^BUILD_EXIT=" $L && break
  [ "$(grep -c '^FAILED' $L)" != "$n0" ] && break
  sleep 10
done
tail -1 $L | cut -c1-160; grep "^BUILD_EXIT" $L; grep -c "^FAILED" $L; grep "^FAILED" $L | cut -c1-250 | head -20
