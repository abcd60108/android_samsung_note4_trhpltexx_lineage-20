# Samsung Galaxy Note 4 SM-N910U (trhpltexx) – 非官方 LineageOS 20 (Android 13)

> 🎉 **實機已成功開機進入 LineageOS 20 系統！**
> 本移植版自 **r31**（2026-12-28）起已於 SM-N910U 實機完整開機完成（`sys.boot_completed=1`，進入設定精靈／系統畫面，全程零崩潰、零看門狗重開）。目前仍為開發測試階段（最新已發布測試版：**`v20.0-20261229-trhpltexx-r37`**（新 r37，實機可開機，但相機列表為 0）；r38 已在本機做好，尚未上傳；可正常開機的版本為 **`v20.0-20261229-trhpltexx-r36`**；舊 r37／舊 r38（已刪除）的 GitHub 發布已應使用者要求移除），刷機仍有風險，請務必先完整備份（**一定要包含 EFS**）。

> 🛑 **只適用 SM-N910U。請勿刷在 N910C（或其他 N910 機型）上，會把通訊弄壞。**
> 安裝程式會檢查兩件事：
> 1. 裝置代號必須是 `trhpltexx` 或 `trhplte`（已拿掉 `treltexx` / `trelte`）。
> 2. 三星 bootloader 字串必須以 `N910U` 開頭（依序檢查 `ro.bootloader`、`ro.boot.bootloader`、核心命令列的 `androidboot.bootloader=`、`/efs/imei/mps_code*`）。
>    如果確認是其他機型（例如 N910C），安裝會中止並顯示「This build is for SM-N910U (trhpltexx) only」。
>    讀 `/efs` 時如果它沒有掛載，安裝程式會以唯讀方式掛載，讀完再卸載。
>
> **讀不到型號時也會中止（fail-closed），沒有任何略過的方法。** 如果以上來源都讀不到型號，安裝會中止並顯示
> 「Could not read the model of this device. The installation was stopped to protect the modem.」（無法讀取這台裝置的型號，為了保護數據機，已停止安裝）。
> 遇到這個訊息，請確認你使用的是**最新的 trhpltexx TWRP**。
>
> **更新：型號檢查改用 shell 腳本，並新增 E3006。**
> - 型號檢查從靜態程式 `n910u_blcheck` 改成 POSIX sh 腳本 `install/bin/n910u_blcheck.sh`，由 TWRP 的 `/sbin/sh` 執行（找不到時改用 `/system/bin/sh`）。讀取來源和順序不變。
> - 安裝畫面會先顯示一行讀到的型號和來源，例如 `Model check: detected N910U from ro.bootloader: N910UXXS2DQG6`。
> - 錯誤碼：
>   - `E3004`：確認是其他 N910 機型。
>   - `E3005`：所有來源都讀不到型號。
>   - `E3006: Model check program failed to run (status X)`：檢查程式本身沒有執行成功（無法啟動或當掉）。這**不代表**手機是其他機型。
> - 三種情況都會停止安裝（fail-closed），沒有略過的方法。
> - TWRP 的字型沒有中文字，所以安裝畫面上的所有訊息都只用英文（ASCII）。

## 這是什麼
- 目標機型：Samsung Galaxy Note 4 **SM-N910U**（Exynos 5433 / universal5433，3GB RAM，代號 `trhpltexx`）。
- 系統：LineageOS 20.0 = Android 13（TQ3A.230901.001），userdebug，ARM **32 位元**，test-keys 簽章。
- 核心：Linux 3.10.27，以 ananjaser1211 的 18.1 核心為底，加上通用的 eBPF 回溯移植（apq8084 `bpf` 分支）。

## 下載
請到 [Releases](../../releases) 下載最新測試版 **`v20.0-20261229-trhpltexx-r34`**（pre-release，核心 `#53`；修正 Wi-Fi 取得 IP 所需的 `IFA_FLAGS` 通知，並啟用 Android 13 標準藍牙設定檔；完整保留 r33 的 MFC `-ENODEV` 繞過、4 顆小核及其他設定）：

| 檔案 | 說明 |
|---|---|
| `lineage-20.0-20261229-UNOFFICIAL-r2-trhpltexx-permissive.zip` | **最新完整測試安裝包**（SELinux permissive，含 N910U 專用防呆檢查；TWRP 刷機時「Zip signature verification」維持預設不勾選） |
| `boot-r34-permissive.img` | 對應的 r34 核心 `boot` 映像，ramdisk 內含藍牙設定檔屬性（已刷過 r30/r31/r32/r33 者可直接於 TWRP 用 Install Image 刷入 Boot 分區） |
| `SHA256SUMS-20261229-r2` | SHA256 校驗碼 |

校驗（下載後用 `sha256sum 檔名` 比對）：
```
4b95eb710e468856491e3c3ae0cdbba5c54dc11a31f3aeb0941afbb30a5ca2d8  lineage-20.0-20261229-UNOFFICIAL-r2-trhpltexx-permissive.zip
0a62015bb1358271c25a3b654bee589169506d35aeedf292ef3c811eaa05f514  boot-r34-permissive.img
```

### r35 測試包（已發布：`v20.0-20261229-trhpltexx-r35`）
修正內容在 system 中，**必須刷完整 ZIP**，只刷 boot 無法套用。

| 檔案 | 說明 |
|---|---|
| `lineage-20.0-20261229-UNOFFICIAL-r3-trhpltexx-permissive.zip` | r35 完整測試安裝包：修正藍牙音訊 HAL，並在開機完成後啟動數據機 |
| `SHA256SUMS-20261229-r3` | r35 SHA256 校驗碼 |

