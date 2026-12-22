# Patches

`git format-patch` output of every commit this port made on top of the upstream base of each source tree,
one subfolder per project, unsquashed (one patch file per commit), in apply order.
Apply inside the matching source tree with `git am`.

Updated 2026-12-14 (Taipei) to include all local commits up to the `r3` build
(`lineage-20.0-20261214-UNOFFICIAL-trhpltexx-enforcing.zip`).
The later `r4` to `r10` diagnostic builds add TEST ONLY commits, kept in separate `test-only-r4/` to `test-only-r17/` subfolders (see below).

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
running when logging stopped. The stall therefore starts in userspace (logd included), unless everything stops at
once right at the end. The boot animation keeps composing frames during that time, so r13 turns it off:

- `device/samsung/trelte-common/test-only-r13/0026` (**must be removed before any final release**, together with the
  other TEST ONLY commits and logpersist), commit `b3ef0d2852f`: appends `debug.sf.nobootanimation=1` to
  `system.prop`, which `TARGET_SYSTEM_PROP` puts into `/system/build.prop`. In this LOS20 tree the `bootanimation`
  process reads `debug.sf.nobootanimation` in `bootAnimationDisabled()` (`cmds/bootanimation/BootAnimationUtil.cpp`)
  and, if it is > 0, logs "boot animation disabled" and exits without drawing (`bootanimation_main.cpp`).
  `debug.` maps to `debug_prop`, and `domain.te` lets every domain read `debug_prop`. Expected on the device: the
  boot screen stays black or frozen, and logcat shows `bootanim: boot animation disabled`. If the boot gets past
  ~18 s, the boot animation / display composition is involved; if it still freezes at ~18 s, display is unlikely and
  the next check is memory / bus frequency (MIF/INT).

No kernel change in r13: the r12 50 ms heartbeat (`R12HB`/`R12HBT`) is kept unchanged. The r10 idle test stays
reverted. Everything else is as in r12: watchdogd 2 10, USB gadget-ready delay 5 s, writeback 20/20, logpersist,
wifiloader disabled (still no Wi-Fi), Wi-Fi vendor HAL and Lineage touch HAL present.

## r12 (2026-12-16, `-r3` build): diagnostic test build - TEST ONLY

`lineage-20.0-20261216-UNOFFICIAL-r3-trhpltexx-enforcing.zip` (kernel `#29`). The single r11 boot in the logs froze at
17.50 s (phase 500). Both r11 heartbeats were regular every 0.5 s with no gaps; the last `R11HB` and `R11HBT` were at
17.41 s, and the next tick was only due at ~17.91 s, after the persisted log ended. So r11 could not tell whether the
kernel was still running when logging stopped. r12 makes the heartbeat faster around the freeze:

- `kernel/samsung/universal5433/test-only-r12/0001` (**must be removed before any final release**, together with the
  other TEST ONLY commits and logpersist), on top of the r11 heartbeat commit `6f3d62980d9`: rewrites
  `arch/arm/mach-exynos/n910u-r11-heartbeat.c`. Both the unbound-workqueue heartbeat (`R12HB`) and the hrtimer
  heartbeat (`R12HBT`) print every 500 ms until 15 s uptime, every 50 ms from 15 s to 30 s, then stop. Lines keep
  `up=`, `cpu=`, `jiffies=` and `seq=`. About 330 heartbeat lines per boot in total. If the 50 ms ticks continue right up
  to the last userspace lines, the kernel timers/workqueues were still running when logging stopped; if they stop or
  stretch out earlier, the kernel stalled first. Same limitation as r11: lines are only kept while userspace
  logd/logpersist is saving kmsg.

No trelte-common change in r12. The r10 idle test stays reverted. Everything else is as in r11: watchdogd 2 10,
USB gadget-ready delay 5 s, writeback 20/20, logpersist, wifiloader disabled (still no Wi-Fi), Wi-Fi vendor HAL and
Lineage touch HAL present.

## r11 (2026-12-16, `-r2` build): diagnostic test build - TEST ONLY

`lineage-20.0-20261216-UNOFFICIAL-r2-trhpltexx-enforcing.zip` (kernel `#28`). r10 disabled the Exynos5433 CPU idle states
(both boots logged `set_enable_mask: val=0, enable_maks=0`, no denial) and still froze before boot completed, at 21.47 s
on the first boot after flashing and 17.70 s on the next boot, about 0.5-0.75 s earlier than r9, not later. So CPU idle
is ruled out. The freeze is still at a fixed time (~18 s, first boot ~22 s) whatever boot phase was reached, and no
kernel event was found that happens at a fixed 17-18 s in every boot. r11 adds a kernel heartbeat to see whether the
kernel itself is still alive when userspace logging stops:

