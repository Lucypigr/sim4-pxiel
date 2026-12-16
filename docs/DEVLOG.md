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

## 2026-12-17（台灣） M02｜生理需求、自主 AI 與行為佇列 v0.2.0

- 五項需求、低值提示、自主生活開關與六項佇列。支援取消、優先插入後續做、如廁、閱讀及看電視。保留住宅、美術與 M01 存檔。
- life.gd 維護需求參數、效用評分、預約、固定步進與 v2 遷移。home.gd、resident.gd、house.gd 更新介面、動作和電視。重用馬桶、茶几與書。
- tests/ai_test.gd 連續推進 10,080 分鐘，434 次決策。每小時抽樣最低 29.58。睡眠 9、進食 24、洗澡 13、如廁 23、閱讀 9、電視 22、坐下 18 次。通過手動優先、滿列、取消與釋放、不可達及占用替代、時間倍率、五項恢復、v1 遷移和 v2 重建。
- 既有 life_test、home_test 通過，含四個視角、八個家具互動點。tests/scenario.gd 可調初始數值與天數。單人原型，尚未驗證 iPhone Safari 實機。
- Chromium 156 WebGL 2 單執行緒匯出，1280×720 滑鼠排程、取消及優先插入通過。844×390 觸控模擬關閉自主、暫停、排六項、手動存檔、重載、取消第六項、優先看電視、取消並返回原任務通過。無阻斷性錯誤。[桌面](m02-pc.png) · [手機](m02-six.png)
- 已寫入 main 4f474aa，發布 gh-pages ed9c058。[Pages 工作流程成功](https://github.com/Lucypigr/sim4-pxiel/actions/runs/49843512489)。正式站 version.txt 與 index.pck 逐一核對相符。正式站觸控模擬顯示看電視 21%、閱讀排第二、娛樂升至 74。[實際截圖](m02-live.png)