```
37ce2e01b1181956c96d35e8fac3e4c9095a518c6c15c472b4948ae41bb4fc1a  lineage-20.0-20261229-UNOFFICIAL-r3-trhpltexx-permissive.zip
```

### r36 測試包（已發布：`v20.0-20261229-trhpltexx-r36`）
在 r35 基礎上僅更新 `/system/lib/libcameraservice.so`，**必須刷完整 ZIP**，只刷 boot 無法套用。

| 檔案 | 說明 |
|---|---|
| `lineage-20.0-20261229-UNOFFICIAL-r4-trhpltexx-permissive.zip` | r36 完整測試安裝包：於 `libcameraservice` 補回 Camera HAL1（`device@1.0`）支援 |
| `SHA256SUMS-20261229-r4` | r36 SHA256 校驗碼 |

```
f8cce84be5cdc539d401dab07d1f41d8b1bc1b1f54b3b5ed050dd2d36f164796  lineage-20.0-20261229-UNOFFICIAL-r4-trhpltexx-permissive.zip
```

### r37 測試包（已發布：`v20.0-20261229-trhpltexx-r37`，新 r37）
版本編號從 r37 重新開始。此版本以核心 `#53`（不含舊 r38 的 `R38CAM1`）為基礎，核心 `#55` 採方向 1：僅放行相機三個電源域 `pd-cam1`/`pd-cam0`/`pd-isp` 走原廠 Runtime PM 流程。核心日誌標記保留原本的 `R39PDCAM` 名稱。系統映像 = r36 + 相機服務的 `media graphics` 群組。**必須刷完整 ZIP**。若卡住或重開，請先在 TWRP 擷取日誌，再刷回 **r36** 完整包；下一次測試編號為 **r38**。

| 檔案 | 說明 |
|---|---|
| `lineage-20.0-20261229-UNOFFICIAL-r7-trhpltexx-permissive.zip` | r37 完整測試安裝包：r36 系統映像 + 相機群組權限 + 核心 `#55`（`R39PDCAM`） |
| `boot-r37-permissive.img` | 對應的 r37 核心 `#55` `boot` 映像（ramdisk 與 r34–r36 一致） |
| `SHA256SUMS-20261229-r7` | r37 SHA256 校驗碼 |

```
5916546601043409289d3e6cd289ecaa1a4e60aabafb02ad4ed6772e453393ce  boot-r37-permissive.img
b3de7f01bf0d464702929ba58fa4b6d79cc761bec7c2dace5b4e35c06f94598d  lineage-20.0-20261229-UNOFFICIAL-r7-trhpltexx-permissive.zip
```


### r38 測試包（已發布：`v20.0-20261229-trhpltexx-r38`）
以新 r37 為基礎，只更新 /system/lib/libcameraservice.so。核心不動，boot.img 與新 r37（核心 #55，R39PDCAM）完全相同。**必須刷完整 ZIP**。預定標籤 v20.0-20261229-trhpltexx-r38。若卡住或重開，請先在 TWRP 擷取日誌，再刷回 **r36** 完整包。

| 檔案 | 說明 |
|---|---|
| lineage-20.0-20261229-UNOFFICIAL-r8-trhpltexx-permissive.zip | r38 完整測試安裝包：新 r37 系統映像 + 放寬 HAL1 device@1.0 查找；boot 與新 r37 相同 |
| SHA256SUMS-20261229-r8 | r38 SHA256 校驗碼 |

```
81a1469e87bbdef69d71c183f64226a1cd1198cda508354e401b6af75b8e91e3  lineage-20.0-20261229-UNOFFICIAL-r8-trhpltexx-permissive.zip
```

### r39 測試包（已發布：`v20.0-20261229-trhpltexx-r39`）
以 r38 為基礎，只更新 `/system/lib/libcameraservice.so`（於 `HidlDeviceInfo1` 實作最小化 `getCameraCharacteristics`，回傳 `FLASH_INFO_AVAILABLE`、`LENS_FACING`、`SENSOR_ORIENTATION`、`INFO_SUPPORTED_HARDWARE_LEVEL=LEGACY`，修復快速設定手電筒 `FlashlightController` 因 `-38` 無法初始化的問題；不改動核心、`boot.img` 與 `n910u_blcheck.sh`）。**必須刷完整 ZIP**。預定標籤 `v20.0-20261229-trhpltexx-r39`。若異常請先在 TWRP 擷取日誌，再刷回 **r38** 完整包。

| 檔案 | 說明 |
|---|---|
| `lineage-20.0-20261229-UNOFFICIAL-r9-trhpltexx-permissive.zip` | r39 完整測試安裝包：r38 系統映像 + HAL1 手電筒修正；`boot.img` 與 r38 相同 |
| `SHA256SUMS-20261229-r9` | r39 SHA256 校驗碼 |

```
be0c97dafa37576dbc27a676d11f54bfea629c379f26a7b30271cf7d8dd33214  lineage-20.0-20261229-UNOFFICIAL-r9-trhpltexx-permissive.zip
```

