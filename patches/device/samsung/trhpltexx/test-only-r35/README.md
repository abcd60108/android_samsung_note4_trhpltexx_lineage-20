# r35 TEST ONLY：數據機啟動

見 [r35 完整說明](../../../../hardware/interfaces/test-only-r35/README.md)。

原本 cpboot-daemon 會在 ro.modemloader.done=1 時提早啟動。由於 r2–r4 曾在早期開機、下載數據機韌體附近凍結，r35 改在 sys.boot_completed=1 後啟動一次。rild.legacy.rc 的 onrestart 連動維持不啟用。SIM 尚待實機測試。
