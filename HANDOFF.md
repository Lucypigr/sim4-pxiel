# M01 交接 · v0.1.0

Godot 4.7.2。main 保存原始碼，gh-pages 保存單執行緒 Web 建置。正式入口 https://lucypigr.github.io/sim4-pxiel/ ，發布對應來源見 version.txt。

由 home.tscn 進入。home.gd 管理輸入、鏡頭與 HUD。house.gd 組裝五區，resident.gd 負責角色動畫。life.gd 的 ITEMS 和 AStarGrid2D 管理家具、牆與可走格。存檔 user://days.json v1 保存目前已到達的格子、三項需求、分鐘、各家具使用次數與進行中的互動。行走途中重載會停在上一格，恢復正常速度。

參閱 README 與 docs/DEVLOG.md 重跑測試。模擬檢查可達性、取消與存檔，場景測試檢查四向點選及完整行為。下次優先驗證 iPhone Safari、背景切換後的持久化與效能。Quaternius 下載超限，目前使用原創角色。建築和自主 AI 尚未開工。

已部署來源 3790312，gh-pages b5d7cee，Actions 49836261805 成功。正式站版本、資料包與觸控移動已核對。後續純文件提交不需重建。