### r40 測試包（已發布：`v20.0-20261229-trhpltexx-r40`）
以 r39 為基礎，完整移植 Camera2-over-HAL1 舊版轉接層（`android.hardware.camera2.legacy`，22 支 Java 類別 + `libandroid_runtime.so` 原生 JNI + `CameraManager`/`Camera`/`SurfaceUtils` 轉接 + `frameworks/av` `connectLegacy`），重建 `framework.jar`、`boot-framework.{art,oat,vdex}`（及相依 `boot-*` 映像）、`services.{jar,art,odex}`、`libandroid_runtime.so`、`libcamera_client.so`、`libcameraservice.so`，以修復原廠內建 Aperture 相機（同時完整保留並由 `LegacyMetadataMapper` 接手 r39 的手電筒特性查詢）。另於 `/system/build.prop` 預設啟用 `logcatd` 永久記錄（`persist.logd.logpersistd=logcatd`、`buffer=all`、`size=64`），方便追蹤偶發按返回鍵重開問題。核心不動，`boot.img` 與 r37–r39（核心 `#55`，`R39PDCAM`）完全相同。**必須刷完整 ZIP**。預定標籤 `v20.0-20261229-trhpltexx-r40`。若異常請先在 TWRP 擷取日誌，再刷回 **r39** 或 **r36** 完整包。

| 檔案 | 說明 |
|---|---|
| `lineage-20.0-20261229-UNOFFICIAL-r10-trhpltexx-permissive.zip` | r40 完整測試安裝包：Camera2-over-HAL1 轉接層（修復內建 Aperture）+ 預設啟用永久 `logcatd`；`boot.img` 與 r39 相同 |
| `SHA256SUMS-20261229-r10` | r40 SHA256 校驗碼 |

```
2b42b6cebf045814d4b690cbbd4e9b78ea3589434baaf6fd7e7a802f4ee438c4  lineage-20.0-20261229-UNOFFICIAL-r10-trhpltexx-permissive.zip
```

### r41 測試包（已發布： `v20.0-20261230-trhpltexx-r41`）
以 r40 為基礎，修正下拉快速設定手電筒。r40 實機記錄顯示：按下快速設定手電筒時，相機 provider（以 `cameraserver` 身分執行，附屬群組為 audio、camera、input、drmrpc、media、graphics）已經呼叫原廠 `HAL_set_torch_mode`，但它用 `fopen(..., "w+")` 開啟 `/sys/class/camera/flash/rear_torch_flash` 失敗。該節點由 init 設為 `media:system`、權限 0664，`cameraserver` 既不是擁有者 media，也不屬於群組 system，因此沒有寫入權限。原廠 HAL 開檔失敗後回傳 `-ENOSYS`，相機服務回報「Camera "0" has no flashlight」，SystemUI 沒有接住 `IllegalArgumentException` 而當掉，畫面因此黑掉。

修正：在 `/vendor/etc/init/hw/init.universal5433.rc` 的 `on post-fs-data` 中，於原本的 `chown media system` 之後加上 `chgrp media` 與 `chmod 0664`，讓屬於 media 群組的相機 provider 可以寫入該節點。沒有修改 frameworks/av：記錄證明 provider 的 `setTorchMode` 路徑本來就有被呼叫，問題在節點權限。沒有修改 SystemUI。r40 的相機、轉接層、永久 logcat 與核心 #55 都保持不變，`boot.img` 與 r40 完全相同。與 r40 相比，系統映像只有這一個 init rc 檔不同。**必須刷完整 ZIP**。尚未實機測試。若異常請先在 TWRP 擷取日誌，再刷回 **r40**、**r39** 或 **r36** 完整包。

| 檔案 | 說明 |
|---|---|
| `lineage-20.0-20261230-UNOFFICIAL-trhpltexx-permissive.zip` | r41 完整測試安裝包：讓相機 provider 能寫入後鏡頭手電筒節點；`boot.img` 與 r40 相同 |
| `SHA256SUMS-20261230` | r41 SHA256 校驗碼 |

修補檔：`patches/device/samsung/trelte-common/test-only-r41/`

```
7764fd4738b0d0300a5bb251ba13b7727c9d3a4af332035907cab0d6344c9d71  lineage-20.0-20261230-UNOFFICIAL-trhpltexx-permissive.zip
```

### r41 test build (released: `v20.0-20261230-trhpltexx-r41`)
Based on r40, this fixes the Quick Settings flashlight. The r40 on-device logs show that when the Quick Settings flashlight is tapped, the camera provider (running as `cameraserver`, supplementary groups audio, camera, input, drmrpc, media, graphics) does call the vendor `HAL_set_torch_mode`, but its `fopen(..., "w+")` of `/sys/class/camera/flash/rear_torch_flash` fails. Init sets that node to `media:system` with mode 0664, and `cameraserver` is neither the owner (media) nor in the group (system), so it has no write permission. The vendor HAL returns `-ENOSYS`, the camera service reports that Camera 0 has no flashlight, and SystemUI crashes on the uncaught `IllegalArgumentException`, which blacks out the screen.

Fix: in `on post-fs-data` of `/vendor/etc/init/hw/init.universal5433.rc`, add `chgrp media` and `chmod 0664` after the existing `chown media system`, so the camera provider, which is in the media group, can write the node. frameworks/av was not changed: the logs prove the provider `setTorchMode` path is already used, and the problem is the node permission. SystemUI was not changed. The r40 camera, shim, persistent logcat and kernel #55 are unchanged, and `boot.img` is identical to r40. Compared with r40, only this one init rc file differs in the system image. **Flash the full ZIP.** Not yet tested on the device. If something goes wrong, capture logs in TWRP first, then flash the full **r40**, **r39** or **r36** package.

Patch: `patches/device/samsung/trelte-common/test-only-r41/`