- `device/samsung/trelte-common/test-only-r11/0025`: reverts the r10 TEST ONLY idle patch (0024, `c197d4c`), so the
  early-init `enable_mask 0` write is gone and CPU idle works as before.
- `kernel/samsung/universal5433/test-only-r11/0001` (**must be removed before any final release**, together with the
  other TEST ONLY commits and logpersist): new file `arch/arm/mach-exynos/n910u-r11-heartbeat.c`, built in through
  `arch/arm/mach-exynos/Makefile` (`CONFIG_SOC_EXYNOS5433`). From `late_initcall` it prints every 0.5 s until 120 s uptime:
  `R11HB up=<s>.<ms> cpu=<n> jiffies=<j> seq=<n>` from a delayed_work on `system_unbound_wq`, and
  `R11HBT up=<s>.<ms> cpu=<n> jiffies=<j> seq=<n>` from an hrtimer (timer context). If `R11HBT` continues after `R11HB`
  stops, workqueues stalled; if both stop together, timer interrupts or the whole kernel stopped. Diagnostics only, no
  other behaviour change.

Limitation: both heartbeats are plain `printk`. They are copied into the Samsung `sec_log` RAM buffer, but S-Boot
overwrites `/proc/last_kmsg` on the next boot (a pulled last_kmsg ends with S-Boot messages), and `ramoops` does not
probe (`The memory size and the record/console size must be non-zero`, `CONFIG_PSTORE_CONSOLE` is off). So heartbeat
lines are only kept while userspace logd/logpersist is still reading and writing kmsg. If the heartbeat stops at the
same moment as the last userspace line, that does not prove the kernel stopped; if heartbeat lines continue past the
last other line, the kernel timers were still running and logd was still saving.

Everything else is as in r10: watchdogd 2 10, USB gadget-ready delay 5 s, writeback 20/20, logpersist, wifiloader
disabled (still no Wi-Fi), Wi-Fi vendor HAL and Lineage touch HAL present.

## r10 (2026-12-16): diagnostic test build - TEST ONLY

`lineage-20.0-20261216-UNOFFICIAL-trhpltexx-enforcing.zip`. r9 (no Lineage touch HAL) still froze in all four boots, at
~22.2 s on the first boot after flashing and ~18.2 s on the next boots, the same times as r7/r8, whatever step
system_server had reached (phase 500, 520 or 550). So the touch HAL is ruled out, and the freeze looks tied to a fixed
point in time rather than to one userspace step. r10 tests CPU idle power saving instead:

- `device/samsung/trelte-common/test-only-r10/0023`: reverts the r9 TEST ONLY patch (0022), so
  `vendor.lineage.touch@1.0-service.samsung`, its rc and its `vendor.lineage.touch` manifest entry are back.
- `device/samsung/trelte-common/test-only-r10/0024` (**must be reverted before any final release**, together with the
  r4-r7 test patches and logpersist): the vendor rc `init.universal5433.rc` writes `enable_mask 0` to
  `/sys/module/cpuidle_exynos5433/parameters/enable_mask` in `on early-init`. This clears the C2, AFTR, LPA and DSTOP bits,
  so idle CPUs only execute WFI. The boot.img command line is not passed on by S-Boot (`buildvariant=userdebug` from the
  image never shows up in `kernel command line`), so the sysfs write is used. The kernel logs
  `set_enable_mask: val=0, enable_maks=0` when the write succeeds. The vendor rc runs as `vendor_init`, which may write
  sysfs; `init` itself is not allowed to (neverallow).

wifiloader is still disabled (r6 TEST ONLY), so there is still no Wi-Fi in this build. The Wi-Fi vendor HAL is present
(restored in r9).

## r9 (2026-12-15, `-r5` build): diagnostic test build - TEST ONLY

