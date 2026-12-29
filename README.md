# Samsung Galaxy Note 4 SM-N910U (trhpltexx) – 非官方 LineageOS 20 (Android 13)

> 🎉 **實機已成功開機進入 LineageOS 20 系統！**
> 本移植版自 **r31**（2026-12-28）起已於 SM-N910U 實機完整開機完成（`sys.boot_completed=1`，進入設定精靈／系統畫面，全程零崩潰、零看門狗重開）。目前仍為開發測試階段（最新已發布穩定開機測試版：**`v20.0-20261229-trhpltexx-r36`**；`r37` 已發布但實機於相機上電時脈切換觸發 `WDTRESET` 重開；本地已建立 **r38**，尚未發布及實機測試），刷機仍有風險，請務必先完整備份（**一定要包含 EFS**）。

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

### r37 測試包（已發布：`v20.0-20261229-trhpltexx-r37`，⚠️ 實機開機重開，請勿日常使用）
在 r36 基礎上僅更新 `/system/vendor/etc/init/android.hardware.camera.provider@2.4-service.rc`，補上 `media` 與 `graphics` 群組。實機結果：第 18 秒相機服務成功打開 `/dev/video109` 後，於 `mux_set_parent (mout_sclk_isp_spi0_user)` 時脈切換逾時鎖死觸發 `WDTRESET` 重開；若已刷入請刷回 **r36** 完整包。

```
6d397566577697cc7da109618aaf316efb64c48a9580ddfcaddf579d7443d4b3  lineage-20.0-20261229-UNOFFICIAL-r5-trhpltexx-permissive.zip
```

### r38 本地測試包（尚未發布）
預定 tag：`v20.0-20261229-trhpltexx-r38`。在 r37 完整包基礎上僅替換核心 `#54`（`boot-r38-permissive.img`，ramdisk 與 r37 系統映像完全不變）；從 r36 升級**必須刷完整 ZIP**（從 r37 升級可刷完整 ZIP 或只刷 `boot-r38-permissive.img`）。若仍卡開機，請在 TWRP 刷回 **r36** 完整包。

| 檔案 | 說明 |
|---|---|
| `lineage-20.0-20261229-UNOFFICIAL-r6-trhpltexx-permissive.zip` | r38 完整測試安裝包：保留 r37 相機群組權限修正，核心 `#54` 為 `gate_top_cam1` 補上 `CLK_IGNORE_UNUSED`（`R38CAM1`） |
| `boot-r38-permissive.img` | 對應的 r38 核心 `#54` `boot` 映像（ramdisk 與 r34–r37 一致） |
| `SHA256SUMS-20261229-r6` | r38 SHA256 校驗碼 |

```
3f4d845d1a75a9d2f43d0744929014c84a7aeab1f6087337b9d796056400bffa  boot-r38-permissive.img
aab4c1918ca85c099f32a2871731aa46c2ecf681f98072f392bc24cd3b24a5fb  lineage-20.0-20261229-UNOFFICIAL-r6-trhpltexx-permissive.zip
```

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
- **r37（已發布，實機重開）：**
  - **實機結果：** `android.hardware.camera.provider@2.4-service.rc` 補上 `media graphics` 群組後，第 18.19 秒相機服務成功開啟 `/dev/video109` 並啟動協同處理晶片上電，但在 `exynos5430_fimc_is_companion_iclk_cfg()` 切換 `mout_sclk_isp_spi0_user` 時逾時（`MUX_REG: 00001000, MUX_STAT_REG: 00114111`），隨即當機並由看門狗觸發 `WDTRESET`（`RST_STAT 0x1000000`）。
- **r38（本地測試包，待實機驗收）：**
  - **修正 `BLK_CAM1` 上層時脈門控（`R38CAM1`，核心 `#54`）：** 查明 `drivers/clk/samsung/clk-exynos5433.c` 的 `gate_top_cam1`（`EXYNOS5430_ENABLE_IP_TOP` bit 6）缺少 `CLK_IGNORE_UNUSED`（相鄰的 `gate_top_cam0` 與 `gate_top_isp` 皆有）；因 `DIAG-F` + `R29PD` 保持 `pd-cam1` 常開，`exynos_pd_cam1_power_on_pre()` 不會重啟 `gateclks_cam1`，導致 `clk_disable_unused()` 關掉 `gate_top_cam1` 後所有 `BLK_CAM1` 時脈被切斷。現為 `gate_top_cam1` 補上 `CLK_IGNORE_UNUSED` 並重包 r38（保留 r37 系統映像與 ramdisk）。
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
**Boot-tested on SM-N910U — boots into LineageOS 20 UI (`sys.boot_completed=1`, first booted on r31; r32 confirmed Wi-Fi `wlan0` + `SCHED_FIFO` + faster boot; r33 confirmed Bluetooth turns on, scans and pairs; r34 verified working Wi-Fi with IPv4, IPv6 and DNS; r35 confirmed Bluetooth connects cleanly without ANR alongside working Wi-Fi, with audio playback and SIM testing pending, and identified that LOS20's libcameraservice rejects HAL1 device@1.0; r36 confirmed HAL1 enumeration works but hit EACCES opening /dev/video109 because vendor.camera-provider-2-4 lacked the media/graphics groups; local r37 adds media and graphics groups to android.hardware.camera.provider@2.4-service.rc).** **N910U only — do not flash on an N910C**, which would break the modem.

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