### r42 測試包（已發布： `v20.0-20261230-trhpltexx-r42`）
以 r41 為基礎，修正在 r41 實機測試中失敗的快速設定手電筒。r41 使用了 Android init 不支援的 `chgrp`，開機時記錄為 `Invalid keyword 'chgrp'`，因此權限沒有變更；相機提供者仍無法開啟 `/sys/class/camera/flash/rear_torch_flash`，SystemUI 再次當掉。

r42 在 `on post-fs-data` 中刪除無效的 `chgrp`，改用 `chown media media /sys/class/camera/flash/rear_torch_flash` 和 `chmod 0664 /sys/class/camera/flash/rear_torch_flash`。相機提供者本身屬於 `media` 群組。核心 #55 和 `boot.img` 不變。與 r41 相比，系統中只有 `/vendor/etc/init/hw/init.universal5433.rc` 不同。**必須刷完整 ZIP**。r42 尚未經實機測試。若有異常，請先在 TWRP 擷取日誌，再刷回 **r40**、**r39** 或 **r36**。

| 檔案 | 說明 |
|---|---|
| `lineage-20.0-20261230-UNOFFICIAL-r2-trhpltexx-permissive.zip` | r42 完整測試安裝包：修正手電筒節點的 init 權限指令 |
| `SHA256SUMS-20261230-r2` | r42 SHA256 校驗碼 |

修補檔：`patches/device/samsung/trelte-common/test-only-r42/`。已套用 r41 的 rc 請用 `0001-trelte-common-r42-fix-torch-permissions-from-r41.patch`；r40 或其他尚未套用 r41 rc 修改的原始碼請改用 `0001-alt-trelte-common-r42-fix-torch-permissions-from-r40-source.patch`，兩者擇一。

### r42 test build (released: `v20.0-20261230-trhpltexx-r42`)
Based on r41, this fixes the Quick Settings flashlight, which failed in the r41 on-device test. r41 used `chgrp`, which Android init does not support; the boot log recorded `Invalid keyword 'chgrp'`, so the permissions never changed. The camera provider still could not open `/sys/class/camera/flash/rear_torch_flash`, and SystemUI crashed again.

In `on post-fs-data`, r42 removes the invalid `chgrp` and uses `chown media media /sys/class/camera/flash/rear_torch_flash` and `chmod 0664 /sys/class/camera/flash/rear_torch_flash`. The camera provider itself belongs to the `media` group. Kernel #55 and `boot.img` are unchanged. Compared with r41, only `/vendor/etc/init/hw/init.universal5433.rc` differs in the system. **Flash the full ZIP.** r42 has not yet been tested on the device. If anything goes wrong, capture logs in TWRP first, then flash **r40**, **r39**, or **r36**.

| File | Description |
|---|---|
| `lineage-20.0-20261230-UNOFFICIAL-r2-trhpltexx-permissive.zip` | r42 full test installation package: fixes the init permission commands for the flashlight node |
| `SHA256SUMS-20261230-r2` | r42 SHA256 checksum |

Patches: `patches/device/samsung/trelte-common/test-only-r42/`. If the r41 rc change is already applied, use `0001-trelte-common-r42-fix-torch-permissions-from-r41.patch`; for r40 or any other source tree without the r41 rc change, use `0001-alt-trelte-common-r42-fix-torch-permissions-from-r40-source.patch` instead. Use only one of the two.

### r43 測試包（已發布：`v20.0-20261230-trhpltexx-r43`）
以 r42 為基礎，包含兩項可獨立隔離或回退的穩定性優先改動（**不啟用大核 `cpu4–7`**，`R30CPU` 維持不變；安裝器型號防護 `n910u_blcheck.sh` 維持不變）。**必須刷完整 ZIP**（同時更新 `boot.img` 與 `system` 映像）。尚未實機測試。若開機異常或重開，請先在 TWRP 擷取日誌，再刷回 **r42** 完整包。

#### 改動一（核心 `#56`）：重新啟用 MFC 硬體 H.264 編碼器（`/dev/video7` / `OMX.Exynos.AVC.Encoder`）
- **根因**：r30 開機卡死於 `s5p_mfc_open()` 內的 `exynos_smc(SMC_DRM_FW_LOADING)`；r32 跳過 `SMC_DRM_*` 後仍在 `OnBootPhase_550` 卡死，因為 `R29PD` 讓 `pd-mfc` 永遠保持通電而未走原廠 runtime-PM 斷電／復電流程，導致 `exynos_pd_mfc_power_on_pre/post()`（`gateclks_mfc`、CMU 時脈還原、`exynos_pd_notify_power_state` 通知 SysMMU `15200000`/`15210000`、`SYSREG_MFC0` NoC timeout 與動態時脈閘控、BTS 初始化）從未執行——與 r39 `R39PDCAM` 修復相機電源域是完全相同的根因。
- **修正**：
  1. `arch/arm/mach-exynos/pm_domains.c`（`R43PDMFC`）：比照 `pd-cam1`/`pd-cam0`/`pd-isp`，僅額外放行 `pd-mfc` 走原廠 `exynos_genpd_power_off()`/`on()` 與開機後段 `exynos_pm_domain_idle()` 斷電流程；其餘電源域維持 `R29PD` 常開。
  2. `drivers/media/platform/exynos/mfc/s5p_mfc.c`（`R43MFC`）：移除 r33 全面 `-ENODEV` 旁路，改為僅放行非 DRM 編碼器節點 `MFCNODE_ENCODER`（`/dev/video7`），並加上執行期開關 `r43_mfc_enc`（預設 `1`，`/sys/module/s5p_mfc/parameters/r43_mfc_enc`）；解碼器（`/dev/video6`）與 DRM 節點（`/dev/video8`、`/dev/video9`）維持 `-ENODEV` 旁路，避免任何解碼副作用。跳過 `SMC_DRM_*` 與 `s5p_mfc_request_sec_pgtable()`。
  3. `drivers/media/platform/exynos/mfc/s5p_mfc_ctrl.c`：跳過安全區 DRM 韌體 ION 配置，並在 `drm_fw_status == 0` 時不切換 `MFCBUF_DRM`。
