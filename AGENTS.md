# Pixel Days 工程規則

使用 Godot 4.7.2 stable、GDScript 與 Compatibility。先讀 HANDOFF.md。以台灣日期更新 docs/DEVLOG.md。保留使用者修改。

- life.gd 管理格線、互動與存檔。渲染不得成為模擬狀態的來源。更新存檔版本時保留舊版測試及遷移函式。
- 家具需宣告占地與可達操作格。模型、相依檔、來源及授權一起提交。不可執行素材包腳本。
- 修改中文 UI 後依 README 更新字型子集。保持 UI 在主視窗，3D 獨立低解析度。
- 提交前跑相關測試，發布前跑 README 完整流程及瀏覽器回歸。gh-pages 只存 Web 輸出、來源版本、授權與截圖。不得提交金鑰或本機存檔。
