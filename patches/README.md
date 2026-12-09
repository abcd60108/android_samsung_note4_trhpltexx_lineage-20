# Patches

`git format-patch` output of every commit on the local `los20-n910u` branch, compared with the upstream base of that tree.
Apply inside the matching source tree with `git am patches/<tree>/*.patch`.

| Tree | Base | Patches |
|---|---|---|
| `device/samsung/trelte-common` | ananjaser lineage-18.1 `007fa94` | 8 |
| `device/samsung/trhpltexx` | ananjaser lineage-18.1 `d1e3d02` | 4 |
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
plus `releasetools/releasetools.py` and the static helper `prebuilt/n910u_blcheck`, source `releasetools/n910u_blcheck.c`).

Patch `0004` makes the N910U guard fail closed: if no model string can be read, the install aborts (E3005) unless the
override file `I_CONFIRM_SM-N910U` exists in /sdcard, /external_sd or /sdcard1. A positively detected other model
still aborts (E3004) even with the override file.