- **隔離／回退方式**：
  - 執行期免重刷停用：`adb shell su -c "echo 0 > /sys/module/s5p_mfc/parameters/r43_mfc_enc"`（編碼器即時退回 `-ENODEV` 與軟體 H.264）。
  - 僅保留拍照修正、回退核心：於 TWRP 刷回 r42 的 `boot.img`（核心 `#55`），或直接還原 `patches/kernel/samsung/universal5433/test-only-r43/` 單一提交。

#### 改動二（使用者空間 `Aperture.apk`）：修正拍照與錄影預覽／輸出比例跟隨 16:9／4:3 設定
- **根因**：`Aperture` 的 `CameraActivity.bindCameraUseCases()` 只設定 `imageCaptureResolutionSelector`（4:3 或 16:9），未設定 `cameraController.previewResolutionSelector`。CameraX `Preview` 預設鎖定 4:3（`1440×1080`），而 `PreviewView` 的 `fitCenter`（`ViewPort.FIT`）會取所有綁定用例的交集矩形，導致 HAL 即使以 16:9 拍攝 `5312×2988`（或錄製 `1920×1080`），CameraX 仍在 CPU 端以 Skia 裁成 4:3（`3984×2988`、耗時 ~2 秒；錄影裁成 `1080×1440`／`720×960`）。
- **修正**：於 `packages/apps/Aperture/.../CameraActivity.kt` 中，`CameraMode.PHOTO` 將 `previewResolutionSelector` 設為與 `photoAspectRatio` 相同的 `AspectRatioStrategy(..., FALLBACK_RULE_AUTO)`；`CameraMode.VIDEO` 依畫質設為 16:9（SD 為 4:3）；`CameraMode.QR` 重設為 `null`。系統映像同步移除舊版 `oat/arm/Aperture.{odex,vdex}` 以避免過期快取。
- **隔離／回退方式**：
  - 僅保留 MFC 核心改動、回退 Aperture：將 r42 的 `/system/product/app/Aperture/Aperture.apk`（與 `oat/`）換回，或還原 `patches/packages/apps/Aperture/test-only-r43/` 單一提交並重編 `Aperture`。

| 檔案 | 說明 |
|---|---|
| `lineage-20.0-20261230-UNOFFICIAL-r3-trhpltexx-permissive.zip` | r43 完整測試安裝包：核心 `#56`（`R43MFC` + `R43PDMFC`）+ 修正比例的 `Aperture.apk` |
| `boot-r43-permissive.img` | r43 獨立開機映像（核心 `#56`，含 `SEANDROIDENFORCE` 尾標，DTB/ramdisk/cmdline 與 r42 一致） |
| `SHA256SUMS-20261230-r3` | r43 SHA256 校驗碼 |

修補檔：
- 核心：`patches/kernel/samsung/universal5433/test-only-r43/`
- 相機 App：`patches/packages/apps/Aperture/test-only-r43/`

```
f7fe704b73c7505ff2a9a57a1f9774c568a133be7b5dd68aa1701cac8721fedf  lineage-20.0-20261230-UNOFFICIAL-r3-trhpltexx-permissive.zip
f5221b8b86a2ea723c80fdb287b71dfb3889335b29f23e7f78983aa7c34b4f21  boot-r43-permissive.img
```

### r43 test build (released: `v20.0-20261230-trhpltexx-r43`)
Based on r42, this build contains two stability-first changes that can be isolated or reverted independently (**big cores `cpu4–7` remain OFF**, `R30CPU` untouched; `n910u_blcheck.sh` unchanged). **Flash the full ZIP** (updates both `boot.img` and `system`). Not yet tested on the device. If boot fails or reboots, capture logs in TWRP first, then flash the full **r42** package.

#### Change 1 (Kernel `#56`): Re-enable MFC hardware H.264 encoder (`/dev/video7` / `OMX.Exynos.AVC.Encoder`)
- **Root cause**: r30 hung in `exynos_smc(SMC_DRM_FW_LOADING)`; r32 skipped `SMC_DRM_*` yet still froze at `OnBootPhase_550` because `R29PD` kept `pd-mfc` permanently on, so `exynos_pd_mfc_power_on_pre/post()` (`gateclks_mfc`, CMU restore, `exynos_pd_notify_power_state` for SysMMU, `SYSREG_MFC0` NoC timeout & dynamic clock gating, and BTS setup) never ran — the same root cause `R39PDCAM` fixed for camera PDs.
- **Fix**: Allow `pd-mfc` alongside `pd-cam1/cam0/isp` in stock runtime-PM (`R43PDMFC`); replace blanket `R33MFC` `-ENODEV` with encoder-only allow (`MFCNODE_ENCODER`, `/dev/video7`) gated by `/sys/module/s5p_mfc/parameters/r43_mfc_enc` (default `1`) while keeping decoder (`/dev/video6`) and DRM nodes (`/dev/video8`, `/dev/video9`) bypassed (`-ENODEV`); skip `SMC_DRM_*`, secure DRM FW ION alloc, and `MFCBUF_DRM` switching.
- **How to isolate / revert**: Disable at runtime with `echo 0 > /sys/module/s5p_mfc/parameters/r43_mfc_enc`, or flash r42's `boot.img` (kernel `#55`) in TWRP / revert `patches/kernel/samsung/universal5433/test-only-r43/`.

