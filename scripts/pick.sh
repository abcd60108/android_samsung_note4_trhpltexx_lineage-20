#!/bin/bash
# resume cherry-pick from bpf-pick.txt; state in bpf-done.txt
cd /workspace/n910u-port/trees/kernel/samsung/universal5433
touch /workspace/n910u-port/bpf-done.txt
while read c; do
  grep -qx "$c" /workspace/n910u-port/bpf-done.txt && continue
  if git cherry-pick -x -X theirs --allow-empty --keep-redundant-commits $c >/dev/null 2>&1; then
    echo $c >> /workspace/n910u-port/bpf-done.txt
  else
    echo "CONFLICT $c $(git log -1 --format=%s $c)"; git status --short | grep -E '^(UU|AA|DU|UD|DD|AU|UA)'; exit 1
  fi
done < /workspace/n910u-port/bpf-pick.txt
echo ALL_DONE
