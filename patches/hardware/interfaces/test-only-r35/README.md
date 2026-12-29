# r35 TEST ONLY：藍牙音訊 HAL 與數據機啟動

本移植自 r31 起已能在 SM-N910U 實機開機進入 LineageOS 20。r35 是從 r34 完整安裝包修改 system 映像製成，尚未實機測試，也尚未發布。預定 tag：「v20.0-20261229-trhpltexx-r35」。

## 藍牙音訊
- 原因：/system/vendor/bin/hw/android.hardware.audio.service 在啟動時執行 ProcessState::initWithDriver("/dev/vndbinder")。AIDL 藍牙音訊服務因此註冊到 vndservicemanager（早期紀錄見 trelte-common 修補 0015），系統端藍牙卻向主 /dev/binder 尋找，導致 r34 藍牙反覆 ANR 與重啟。
- 修正：將該執行檔改為初始使用 /dev/binder。等長字串替換，檔案位移 0xb9c，/dev/vndbinder 改為 /dev/binder，其餘以 NUL 補足。
- 映像內沒有 HIDL android.hardware.bluetooth.audio@2.x 實作，也沒有舊版 audio.a2dp.default.so；只有 HIDL 介面程式庫。因此保留現有 AIDL 實作、audio.bluetooth.default.so 與 VINTF 宣告。
- 主要音訊與音效 HAL 仍使用 HIDL／hwbinder。
- 原執行檔 SHA256：970a2c08b94bba6e62dc92e33af1bdbbce8b3fafed852f41a99b3753de4e6aca
- 新執行檔 SHA256：0efa7d4fa9df135bf1b852dcb9fb08c2fa31333da611b7f9021ec32cbc4fd370

## 數據機
- 原版在 ro.modemloader.done=1 啟動 cpboot-daemon，並在 sys.boot_completed=1 重新啟動；rild 重新啟動時也會重啟它。
- r2–r4 曾在早期開機、下載數據機韌體附近凍結。r35 改為只在 sys.boot_completed=1、建立 telephony 資料庫連結之後啟動一次 cpboot-daemon，接著重新啟動 ril-daemon。
- rild.legacy.rc 中原本的 onrestart restart cpboot-daemon 維持註解，避免 rild 重啟時重置數據機，或在開機完成前啟動數據機。原有的 persist.sys.cpboot=disable 與 ro.radio.noril=1 停用條件仍有效。
- SIM 稍後再測試。刷機前請備份 EFS；若開機後出現凍結，可進 TWRP 重刷 r34 完整包。

## 備援方案
- 若無法修正 HAL，可暫時關閉 bluetooth.profile.a2dp.source.enabled 與 bluetooth.profile.asha.central.enabled，保留 HID、PAN、OPP、PBAP 等設定檔。r34 顯示助聽器初始化時阻塞，原始碼也顯示 A2DP 使用同一個音訊 HAL。HFP 使用語音通話路徑，建議先關閉或另行測試。此備援未實機驗證，且無法提供藍牙音樂。
- 另一個備援是 persist.bluetooth.bluetooth_audio_hal.disabled=true；它是持久屬性，修復後須還原。

## 安裝包
- lineage-20.0-20261229-UNOFFICIAL-r3-trhpltexx-permissive.zip：624111045 bytes，SHA256 37ce2e01b1181956c96d35e8fac3e4c9095a518c6c15c472b4948ae41bb4fc1a。
- 必須刷完整 ZIP。包內 boot.img 與 r34 完全相同（SHA256 0a62015bb1358271c25a3b654bee589169506d35aeedf292ef3c811eaa05f514），保留核心 #53、Wi-Fi IFA_FLAGS、13 項藍牙設定檔、MFC -ENODEV 繞過及 4 顆小核心。
- system.transfer.list、檔案權限、擁有者、SELinux xattr 與 capabilities 均保留；只改了上述兩個 system 檔案。此系統未使用 dm-verity／AVB 驗證。N910U 專用安裝檢查腳本未變更。
- 重打包後沒有有效的原始整包簽章，r35 移除了失效的 ZIP 簽章註解。依原說明，TWRP 刷機時不要勾選 Zip signature verification。