#### Change 2 (Userspace `Aperture.apk`): Make photo/video preview and output follow 16:9 / 4:3 selection
- **Root cause**: `CameraActivity.bindCameraUseCases()` set `imageCaptureResolutionSelector` with `photoAspectRatio` but left `cameraController.previewResolutionSelector` unset. CameraX `Preview` stayed 4:3 (`1440x1080`), and `PreviewView`'s `fitCenter` (`ViewPort.FIT`) intersected bound use cases to 4:3, cropping 16:9 photos (`5312x2988` -> `3984x2988` on CPU via Skia) and 16:9 videos (`1920x1080` -> `1440x1080`).
- **Fix**: Set `cameraController.previewResolutionSelector` with `AspectRatioStrategy(..., FALLBACK_RULE_AUTO)` matching `photoAspectRatio` in `PHOTO` mode and 16:9 (4:3 for SD) in `VIDEO` mode, and `null` in `QR` mode. Removed stale `oat/arm/Aperture.{odex,vdex}` from `system.img`.
- **How to isolate / revert**: Restore r42's `/system/product/app/Aperture/` or revert `patches/packages/apps/Aperture/test-only-r43/` and rebuild `Aperture`.

Patches:
- Kernel: `patches/kernel/samsung/universal5433/test-only-r43/`
- Aperture: `patches/packages/apps/Aperture/test-only-r43/`

## 來源與致謝
- 裝置樹、核心、vendor blob：**ananjaser1211 / universal5433** 組織的 **lineage-18.1** 分支（device trelte-common、trhpltexx、kernel universal5433、proprietary vendor、hardware samsung_slsi）。
- 系統：**官方 LineageOS lineage-20.0**，由本專案自行升級移植。
- SELinux：LineageOS `device/samsung_slsi/sepolicy`（lineage-20，mobicore）加上本專案的裝置政策。
- eBPF 回溯移植：apq8084/android_kernel_samsung_apq8084 的 `bpf` 分支（Nicholas Magill、Yaroslav Zviezda 及上游作者）。
- **沒有使用** Lucaa1、salih4187、meronmert1 的 LOS20 / 19.1 樹或它們的 commit。
- N910U 通訊元件使用 ananjaser 樹裡的 N910U RIL（`cbd -t xmm72xx_lli`、`libsec-ril.so`）。

## 功能狀態（實機已成功開機，持續收尾中）
- **已於實機開機驗證正常（r31／r32 log 確認）：**
  - **r31 首次完整開機進 LineageOS 20 系統**（`sys.boot_completed=1`）：Mali-T760 GPU／顯示、觸控、Wacom S-Pen、喇叭音效、軟體視訊編解碼（`mediaswcodec`）、NFC、LTE 行動網路 `rild` 初始化、SSP 感測器中樞、相機服務、電池／充電與 `dwc3` USB。
  - **r32 進一步驗證成功**：**Wi‑Fi（`wlan0`）**（關閉 `CONFIG_DEFERRED_INITCALLS`，成功載入 `bcmdhd_sta.bin`／`nvram_net.txt` 並啟動 `WifiScanningService`）、**即時排程 `SCHED_FIFO`**（關閉 `CONFIG_RT_GROUP_SCHED`，`SurfaceFlinger` 與 `SensorService` 零警告）、以及**移除舊臨時鎖頻 `R19INT`/`R20CPU`**（開機到 Phase 550 快了約 15 秒）；但 r32 測試的非 DRM MFC 硬體初始化仍在 Phase 550 凍結。
- **r33（實機 log 確認）：** 恢復 r31 的 MFC `-ENODEV` 繞過（維持 `mediaswcodec` 軟體編解碼），76.69 秒開機並穩定運行至使用者關機。**藍牙**可正常開啟、掃描並成功配對裝置，先前的藍牙閃退已消失；但因缺少 Android 13 的藍牙設定檔屬性，配對後無法連線。Wi-Fi 已完成密碼驗證並收到 DHCP 位址，但核心未送出 Android 13 需要的 `IFA_FLAGS`，導致系統顯示無法設定 IP。
- **r34（實機 log 確認 Wi‑Fi 可正常上網）：**
  - **Wi‑Fi 已驗證：** DHCP、IPv4、IPv6、DNS 均正常，網路驗證為 VALIDATED；`unparsable netlink msg` 由 r33 的 97 次降為 0。
  - **藍牙退步：** 設定檔已啟用，但藍牙音訊 AIDL 服務註冊到 `/dev/vndbinder`，系統端藍牙找不到，造成藍牙反覆 ANR 與閃退。
  - **Wi‑Fi `IFA_FLAGS` 修正：** 核心的 IPv4 與 IPv6 位址通知補上 `IFA_FLAGS`（屬性 8），讓 Android 13 能辨識已取得的 IP 位址。
  - **藍牙設定檔：** 在 boot ramdisk 的 `/system/etc/ramdisk/build.prop` 啟用 13 項標準設定檔屬性（A2DP、AVRCP、HFP、HID、GATT、PAN、OPP、MAP、PBAP、SAP、助聽器），修正配對後顯示沒有可用設定檔的問題。