`lineage-20.0-20261215-UNOFFICIAL-r5-trhpltexx-enforcing.zip`. r8 (no Wi-Fi vendor HAL) still froze, at the same step as
the r7 boot that got furthest: system_server enters boot phase 550 and LineageHardwareService asks the Lineage touch HAL for
`IStylusMode`/`IGloveMode`; the HAL sends `hover_enable` and `glove_mode` to the FTS touch IC and the SoC hard-hangs 5-50 ms
later (r8's last kernel line is a truncated `fts_touch 4-004`). The touch HAL's `IKeyDisabler` write to the touchkey
`input1/enabled` sysfs node was also within the last 0.4 s in r7, r8 and one r6 boot. So the Wi-Fi vendor HAL is ruled out,
and r9 tests the touch HAL instead:

- `device/samsung/trelte-common/test-only-r9/0021`: reverts the r8 TEST ONLY patch (0020), so
  `android.hardware.wifi@1.0-service` is installed again. wifiloader is still disabled (r6 TEST ONLY), so there is still no
  Wi-Fi in this build.
- `device/samsung/trelte-common/test-only-r9/0022` (**must be reverted before any final release**, together with the r4-r7
  test patches and logpersist): `vendor.lineage.touch@1.0-service.samsung` left out of PRODUCT_PACKAGES
  (`N910U_TEST_NO_TOUCH_HAL`), and its `vendor.lineage.touch` entry moved out of `manifest.xml` into `manifest_touch.xml`, which
  is only added to `DEVICE_MANIFEST_FILE` when the HAL is built, so the device manifest does not declare a HAL that is not
  there (the HAL is optional in the framework compatibility matrix). Touchscreen and touch keys still work through the kernel
  drivers; only glove mode, stylus/hover and key-disable settings are unavailable.

## r8 (2026-12-15, `-r4` build): diagnostic test build - TEST ONLY

`lineage-20.0-20261215-UNOFFICIAL-r4-trhpltexx-enforcing.zip`. With 0.2 s log writeback, r7 showed the freeze comes
within ~0.15-0.6 s after the Wi-Fi vendor HAL starts (`WifiVendorHal: Vendor Hal started successfully`, then the
`firmware_path` write and `Unknown iface name: wlan0`), not right after `StartWifi`; the same was seen in the one r6 boot
that logged that far. r8 keeps all r4-r7 test patches and adds one more, which **must be reverted before any final
release** (together with the r4-r7 test patches and logpersist):

- `device/samsung/trelte-common/test-only-r8/0020`: `android.hardware.wifi@1.0-service` (`vendor.wifi_hal_legacy`) left out
  of PRODUCT_PACKAGES, so the Wi-Fi vendor HAL, its rc and its VINTF fragment are not installed (the HAL is optional in
  the framework compatibility matrices). No Wi-Fi in this build.

## r7 (2026-12-15, `-r3` build): diagnostic test build - TEST ONLY

`lineage-20.0-20261215-UNOFFICIAL-r3-trhpltexx-enforcing.zip`. r6 (wifiloader off) still froze, always right after
system_server's `StartWifi` (~17.4 s uptime), with or without a USB cable, and the hang/softlockup panics never fired.
With a cable plugged in, Windows reported "Device Descriptor Request Failed": Samsung's usb_notifier holds the boot-time
VBUS event back until a delayed work runs 15 s after probe (~17.5 s uptime), so the DWC3 controller never got its VBUS
session before the freeze. r7 keeps the r4, r5 and r6 test patches and adds two more, which **must be reverted before any
final release** (together with the r4/r5/r6 test patches and logpersist):

- `kernel/samsung/universal5433/test-only-r7/0007`: `drivers/usb/notify/usb_notifier.c` gadget-ready delay 15 s -> 5 s,
  so USB/adb enumerates at ~7.5 s, well before the freeze.
- `device/samsung/trelte-common/test-only-r7/0019`:
  - hardware watchdog: `/system/etc/init/n910u_test_watchdogd.rc` starts AOSP `watchdogd 2 10` (seclabel `watchdogd`)
    in `on init`; the s3c2410 watchdog resets the phone ~12 s after a hard hang.
  - `vm.dirty_expire_centisecs=20`, `vm.dirty_writeback_centisecs=20` (persisted logs reach eMMC within ~0.4 s).

## r6 (2026-12-15, `-r2` build): diagnostic test build - TEST ONLY

`lineage-20.0-20261215-UNOFFICIAL-r2-trhpltexx-enforcing.zip`. r5 (modem boot daemon off) still froze. The last kernel
activity before the freeze in r3 was `wifiloader` running the deferred initcalls of the built-in bcmdhd driver and
then `free_initmem()` (528 KB freed ~0.9 s before the freeze). r6 keeps the r4 and r5 test patches and adds one more,
which **must be reverted before any final release** (together with the r4/r5 test patches and logpersist):

- `device/samsung/trelte-common/test-only-r6/0018`:
  - `wifiloader` service `disabled` (no deferred initcalls, no `free_initmem()`, no bcmdhd). No Wi-Fi in this build.
  - `on early-init`: `kernel.softlockup_panic=1`, `kernel.panic_on_oops=1`, `kernel.panic=5`,
    `vm.dirty_expire_centisecs=100`, `vm.dirty_writeback_centisecs=100` (persisted logs reach eMMC within ~1 s).
  - `on init`: `kernel.hung_task_timeout_secs=20`, `kernel.hung_task_panic=1` (must run after the system
    `init.rc` `on init`, which sets the timeout to 0).
  - vendor `genfs_contexts` (`kernel/softlockup_panic`, `kernel/panic` -> `proc_panic`,
    `vm/dirty_writeback_centisecs` -> `proc_dirty`) and `vendor_init.te` write access to
    `proc_hung_task proc_panic proc_dirty`.

## r5 (2026-12-15): diagnostic test build - TEST ONLY

`lineage-20.0-20261215-UNOFFICIAL-trhpltexx-enforcing.zip`. r4 (fingerprint off) still froze right after the modem
boot daemon reached `lli_xmit_boot: check [BOOTROM] link connected` (with /efs now mounted it continues the CP firmware
download; in r2 it stopped there with an EFS error). r5 keeps the r4 test patches and adds two more, which
**must be reverted before any final release** (together with the r4 test patches and logpersist):

- `device/samsung/trhpltexx/test-only-r5/0009`: modem boot daemon (cbd / `cpboot-daemon`) never started (no start on
  `ro.modemloader.done`, no restart on boot_completed, no `onrestart` from ril-daemon). No calls or mobile data in this build.
- `device/samsung/trelte-common/test-only-r5/0017`: `sys.usb.config=mtp,adb` already on `apexd.status=activated`
  (~1.5 s before `on boot`) so adb is reachable before a freeze.

## r4 (2026-12-14, `-r2` build): diagnostic test build - TEST ONLY

`lineage-20.0-20261214-UNOFFICIAL-r2-trhpltexx-enforcing.zip`. r3 froze about 2 s after zygote started; the Validity
fingerprint daemon (TEE + SPI DMA) was the last thing active. These two patches exist only to narrow that down and
**must be reverted before any final release** (together with the logpersist bring-up props):

- `device/samsung/trelte-common/test-only-r4/0016`: fingerprint stack left out (vcsFPService disabled, fingerprint@2.1
  service, universal5433 fingerprint HAL, ValidityService and the feature xml not built); adb on at boot
  (`persist.sys.usb.config=mtp,adb` plus an `on boot` `sys.usb.config=mtp,adb`).
- `device/samsung/trhpltexx/test-only-r4/0008`: `WITH_ADB_INSECURE := true` (`ro.adb.secure=0`, adb without authorization).

Apply them after the normal series only to reproduce the r4 build.

## r3 (2026-12-14): boot hang fix

- `device/samsung/trelte-common` 0014: root cause of the endless boot animation in r2. SELinux denied init
  `mounton` on `/efs` (and fsck access to the EFS block device), so `mount_all` returned
  `FS_MGR_MNTALL_FAIL` (-1), `ro.crypto.state` was never set, and no `zygote-start && ro.crypto.state=...`
  action ran (zygote/system_server never started). Allows the mount, adds init setattr on vendor sysfs nodes,
  and marks EFS `nofail` in the fstab so a future /efs problem cannot block boot.
- `device/samsung/trelte-common` 0015: labels the Bluetooth audio provider registered by the audio HAL in
  vndservicemanager (`hal_bluetooth_audio_vndservice`) and `dontaudit`s the harmless
  `/system/bin/mediaserver` access probes.

## Overview

| Project (source path) | Upstream remote | Upstream branch | Base commit | Patches |
|---|---|---|---|---|
| `kernel/samsung/universal5433` | https://github.com/universal5433/android_kernel_samsung_universal5433 | `lineage-18.1` | `f82aa9085561a94894caabfe57de1f521f12f3b0` | 494 eBPF/BPF backport commits (list only) + 2 utsname + 6 own (+2 diagnostic, superseded) |
| `system/core` | https://github.com/LineageOS/android_system_core | `lineage-20.0` | `c0500ffe2cc283d61f1e3db1b2c979bfbd9beb8c` | 2 |
| `device/samsung/trelte-common` | https://github.com/universal5433/android_device_samsung_trelte-common | `lineage-18.1` | `007fa9484ed246b2ed1c8633950075b9f27b1e74` | 15 |
| `device/samsung/trhpltexx` | https://github.com/universal5433/android_device_samsung_trhpltexx | `lineage-18.1` | `d1e3d0224202c5d84815f2acf75a1fd296e96233` | 7 |
| `vendor/lineage` | https://github.com/LineageOS/android_vendor_lineage | `lineage-20.0` | `e855b46998626f60c437e3db091f009ba6ec4252` | 1 |
| `hardware/samsung_slsi/exynos` | https://github.com/universal5433/android_hardware_samsung_slsi_exynos | `lineage-18.1` | `d2ca03b8870c849802595cb4d770baff4efa8a5f` | 2 |
| `hardware/interfaces` | https://github.com/LineageOS/android_hardware_interfaces | `lineage-20.0` | `91fa300c9e17925cd9e6a422f2590eb475d695a0` | 1 |
| `hardware/samsung_slsi/exynos5433` | https://github.com/universal5433/android_hardware_samsung_slsi_exynos5433 | `lineage-18.1` | `3b561fdd4a125cb75930dfd99d30c701f675cd4a` | 1 |
| `hardware/lineage/interfaces` | https://github.com/LineageOS/android_hardware_lineage_interfaces | `lineage-20.0` | `56bf43755bdc4045ec56b4c02eaaaf9894f91003` | 1 |
| `packages/modules/NetworkStack` | https://android.googlesource.com/platform/packages/modules/NetworkStack | `android-13.0.0_r75` (LineageOS 20.0 manifest) | `f6272676a666dd6277b171105f10bd62f9ec9da7` | 1 |

Every series above was applied with `git am` to its base commit in a test clone, and the resulting tree
matches the local source tree used for the r2 build.

## How to apply

```sh
# inside <source>/<project>, checked out at the base commit listed above:
git am /path/to/patches/<project>/*.patch
```

- `device/samsung/trelte-common` has CRLF line endings in some files: use `git am --keep-cr patches/device/samsung/trelte-common/*.patch`.
- Kernel: first apply the 494-commit eBPF/BPF backport from
  https://github.com/apq8084/android_kernel_samsung_apq8084 branch `bpf` (cherry-pick list in
  `kernel/samsung/universal5433/bpf-backport-picked-commits.txt`; the last two of those commits, the utsname /
  kernel-version spoof, are also included as patches in `kernel/samsung/universal5433/bpf-utsname-from-apq8084/`).
  Then `git am patches/kernel/samsung/universal5433/000*.patch`. The `diagnostic-superseded/` folder is **not** part of this series.

