# Patches

`git format-patch` output of every commit this port made on top of the upstream base of each source tree,
one subfolder per project, unsquashed (one patch file per commit), in apply order.
Apply inside the matching source tree with `git am`.

Updated 2026-12-14 (Taipei) to include all local commits up to the `r3` build
(`lineage-20.0-20261214-UNOFFICIAL-trhpltexx-enforcing.zip`).
The later `r4` to `r10` diagnostic builds add TEST ONLY commits, kept in separate `test-only-r4/` to `test-only-r17/` subfolders (see below).

## test-only-r31 (2026-12-28, kernel-only boot-r31-permissive.img): bypass s5p_mfc_open (-ENODEV) to unblock OnBootPhase_550 - TEST ONLY

On top of the r30 tree (kernel `3d33a0e71` / `#50`). Keeps R30CPU (8-core early init + safe `late_initcall_sync` big-core offline 7..4, which 100% eliminated `0x1406`), `cpu_cooling.c` fix, R29IDLE (all-CPU WFI-only), R29PD (runtime power domains always on), R29PC, CP15 ADFSR/AIFSR, R27SEL (kernel-forced SELinux permissive), BPF_JIT disabled, CPD=0, idle_clock_down=0, R24RST, R21ALIVE + prev_long, R23CPU, R26FAULT, R27ABT, R28ABT. Remove before release.

| Patch | Commit | What it does | Why | Risk |
|---|---|---|---|---|
| kernel/samsung/universal5433/test-only-r31/0001-exynos5433-r31-TEST-ONLY-bypass-s5p_mfc_open-ENODEV-.patch | kernel 3d33a0e71 | Immediately returns `-ENODEV` at the start of `s5p_mfc_open()` in `drivers/media/platform/exynos/mfc/s5p_mfc.c` and logs `R31MFC: s5p_mfc_open bypassed (-ENODEV) to unblock phase 550 (pid=%d comm=%s)` once. | r30 `R29PC` caught the `OnBootPhase_550` 4-CPU hard lockup red-handed on CPU 0 inside `s5p_mfc_open()` (`pid=3949`, HwBinder thread of `android.hardware.media.omx@1.0-service`) at `pc=exynos_smc` (`exynos-smc.S:23`) / `lr=s5p_mfc.c:2313` right after `exynos_smc(SMC_DRM_FW_LOADING)`, with all 4 CPUs freezing within 9 ms during `s5p_mfc_request_sec_pgtable()` / `s5p_mfc_power_on()` / `s5p_mfc_init_hw()` (even non-DRM instances enter `SMC_DRM_*` and `MFCBUF_DRM` in `mfc_init_hw()`). Returning `-ENODEV` cleanly forces Android to fall back to software codecs (`OMX.google.*` / `mediaswcodec`) to unblock booting past `OnBootPhase_550`. | Low: hardware video codec falls back to software decode/encode; TEST ONLY build to verify desktop boot before fixing MFC TrustZone/HW init cleanly. |

## test-only-r30 (2026-12-23, r4-permissive build): 8-core early init + safe late_initcall big-core offline + cpu_cooling fix - TEST ONLY

On top of the r29 tree (665ea114f49). Keeps R29IDLE (all-CPU WFI-only), R29PD (runtime power domains always on), R29PC (per-CPU PC/LR/cpsr/pid/comm snapshot), CP15 ADFSR/AIFSR, R27SEL (kernel-forced SELinux permissive), BPF_JIT disabled, CPD=0, idle_clock_down=0, R24RST, R21ALIVE + prev_long, R23CPU, R26FAULT, R27ABT, R28ABT, and PID 1 early-init stage markers 8..13. Remove before release.

| Patch | Commit | What it does | Why | Risk |
|---|---|---|---|---|
| kernel/samsung/universal5433/test-only-r30/0001-exynos5433-r30-TEST-ONLY-8-core-early-init-safe-late.patch | kernel 19afdba5460 | (1) Reverts the early `setup_max_cpus = 4` clamp in `init/main.c` so all 8 CPUs (0-7) boot and initialize `CMU_EGL`, `exynos_cpufreq_init`, `dm_cpu_hotplug_init`, `exynos_thermal`, and HMP normally. (2) Fixes an inverted return-value check in `drivers/thermal/cpu_cooling.c:441` (`if (cpufreq_get_policy(&policy, i)) continue;` instead of `!cpufreq_get_policy`), preventing uninitialized stack reads when a CPU has no cpufreq policy. (3) In `kernel/cpu.c`, gates the big-core `_cpu_up()` block on `r30_block_big_up` and adds `late_initcall_sync(r30_offline_big_cores)` to set `r30_block_big_up = true` and safely offline CPUs 7..4 via `cpu_down()` right before `/init` starts (logging `R30CPU:`). | r29 reboot-looped at the Samsung Logo before `/data` mount because clamping `setup_max_cpus=4` left the EAGLE big cluster unpowered while `exynos5_cpufreq_CA15_init()` still accessed `CMU_EGL` registers, `dm_cpu_hotplug_init()` failed on `cpufreq_cpu_get(4)`, and `cpu_cooling.c` hit its inverted check. Booting all 8 CPUs through early init and offlining CPUs 7..4 at `late_initcall_sync` cleanly tests little-core-only Android boot + `R29IDLE` + `R29PD` + `R29PC`/`ADFSR`/`AIFSR`. | Low: uses standard `cpu_down(7..4)` (same mechanism as Exynos `dm_cpu_hotplug` `CMD_BIG_OUT`) after all early drivers have initialized; TEST ONLY build. |

## test-only-r29 (2026-12-23, r3-permissive build): 4 little cores only + all-CPU WFI + PD always-on + R29PC & ADFSR/AIFSR - TEST ONLY

On top of the r28 tree (214546620b9). Keeps R27SEL (kernel-forced SELinux permissive), BPF_JIT disabled, R28IDLE (CPD=0, idle_clock_down=0), R24RST, R21ALIVE + prev_long, R23CPU, R26FAULT, R27ABT, R28ABT, and PID 1 early-init stage markers 8..13. Remove before release.

| Patch | Commit | What it does | Why | Risk |
|---|---|---|---|---|
| kernel/samsung/universal5433/test-only-r29/0001-exynos5433-r29-TEST-ONLY-4-little-cores-WFI-only-PD-.patch | kernel 665ea114f49 | (1) `R29CPU` (4 little cores only, CPUs 0-3): clamps `setup_max_cpus` to 4 in `init/main.c` before `smp_prepare_cpus()` (immune to bootloader `maxcpus=8`), blocks `cpu >= 4` in `kernel/cpu.c` `_cpu_up()` with `-EPERM` (blocks `init.universal5433.rc` writing 1 to `cpu4/online` and `dm_cpu_hotplug`), and guards `cpufreq_get_policy(&policy, CA15_POLICY_CORE)` in `drivers/thermal/exynos_thermal.c`. (2) `R29IDLE` (all-CPU WFI-only): forces both `exynos_enter_c2()` and `exynos_enter_lowpower()` in `cpuidle-exynos5433.c` to fall back to safe WFI (C1) for ALL CPUs (0-7), eliminating every `SMC_CMD_SHUTDOWN` / C2 / AFTR / LPA power-gating transition. (3) `R29PD` (runtime power domains always-on): returns `-EBUSY` from `exynos_genpd_power_off()` in `arch/arm/mach-exynos/pm_domains.c` so genpd keeps every power domain (`pd-disp`, `pd-g3d`, `pd-aud`, `pd-gscl`, `pd-mfc`, etc.) active cleanly without clock/BTS teardown. (4) `R29PC` + CP15 `ADFSR`/`AIFSR` in `n910u-r21-alive.c` (v6, `prev_long` v4, strictly within 8 KiB / 2048 words, `BUILD_BUG_ON` verified): snapshots per-CPU interrupted `pc`/`lr`/`cpsr`/`pid`/`comm4` on every 50 ms hrtimer tick (archived in `prev_long`) and captures ARMv7 CP15 `ADFSR`/`AIFSR` on every external abort in `R28ABT`/`R27ABT`. | r28 logs proved disabling big-core C2, CPD, and idle-clock-down did NOT stop `FSR=0x1406` (now 8/8 exclusively on Cortex-A57 big cores 4-7, 0 on little cores 0-3) or the `phase 550` 8-CPU lockup (`KFC_WDTRESET`). Keeping big cores completely offline tests whether the big cluster is the source of `FSR=0x1406` and/or the lockup; all-CPU WFI + keeping runtime power domains on removes the two remaining hardware/bus power-gating mechanisms that can silently wedge the Exynos 5433 AXI interconnect at `phase 550`; if a freeze still occurs, `R29PC` pinpoints the exact PC/LR/task on every CPU 50 ms before lockup. | Low/medium: 4 little cores only reduces peak throughput slightly (fine to boot desktop); WFI-only and PD always-on increase idle power slightly; TEST ONLY diagnostic/breakthrough build. |

## test-only-r28 (2026-12-23, r2-permissive build): disable big-core C2/CPD/idle-clock-down + live R28ABT log - TEST ONLY

On top of the r27 tree (eeb9af1dc86). Keeps R27SEL (kernel-forced SELinux permissive), BPF_JIT disabled, R24RST, R21ALIVE + prev_long, R23CPU, R26FAULT, R27ABT, and PID 1 early-init stage markers 8..13. Remove before release.