- **r35（已發布，實機部分驗收）：**
  - **實機結果：** 正常開機進入系統，Wi‑Fi 連線正常，藍牙可連線至 S25 Ultra（不再像 r34 反覆 ANR）；藍牙音訊播放與 SIM／LTE 尚待實機測試。實測相機顯示「未在設備上找到相機」，手電筒顯示「正在使用相機」無法開啟（因 LineageOS 20 的 `libcameraservice` 拒絕 HAL1 `device@1.0`）。
  - **修正內容：** 音訊 HAL 改用 `/dev/binder`；`cpboot-daemon` 改於 `sys.boot_completed=1` 後啟動；保留 r34 核心 #53、Wi‑Fi 修正、13 項藍牙設定檔、MFC `-ENODEV` 繞過及 4 顆小核心。
- **r36（已發布，實機部分驗收）：**
  - **實機結果：** `libcameraservice` HAL1 補回生效，`cameraserver` 成功列舉後鏡頭（`device@1.0/legacy/0`）。但打開後鏡頭時 `exynos_v4l2_open(/dev/video109)` 失敗（`ret(-1)` → `ret(-38)`），導致 `libexynoscamera.so` 在 `setOISNode` 發生 `SIGSEGV` 並反覆重啟，前鏡頭與手電筒受連累。
- **舊 r37／舊 r38（已刪除）：** GitHub 發布已刪除，以下保留實機紀錄作為依據。
  - **舊 r37 實機結果：** 補上 `media graphics` 群組後成功開啟 `/dev/video109`，但於 `mux_set_parent (mout_sclk_isp_spi0_user)` 逾時觸發 `WDTRESET`。
  - **舊 r38 實機結果：** 單獨為 `gate_top_cam1` 補 `CLK_IGNORE_UNUSED` 後，順利通過時脈切換、SPI 讀取 FROM 校正資料（`H16LSHA00SM`）與載入兩支韌體，並讀出 `Companion version: 0x00b0`，但於下一步寫入協同晶片 I2C（`i2c@14130000`）時再度觸發 `WDTRESET`，確認不能逐顆補時脈。
- **r37（新，已發布，方向 1，實機結果）：**
  - **實機結果：** 可開機進入系統（RST_STAT=0x20000000 [SWRESET]，不是看門狗重開）。開機末期 R39PDCAM 關閉 pd-isp／pd-cam0／pd-cam1 成功。相機 app 一打開就顯示「未在設備上找到相機。無法啟動應用程式。」dumpsys media.camera 為 Number of camera devices: 0，但 provider legacy/0 的靜態資料仍列出 2 台 HAL1 裝置（後鏡頭有閃光燈、前鏡頭）。原因是 r36 補回 HAL1 後，CameraProviderManager::findDeviceInfoLocked 仍只接受 HIDL {3, 2} 以上，device@1.0 查不到，於是 getCameraCount／getResourceCost 失敗（r36 日誌有 Failed to query device resource cost: No such file or directory (-2)）。這與這次電源域修改無關；r36 也是 0 台，當時被 provider 反覆崩潰蓋住。沒有 fimc_is_comp_video_open，也沒有 R39PDCAM power_on，因為應用程式根本沒走到開相機。
  - **PM DOMAIN: pd-cam1 can't add device exynos-fimc-is-companion 是無害的重複加入：** 第一次 probe 已把 fimc_is_companion.18 註冊進 pd-cam1，隨後因 fimc_is_dev 尚未 probe 而 defer，並把裝置改名為 exynos-fimc-is-companion。defer 不會從電源域移除裝置，重新 bind 時再加入一次，已存在所以回報 can't add。r36 也有同一行。pd-cam0 有兩顆 sensor，pd-cam1 有 141a0000.spi 與 companion，pd-isp 有 14180000.fimc_is。
- **r37（新，方向 1 原規劃，保留）：**
  - **僅放行相機三個電源域走原廠 Runtime PM（`R39PDCAM`，核心 `#55`）：** 從核心 `#53`（不含 `R38CAM1`）重新出發，在 `arch/arm/mach-exynos/pm_domains.c` 放行 `pd-cam1`、`pd-cam0`、`pd-isp` 走原廠斷電／上電流程（開機末期只關這三個域，其餘維持 `R29PD` 常開），讓相機開啟時完整執行原廠 `on_pre`/`on_post`（18 條 gateclks、CMU 還原、ISP/INT 通知、`SYSREG_CAM1` NoC timeout／動態時脈門控、BTS）。日誌標記 `R39PDCAM` 保留建置時的名稱。若方向 1 失敗，下一次測試（r38）改用方向 2（不斷電補跑相機初始化），再失敗則測試方向 3（撤除 `R29PD`/`DIAG-F`）。
- **r38（本機已完成，尚未上傳）：**
  - 只改 frameworks/av 的 libcameraservice：findDeviceInfoLocked 的 HIDL 最低版本由 {3, 2} 改為 {1, 0}，讓已列舉的 HAL1 device@1.0 能被計數、查 resource cost、查 camera info，以及走 API1 開啟與手電筒路徑。camera3 的 HIDL／AIDL open 若遇到 HAL1，改回 INVALID_OPERATION，避免把 HAL1 物件轉成 camera3 物件。HAL1 的 getCameraCharacteristics 本來就回 INVALID_OPERATION，不會 abort。
  - 系統映像只替換 /system/lib/libcameraservice.so；boot.img 與新 r37 相同。鏡頭列出來之後，相機才會真正打開硬體，那時才會第一次測到 R39PDCAM 的上電流程。LineageOS 相機（Aperture）走 CameraX／API2，HAL1 沒有 camera3 metadata，API2 開啟會得到 ERROR_DEPRECATED_HAL；API1 路徑才是這次要驗證的。
