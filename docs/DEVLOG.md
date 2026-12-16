# 像素日常開發日誌

## 2026-12-16（台灣） M01｜3D 像素生活模擬核心原型 v0.1.0

- 玩家可在四房一庭院內移動，使用床、餐桌、淋浴、沙發與長椅，控制時間、取消動作、旋轉縮放及手動存檔。見 [住宅](room.png) 和 [進食](dinner.png)。
- 入口 home.tscn、home.gd。life.gd 管理格線、三項需求與存檔，house.gd 組裝住宅，resident.gd 提供原創關節動畫。
- 修正書架封路與介面攔截點擊，測試場景改用隔離的存檔替身。合併靜態繪製，降低陰影解析度。
- Godot 4.7.2 headless 通過全空格可達、需求恢復、暫停、取消、版本檢查、讀回與四向投影點選。五個互動點在四個視角下各執行至完成。Web 匯出成功。
- Linux 容器、2 vCPU 配額、Chromium 156、SwiftShader WebGL 2。1280×720 滑鼠點餐桌後角色走到餐桌開始吃飯。桌面動畫回呼抽樣約 3 秒，從 1.32 次/秒提升至 2.80 次/秒。軟體渲染仍慢，不能據此推估實機 FPS。
- 限制：Quaternius 官方 Drive 超限，未驗證其骨架。未測 iPhone Safari 或硬體 GPU。下版先補實機驗證。
- Chromium 844×390 觸控模擬通過點床、加速、暫停、存檔、重載、取消、旋轉與放大。08:48 睡眠 21%，重載後正常速度繼續至 08:51、25%。見 [手機模擬](mobile.png) 及 [轉向](rotate.png)。
- 已寫入並發布。[原始碼 3790312](https://github.com/Lucypigr/sim4-pxiel/commit/3790312e0882c61a718932eb02bd5cc021d36e95) 匯出至 gh-pages b5d7cee。[Pages 部署成功](https://github.com/Lucypigr/sim4-pxiel/actions/runs/49836261805)。[正式站](https://lucypigr.github.io/sim4-pxiel/) version.txt 符合來源，index.pck 逐位元組一致。Chromium 844×390 正式站開啟 WebGL 住宅，觸控床後角色由客廳走至床邊，未見阻斷錯誤。[正式站截圖](live.png)。
