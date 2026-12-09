# Scripts
- `sync.sh` – repo sync (from LineageOS lineage-20.0 + manifest/n910u.xml + manifest/universal5433-lineage-18.1-trhpltexx.xml)
- `env.sh` – sets OUT_DIR=/var/tmp/n910u-out and runs envsetup
- `build.sh` – low-priority `m bacon` for `lineage_trhpltexx-userdebug`. Permissive fallback: `N910U_SELINUX_PERMISSIVE=true ./build.sh`
- `kbuild.sh` – standalone kernel build
- `sepbuild.sh` – sepolicy-only build in a separate OUT_DIR
- `pick.sh` – cherry-pick helper for the BPF backport
- `wait.sh` / `poll.sh` – wait for BUILD_EXIT / failures
- `finalize.sh` – copy the zip + boot.img to artifacts with a suffix and sha256
- `selinux-audit/` – static checks for services/init files without an SELinux domain
