# N910U (trhpltexx, Exynos 5433) LineageOS 20 port — notes
Started 2026-12-09 (Asia/Taipei). Sources rule: ONLY ananjaser1211 (github.com/universal5433 org) trees + official LineageOS lineage-20.0.
NOT used: Lucaa1, salih4187, meronmert1.

## Layout
- src: /workspace/n910u-src (repo lineage-20.0, depth=1)
- out: /var/tmp/n910u-out
- staging clones of universal5433 trees (lineage-18.1, full history): /workspace/n910u-port/trees/<path>
- ref clones: /workspace/n910u-port/ref (local_manifests, universal5433_patches, ...)
- sync: /workspace/n910u-port/sync.sh -> sync2.log

## Source map (universal5433/local_manifests lineage-18.1 trhpltexx.xml)
device/samsung/trelte-common, device/samsung/trhpltexx, kernel/samsung/universal5433, vendor/samsung (proprietary_vendor_samsung),
hardware/samsung_slsi/{exynos5433,exynos,exynos5,openmax} (universal5433), hardware/samsung (LineageOS, -> lineage-20.0)

## Log
### 2026-12-09 ~09:40 (UTC+8)
- Sync resumed (sync.sh -j6, log n910u-port/sync2.log).
- Trees cloned to n910u-port/trees (universal5433 org = ananjaser1211, branch lineage-18.1). N910U modem per tree = BOARD_MODEM_TYPE xmm7260 + cbd + libsec-ril (tree), not Shannon.
- KERNEL (trees/kernel/samsung/universal5433, branch los20-n910u, base f82aa908556 lineage-18.1, 3.10.27):
  * cherry-picked apq8084/android_kernel_samsung_apq8084 bpf branch commits 5..498 (generic eBPF/cgroup-bpf/ARM JIT/utsname spoof backport
    by Nicholas Magill / Yaroslav Zviezda et al; skipped apq-only treewide Knox/debug removal + apq defconfig) with `-X theirs`
    -> list: n910u-port/bpf-pick.txt, done: bpf-done.txt, script pick.sh. All 494 applied w/o manual conflict; compile-fix next.
  * commit de47352b0b3: bpffs SE_SBGENFS + defconfig (BPF, CGROUP_BPF, BPF_JIT, cls/act bpf, xt_bpf/owner, spoof 4.9.337,
    CONFIG_SECURITY_SELINUX_PERMISSIVE off – ananjaser kernel forced permissive; now cmdline decides)
  * standalone kernel build: n910u-port/kbuild.sh (O=/var/tmp/n910u-kout, gcc4.9 /workspace/note4-port/gcc-arm) -> kbuild*.log
