# SELinux notes — N910U (trhpltexx) LineageOS 20

## Two zips
| Zip | Kernel cmdline in boot.img | Meaning |
|---|---|---|
| `...-enforcing.zip` (main) | `buildvariant=userdebug` | SELinux **enforcing** for Android itself |
| `...-permissive.zip` (fallback) | `androidboot.selinux=permissive buildvariant=userdebug` | whole system permissive |

Build the fallback with `N910U_SELINUX_PERMISSIVE=true ./build.sh` (device/samsung/trelte-common/BoardConfigCommon.mk).
The ananjaser 18.1 kernel forced permissive with `CONFIG_SECURITY_SELINUX_PERMISSIVE=y`; this port turns that off,
so only the cmdline decides.

## Policy sources
- LineageOS `device/samsung_slsi/sepolicy` (branch lineage-20), `BOARD_SEPOLICY_TEE_FLAVOR := mobicore` (legacy, shipping API 19).
- Device policy: `device/samsung/trelte-common/sepolicy-los20/vendor/` (new). The old Oreo policy in
  `trelte-common/sepolicy/` is kept only for reference (it was disabled in 18.1).

## Device policy content
- file_contexts: Samsung blob binaries under `/system/vendor` (cbd in `bin/hw`, gpsd, lhd, argosd, macloader, modemloader,
  wifiloader, Audioloader, sensorhubservice, vcsFPService, lpm), universal5433 HAL services, device nodes, `/efs` (Note 4 mounts EFS at `/efs`).
- device.te: new domains modemloader, wifiloader, audioloader, sensorhubservice, vcs, lpm.
- permissive.te: scoped `permissive` for Samsung blob daemons and vendor HAL domains:
  cbd, rild, gpsd, lhd, argosd, macloader, tee, modemloader, wifiloader, audioloader, sensorhubservice, vcs, lpm,
  hal_audio/bluetooth/camera/fingerprint/gnss/graphics_allocator/graphics_composer/health/ir/light/power/sensors/wifi/wifi_supplicant/wifi_hostapd,
  lineage livedisplay/fastcharge/touch, mediacodec.

## Why scoped permissive domains
- The blob daemons and 18.1-era HALs have unknown sysfs/dev access patterns.
- The 3.10 kernel cannot label sysfs per path with genfscon, so sysfs-heavy HALs would hit denials.
- The Android framework, apps, zygote, init, vold and netd stay enforcing.

## How to tighten later
1. `adb logcat -b all | grep "avc: *denied"` (or `adb shell dmesg | grep avc`) after a full session.
2. Add the needed allow rules / labels.
3. Remove the domain's line from `permissive.te`.

## If something is broken in enforcing
- Temporarily: `adb root && adb shell setenforce 0` (back to enforcing after reboot).
- If it does not boot: flash the permissive fallback zip.