---

## kernel/samsung/universal5433

Base: `f82aa9085561a94894caabfe57de1f521f12f3b0` (universal5433 `lineage-18.1`), then the 494-commit eBPF/BPF backport
(ends at `8cb5cdc0e66` "utsname: spoof kernel version for netbpfload"). Own commits on top, in apply order:

| # | Patch | Local commit | Purpose |
|---|---|---|---|
| 1 | `0001-trhpltexx-LOS20-kernel-prep.patch` | `de47352b0b3` | bpffs SELinux label + defconfig for LOS20 (BPF, CGROUP_BPF, BPF_JIT, version spoof 4.9.337, forced SELINUX_PERMISSIVE off) |
| 2 | `0002-trhpltexx-fix-eBPF-backport-build-on-3.10.27-Exynos-.patch` | `f1830f0ff68` | compile fixes for the eBPF backport on the 3.10.27 Exynos base |
| 3 | `0003-kbuild-pass-HOSTLDFLAGS-to-single-file-host-programs.patch` | `ade48727341` | kbuild: pass HOSTLDFLAGS to host programs (LOS20 lld host build) |
| 4 | `0004-kbuild-create-directory-for-make-O-dir-upstream-back.patch` | `b31e6b33bd2` | kbuild: create the `O=` output directory (LOS20 generated_kernel_includes) |
| 5 | `0005-exynos-pm_domains-don-t-power-off-unused-power-domai.patch` | `4264329b50d` | keep unused Exynos power domains on at late_initcall (fixes the imprecise external abort that killed init; tested on device as diag F) |
| 6 | `0006-BACKPORT-selinux-enable-genfscon-labeling-for-sysfs-.patch` | `098514d5749` | SELinux genfscon labeling for sysfs and pstore (so enforcing policy can manage sysfs nodes; lmkd / in-kernel LMK) |