### 2026-12-09 ~11:00 (UTC+8)
- Sync COMPLETE. Space savers: .repo/local_manifests/n910u.xml removes prebuilts/remoteexecution-client + kernel/prebuilts/* (GKI). /workspace ~26G free after.
  (prebuilts/kernel-build-tools re-synced after accidental object deletion.)
- Kernel compiles standalone (kbuild8 KBUILD_EXIT=0). Commit f1830f0ff68 = compile fixes (see commit msg). Kernel moved to src/kernel/samsung/universal5433.
- Trees moved into src, each on branch los20-n910u (base: trelte-common 007fa94, trhpltexx d1e3d02, vendor/samsung c57bfa93,
  slsi exynos d2ca03b / exynos5 a66af5a / exynos5433 3b561fd / openmax 255eb8a). hardware/samsung = LineageOS lineage-20 (65fcb7b).
- Applied from universal5433_patches: NetworkStack TcpSocketTracker legacy opt-out (74add66), libutils empty thread names (f7d5c3d).
  NOT applied: signature spoofing, attestation hooks, stylus palm rejection (fuzzy). trelte-common/vendorsetup.sh neutered (no git clone on envsetup).
- Build scripts: n910u-port/env.sh, build.sh (lunch lineage_trhpltexx-userdebug, JOBS=4, NINJA -k 0), logs build*.log
### 2026-12-09 ~10:00 (UTC+8) – kati passes (build9), full bacon started (build10.log, -k 0, j4)
- trelte-common 5bbbc4b "LOS20 uplift (build fixes)" – see commit msg (power w/o lineage power, AIDL light/clearkey, BT audio HAL, removed dup modules).
- trelte-common: permissive only with env N910U_SELINUX_PERMISSIVE=true (adds androidboot.selinux=permissive). Default = enforcing.
- trhpltexx: TARGET_OTA_ASSERT_DEVICE := trhpltexx,trhplte,treltexx,trelte (ananjaser had restricted to trhpltexx in d1e3d02 because
  N910C owners flashed it – warn user!).
- TODO: device sepolicy (trelte-common/sepolicy is old Oreo policy and was DISABLED in 18.1 -> 18.1 ran permissive-only kernel).
- Use n910u-port/wait.sh LOG SECS to wait for BUILD_EXIT.

## 2026-12-09 ~10:10 (UTC+8) sepolicy + kernel toolchain
- build10 (bacon -k0 j4) failures: non-ELF prebuilt checks (fixed with BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES), mobicore strcpy, voice.c, and KERNEL_OBJ/.config:
  - LOS20 kernel.mk defaults to clang+LLVM; 3.10 Samsung kernel needs gcc → `TARGET_KERNEL_CLANG_COMPILE := false` (uses prebuilts/gcc arm-linux-androideabi-4.9).
  - host fixdep link failed (no system ld in build PATH): kernel commit ade48727341 passes HOSTLDFLAGS (-fuse-ld=lld) to single-file host progs (generic kbuild backport).
- SELinux: BoardConfigCommon now includes LineageOS device/samsung_slsi/sepolicy (lineage-20, mobicore) + trelte-common/sepolicy-los20/vendor:
  - file_contexts for /system/vendor blobs (cbd in bin/hw, gpsd, lhd, argosd, macloader, modemloader, wifiloader, Audioloader, sensorhubservice, vcsFPService, lpm), universal5433 HAL services, dev nodes, /efs (Note 4 mounts /efs).
  - new domains (device.te), scoped `permissive` for blob daemons and vendor HAL domains (permissive.te). Framework/apps/init/vold/netd/zygote stay enforcing.
  - kernel 3.10 can't genfs-label sysfs per path → sysfs-heavy HALs are in the permissive list.
  - Revert/tighten: drop lines in permissive.te after collecting avc logs.
- sepolicy test build in separate OUT_DIR /var/tmp/n910u-out-sep (sepbuild.sh, sep*.log).

## 10:15–10:52 (UTC+8)
- kernel b31e6b33bd2: kbuild create O= dir (upstream backport) for LOS20 generated_kernel_includes (sbox headers_install).
- trelte-common 1e1ebf9: removed loggy service (logcat -b all + kmsg to /cache forever at every boot → battery/IO drain), dead fingerprintd service, cameraserver override (A13 dup); camera provider now binderized (android.hardware.camera.provider@2.4-service, hal_camera_default); /dev/video20 group camera.
- exynos 192c89b: libfimg4x -Wno-unreachable-code-loop-increment.
- Kernel builds with LOS20 flags + prebuilt gcc 4.9 (test in /var/tmp/n910u-ktest, zImage OK).
- builds: build11 → build12 → build13 (restarted for kati changes).
- Power-off drain: modem_shutdown() (modem_v1) and sec_power_off present; no code cause found; loggy removal helps runtime drain only.

## 11:06–11:42 (UTC+8)
- trelte-common 2ff5a5b: wifi HAL → AOSP android.hardware.wifi@1.0-service (1.6, libwifi-hal-bcm; kernel bcmdhd has wl_cfgvendor). LineageOS 1.0-legacy service doesn't compile on A13 (stale wifi_hal enums, NAN macro clash). power HAL include → hardware/samsung/aidl/light/include.
- hardware/lineage/interfaces b263ca6 (branch los20-n910u): camera device@1.0-legacy include fcntl.h.
- build14 running (started 11:06), 52% of 44844 at 11:42, no FAILED yet. / has 57G free, /workspace 26G.
- After success: ./finalize.sh enforcing ; then N910U_SELINUX_PERMISSIVE=true ./build.sh → ./finalize.sh permissive. Artifacts: /workspace/n910u-port/artifacts.
- 12:22 build14 at 97%, no failures
- 12:32 freed /var/tmp sep/ktest/kout (~12G); build14 99%
- 12:33 build14 failed only on dup prop ro.ril.telephony.mqanelements (5 vs 6); removed common one; build15 started
- 12:38 build15 OK → artifacts/*-enforcing.zip. Starting permissive build16 (N910U_SELINUX_PERMISSIVE=true)
- 12:42 build16 (permissive, cmdline androidboot.selinux=permissive) OK → artifacts/*-permissive.zip. DONE.
- 13:07 N910U guard: trhpltexx commit 51d06aa+: assert trhpltexx,trhplte only + releasetools FullOTA_Assertions runs static /tmp/n910u_blcheck (checks ro.bootloader, ro.boot.bootloader, cmdline androidboot.bootloader, /efs/imei/mps_code*). Repackaged old E/P zips (same system/boot payloads, backuptool kept), re-signed testkey whole-file (verified). Old zips in artifacts/superseded-before-n910u-guard.
- 13:50 trhpltexx 6bb5bb5: guard fail-closed. checker exit 0 = N910U, 10 = other N910 model, 20 = unknown. releasetools stores run_program result (waitpid status = exit<<8: 2560/5120) in /tmp/n910u_blcheck.result; result 5120 -> abort E3005 (EN+zh-Hant, no bypass), else abort E3004. /efs mounted ro if not mounted, unmounted after.
  Repackaged both zips (script+checker only), signed testkey, signature OK, metadata.pb OK. New sha256 E 103c2b64..., P 446177a9...
- 20:15 trhpltexx: user asked to remove the bypass from the fail-closed guard; removed from checker + releasetools, unknown -> abort E3005 always: "Could not read the model of this device. The installation was stopped to protect the modem. Please check that your trhpltexx TWRP is up to date." (+zh-Hant). Repackaged both zips (script+checker only), signed testkey. sha256 E 7fbb83f4..., P db4cd578...
- 21:10 Real-device test (TWRP-3.7.0_9-trhpltexx-20221231): enforcing zip aborted with E3004 "not N910U", although ro.bootloader and cmdline androidboot.bootloader = N910UXXS2DQG6. Cause (inferred): run_program returned something other than 0/2560/5120 (e.g. 256 = execv failed), and the old edify catch-all mapped every other value to E3004. Fix: trhpltexx ad9605d replaces the static binary with POSIX sh script releasetools/n910u_blcheck.sh (run via /sbin/sh, fallback /system/bin/sh on status 256), writes detected source/value to /tmp/n910u_blcheck.info and ui_prints it; only 2560 -> E3004, 5120 -> E3005, anything else -> E3006 "Model check program failed to run (status X)". 230a0e5: all on-screen guard messages ASCII English only (TWRP font has no CJK glyphs).
  Repackaged both zips (updater-script + install/bin only), testkey whole-file signed, verified. sha256 E e915477e..., P 71e4b677...