| Patch | Commit | What it does | Why | Risk |
|---|---|---|---|---|
| kernel/samsung/universal5433/test-only-r28/0001-exynos5433-r28-TEST-ONLY-disable-big-core-C2-CPD-idl.patch | kernel 214546620b9 | (1) Disables `CONFIG_EXYNOS_IDLE_CLOCK_DOWN` in `lineage_trhpltexx_defconfig` (aligns with confirmed-booting `meronmert1` LOS20 kernel; stops writing `EXYNOS5430_USE_L2QACTIVE` to `EGL_PWR_CTRL`/`KFC_PWR_CTRL`, which r10's userspace `enable_mask=0` did not disable). (2) Disables `CONFIG_EXYNOS_CLUSTER_POWER_DOWN` (stops big-cluster L2/CCI-400 `L2_CCI_OFF` power-down via `SMC_CMD_SHUTDOWN`, moving `L2_OFF`/`L2_CCI_OFF`/`CMU_OFF`/`MIF_LIMIT` defines outside `#ifdef CONFIG_EXYNOS_CLUSTER_POWER_DOWN` so `cpuidle-exynos5433.c` compiles cleanly). (3) In `cpuidle-exynos5433.c` `exynos_enter_c2()`, forces Cortex-A57 big cores (`cpuid & 0x4`, CPUs 4-7) to fall back to WFI (`C1`) instead of entering C2 core power-down / `SMC_CMD_SHUTDOWN`; logs `R28IDLE: big-core C2 power-down disabled, CPD=0, idle_clock_down=0` at `exynos_init_cpuidle()`. (4) Adds live `KERN_ALERT "R28ABT: live ..."` logging in `n910u_r27_record_abort()` (first 8 external aborts) so surviving external aborts identify pid/comm/pc/lr/cpu/mode directly in kmsg. | r27 logs proved SELinux enforcing is NOT the cause of the phase 550 freeze (first-boot dexopt shifted phase 500/520/550 by ~14 s and the freeze moved with phase 550 to 35.777 s), and showed 5 of 5 captured `FSR=0x1406` imprecise external aborts across r25/r26/r27 occurred exclusively on Cortex-A57 big cores (CPUs 4-7), 0 on little cores (CPUs 0-3), starting ~0.6-1.2 s after `exynos_init_cpuidle()` arms big-core C2/CPD/idle-clock-down (`dm_cpu_hotplug` is already disabled in `init.universal5433.rc`). | Low: big cores remain in safe WFI (C1) instead of SMC power-gating (slightly higher idle power, zero functional loss); little cores still use C2/C3; live `R28ABT` is capped at 8 lines. |

## test-only-r27 (2026-12-23, permissive build): kernel-forced SELinux permissive + R27ABT external-abort recorder - TEST ONLY

On top of the r26 tree (88d83e90368). Keeps R24RST, R21ALIVE + prev_long, R23CPU, R26FAULT, BPF_JIT disabled, and PID 1 early-init stage markers 8..13. Remove before release.

| Patch | Commit | What it does | Why | Risk |
|---|---|---|---|---|
| kernel/samsung/universal5433/test-only-r27/0001-exynos5433-r27-TEST-ONLY-kernel-forced-SELinux-permi.patch | kernel eeb9af1dc86 | (1) `CONFIG_SECURITY_SELINUX_PERMISSIVE=y`: `enforcing_setup()` keeps `selinux_enforcing = 0` and `sel_write_enforce()` forces `new_value = 0`, so init writing 1 to `/sys/fs/selinux/enforce` cannot enable enforcing; the write still returns `count`. Adds `R27SEL: kernel-forced SELinux permissive active (enforcing=0)` at `selinux_init` and `R27SEL: blocked enforce=1, keeping permissive (pid .. ..)` when a non-zero value is written. (2) R27ABT: `do_DataAbort()` calls `n910u_r27_record_abort()` (lockless) for external aborts only (FS 0x16 imprecise external abort; 0x08/0x0a/0x0c/0x0e precise external aborts), for any task and kernel mode. Records count, pid, first 4 chars of comm, fsr, fs, far, pc, lr, cpsr, cpu, user/kernel mode, imprecise flag, ms in a 12-word block at word 1812 of the same 8 KiB R21ALIVE area (version 5, ring 452 -> 449 records, BUILD_BUG_ON checked) and archives it in prev_long (v3, 28 -> 25 tail records). A stored imprecise external abort is kept over later non-imprecise external aborts. Printed as `R27ABT: prev ...` / `R27ABT: prev_long ...` (or `none`). (3) Power/clock: no change. | r26 logs: the running kernel used `androidboot.selinux=enforcing` (enforcing=1 at 3.438 s) although the r26 boot.img was built with permissive; kernel-forced permissive removes any dependence on bootloader cmdline or init. R26FAULT showed PID 1 died with SIGBUS from an imprecise external abort (FSR 0x1406) on big CPU 4 at 3.499 s, 1 ms after the 3rd PID 1 exec. Power/clock: `CONFIG_EXYNOS5433_ASV_NEON_WORKAROUND` adds +25 mV to the big-core voltage at 700-900 MHz, so disabling it to match the reference would lower stability; `CONFIG_EXYNOS_IDLE_CLOCK_DOWN` only acts around cpuidle/suspend and has no evidenced link to the abort; the unused-power-domain poweroff previously linked to FSR 0x1406 is already skipped (4264329b50d), and r26 still printed `PM DOMAIN: Keeping unused power domains on (n910u).` at 2.802 s yet aborted at 3.499 s, so the abort cause is still unknown and R27ABT is added to capture it for any task/kernel mode. | Low: SELinux permissive is TEST ONLY (no enforcement); recorder is read/write only inside the bounded 8 KiB RAM area, filters out normal page faults. |

## test-only-r26 (2026-12-22, r6-permissive build): SELinux permissive + PID 1 fault/panic recorder (R26FAULT) + disable BPF_JIT - TEST ONLY

Reverts R25DISP (r25 logs proved skipping brightness/fb_blank hardware writes in 15..90 s did not prevent the ~21 s freeze). Keeps R24RST, R21ALIVE + prev_long, R23CPU, and PID 1 early-init stage markers 8..13. Built with `N910U_SELINUX_PERMISSIVE=true` (`androidboot.selinux=permissive` in `boot.img` cmdline). Remove before release.

| Patch | Commit | What it does | Why | Risk |
|---|---|---|---|---|
| kernel/samsung/universal5433/test-only-r26/0001-exynos5433-r26-TEST-ONLY-PID-1-fault-panic-recorder-.patch | kernel 88d83e90368 | (1) Reverts R25DISP display skip hooks. (2) Adds R26FAULT (16 words inside the exact 8 KiB R21ALIVE RAM region, version 4, BUILD_BUG_ON verified, also archived in prev_long v2 [28 tail recs]): hooks `force_sig_info()` (PID 1 SIGBUS/SIGSEGV/SIGILL/SIGABRT), `do_exit()` (PID 1), and lockless `panic()` marker; records sig, exit_code, si_code, thread.address, thread.error_code (FSR), ARM_pc/lr/sp/cpsr, fault_ms, panic_ms, panic_cpu, and prints `R26FAULT:` in prev and prev_long on next boot. (3) Disables `CONFIG_BPF_JIT` in `lineage_trhpltexx_defconfig` so ARM32 eBPF JIT (`bpf_jit_32.c`) is bypassed in favor of the pure C interpreter while keeping `CONFIG_BPF_SYSCALL`/`CONFIG_CGROUP_BPF` enabled (official LOS20 `bpfloader.rc` has `reboot_on_failure` and `netd` exits on BPF init failure). | r25 logs showed: (a) skipping brightness=186 did not stop the ~21 s freeze; (b) prev_long captured all 8 CPUs stalling together within 40 ms after logd stopped; (c) early ~2.9-3.5 s reboots are PID 1 exiting with signal 7 (SIGBUS) 1 ms after re-exec; (d) reference LOS20 kernel boots N910C in forced SELinux permissive mode without ARM32 eBPF JIT. | Low: strictly bounded 8 KiB RAM layout (BUILD_BUG_ON), lockless panic hook, interpreter-only eBPF (slightly slower packet filtering, zero userspace breakage), TEST ONLY permissive SELinux mode. |

## test-only-r25 (2026-12-22, r5 build): multi-boot archive + PID 1 checkpoints + display boot-window skip - TEST ONLY

Reverts R24GPU (r24 logs proved holding 14ac0000.mali awake did not fix either the ~2.72 s early stop or the ~21 s freeze). Keeps R24RST, R21ALIVE, and R23CPU. Remove before release.

| Patch | Commit | What it does | Why | Risk |
|---|---|---|---|---|
| kernel/samsung/universal5433/test-only-r25/0001-exynos5433-r25-TEST-ONLY-prev_long-archive-PID-1-ear.patch | kernel ef872c48bec | (1) Multi-boot prev_long archive inside the existing 8 KiB R21ALIVE RAM region (version 3, exact 2048 words: active header 0..15, active ring 16..1839 [456 recs], active per-CPU table 1840..1871, prev_long 1872..2047 [176 words: 16 hdr + 32 cpu + 32 tail recs]). Any previous boot >= 5000 ms is archived; short boots (< 5000 ms) leave prev_long untouched. Dumps both R21ALIVE prev: and R21ALIVE prev_long:. (2) Kernel-side PID 1 early-init checkpoints (< 15 s): do_execve_common entry/ok/err (stages 8/9/16), first 8 sys_mount calls (stage 10), security_load_policy start/end (stages 11/12), and do_exit of PID 1 (stage 13, always active). (3) R25DISP: during uptime 15000..90000 ms, s6e3ha2_set_brightness() and s3c_fb_blank() return 0 without touching display hardware, logging R25DISP: and recording stage 14/15. n910u_r25.disp_skip=0 disables it. | r24 logs showed two failures: an early ~2.72 s stop right after exec /init (all 8 CPUs stopping within 40 ms), which overwrote the previous 21 s boot's RAM record before it could be dumped, and the recurring ~21 s freeze 0.16-0.87 s after phase-500 screen-on / brightness=186. | Low: strictly bounded 8 KiB RAM layout (compile-time checked with BUILD_BUG_ON), lightweight PID 1 markers, and reversible boot-window display no-op returning 0 (panel stays at working 2.6 s probe brightness=134 during 15-90 s). |

## test-only-r24 (2026-12-22, r4 build): diagnostic + boot workaround test build - TEST ONLY

One kernel commit on top of the r23 tree (1e01851159e), containing the three items the user asked for.

| Patch | Tree / local commit | What | Why (log evidence) | Risk |
|---|---|---|---|---|
| kernel/samsung/universal5433/test-only-r24/0001-exynos5433-r24-TEST-ONLY-log-reset-reason-add-boot-s.patch | kernel 422335b3a17 | (1) R24RST: at early_initcall read PMU RST_STAT (S5P_VA_PMU + 0x0404, static map_io mapping, physical 0x105C0000 on Exynos 5433) and INFORM2/INFORM3 (sec_reboot writes the reboot mode to INFORM3). Read only. Saved in unused R21ALIVE header words 8..11 and printed this boot and, for the previous boot, next boot. (2) Boot-stage markers, new ring record type 4: 1 late_initcall, 2 kernel_init, 3 before exec of /init, 4 software restart (sec_reboot), 5/6 GPU hold taken/released, 7 GPU device not found. (3) R24GPU: late_initcall takes one runtime PM reference on the Mali device 14ac0000.mali (pd-g3d) until 120 s after kernel start. n910u_r24.gpu_hold=0 disables it. | The r23 logs show the previous r23 boot stopped at about 2.72 s with all 8 CPUs within 50 ms, before logd starts, and boot counter 6 while only one r23 boot is persisted. The ~21 s freeze follows screen-on (brightness 186) by 0.16-0.87 s in r19-r23. The GPU power domain cycles at runtime (pd-g3d power on/off latency warnings at 6-11 s); GPU power was never held in r14-r23. No LPD feature exists in this DECON driver (PSR mode 2 = MIPI command mode). | Low: read-only register reads, a few marker writes, one extra runtime PM usage count for 120 s (more GPU power use during boot only). |

Kept from r23/r22/r21/r20/r19/r18: per-CPU liveness table (R23CPU), r22 static uncached mapping, R21ALIVE ring and markers, r20 CPU pin, r19 INT/MIF pin, touchkeys and LED on, GPS fixes, R17KD, heartbeat R12HB/R12HBT, boot animation on.

## test-only-r23 (2026-12-22): diagnostic test build - TEST ONLY (prepared)

One kernel change on top of the r22 tree: per-CPU liveness progress in the R21ALIVE RAM area.

| Patch | Tree / local commit | What | Why (log evidence) | Risk |
|---|---|---|---|---|
| `kernel/samsung/universal5433/test-only-r23/0001-exynos5433-r23-TEST-ONLY-add-per-CPU-liveness-progress-to-R21ALIVE.patch` | kernel `1e01851159e` | Adds a per-CPU table at the end of the same 8 KiB static uncached area (0x26200000 -> 0xfd800000): 8 CPUs x 4 words (tick count, last boottime ms, jiffies + online CPUs, checksum). Each online CPU updates only its own slot every 50 ms from its own pinned hrtimer in hard-IRQ context. Timers start on CPUs already online at early_initcall and on later CPUs from CPU_STARTING; cancelled on CPU_DYING. Header version 2; ring 508 -> 500 records. Boot prints `R23CPU: per-CPU timers started ...`; next boot prints `R21ALIVE prev cpuN: ticks=... last_ms=... last=s.ms jiffies=... online=... checksum ok` (or `never ran`) for cpu0..cpu7 after `last valid tick` | r22: recorder worked; boot 17 log stopped at 21.397 s, last ring tick at 21.670 s (+0.273 s), all ticks on cpu0. Cannot tell whether all CPUs stopped, only CPU 0 stopped taking interrupts, or the SoC reset | Low: same reserved RAM and mapping; per-CPU slots written without locks; extra 8 hrtimers at 50 ms |

Kept from r22/r21/r20/r19/r18: r22 static uncached mapping (`594d21004b3`), R21ALIVE ring and markers, r20 CPU pin, r19 INT/MIF pin, touchkeys and LED on, GPS fixes, R17KD, heartbeat R12HB/R12HBT, boot animation on.

## test-only-r22 (2026-12-22): diagnostic test build - TEST ONLY (prepared, not built yet)

One kernel change on top of the r21 tree: fix how the R21ALIVE recorder maps its RAM.

| Patch | Tree / local commit | What | Why (log evidence) | Risk |
|---|---|---|---|---|
| `kernel/samsung/universal5433/test-only-r22/0001-exynos5433-r22-TEST-ONLY-fix-R21ALIVE-memory-mapping.patch` | kernel `594d21004b3` | Replaces `ioremap(0x26200000, 0x2000)` with a static MT_DEVICE (uncached) mapping made by `iotable_init()` in new `n910u_r22_map_io()`, called from `universal5433_dt_map_io()` (map_io, before mem_init, while memblock can still allocate page tables). Virtual address `S3C_ADDR(0x01800000)` = 0xfd800000, in the gap between the sec_debug aux log mapping (ends at offset 0x01800000) and `S5P_VA_CHIPID` (0x02000000). Same method Samsung sec_log uses for its RAM log buffer. `early_initcall` prints `R21ALIVE: mapped 0x26200000 -> 0xfd800000 (static uncached, size 0x2000)` before the existing `R21ALIVE: recorder started ...` line. Recorder logic, ring, markers, header and `R21ALIVE prev:` printing unchanged | r21 logs: all 11 r21 boots (#40) printed `R21ALIVE: ioremap of 0x26200000 failed`, with `WARNING: at arch/arm/mm/ioremap.c:301` (ARM ioremap refuses System RAM, `pfn_valid`). No record was ever written and no `R21ALIVE prev:` line appeared. sec_log kept its magic (`4d474f4c`) across boots, so DRAM survives the warm reset | Low: only changes how the reserved 8 KiB gap is addressed; uncached like sec_log |

Kept from r21/r20/r19/r18: R21ALIVE recorder (`4fa117f44da`), r20 CPU pin (`d3abe6eb096`), r19 INT/MIF pin (`081eb3eabf1`), touchkeys and LED on, GPS fixes, R17KD, heartbeat R12HB/R12HBT, boot animation on.

Both changed files compiled cleanly as single objects with the r21 kernel build flags (output in /tmp, KERNEL_OBJ untouched). Not built yet: / is below 10 GB free.

## test-only-r21 (2026-12-21): diagnostic test build - TEST ONLY

One kernel change on top of the r20 tree: a kernel liveness recorder that does not go through logd.

| Patch | Tree / local commit | What | Why (log evidence) | Risk |
|---|---|---|---|---|
| `kernel/samsung/universal5433/test-only-r21/0001-exynos5433-r21-TEST-ONLY-kernel-liveness-recorder-R21ALIVE.patch` | kernel `4fa117f44da` | New `arch/arm/mach-exynos/n910u-r21-alive.c`: an hrtimer (hard-IRQ context, no workqueue, no logd) writes a record every 50 ms (tick counter, boottime ms, CPU, online CPUs) into a ring of 508 records in RAM at physical 0x26200000..0x26202000, the unused 8 KiB gap between the Samsung sec_log buffer (ends 0x26200000) and sec_tima_log (starts 0x26202000). The gap is reserved with memblock in `universal5433_reserve()` and mapped uncached. Panel brightness changes (`update_brightness()` in s6e3ha2) and framebuffer blank/unblank calls (`s3c_fb_blank()`) add marker records. Header with magic `R21A`, version and checksum; each record has a checksum. At `early_initcall` the previous boot's records are copied, then a new header is written; at `late_initcall` they are printed as `R21ALIVE prev: ...` lines | r20: CPU pin really applied (big 1200 / little 800 MHz), yet the boot froze the old way at 21.320 s, 0.679 s after screen-on. CPU frequency ruled out. All saved logs go through logd, so it is unknown whether the kernel kept running after the log stopped | Low: only writes 8 KiB of otherwise unused reserved RAM and adds a 50 ms hrtimer |

Kept from r20/r19/r18: r20 CPU pin (`d3abe6eb096`), r19 INT/MIF pin (`081eb3eabf1`), touchkeys and LED on (R16TK reverted), GPS fixes, R17KD, heartbeat R12HB/R12HBT, boot animation on. The screen is not kept off.

## test-only-r20 (2026-12-21): diagnostic test build - TEST ONLY (prepared, not built yet)

One kernel change on top of the r19 tree: pin the CPU cluster frequencies during boot.

| Patch | Tree / local commit | What | Why (log evidence) | Risk |
|---|---|---|---|---|
| `kernel/samsung/universal5433/test-only-r20/0001-exynos5433-r20-TEST-ONLY-pin-big-CPU-1200-MHz-little.patch` | kernel `d3abe6eb096` | Holds the big cluster (A57) at 1200 MHz and the little cluster (A53) at 800 MHz from cpufreq init (about 1.5 s) until 120 s after kernel start. In `exynos_target()` the pin replaces the request after PM QoS min/max and the IPA clamp, before the table lookup and scaling, so nothing overwrites it. A check every 250 ms reads the real PLL rate and re-applies the pin if a running cluster is not at its pin. While cpufreq is blocked (hotplug transition, suspend, reboot) nothing is changed. New log marker `R20CPU` | r19: INT really pinned at 267 MHz and MIF at 543 MHz, yet 6 of 6 boots froze the old way (19.1-19.6 s, 0.24-0.67 s after screen-on). INT/MIF frequency ruled out; CPU DVFS is the last untested candidate | Medium: boot runs at fixed middle frequencies; big cluster loses its 1500 MHz boot floor |

Kept from r19/r18: r19 INT/MIF pin (`081eb3eabf1`), touchkeys and LED on (R16TK reverted), GPS fixes (trelte-common `9de0939`, `c02686f`, `631a179`), R17KD, heartbeat R11HB/R12HB/R12HBT, boot animation on.

Not built yet: / is below 10 GB free.

## test-only-r19 (2026-12-21): diagnostic test build - TEST ONLY

One change on top of the r18 trees: the r14 bus pin re-applied, with the r14 INT placement bug fixed.

| Patch | Tree / local commit | What | Why (log evidence) | Risk |
|---|---|---|---|---|
| `kernel/samsung/universal5433/test-only-r19/0001-exynos5433-r19-TEST-ONLY-r14-pin-MIF-543-INT-267-MHz.patch` | kernel `081eb3eabf1` | Re-applies the reverted r14 pin (`432cb43e71b`): MIF held at 543 MHz and INT held at 267 MHz from driver probe until 120 s. In `exynos5_devfreq_int_target()` the INT override now runs BEFORE `devfreq_recommended_opp()`, as in the MIF driver. New log marker `R19INT`: the probe line prints the INT frequency after the pin, and every INT frequency change while the pin is held is logged as `R19INT int set <old> -> <new>` | r14 log: `R14PIN mif=543000 int=267000 applied (int now 400000 ...)`, because r14 set the INT pin after the OPP lookup and `*target_freq = opp_get_freq(target_opp)` overwrote it. So r14 pinned MIF only, and INT was never tested. r18 froze 3 of 3 times in the old way | Low/medium: same as the r14 MIF pin, which ran fine; INT at 267 MHz is a middle OPP with its normal ASV voltage |

Kept from r18: touchkeys and LED on (R16TK reverted, `d75df6c202d`), GPS fixes (trelte-common `9de0939`, `c02686f`, `631a179`), R17KD (hardware/samsung `f48e814`), heartbeat R11HB/R12HB/R12HBT, boot animation on.

Built as `lineage-20.0-20261221-UNOFFICIAL-trhpltexx-enforcing.zip` (kernel #38). Not uploaded.

## r17 (2026-12-17): diagnostic test build - TEST ONLY

r17 = r16 state + boot animation turned back on (user request) + IKeyDisabler stub fix (user request, after the r16 logs).

- `device/samsung/trelte-common/test-only-r17/0001`: `git revert` of the r13 commit `b3ef0d2`, commit `5455e81`.
  It removes `debug.sf.nobootanimation=1` (and its comment) from `system.prop`, so bootanimation plays again.
- `hardware/samsung/hidl/test-only-r17/0001` (**must be removed before any final release**, together with the other
  TEST ONLY commits), commit `f48e814`: `hidl/touch/service.cpp`, `KeyDisabler.cpp`, `KeyDisabler.h`.
  In r16 the touchkey driver is not loaded, so `/sys/class/sec/sec_touchkey/input/enabled` does not exist and the
  touch HAL (`vendor.lineage.touch@1.0-service.samsung`) did not register `IKeyDisabler`. system_server's main thread
  then blocked in `IKeyDisabler.getService()` (called from `PhoneWindowManager.systemReady`), the lock screen was never
  drawn, and the framework watchdog killed system_server about every 100 s. Now:
  - `service.cpp` registers `IKeyDisabler` unconditionally.
  - At start the HAL checks the node. If it is missing, the service is a stub and logs
    `R17KD stub IKeyDisabler (no touchkey node)`; `isEnabled()` returns false and `setEnabled()` does nothing and
    returns true.
  - If the node exists (touchkey driver loaded), behaviour is unchanged.
  - The device VINTF manifest (`device/samsung/trelte-common/manifest.xml`) already declares
    `vendor.lineage.touch@1.0::IKeyDisabler/default`; unchanged.

Kernel unchanged from r16 (`405f2899333`): the r12 50 ms heartbeat (`R12HB`/`R12HBT`) and the r16 touchkey disable
(`R16TK`) stay. The r14 bus pin and the r15 EHCI hold stay reverted.

Build history: the first r17 build (`lineage-20.0-20261217-UNOFFICIAL-r4-trhpltexx-enforcing.zip`, kernel `#34`,
sha256 `ca076b6dd33267efddb75e9b07fc227682ba7962dcdf93b1557e5c28e6aa5240`) had only the animation revert, not the
IKeyDisabler fix, and was never uploaded. After the user approved deleting the 1.9 GB verify folder, r17 was rebuilt with the fix as
`lineage-20.0-20261217-UNOFFICIAL-r5-trhpltexx-enforcing.zip` (kernel `#35`,
sha256 `7e5bd53c2f34b58e60eb3f8d067a1cd110f2bd463c6c1dd0913f7e5ec8ad32c2`, boot.img sha256
`58b7167a727f3f998b91d682b6574d14b612f080609ae3a0278686049e755c47`). Not uploaded.
## r16 (2026-12-17, `-r3` build): diagnostic test build - TEST ONLY

`lineage-20.0-20261217-UNOFFICIAL-r3-trhpltexx-enforcing.zip` (kernel `#33`). r15 held the EHCI USB host off until
120 s, and the logs showed the hold working: boots A and B froze in phase 500 before any EHCI resume was tried, and in
boot C the one resume attempt (`UsbService host`, 17.449 s) was blocked, yet it still froze at 17.460 s. All three r15
boots froze at 16.800 / 17.057 / 17.460 s, so the EHCI host is ruled out. r16 puts the USB host back to stock and
switches off the capacitive touchkeys (back/recent) and their backlight LED instead:

- `kernel/samsung/universal5433/test-only-r16/0001`: `git revert` of the r15 commit `ce23949bac6` (EHCI hold
  removed, `drivers/usb/host/ehci-s5p.c` back to the r13/r14 state), commit `6a5169708f7`.
- `kernel/samsung/universal5433/test-only-r16/0002` (**must be removed before any final release**, together with the
  other TEST ONLY commits and logpersist), commit `405f2899333`:
  `drivers/input/keyboard/cypress_20075/cypress-touchkey.c` (the driver built for trhpltexx:
  `CONFIG_KEYBOARD_CYPRESS_TOUCH_MBR31X5=y`, DT node `cypress,cypress_touchkey` at 7-0020, `sec_touchkey_driver`).
  `i2c_touchkey_probe()` logs and returns `-ENODEV` as its first statement, before it allocates anything, powers
  anything, requests the IRQ, or registers the input device or the `/sys/class/sec/sec_touchkey` nodes:
  `R16TK touchkey+LED disabled (test only): 7-0020 probe skipped, driver not loaded`.
  - Touchkey IC power is `vtouch_1.8v` (PMIC LDO32); touchkey LED power is `vtouch_3.3v` (LDO33). Both are
    `regulator-boot-on` in the trlte DTS and have no other consumer in this kernel. In stock boots the driver turns
    both on at ~1.3 s, off at ~4 s, and on again at ~15.6 s when the screen comes on.
  - With no driver holding them, the regulator core's `regulator_init_complete()` (late_initcall, ~2.4 s) disables
    unused regulators. The log should then show `vtouch_1.8v: disabling` and `vtouch_3.3v: disabling`. Between
    regulator registration (~0.2 s) and that point, the boot-on LDOs are on, as in stock.
  - Userspace is unchanged. The power HAL (`/sys/class/input/inputN/enabled`) and LineageOS KeyDisabler
    (`/sys/class/sec/sec_touchkey/input/enabled`) only write nodes that the driver creates, so they find nothing.
    The init.rc chown lines on missing nodes are harmless.
  If the boot now gets past ~18-22 s, the touchkeys or their LED power are involved; if it still freezes at the same
  point, they are not the cause. Side effect for this test: the back/recent keys and their backlight do not work.

No trelte-common change in r16. Kept: the r12 50 ms heartbeat (`R12HB`/`R12HBT`) and r13
`debug.sf.nobootanimation=1`. The r14 bus pin stays reverted. Everything else is as in r13.

## r15 (2026-12-17, `-r2` build): diagnostic test build - TEST ONLY

`lineage-20.0-20261217-UNOFFICIAL-r2-trhpltexx-enforcing.zip` (kernel `#32`). r14 froze twice (17.579 s in
phase 500, 18.014 s in phase 550). MIF really ran at 543 MHz and the freeze did not move (the r14 INT pin did not take
effect). The 50 ms heartbeat again ran up to 0.009-0.026 s before the log ended. The second r14 boot ended right
after UsbPortManager `ClientCallback V1_0: otg_default`: kernel `s5p_ehci_runtime_resume`, usb2phy init after LPA,
`usb usb1: root hub lost power or was reset`, `reset command ... Reset HALT`, then an empty line. r15 drops the bus
pin and keeps the EHCI USB host from waking up during boot instead:

- `kernel/samsung/universal5433/test-only-r15/0001`: `git revert` of the r14 commit `432cb43e71b` (MIF/INT pin
  removed, devfreq back to the r13 state), commit `7e96cb836b7`.
- `kernel/samsung/universal5433/test-only-r15/0002` (**must be removed before any final release**, together with the
  other TEST ONLY commits and logpersist), commit `ce23949bac6`: `drivers/usb/host/ehci-s5p.c` (EHCI host
  `15510000.usb`, HSIC/USB2 host). EHCI probe at ~1.3 s and its first runtime suspend stay stock. From probe until
  120 s uptime:
  - `s5p_ehci_runtime_resume()` returns `-EBUSY` before touching the PHY or EHCI registers, so the host stays
    runtime-suspended with its PHY off. Logged as `R15USB blocked EHCI runtime resume #N at ... ms (comm=... pid=...
    post_lpa=...)`; the first block also dumps the kernel stack, so the log shows who asked for the resume.
  - Writes of `ehci_power=1` and `port_power` on are logged (`R15USB deferred ...`) and not applied.
  - `R15USB hold armed at ... ms` at probe; at 120 s `R15USB hold ended at ... ms uptime: blocked N EHCI runtime
    resume(s), M power-on request(s)`. Then the runtime PM error state is cleared and EHCI works as stock again.
  - Not touched: the dwc3 OTG/gadget path (adb/MTP), the USB HAL and UsbPortManager. There is no OHCI in this config
    (`CONFIG_USB_OHCI_EXYNOS` not set).
  If the boot now gets past ~18-22 s, the EHCI resume is involved; if it freezes at the same point (and the log shows
  no or only blocked EHCI resumes), the USB host is not the cause.

No trelte-common change in r15. Kept: the r12 50 ms heartbeat (`R12HB`/`R12HBT`) and r13
`debug.sf.nobootanimation=1`. Everything else is as in r13.

## r14 (2026-12-17, first build of the day): diagnostic test build - TEST ONLY

`lineage-20.0-20261217-UNOFFICIAL-trhpltexx-enforcing.zip` (kernel `#31`, kernel source `432cb43e71b`, on top of r13:
kernel `746ccd45bc9`, trelte-common `b3ef0d2852f`). r13 (no boot animation) still froze, at 16.856 s (phase 520),
with the 50 ms heartbeat regular up to 16.850 s. In r10-r13 the freeze always came 17-22 s into boot, inside the
stock 40 s window in which the kernel holds MIF (memory bus) at 825 MHz and INT (internal bus) at 400 MHz, their
top levels and top voltages. r14 holds both buses at a middle level instead:

- `kernel/samsung/universal5433/test-only-r14/0001` (**must be removed before any final release**, together with the
  other TEST ONLY commits and logpersist): `drivers/devfreq/exynos5_bus_mif.c` and `exynos5_bus_int.c`.
  From driver probe until 120 s later, every devfreq target request is forced to MIF 543000 kHz (MIF_LV2) and
  INT 267000 kHz (INT_LV2), after the thermal ceiling is applied, so the governor, PM QoS floors (boot floor,
  BTS/display, GPU, thermal cold floors), thermal ceilings and sysfs min/max cannot move them. Voltages come from
  the normal ASV table for those levels (plus the usual thermal cold offset). The boot floors are changed to the same
  values for 120 s (stock: 825/400 MHz for 40 s). The pin is dropped early on reboot (so the stock 222/133 MHz reboot
  setting still applies) and on suspend. After 120 s everything is stock again.
  Log lines: `R14PIN mif=543000 int=267000 applied (mif now ..., hold 120000 ms)` and the same for int, then
  `R14PIN released mif/int after 120000 ms`. While pinned, every change of the PM QoS minimum request is logged
  (up to 64 lines per bus) as `R14PIN mif|int qos_min=... req=... held=...`, so the log shows when something
  (for example the display BTS code) asked for more than the pin.
  Note: the WQHD display bandwidth table (`distriction_wqhd` in `exynos5433_bus.c`) asks for INT 400 MHz with 4 or
  more display layers and MIF 825 MHz with 6 layers. While pinned these requests are held back (and logged), so
  display flicker/underrun during the first 120 s is possible and would not by itself be the freeze.
  If the boot gets past ~22 s, top-level MIF/INT frequency/voltage is involved; if it still freezes at the same
  point, bus frequency is unlikely.

No trelte-common change in r14. Kept from r12/r13: the 50 ms heartbeat (`R12HB`/`R12HBT`) and
`debug.sf.nobootanimation=1`. Everything else is as in r13.

## r13 (2026-12-16, `-r4` build): diagnostic test build - TEST ONLY

`lineage-20.0-20261216-UNOFFICIAL-r4-trhpltexx-enforcing.zip` (kernel `#30`; same kernel source as r12, `746ccd45bc9`,
only the build counter went up). The r12 boot froze at 18.103 s (phase 550). The r12 heartbeats kept their 50 ms
rhythm up to 18.050/18.055 s, 0.049 s before the persisted log ended, so the kernel timers/workqueues were still

- `kernel/samsung/universal5433/test-only-r32/` — r32 TEST ONLY (`#51`): disable `CONFIG_RT_GROUP_SCHED` (fixes Bluetooth 6x SIGABRT + SurfaceFlinger/SensorService `SCHED_FIFO`, with `rq_of_rt_rq` fix in `kernel/sched/rt.c`), disable `CONFIG_DEFERRED_INITCALLS` (fixes Wi-Fi `bcmdhd4358` `dhd_module_init` creating `wlan0`), fix MFC non-DRM HW decode path (skip `SMC_DRM_*` & guard `MFCBUF_DRM`, reject DRM nodes with `-ENODEV`), and remove obsolete `R19INT`/`R20CPU` frequency pins (keeps `R30CPU` 4 little cores).

- `kernel/samsung/universal5433/test-only-r33/` — r33 TEST ONLY (`#52`): restore proven `s5p_mfc_open()` `-ENODEV` bypass (`R33MFC:`, using `mediaswcodec`) so the device boots cleanly to LineageOS 20 UI while keeping all 3 verified r32 fixes: Wi-Fi `wlan0` (`CONFIG_DEFERRED_INITCALLS` off), Bluetooth/`SCHED_FIFO` (`CONFIG_RT_GROUP_SCHED` off + `kernel/sched/rt.c` fix), and removal of `R19INT`/`R20CPU` frequency pins.

- `kernel/samsung/universal5433/test-only-r34/` — r34 TEST ONLY (`#53`, kernel commit `6202ddf5e`): backport the `IFA_FLAGS` (attribute 8) netlink attribute for IPv4 and IPv6, required by Android 13 to recognize IP addresses; also account for `IFA_CACHEINFO` in IPv4 notification allocation. Keeps all r33 settings (MFC `-ENODEV` bypass, `R30CPU` 4 little cores, `CONFIG_RT_GROUP_SCHED` off, `CONFIG_DEFERRED_INITCALLS` off). `ramdisk-bluetooth-profiles.prop` lists the 13 Bluetooth profile properties appended to the boot ramdisk's `/system/etc/ramdisk/build.prop`, so flashing only `boot-r34-permissive.img` applies both fixes.

## r35 TEST ONLY

- hardware/interfaces/test-only-r35/ — r35 TEST ONLY: switch the audio HAL service from /dev/vndbinder to /dev/binder so the Bluetooth audio AIDL provider is visible to the system Bluetooth stack.
- device/samsung/trhpltexx/test-only-r35/ — r35 TEST ONLY: restore the modem boot daemon (cpboot-daemon), starting it after sys.boot_completed=1 to avoid the early-boot modem freeze risk seen in r2–r4. SIM has not been tested yet. Requires flashing the full r35 ZIP; boot is identical to r34.

## r36 TEST ONLY

- `frameworks/av/test-only-r36/0001-libcameraservice-restore-Camera-HAL1-device-1.0-supp.patch` — r36 TEST ONLY: restore Camera HAL1 (HIDL `android.hardware.camera.device@1.0`) support in `libcameraservice.so` (`HidlDeviceInfo1`, `api1/CameraClient`, `device1/CameraHardwareInterface`, `CameraHardwareInterfaceFlashControl`, and `CameraService::makeClient` routing for `CAMERA_DEVICE_API_VERSION_1_0`), without altering `ICameraService.aidl`. Rebuilt only `libcameraservice.so` and swapped it into the r35 system image (full ZIP required; `boot.img` is identical to r34/r35).

## 舊 r37（已刪除）TEST ONLY — archived camera provider permission patch (retained in the new r37 system image)

- `hardware/interfaces/test-only-r37-old/0001-camera.provider-2.4-service-add-media-and-graphics-g.patch` — 舊 r37（已刪除）TEST ONLY: add `media` and `graphics` supplementary groups to `/system/vendor/etc/init/android.hardware.camera.provider@2.4-service.rc` so `vendor.camera-provider-2-4` (running as `cameraserver`) can open `/dev/video109` (companion), `/dev/video100`–`149`, `/dev/media2`, `/dev/m2m1shot_jpeg`, `/dev/video12`, `/dev/video50`–`51` (`0660 media:media`), and `/dev/video23`–`31` (`0660 media:graphics`). Patched in-place on top of r36 (full ZIP required; `boot.img` is identical to r34/r35/r36).

## 舊 r38（已刪除）TEST ONLY — archived; do not apply to the new r37

- `kernel/samsung/universal5433/test-only-r38-old/0001-exynos5433-r38-TEST-ONLY-mark-gate_top_cam1-CLK_IGNO.patch` — 舊 r38（已刪除）TEST ONLY (`#54`, kernel commit `36fed0ead`, tagged `R38CAM1`): mark `gate_top_cam1` (`EXYNOS5430_ENABLE_IP_TOP` bit 6) with `CLK_IGNORE_UNUSED` in `drivers/clk/samsung/clk-exynos5433.c` (matching sibling `gate_top_cam0` and `gate_top_isp`). In 舊 r37, keeping `pd-cam1` permanently on under `DIAG-F` + `R29PD` meant `exynos_pd_cam1_power_on_pre()` never ran to re-enable `gateclks_cam1` after `clk_disable_unused()` cleared `gate_top_cam1` at `late_initcall_sync`; when `vendor.camera-provider-2-4` opened `/dev/video109` at ~18 s, `mout_sclk_isp_spi0_user` timed out (`MUX_REG: 00001000, MUX_STAT_REG: 00114111`) and `CMU_CAM1` locked up (`WDTRESET`). Repacked on top of 舊 r37's system image and ramdisk (`boot.img` replaced with kernel `#54`).

## r37 TEST ONLY (new numbering)

Numbering restarts at r37 because the GitHub releases and tags of 舊 r37／舊 r38（已刪除）were deleted. The new r37 consists of the camera provider permission patch above (archived old r37 patch) plus this kernel patch. The next test build will be **r38**.

- `kernel/samsung/universal5433/test-only-r37/0001-exynos5433-r39-TEST-ONLY-restore-stock-runtime-PM-po.patch` — new r37 TEST ONLY (`#55`, kernel commit `ae3f2e05f`, log marker `R39PDCAM` kept unchanged from the original build; no rebuild): **Direction 1**, branched fresh from kernel `#53` (commit `6202ddf5e`, without `R38CAM1`). In `arch/arm/mach-exynos/pm_domains.c`, allow ONLY `pd-cam1`, `pd-cam0`, and `pd-isp` to follow the stock runtime-PM power off/on path (`exynos_genpd_power_off/on` → `exynos_pd_cam*/isp_power_on_pre/on_post` for full gateclks, CMU restore, ISP/INT notify, `SYSREG_CAM1` NoC timeout/dynamic clock gating, and BTS) and queue late-boot power-off ONLY for those three domains in `exynos_pm_domain_idle()`. All other domains remain `R29PD` always-on. System image = r36 + camera provider `media`/`graphics` groups; ramdisk unchanged.
- **舊 r37／舊 r38（已刪除）history & plan:** Their GitHub releases and tags were deleted at user request (local archives kept). Field results: 舊 r37 bootlooped (`WDTRESET`) at `mux_set_parent (mout_sclk_isp_spi0_user) is timeout.`; 舊 r38 (`R38CAM1`) got past the SPI mux, FROM cal read, and firmware load, then hung (`WDTRESET`) at the first companion I2C write (`i2c@14130000` inside `pd-cam1`). If the new r37 (Direction 1) fails, the next test is **r38 — Direction 2** (keep `R29PD` always-on, run one-shot camera PD init at late boot), then **Direction 3** (drop `R29PD`/`DIAG-F` globally).

## r38 TEST ONLY（本機，尚未上傳）

- frameworks/av/test-only-r38/0001-libcameraservice-allow-HIDL-device-1.0-in-findDeviceInfoLocked.patch — r38 TEST ONLY: in CameraProviderManager::findDeviceInfoLocked, lower the HIDL minimum version from {3, 2} to {1, 0} so enumerated HAL1 device@1.0 cameras are found by getCameraCount, collectDeviceIdsLocked, getResourceCost, getSystemCameraKindLocked, getCameraInfo, HAL1 openSession, and the flashlight path. Camera3 HIDL open returns INVALID_OPERATION for HAL major < 3 instead of casting to HidlDeviceInfo3; AIDL open rejects a non-AIDL provider; HAL1 openSession rejects a non-HAL1 device. Built on top of the r36 HAL1 restore. Only /system/lib/libcameraservice.so is replaced in the new r37 system image; boot.img is identical to new r37 (kernel #55, R39PDCAM). New r37 field result: boots, camera power-domain power-off succeeded, camera app showed 「未在設備上找到相機」, and the device count was 0 because of the {3, 2} minimum. pd-cam1 can't add device exynos-fimc-is-companion is a harmless duplicate add after probe deferral.

## r44 TEST ONLY / r44 TEST ONLY

Built on top of r43. The only change is kernel `#57` (commit `2d96f7a07`, marker `R44HALL`), which fixes false flip-cover detection. The system image, ramdisk, DTB, cmdline and recovery are exactly the same as r43.

以 r43 為基礎，唯一的變更是核心 `#57`（commit `2d96f7a07`，標記 `R44HALL`），修正皮套誤判。system 映像檔、ramdisk、DTB、cmdline 與 recovery 均與 r43 完全相同。

- Zip: `lineage-20.0-20261230-UNOFFICIAL-r7-trhpltexx-permissive.zip` (624,276,090 bytes, sha256 `27a2aa4075d22c04e3271f248b3d06a2496b3eecb361c67363251fc4856acf6d`)
- `boot-r44-permissive.img`: 7,223,312 bytes, sha256 `d36e92206842b60f3b96f73672c0791f2aa8b7d3e532967567793efa3e0017fd`
- Installer guard / 安裝程式檢查檔 `install/bin/n910u_blcheck.sh`: sha256 `090fa849646feaa264d728fa34950a72d72af4726ff3197b071edb7918d34143`

### 1. False flip-cover / 誤判皮套

- `kernel/samsung/universal5433/test-only-r44/0001-exynos5433-r44-TEST-ONLY-ignore-false-hall-lid-close.patch`

With no flip cover installed, the hall sensor still reported lid closed. One closed interval lasted about 35 seconds, so a short debounce would not reject it. The kernel still logs the raw GPIO, but always reports `SW_LID` open. FlipFlap therefore does not show the rectangular blue cover clock, and the lid does not request sleep.

沒有安裝皮套時，霍爾感測器仍會回報 lid closed。有一次 closed 狀態維持約 35 秒，短 debounce 擋不住。核心仍記錄原始 GPIO，但一律回報 `SW_LID` 為打開。因此 FlipFlap 不會再顯示矩形藍色皮套時鐘，lid 也不會因此要求休眠。

Side effect: a real closed flip cover no longer shows the cover screen.
代價：真正的皮套闔上也不會再顯示皮套畫面。

Revert: flash the r43 boot image or the r43 zip (kernel `#56`), or revert this kernel patch and rebuild.
還原：刷入 r43 的 boot 或 r43 zip（核心 `#56`），或還原這個核心修補檔後重新編譯。

Fallback: r43, `lineage-20.0-20261230-UNOFFICIAL-r3-trhpltexx-permissive.zip`.
退回版本：r43（`lineage-20.0-20261230-UNOFFICIAL-r3-trhpltexx-permissive.zip`）。

## r45 TEST ONLY / r45 TEST ONLY

Built on top of r44. The only change is kernel `#58` (branch `los20-n910u-r45`, commit `7c35218f8`, marker `R45GSC`), which fixes the camera GScaler (`mout_aclk_gscl_333_user`) clock mux timeout and `WDTRESET`. The system image, ramdisk, DTB, cmdline and recovery are exactly the same as r44.

以 r44 為基礎，唯一的變更是核心 `#58`（分支 `los20-n910u-r45`，commit `7c35218f8`，標記 `R45GSC`），修正相機 GScaler（`mout_aclk_gscl_333_user`）時脈 mux 逾時與 `WDTRESET`。system 映像檔、ramdisk、DTB、cmdline 與 recovery 均與 r44 完全相同。

- Zip: `lineage-20.0-20261230-UNOFFICIAL-r8-trhpltexx-permissive.zip` (624,276,090 bytes, sha256 `4660ac9705f91c2791e31c69b32e30c3135fe8d3a474d1c7bad9bec3ee268e95`)
- `boot-r45-permissive.img`: 7,223,312 bytes, sha256 `2b1bb14526d628d5155c7eea9b4d5deed143157ee88a396419ab1eb448d6eddc`
- Installer guard / 安裝程式檢查檔 `install/bin/n910u_blcheck.sh`: sha256 `090fa849646feaa264d728fa34950a72d72af4726ff3197b071edb7918d34143`

### 1. Camera GScaler clock hang / 相機 GScaler 時脈卡死

- `kernel/samsung/universal5433/test-only-r45/0001-exynos5433-r45-TEST-ONLY-restore-stock-pd-gscl-spd-g.patch`

In r44 logs, when the rear camera restreamed at 3008x3000 and HWC opened `/dev/video23` (`13c00000.gsc`), `gsc_runtime_resume()` timed out setting parent `aclk_gscl_333` of `mout_aclk_gscl_333_user` (`MUX_REG=0x1`, `MUX_STAT_REG=0x14`), culminating in a `WDTRESET`. `gate_top_gscl` (`ENABLE_IP_TOP` bit 7) lacks `CLK_IGNORE_UNUSED` and is gated off by `clk_disable_unused()` at `late_initcall_sync`, while `R29PD` kept `pd-gscl` and its logical subdomains `spd-gscl0/1/2` always-on so stock `exynos_pd_gscl_power_on_pre/post` (re-enabling `gateclks_gscl`, restoring CMU state, notifying SysMMU, and setting `SYSREG_GSCL+0x700`) never ran. `R45GSC` restores stock runtime-PM for `pd-gscl` and `spd-gscl0/1/2` (queuing child subdomains before their parent in `exynos_pm_domain_idle()`), and guards `pm_runtime_get/pm_runtime_get_sync` failure in `drivers/media/platform/exynos/gsc/gsc-m2m.c` by balancing `pm_runtime_put_noidle()`, completing vb2 buffers with `VB2_BUF_STATE_ERROR`, and calling `v4l2_m2m_job_finish()`.

在 r44 紀錄中，當後鏡頭以 3008x3000 重開串流且 HWC 開啟 `/dev/video23`（`13c00000.gsc`）時，`gsc_runtime_resume()` 切換 `mout_aclk_gscl_333_user` 的上層時脈 `aclk_gscl_333` 發生逾時（`MUX_REG=0x1`、`MUX_STAT_REG=0x14`），最終觸發 `WDTRESET`。原因是 `gate_top_gscl`（`ENABLE_IP_TOP` bit 7）沒有 `CLK_IGNORE_UNUSED`，開機末段被 `clk_disable_unused()` 關閉，而 `R29PD` 將 `pd-gscl` 與三個邏輯子電源域 `spd-gscl0/1/2` 維持常開，導致原廠 `exynos_pd_gscl_power_on_pre/post`（重新開啟 `gateclks_gscl`、還原 CMU、通知 SysMMU 與設定 `SYSREG_GSCL+0x700`）從未執行。`R45GSC` 為 `pd-gscl` 與 `spd-gscl0/1/2` 恢復原廠 runtime-PM（於 `exynos_pm_domain_idle()` 先排入子電源域再排入父電源域關電），並在 `drivers/media/platform/exynos/gsc/gsc-m2m.c` 的 `pm_runtime_get/pm_runtime_get_sync` 失敗時改以 `pm_runtime_put_noidle()` 平衡計數、以 `VB2_BUF_STATE_ERROR` 完成 vb2 緩衝區並呼叫 `v4l2_m2m_job_finish()`。

## r46 TEST ONLY / r46 TEST ONLY

Built on top of r45. Includes two independent TEST ONLY changes, each with its own off switch so failures can be isolated: **(B)** safe post-boot bring-up of the big cores (`cpu4-7`) in kernel `#59` (branch `los20-n910u-r46`, commit `b8a642d92`, marker `R46CPU`) plus `init.universal5433.rc` triggers, and **(C)** a `libshim_gpsd.so` fix for repeated `gpsd` SIGSEGV crashes (`fault addr 0x8`, marker `R46GPS`).

以 r45 為基礎，包含兩項可獨立關閉的 TEST ONLY 變更：**（B）**核心 `#59`（分支 `los20-n910u-r46`，commit `b8a642d92`，標記 `R46CPU`）搭配 `init.universal5433.rc` 在開機完成後安全啟用大核心 `cpu4-7`，以及 **（C）**`libshim_gpsd.so` 修正 `gpsd` 反覆 SIGSEGV 當機（`fault addr 0x8`，標記 `R46GPS`）。

- Zip: `lineage-20.0-20261231-UNOFFICIAL-r2-trhpltexx-permissive.zip` (624,270,085 bytes, sha256 `faa05a9c7abaef967c685156e26d82d5cab9149757462f742aaeb7af38d92ec0`)
- `boot-r46-permissive.img`: 7,225,360 bytes, sha256 `77e022ee77922c9618e7fcaa34c78ced2ade37f6a727405cd850e37028082694`
- Installer guard / 安裝程式檢查檔 `install/bin/n910u_blcheck.sh`: sha256 `090fa849646feaa264d728fa34950a72d72af4726ff3197b071edb7918d34143`

### 1. (B) Safe post-boot bring-up of big cores cpu4-7 / 開機完成後安全啟用大核心 cpu4-7

- `kernel/samsung/universal5433/test-only-r46/0001-exynos5433-r46-TEST-ONLY-safe-post-boot-big-core-bri.patch`
- `device/samsung/trelte-common/test-only-r46/0002-trelte-common-r46-TEST-ONLY-post-boot-cpu4-7-bringup-toggles.patch`

In r25–r28, 8/8 `FSR=0x1406` imprecise external aborts hit `cpu4-7` before `R29PD`, `R29IDLE`, and `R32` (`CONFIG_RT_GROUP_SCHED=n`) existed, while `dm_cpu_hotplug` dynamically power-cycled the EAGLE cluster and boosted up to 1900 MHz. `R46CPU` keeps `R30CPU`'s early offline so Android boots identically to r45 on `cpu0-3`, then 3 seconds after `sys.boot_completed=1` writes `1` to `/sys/module/cpu/parameters/r46_big_cores`: disabling `dm_cpu_hotplug`, capping big-cluster frequency at a conservative 1400 MHz (`r46_big_max_khz`), onlining `cpu4..7` with rollback on error, and arming an emergency offline callback from `R27ABT` if an external abort ever hits `cpu4..7`.

在 r25–r28 階段，8 次 `FSR=0x1406` 外部異常全發生在 `cpu4-7`，當時尚未套用 `R29PD`、`R29IDLE` 與 `R32`，且 `dm_cpu_hotplug` 持續動態斷電／上電大核叢集並拉頻至 1900 MHz。`R46CPU` 保留 `R30CPU` 讓系統先以 `cpu0-3` 與 r45 完全相同的方式完成開機，在 `sys.boot_completed=1` 後延遲 3 秒再寫入 `/sys/module/cpu/parameters/r46_big_cores`：關閉 `dm_cpu_hotplug`、以 `PM_QOS_CPU_FREQ_MAX` 將大核最高頻保守限制在 1400 MHz（可由 `r46_big_max_khz` 調整）、逐核上線 `cpu4..7`（任一核失敗自動退回離線），並於 `R27ABT` 掛載緊急降級回呼，若大核再次發生外部異常會立即鎖定並排程離線 `cpu7..4`。

Off switches / 關閉開關：
- adb (immediate & persistent / 立即生效且跨重開機保留): `adb shell setprop persist.vendor.n910u.r46_big_cores 0` (or `echo 0 > /sys/module/cpu/parameters/r46_big_cores`)
- TWRP: `mkdir -p /data/vendor/n910u && touch /data/vendor/n910u/r46_disable_big_cores`

### 2. (C) Fix repeated gpsd SIGSEGV (fault addr 0x8) / 修正 gpsd 反覆 SIGSEGV（fault addr 0x8）

- `device/samsung/trelte-common/test-only-r46/0001-trelte-common-r46-TEST-ONLY-fix-gpsd-Looper-heap-size.patch`

Stock Android 6.0 `/vendor/bin/gpsd` allocates 112 bytes (`0x70`, Android 6.0 `sizeof(android::Looper)`) via `operator new(unsigned int)` (`_Znwj`) before invoking `android::Looper::Looper(bool)`. Android 13's `libutils.so` enlarged `android::Looper` (adding `mRequests`, `mSequenceNumberByFd`, and `mNextRequestSeq`), causing heap overflow and `mResponses` corruption (`fault addr 0x8` in `Vector<Looper::Response>::do_copy`). `libshim_gpsd.so` (loaded exclusively into `gpsd` via `TARGET_LD_SHIM_LIBS`) now intercepts `_Znwj(112)` and upgrades the allocation to `sizeof(android::Looper)` zero-initialized via `calloc`.

原廠 Android 6.0 的 `/vendor/bin/gpsd` 透過 `operator new(unsigned int)`（`_Znwj`）僅配置 112 bytes（`0x70`，即 Android 6.0 的 `sizeof(android::Looper)`）便呼叫 `android::Looper::Looper(bool)`。Android 13 的 `libutils.so` 擴大了 `android::Looper` 結構（新增 `mRequests`、`mSequenceNumberByFd` 與 `mNextRequestSeq`），導致堆積溢位並破壞 `mResponses`（於 `Vector<Looper::Response>::do_copy` 觸發 `fault addr 0x8`）。僅載入於 `gpsd` 的 `libshim_gpsd.so`（透過 `TARGET_LD_SHIM_LIBS`）現攔截 `_Znwj(112)` 並改以 `calloc` 配置 `sizeof(android::Looper)` 大小的清零記憶體。

Off switches / 關閉開關：
- adb: `adb shell setprop persist.vendor.n910u.r46_gps_fix 0` (then `stop gpsd && start gpsd` or reboot)
- TWRP: `mkdir -p /data/vendor/n910u && touch /data/vendor/n910u/r46_disable_gps_fix`

The root service `vendor.n910u_r46_cpu` runs `/system/vendor/etc/n910u_r46.sh` after boot. The same script runs once as root during `post-fs-data`, before gpsd starts, and translates the GPS TWRP flag into `vendor.n910u.r46_gps_disabled`. Run `adb root` before setting properties over adb. TWRP flags take precedence; remove the flag and reset the corresponding property to 1, then reboot, to re-enable.
開機後由 root 服務 `vendor.n910u_r46_cpu` 執行 `/system/vendor/etc/n910u_r46.sh`。同一支腳本也會在 gpsd 啟動前的 `post-fs-data` 階段以 root 執行，將 GPS 的 TWRP 標記轉換為 `vendor.n910u.r46_gps_disabled`。使用 adb 設定屬性前請先執行 `adb root`。TWRP 標記優先；要恢復時，移除標記並將對應屬性設回 1，然後重新開機。

Fallback / 退回版本: r45 (`lineage-20.0-20261230-UNOFFICIAL-r8-trhpltexx-permissive.zip`).

## r47 TEST ONLY / r47 TEST ONLY

Based on r46 r2. The only change restores the r18 compatibility symbols that were missing from the rebuilt r46 `libshim_gpsd.so`. Kernel #59 and `boot.img` are identical to r46; big cores remain capped at 1400 MHz.

以 r46 r2 為基礎，唯一變更是補回 r46 重建 `libshim_gpsd.so` 時遺漏的 r18 相容符號。核心 #59 與 `boot.img` 均與 r46 相同，大核心仍限制在 1400 MHz。

- Zip: `lineage-20.0-20261231-UNOFFICIAL-r3-trhpltexx-permissive.zip` (624,270,460 bytes, sha256 `d38d1355f8710972393da1746fc6ecdc5c4286aa7b5fbb4884f73ddf8d786427`)
- `boot-r47-permissive.img`: 7,225,360 bytes, sha256 `77e022ee77922c9618e7fcaa34c78ced2ade37f6a727405cd850e37028082694`
- Installer guard / 安裝程式檢查檔 `install/bin/n910u_blcheck.sh`: sha256 `090fa849646feaa264d728fa34950a72d72af4726ff3197b071edb7918d34143`

- `device/samsung/trelte-common/test-only-r47/0001-trelte-common-r47-restore-gpsd-createEventQueue-compat.patch`

In r46, gpsd failed to start because `_ZN7android13SensorManager16createEventQueueENS_7String8Ei` was missing. The merge restores the r18 `SensorManager::createEventQueue(String8, int)` wrapper and preserves the R46GPS Looper allocation fix and its off switches. The new library exports all four r45 symbols plus two new ones. All 353 undefined gpsd symbols resolve against the final image's libraries.

r46 的 gpsd 因缺少 `_ZN7android13SensorManager16createEventQueueENS_7String8Ei` 而無法啟動。此次補回 r18 的 `SensorManager::createEventQueue(String8, int)`，並保留 R46GPS 的 Looper 記憶體配置修正及其關閉開關。新函式庫匯出 r45 的全部 4 個符號及 2 個新增符號；gpsd 的 353 個未定義符號都能在最終映像檔的函式庫中解析。

### Off switches / 關閉開關

Run `adb root` first. TWRP flags take precedence; remove the relevant flag and restore the property to re-enable.
先執行 `adb root`。TWRP 標記檔優先；恢復時移除對應標記檔並將屬性設回 1。

- Big cores / 大核心:
  - adb: `adb shell setprop persist.vendor.n910u.r46_big_cores 0`
  - TWRP: `mkdir -p /data/vendor/n910u && touch /data/vendor/n910u/r46_disable_big_cores`
- GPS fix / GPS 修正（重新開機後生效 / reboot to apply）:
  - adb: `adb shell setprop persist.vendor.n910u.r46_gps_fix 0`
  - TWRP: `mkdir -p /data/vendor/n910u && touch /data/vendor/n910u/r46_disable_gps_fix`

The r18 compatibility symbol is always exported, including when the R46GPS Looper fix is disabled.
即使關閉 R46GPS 的 Looper 修正，r18 相容符號仍會匯出。

Flash the full ZIP. / 請刷完整 ZIP。

## r49 (TEST ONLY) — Deep Sleep Disabled by Default + Delayed RIL Restart

Based on r48. Kernel #59 and boot.img are identical to r48; r48 GPS fixes remain, and big cores stay capped at 1400 MHz. SELinux remains permissive. Flash the full ZIP; the fallback without deep-sleep auto-release is r47.

以 r48 為基礎，核心 #59 與 boot.img 完全相同；保留 r48 GPS 修正，大核心仍限制在 1400 MHz，SELinux 維持 permissive。請刷完整 ZIP；若需回復，可使用不會自動深度休眠的 r47。

**Before flashing, back up the EFS partition in TWRP and keep a copy off the phone.**
**刷機前，請先在 TWRP 備份 EFS 分割區，並將一份備份保存到手機以外的地方。**

- Zip: lineage-20.0-20261231-UNOFFICIAL-r5-trhpltexx-permissive.zip (617,749,273 bytes, sha256 5036243ca3630371210a5c244b8ed3a52d2c84ce3b9c65784024fd3a14393d2f)
- boot-r49-permissive.img: 7,225,360 bytes, sha256 77e022ee77922c9618e7fcaa34c78ced2ade37f6a727405cd850e37028082694
- Installer guard / 安裝程式檢查檔 install/bin/n910u_blcheck.sh: sha256 090fa849646feaa264d728fa34950a72d72af4726ff3197b071edb7918d34143 (unchanged)

### Staged patches / 已暫存修補檔

- device/samsung/trelte-common/test-only-r49/0001-trelte-common-r49-TEST-ONLY-disable-deep-sleep-and-delay-ril.patch
- device/samsung/trhpltexx/test-only-r49/0001-trhpltexx-r49-TEST-ONLY-delay-ril-restart.patch

### What changed / 變更說明

1. **Deep sleep disabled by default / 預設關閉深度休眠**:
   - r48 could hang while resuming after deep sleep. r49 defaults vendor.n910u.r48_ril_wl_disabled=1 in /system/vendor/build.prop, and the root flags stage prevents automatic release of radio-interface, as on r47. Standby battery consumption is higher.
   - r48 從深度休眠喚醒時可能當機。r49 預設不自動釋放 radio-interface，與 r47 相同；待機耗電會較高。
   - Opt in / 選擇啟用深度休眠測試 (reboot required / 需重新開機):
     - TWRP: mkdir -p /data/vendor/n910u && touch /data/vendor/n910u/r49_enable_ril_wl_fix
     - adb: adb root, then adb shell setprop persist.vendor.n910u.r49_ril_wl_fix 1
   - Existing r48 disable controls take priority / 原有 r48 關閉開關優先:
     - /data/vendor/n910u/r48_disable_ril_wl_fix
     - persist.vendor.n910u.r48_ril_wl_fix=0
   - Return to the r49 default / 恢復 r49 預設: remove r49_enable_ril_wl_fix, set persist.vendor.n910u.r49_ril_wl_fix to 0, and reboot.

2. **SIM startup order / SIM 啟動順序**:
   - CBD still starts at boot completion. An asynchronous root oneshot service waits for ril.cbd.boot_done=1, then restarts ril-daemon once. If the modem is not ready after 30 seconds, it restarts ril-daemon anyway.
   - CBD 仍在開機完成後啟動。背景服務等待 ril.cbd.boot_done=1 後重啟一次 ril-daemon；若 30 秒內數據機未完成啟動，仍會重啟一次。
   - Disable / 關閉此變更 (reboot required / 需重新開機; restores immediate restart / 恢復立即重啟):
     - TWRP: mkdir -p /data/vendor/n910u && touch /data/vendor/n910u/r49_disable_ril_delay
     - adb: adb root, then adb shell setprop persist.vendor.n910u.r49_ril_delay 0
   - Re-enable / 重新啟用: remove r49_disable_ril_delay, set persist.vendor.n910u.r49_ril_delay to 1, and reboot.

No kernel, EFS, CPU, or rild/libril binary changes. GPS and big-core switches are unchanged from r48.
未更改核心、EFS、CPU，也未更改 rild/libril 程式；GPS 與大核心開關和 r48 相同。

## r48 (TEST ONLY) — GPS PSDS/SV Fix + Deep Sleep (`radio-interface` Wakelock) Fix

Based on r47, adding two userspace fixes while keeping kernel #59, `boot.img`, and the 1400 MHz big-core cap unchanged.

以 r47 為基礎，新增兩項使用者空間修正；核心 #59、`boot.img` 與大核心 1400 MHz 限頻均維持不變。

- Zip: `lineage-20.0-20261231-UNOFFICIAL-r4-trhpltexx-permissive.zip` (624,274,961 bytes, sha256 `1a57ebdd002cb5e9a5d5d5e9de65c2a6109fb2c75ad123d6a6c3bafada4c1958`)
- `boot-r48-permissive.img`: 7,225,360 bytes, sha256 `77e022ee77922c9618e7fcaa34c78ced2ade37f6a727405cd850e37028082694` (identical to r46/r47)
- Installer guard / 安裝程式檢查檔 `install/bin/n910u_blcheck.sh`: sha256 `090fa849646feaa264d728fa34950a72d72af4726ff3197b071edb7918d34143`

### Staged patches / 已暫存修補檔

- `device/samsung/trelte-common/test-only-r48/0001-trelte-common-r48-TEST-ONLY-gps-psds-sv-guard-and-ril-wl-flag.patch`
- `hardware/samsung/test-only-r48/0001-libril-r48-TEST-ONLY-radio-interface-wakelock-watchdog.patch`

### What changed / 變更說明

1. **GPS (`gps.conf` + `android.hardware.gnss@1.0-impl.universal5433.so`)**:
   - Android 13 `GnssConfiguration`/`GnssPsdsDownloader` only reads `LONGTERM_PSDS_SERVER_1/2/3` and ignores legacy `XTRA_SERVER_1/2`. Added `LONGTERM_PSDS_SERVER_1/2` pointing to Broadcom's live `lto2.dat` endpoints so PSDS/LTO ephemeris download succeeds.
   - Guarded a 4-byte out-of-bounds stack read of `gloUsedInFixMask` in `Gnss::gpsSvStatusCb` when `gps.universal5433.so` passes standard 788-byte `GpsSvStatus`.
   - Android 13 僅讀取 `LONGTERM_PSDS_SERVER_1/2/3` 而忽略舊版 `XTRA_SERVER_1/2`，補上 Broadcom 官方 `lto2.dat` 位址以恢復星曆下載；同時修正 `Gnss::gpsSvStatusCb` 對 788 位元組 `GpsSvStatus` 越界讀取 4 位元組堆疊垃圾資料的問題。

2. **Deep Sleep (`libril.so` + `n910u_r46.sh`)**:
   - Root cause: proprietary `libsec-ril.so` (RIL v8) schedules `LazyRilInit` onto `libril`'s `eventLoop` thread via `RIL_requestTimedCallback` and never returns from it (stays blocked in `futex_wait_queue_me`), so `libril`'s 200 ms `wakeTimeoutCallback` never fires and the `radio-interface` native wakelock stays held permanently (0 suspend attempts).
   - Fix: added a dedicated 5-second `CLOCK_MONOTONIC` watchdog thread in `hardware/samsung/ril/libril/ril.cpp` that releases `radio-interface` if no new acquire/radio event occurs for 5 s, re-arming on each new event.
   - 根因：閉源 `libsec-ril.so`（RIL v8）把 `LazyRilInit` 排進 `libril` 的 `eventLoop` 執行緒後永不返回（長期卡在 `futex_wait_queue_me`），導致 `libril` 的 200 ms `wakeTimeoutCallback` 永遠無法觸發，`radio-interface` 喚醒鎖被永久持有（休眠嘗試次數 0）。
   - 修正：在 `libril` 新增獨立的 5 秒 `CLOCK_MONOTONIC` 看門狗執行緒，若 5 秒內無新的通訊事件即主動釋放 `radio-interface`，每次新事件會重新計時。

### Off switches / 關閉開關

Run `adb root` first. TWRP flags take precedence; remove the flag and restore the property to re-enable.
先執行 `adb root`。TWRP 標記檔優先；恢復時移除標記檔並將屬性設回 1。

- Big cores / 大核心:
  - adb: `adb shell setprop persist.vendor.n910u.r46_big_cores 0`
  - TWRP: `mkdir -p /data/vendor/n910u && touch /data/vendor/n910u/r46_disable_big_cores`
- GPS shim fix / GPS 修正（重新開機後生效 / reboot to apply）:
  - adb: `adb shell setprop persist.vendor.n910u.r46_gps_fix 0`
  - TWRP: `mkdir -p /data/vendor/n910u && touch /data/vendor/n910u/r46_disable_gps_fix`
- RIL wakelock watchdog / RIL 喚醒鎖深睡修正（重新開機或重啟 rild 後生效 / reboot to apply）:
  - adb: `adb shell setprop persist.vendor.n910u.r48_ril_wl_fix 0`
  - TWRP: `mkdir -p /data/vendor/n910u && touch /data/vendor/n910u/r48_disable_ril_wl_fix`

Flash the full ZIP. / 請刷完整 ZIP。

## r50 (TEST ONLY, 2026-12-31, kernel #60): R50GENPD fix for deep-sleep resume hang

### Staged patch / 已暫存修補檔

- `kernel/samsung/universal5433/test-only-r50/0001-PM-Domains-r50-TEST-ONLY-R50GENPD-keep-domain-active.patch`

### What changed / 變更說明

- **Deep-sleep resume hang fix (`R50GENPD`, `drivers/base/power/domain.c`)**:
  - Root cause: On Exynos5433 (N910U), `exynos_genpd_power_off()` returns `-EBUSY` (due to `R29PD`) for most power domains without running `off_pre`/`s3c_pm_do_save`. Unlike runtime PM (`pm_genpd_poweroff()`), system `suspend_noirq` (`pm_genpd_sync_poweroff()`) ignored the return value, marked `genpd->status = GPD_STATE_POWER_OFF`, and decremented master `sd_count`. On `resume_noirq`, `pm_genpd_sync_poweron()` then called `exynos_genpd_power_on()` -> `on_pre`/`on_post`, restoring unsaved (zeroed) CMU registers and hanging right after `enable_nonboot_cpus` (`CPU7 is up`).
  - Fix: `pm_genpd_sync_poweroff()` now checks the return value of `genpd->power_off()`. When non-zero and `r50_genpd_sync_fix=1` (default), it logs one `R50GENPD:` line, calls `genpd_set_active(genpd)`, and returns without marking `GPD_STATE_POWER_OFF` or decrementing master `sd_count`. On resume, `pm_genpd_sync_poweron()` skips those domains cleanly.
  - 根因：在 Exynos5433（N910U）上，`exynos_genpd_power_off()` 因 `R29PD` 對多數電源域回傳 `-EBUSY` 且未執行 `off_pre`/`s3c_pm_do_save`。執行期電源管理（`pm_genpd_poweroff()`）會處理 `-EBUSY`，但系統休眠 `suspend_noirq`（`pm_genpd_sync_poweroff()`）忽略了回傳值，仍將電源域標記為 `GPD_STATE_POWER_OFF` 並遞減父域 `sd_count`；喚醒時 `pm_genpd_sync_poweron()` 因而呼叫 `on_pre`/`on_post`，把未保存的零值寫回 CMU 暫存器，造成在 `CPU7 is up` 之後立即卡死。
  - 修正：`pm_genpd_sync_poweroff()` 檢查 `genpd->power_off()` 回傳值；若非 0 且 `r50_genpd_sync_fix=1`（預設開啟），則記錄一行 `R50GENPD:`、維持 `GPD_STATE_ACTIVE` 並直接返回，不遞減父域 `sd_count`；喚醒時 `pm_genpd_sync_poweron()` 會自然略過這些電源域。
- Inherits r49 (deep sleep default OFF with opt-in flag, SIM/RIL startup-order delay) and r48 (GPS fixes, big cores capped at 1400 MHz).
- 繼承 r49（深睡預設關閉，提供手動啟用開關；SIM/RIL 啟動順序延遲）與 r48（GPS 修正、大核心上限 1400 MHz）。

### Off switch / 關閉開關

- Revert `R50GENPD` to previous kernel behavior / 還原 `R50GENPD` 為舊行為：
  - runtime (root): `su -c 'echo 0 > /sys/module/domain/parameters/r50_genpd_sync_fix'`
  - kernel cmdline: `domain.r50_genpd_sync_fix=0`
- Enable deep sleep (default OFF from r49) / 啟用深睡（自 r49 起預設關閉）：
  - TWRP / root flag: `mkdir -p /data/vendor/n910u && touch /data/vendor/n910u/r49_enable_ril_wl_fix`
  - or property / 或屬性: `adb shell setprop persist.vendor.n910u.r49_ril_wl_fix 1`

Flash the full ZIP. / 請刷完整 ZIP。