Result: `098514d57497a47dd773d2543a9ece0ec11e60f3` (kernel in the r2 build).

### Diagnostic-only kernel commits (superseded) - do NOT apply

Folder: `kernel/samsung/universal5433/diagnostic-superseded/`

| File | Local commit | Status |
|---|---|---|
| `DIAG-F-4974c2d6442-exynos-pm_domains-dont-power-off-unused-domains.patch` | `4974c2d6442` (branch `diag-F-keep-pd-on`) | **DIAGNOSTIC, SUPERSEDED.** Same change as `0005` (`4264329b50d`, identical patch), which is the permanent version in the shipped kernel. Kept for the record only. |
| `DIAG-G-cee5ced26bf-unmask-async-aborts-in-kernel.patch` | `cee5ced26bf` (branch `diag-G-abort-catcher`; boot image sha256 `058b4654...`) | **DIAGNOSTIC, SUPERSEDED.** Unmasks asynchronous aborts in the kernel to locate the imprecise abort. Not in the shipped kernel. |

Both are based on `b31e6b33bd2` (after `0004`). Do not apply them on top of the main series: diag F duplicates `0005`.

## system/core

Base: `c0500ffe2cc283d61f1e3db1b2c979bfbd9beb8c` (LineageOS `lineage-20.0`).