- **後續收尾項目：** 喚回大核 `cpu4–7`（根治早期 `0x1406` 外部中止，目前先以 4 顆小核穩定開機）、MFC 硬體視訊解碼、補齊 SELinux 規則並切回 Enforcing、移除 `TEST ONLY` 診斷補丁。

## 優化（只保留低風險項目，沒有超頻或降壓）
| 項目 | 內容 | 還原方法 |
|---|---|---|
| lmkd | `ro.lmk.use_minfree_levels=true`、`ro.lmk.kill_heaviest_task=true` | 刪除 `trelte-common/system.prop` 裡「LOS20 n910u port optimizations」區塊 |
| zram | 1 GB（`zramsize=1073741824`） | 把 `rootdir/etc/fstab.universal5433` 改回 `zramsize=75%` |
| dexpreopt | system_server 用 speed-profile；SystemUI / Settings / 桌面用 speed | 移除 `device-common.mk` 裡的 `PRODUCT_SYSTEM_SERVER_COMPILER_FILTER`、`PRODUCT_DEXPREOPT_SPEED_APPS`、`PRODUCT_ALWAYS_PREOPT_EXTRACTED_APK` |
| 紀錄 | `ro.logd.size=262144`；移除 `loggy` 服務 | 還原 logd 大小；把 `loggy` 服務加回 `init.universal5433.rc` |
| dex2oat | 4 個執行緒 | 刪除對應屬性 |

## 刷機步驟
1. 電量充到 60% 以上。
2. 建議使用 **trhpltexx 的 TWRP**（例如 ananjaser 的 TWRP 3.7.0_9 trhpltexx）。
3. 在 TWRP 備份 **EFS**（有 modem 選項的話也一起備份），並備份目前的系統；把備份複製到電腦。
4. 確認下載檔案的 sha256。
5. 清除 Data、Cache、Dalvik、System（**一定要乾淨刷**：從 19.1 升級到 20，而且 Android 13 已移除全碟加密）。
6. 刷 **enforcing** 版本。需要 Google 服務的話，接著刷 **Android 13、ARM 32 位元**的 GApps（例如 MindTheGapps 13.0 arm），然後重開機。
7. 如果一直卡在開機畫面，或 enforcing 下通訊 / Wi‑Fi 異常：改刷 **permissive** 備用版。如果開得了機但某個功能壞掉，也可以用 `adb root && adb shell setenforce 0` 暫時切成寬鬆模式。
8. 要回到舊系統：還原之前的備份。

## 這個 repo 的內容
- `docs/`：移植筆記、SELinux 說明、SHA256SUMS
- `patches/`：各原始碼樹在 `los20-n910u` 分支上的修改（`git format-patch`）；核心的 494 個 eBPF 回溯移植只附清單
- `manifest/`：使用的 local manifest
- `scripts/`：編譯與整理腳本

---

## English summary
Unofficial LineageOS 20 (Android 13) for the Samsung Galaxy Note 4 **SM-N910U (trhpltexx)**, userdebug, ARM 32-bit.
**Boot-tested on SM-N910U — boots into LineageOS 20 UI (`sys.boot_completed=1`, first booted on r31; r32 confirmed Wi-Fi `wlan0` + `SCHED_FIFO` + faster boot; r33 confirmed Bluetooth turns on, scans and pairs; r34 verified working Wi-Fi with IPv4, IPv6 and DNS; r35 confirmed Bluetooth connects cleanly without ANR alongside working Wi-Fi, with audio playback and SIM testing pending, and identified that LOS20's libcameraservice rejects HAL1 device@1.0; r36 confirmed HAL1 enumeration works but hit EACCES opening /dev/video109 because vendor.camera-provider-2-4 lacked the media/graphics groups; r37 (including its earlier attempt) adds media and graphics groups to android.hardware.camera.provider@2.4-service.rc).** **N910U only — do not flash on an N910C**, which would break the modem.

The installer checks the device name (`trhpltexx` or `trhplte`) and the Samsung bootloader string, which must start with `N910U`.
It reads the bootloader string from `ro.bootloader`, `ro.boot.bootloader`, `androidboot.bootloader=` in `/proc/cmdline`, and `/efs/imei/mps_code*`.
If it positively identifies another N910 model it aborts with "This build is for SM-N910U (trhpltexx) only".
If no model string can be read at all, the install **aborts** (fail-closed, E3005) with "Could not read the model of this device. The installation was stopped to protect the modem. Please check that your trhpltexx TWRP is up to date." There is no bypass.

Update: the model check is now a POSIX sh script (`install/bin/n910u_blcheck.sh`, run with the recovery `/sbin/sh`, falling back to `/system/bin/sh`) instead of a static binary.
Before deciding, the installer prints the detected source and value, e.g. `Model check: detected N910U from ro.bootloader: N910UXXS2DQG6`.
Error codes: E3004 = another N910 model positively detected; E3005 = no model string readable; E3006 = "Model check program failed to run (status X)" (the check program itself could not run or crashed; this does **not** mean the phone is another model).
All three stop the install (fail-closed, no bypass). All messages shown on the TWRP screen are ASCII English only, because this TWRP font has no CJK glyphs.

Based on ananjaser1211/universal5433 lineage-18.1 trees plus official LineageOS lineage-20.0; no Lucaa1/salih4187/meronmert1 trees.
Two zips: enforcing (main) and permissive (fallback). Recommended recovery: trhpltexx TWRP. Back up EFS first and do a clean flash.
