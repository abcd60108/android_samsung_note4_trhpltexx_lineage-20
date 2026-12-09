# Patches

`git format-patch` output of every commit on the local `los20-n910u` branch, compared with the upstream base of that tree.
Apply inside the matching source tree with `git am patches/<tree>/*.patch`.

| Tree | Base | Patches |
|---|---|---|
| `device/samsung/trelte-common` | ananjaser lineage-18.1 `007fa94` | 8 |
| `device/samsung/trhpltexx` | ananjaser lineage-18.1 `d1e3d02` | 6 |
| `kernel/samsung/universal5433` | ananjaser lineage-18.1 `f82aa908556` | 4 own + 2 utsname from the BPF series |
| `hardware/samsung_slsi/exynos` | ananjaser lineage-18.1 `d2ca03b` | 1 |
| `hardware/samsung_slsi/exynos5433` | ananjaser lineage-18.1 `3b561fd` | 1 |
| `hardware/lineage/interfaces` | LineageOS lineage-20.0 `56bf437` | 1 |
| `packages/modules/NetworkStack` | LineageOS lineage-20.0 `f627267` | 1 |
| `system/core` | LineageOS lineage-20.0 `c0500ff` | 1 |

Kernel eBPF backport: 494 commits cherry-picked from apq8084/android_kernel_samsung_apq8084 branch `bpf`
(listed in `kernel/samsung/universal5433/bpf-backport-picked-commits.txt`). The 2 utsname/kernel-version-spoof commits
of that series are also included as patches in `kernel/samsung/universal5433/bpf-utsname-from-apq8084/`.
The 4 later kernel patches are this port's own changes (prep, compile fixes, kbuild HOSTLDFLAGS, kbuild O= dir).

The N910U-only installer guard is in `device/samsung/trhpltexx/` patches (TARGET_OTA_ASSERT_DEVICE = trhpltexx,trhplte
plus `releasetools/releasetools.py` and the POSIX sh helper `releasetools/n910u_blcheck.sh`, installed as `install/bin/n910u_blcheck.sh`).

Patch `0004` makes the N910U guard fail closed: if no model string can be read, the install always aborts (E3005),
with no bypass. A positively detected other model aborts with E3004.

Patch `0005` replaces the static helper binary with the POSIX sh script `releasetools/n910u_blcheck.sh` (run with `/sbin/sh`,
fallback `/system/bin/sh`), prints the detected source/value on screen, and reports a checker exec failure or crash as
E3006 "Model check program failed to run (status X)" instead of E3004. Patch `0006` makes all on-screen guard messages ASCII English only.