| # | Patch | Local commit | Purpose |
|---|---|---|---|
| 1 | `0001-utils-Threads-Handle-empty-thread-names-from-univers.patch` | `f7d5c3d` | libutils: handle empty thread names (from universal5433_patches) |
| 2 | `0002-libprocessgroup-support-legacy-kernels-without-cgrou.patch` | `c159b25` | libprocessgroup: fall back to the cgroup v1 cpuacct hierarchy (`/acct`) and skip JoinCgroup on unmounted controllers (kernel 3.10 has no cgroup v2) |

Result: `c159b256c1e4433f67a325ee4b3b13a24ca680d9`.

## device/samsung/trelte-common

Base: `007fa9484ed246b2ed1c8633950075b9f27b1e74` (universal5433 `lineage-18.1`). Apply with `git am --keep-cr`.

| # | Patch | Local commit | Purpose |
|---|---|---|---|
| 1 | `0001-...vendorsetup-stop-fetching-applying-18..patch` | `d096460` | vendorsetup: stop fetching/applying 18.1 patches at envsetup |
| 2 | `0002-...LOS20-uplift-build-fixes.patch` | `5bbbc4b` | LOS20 uplift build fixes |
| 3 | `0003-...optional-permissive-cmdline-via-N910U_.patch` | `dcd846a` | optional permissive kernel cmdline via `N910U_SELINUX_PERMISSIVE` |
| 4 | `0004-...LOS20-build-fixes-voice-ALL_SCO-case-E.patch` | `589bfd0` | build fixes (voice ALL_SCO case, ELF copy files) + low-risk optimizations |
| 5 | `0005-...LOS20-sepolicy-use-LineageOS-samsung_s.patch` | `30b62c2` | LOS20 sepolicy: LineageOS samsung_slsi policy + device policy |
| 6 | `0006-...LOS20-drop-loggy-fingerprintd-camerase.patch` | `1e1ebf9` | drop stale services, binderized camera provider, gcc kernel, sepolicy dup cleanup |
| 7 | `0007-...LOS20-AOSP-wifi-HAL-libwifi-hal-bcm-in.patch` | `2ff5a5b` | AOSP wifi HAL instead of stale 1.0-legacy; power HAL AIDL light header |
| 8 | `0008-...drop-mqanelements-device-sets-5-A13-re.patch` | `d22a9f3` | drop duplicate `ro.ril.telephony.mqanelements` |
| 9 | `0009-trelte-common-LOS20-second-stage-fixes.patch` | `361136a` | vendor cgroups.json (cpuacct at `/acct`), gatekeeper software label, `ro.oem_unlock_supported` type |
| 10 | `0010-trelte-common-use-literal-path-for-vendor-sepolicy-d.patch` | `ec00d48` | literal path for `BOARD_VENDOR_SEPOLICY_DIRS` so the device file_contexts reach file_contexts.bin |
| 11 | `0011-trelte-common-drop-efs-duplicate-of-plat-file_contex.patch` | `400f12e` | drop `/efs` duplicate of platform file_contexts (checkfc) |
| 12 | `0012-trelte-common-LOS20-HAL-transports-bring-up-log-pers.patch` | `669f0ec` | declare audio/audio.effect/IR as hwbinder; **debug-only** persistent logcat (`persist.logd.logpersistd=logcatd`) |
| 13 | `0013-trelte-common-silence-sensorhub-blob-log-flood-log.t.patch` | `eb9556a` | `log.tag.Sensors=F` to silence the sensorhub blob log flood |

Result: `eb9556a348fbc73fba03d8502467328efb853a0a`.

**Debug-only:** patch `0012` enables logpersist (`persist.logd.logpersistd=logcatd`, all buffers, to `/data/misc/logd`)
for bring-up debugging. It must be removed before a final release.

## device/samsung/trhpltexx

Base: `d1e3d0224202c5d84815f2acf75a1fd296e96233` (universal5433 `lineage-18.1`).

| # | Patch | Local commit(s) | Purpose |
|---|---|---|---|
| 1 | `0001-trhpltexx-LOS20-uplift-drop-SamsungServiceMode-OTA-a.patch` | `f417088` | LOS20 uplift: drop SamsungServiceMode |
| 2 | `0002-trhpltexx-OTA-assert-trhpltexx-trhplte-only-drop-tre.patch` | `51d06aa` | OTA assert `trhpltexx,trhplte` only; N910U model guard |
| 3 | `0003-trhpltexx-move-releasetools.py-into-releasetools-TAR.patch` | `64a4d44` | move releasetools.py into `releasetools/` |
| 4 | `0004-trhpltexx-N910U-guard-fails-closed-if-the-model-cann.patch` | `6bb5bb5` + `1883c9e` + `c7b7cc5` (folded, see note) | N910U guard fails closed: if the model cannot be read, the install always aborts (E3005) |
| 5 | `0005-trhpltexx-installer-guard-replace-static-n910u_blche.patch` | `ad9605d` | guard helper is a POSIX sh script; checker failure reported as E3006; print detected source/value |
| 6 | `0006-trhpltexx-installer-guard-messages-ASCII-English-onl.patch` | `230a0e5` | on-screen guard messages ASCII English only |
| 7 | `0007-trhpltexx-use-literal-releasetools-path.patch` | `21bffce` | literal `TARGET_RELEASETOOLS_EXTENSIONS` path so every build includes the guard |

Result: `21bffce3df67940d54c12827c03e3bee77d4ee59`.

Note on `0004`: the local history has three intermediate commits between `0003` and `0005` (`6bb5bb5`, `1883c9e`,
`c7b7cc5`). They are deliberately published only as this one folded patch, which was already in this repo: an
intermediate version briefly had an override file for the guard, and the user wants that bypass to exist nowhere,
so those intermediate commits are not published separately. The folded `0004` gives the same result as the three
commits together. The guard is N910U-only and fail-closed, with no override.

## vendor/lineage

Base: `e855b46998626f60c437e3db091f009ba6ec4252` (LineageOS `lineage-20.0`).

| # | Patch | Local commit | Purpose |
|---|---|---|---|
| 1 | `0001-version-use-local-time-zone-for-LINEAGE_BUILD_DATE-N.patch` | `2578708` | stamp `LINEAGE_BUILD_DATE` in the builder's local time zone instead of UTC |

Result: `257870846e3af711cb277a37f9437c17585e54f3`.

## hardware/samsung_slsi/exynos

Base: `d2ca03b8870c849802595cb4d770baff4efa8a5f` (universal5433 `lineage-18.1`).

| # | Patch | Local commit | Purpose |
|---|---|---|---|
| 1 | `0001-libfimg4x-silence-Wunreachable-code-loop-increment-c.patch` | `192c89b` | silence a clang 14 warning |
| 2 | `0002-libhwcutils-hold-BufferFreeThread-in-sp-Android-13-R.patch` | `39613b2` | libhwcutils: hold `BufferFreeThread` in `sp<>` (A13 RefBase) - fixes composer@2.1-service SIGABRT `incStrongRequireStrong()` |

Result: `39613b20192f07a8ce1695f30cd8ad2f8edd4399`.

## hardware/interfaces

Base: `91fa300c9e17925cd9e6a422f2590eb475d695a0` (LineageOS `lineage-20.0`).

| # | Patch | Local commit | Purpose |
|---|---|---|---|
| 1 | `0001-audio-service-don-t-shrink-the-started-vndbinder-thr.patch` | `a907bfd` | audio service: don't shrink the already started vndbinder threadpool - fixes audio.service SIGABRT "Binder threadpool cannot be shrunk after starting" |

Result: `a907bfd524d2c9a644cffffcb4a59cd5d646f9b4`.

## hardware/samsung_slsi/exynos5433

Base: `3b561fdd4a125cb75930dfd99d30c701f675cd4a` (universal5433 `lineage-18.1`).

| # | Patch | Local commit | Purpose |
|---|---|---|---|
| 1 | `0001-mobicore-GP-client-copy-8-byte-TCI-header-without-tr.patch` | `62495a0` | mobicore GP client: copy the 8-byte TCI header without trailing NUL (fortify error) |

## hardware/lineage/interfaces

Base: `56bf43755bdc4045ec56b4c02eaaaf9894f91003` (LineageOS `lineage-20.0`).

| # | Patch | Local commit | Purpose |
|---|---|---|---|
| 1 | `0001-camera-device-1.0-legacy-include-fcntl.h.patch` | `b263ca6` | camera device@1.0-legacy: include `fcntl.h` |

## packages/modules/NetworkStack

Base: `f6272676a666dd6277b171105f10bd62f9ec9da7` (LineageOS 20.0 manifest).

| # | Patch | Local commit | Purpose |
|---|---|---|---|
| 1 | `0001-TcpSocketTracker-Opt-out-for-TCP-info-parsing-on-leg.patch` | `74add66` | TcpSocketTracker: opt out of TCP info parsing on legacy kernels (from universal5433_patches) |

---

## N910U installer guard

The N910U-only installer guard is in the `device/samsung/trhpltexx/` patches (`TARGET_OTA_ASSERT_DEVICE = trhpltexx,trhplte`
plus `releasetools/releasetools.py` and the POSIX sh helper `releasetools/n910u_blcheck.sh`, installed as
`install/bin/n910u_blcheck.sh`). It fails closed: if no model string can be read, the install always aborts (E3005).
A positively detected other model aborts with E3004; a checker that fails to run is reported as E3006.
All on-screen guard messages are ASCII English only. Patch `0007` makes sure every build includes the guard.

---

## test-only-r18 (2026-12-17): diagnostic test build - TEST ONLY

Separate single-purpose commits on top of the r17 trees. Each can be applied alone.

| Patch | Tree / local commit | What | Why (r17 log evidence) | Risk |
|---|---|---|---|---|
| `kernel/samsung/universal5433/test-only-r18/0001-Revert-cypress-touchkey-r16-TEST-ONLY-disable-capaci.patch` | kernel `d75df6c202d` | Revert R16TK (`405f2899333`): touchkeys (back/recent) and their LED on again | User request "返回鍵和燈開啟"; r16+r17 showed R16TK does not stop the freeze (3 of 5 boots froze with it) | Low: returns to the r15 state. R17KD touch HAL stays (no change when the node exists) |
| `device/samsung/trelte-common/test-only-r18/0001-trelte-common-libshim_gpsd-provide-SensorManager-cre.patch` | trelte-common `9de0939` | libshim_gpsd exports the old `SensorManager::createEventQueue(String8,int)` and forwards to the A13 3-argument version | `CANNOT LINK EXECUTABLE "/vendor/bin/gpsd": cannot locate symbol "_ZN7android13SensorManager16createEventQueueENS_7String8Ei"`, gpsd restarted every 5 s | Low/medium: gpsd will actually run (GPS chip power, /dev/bbd_*) |
| `device/samsung/trelte-common/test-only-r18/0002-trelte-common-let-vendor_init-create-data-system-gps.patch` | trelte-common `631a179` | vendor_init may create /data/system/gps (+ symlinks); stop chmod/chown of /data/system | `mkdir /data/system/gps ... failed: Permission denied`; `lhd: LHD Daemon Process is already running` (lock file ENOENT), lhd exit 255 every 5 s | Medium: lhd will really start (BCM477x hub patch download via /dev/bbd_patch). Userdebug only rule |

GPS needs both trelte-common patches. Kept the test bits: heartbeat (R11HB/R12HB), R17KD, boot animation on.

r18 content, chosen by the user ("r18 恢復返回鍵和燈，加上 GPS 修正"): the three patches above together.
Kernel = r17 kernel + touchkey revert. Device tree = r17 tree (boot animation on) + both GPS fixes.
Kept: R17KD touch HAL (hardware/samsung f48e814), heartbeat R11HB/R12HB/R12HBT, boot animation on.

| `device/samsung/trelte-common/test-only-r18/0003-trelte-common-libshim_gpsd-export-the-old-createEven.patch` | trelte-common `c02686f` | Build fix for 0001: the first r18 build failed with `-Werror,-Wreturn-type-c-linkage` (extern "C" function returning `sp<>`). The shim now has C++ linkage and gets the old symbol name through an asm `.globl`/`.set` alias | build failure | none |

Built as `lineage-20.0-20261217-UNOFFICIAL-r6-trhpltexx-enforcing.zip` (kernel #37). Not uploaded.

## Previous version of this README (repo commit b61d85f, kept for reference)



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
