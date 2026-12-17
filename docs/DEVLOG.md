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

## 2026-12-17（台灣） M03｜家具互動、烹飪與日常生活 v0.3.0

- 新增家具選單、八種料理、庫存與批次剩餐、五項家務及環境整潔度。household.gd 維護資料和結算，life.gd 串接 AI、佇列、占用及 v3 存檔。home.gd、house.gd、props.gd、resident.gd 負責選單、物件與動畫。
- 已核對 KayKit Restaurant Bits 1.0 CC0，新增 13 模型、13 相依 bin、1 張共用貼圖。原創家務道具沿用居民關節。
- Godot 4.7.2 四組測試通過。八種食譜皆可吃完，逐一檢查五階段共 40 個中斷點的取消和重載。食材不足、成品份數、過期、補給、家務清潔、優先插入、v1 與 v2 遷移、四向家具選單及動態道具通過。
- 連續七日模擬 10,080 分鐘，280 次決策，每小時抽樣最低需求 29.58。另按活動追蹤，執行 13 次烹飪、21 次用餐，五種家務均有執行。未驗證 iPhone Safari 實機。
- Chromium 156 WebGL 2（SwiftShader），1280×720 滑鼠、844×390 模擬觸控均完成炒飯。另以觸控驗證洗碗使髒餐具 1 → 0、整潔 95% → 100%。[食譜](m03-recipes.png) · [烹飪](m03-cooking.png) · [用餐](m03-dinner.png)
- 已寫入 main e9d1161，發布 gh-pages 88ef54e。[GitHub Pages 部署成功](https://github.com/Lucypigr/sim4-pxiel/actions/runs/49858001711)。正式站版本與 index.pck 核對一致，觸控模擬成功指定炒飯並前往冰箱。[正式站截圖](m03-live.png)

## 2026-12-17（台灣） M04｜自由建築、家具商城與室內裝修 v0.4.0

- [建築](m04-build.png) 暫停生活，可改造原宅或從空地建屋。[商城](m04-shop.png) 有 10 類 34 件，提供縮圖、搜尋、價格篩選及配色。支援 8 種地板、8 種牆面、3 門、3 窗，家庭與無限資金沙盒分存。
- plot.gd、builder.gd、house.gd 負責驗證、交易、操作與渲染。life.gd、home.gd、resident.gd、props.gd 銜接尋路、活動與存檔 v4。新增 12 組 KayKit 模型。
- Godot 4.7.2 六組回歸通過。空地建成客廳、臥室、廚房、浴室共花 15,278，餘 4,722。[入住](m04-home.png) 後完成料理、睡眠、洗澡、如廁、家務及重載後七日自主模擬。另驗證防堵、34 件四向放置、買賣撤銷重做、移床續睡、八食譜與 v1～3 遷移。
- Linux Chromium 156、SwiftShader WebGL 2，1280×720 滑鼠鍵盤及 844×390 橫向觸控模擬進入商城、建四房、回生活、重載並切換沙盒。另在觸控模擬拖曳鋪地、雙指縮放、[放置雙人床](m04-placement.png)、睡覺及取消。未驗 iPhone Safari、實機效能。限單層，家庭共用庫存與髒污。
- [main 8fc885c](https://github.com/Lucypigr/sim4-pxiel/commit/8fc885cc771eac316e02439cc2f5928149b463fe) 已寫入。[gh-pages 7989448](https://github.com/Lucypigr/sim4-pxiel/commit/79894481c27de8f2855d803568452e7bf9752969) [部署成功](https://github.com/Lucypigr/sim4-pxiel/actions/runs/49999043652)。[正式站](https://lucypigr.github.io/sim4-pxiel/) version.txt、index.pck 及三張截圖比對一致。844×390 觸控模擬實際從住宅開啟建築與商城，顯示 34 件、9 頁及模型縮圖。

## 2026-12-17（台灣） M05｜人物創建、換裝、性格與多人家庭 v0.5.0

- [人物創建](m05-creator.png) 支援旋轉、縮放、姓名、成人年齡、隨機及 23 種造型選項。[衣櫃](m05-wardrobe.png) 編輯四套服裝，睡眠及運動自動換裝。[性格](m05-traits.png) 12 選 3，阻擋互斥組合。重用原創關節與 KayKit 櫃體，新增外部人物素材 0 件。
- [家庭](m05-family.png) 最多 4 人，個別需求、AI、佇列，家庭共用地塊、庫存及資金。可指定常用床位。建築保護全家站位，移床後重新尋路。家庭與沙盒分存，v5 保留 v1～4 讀取。
- 主要變更在 family.gd、life.gd、home.gd、profile.gd、creator.gd、resident.gd、plot.gd。Godot 4.7.2 十組完整回歸通過。四人連續七日切換控制無同格占用，另驗證四床同睡、指定交換、重載、移床、12 種特質、危急需求、換裝時保留佇列與關節、料理家務及建築交易。
- Linux Chromium 156、SwiftShader WebGL 2，844×390 橫向觸控模擬完成新增四人、選人、進出建築及切換獨立沙盒。快速重整曾讀到上一筆；單獨切換小禾、手動存檔、等待約 12 秒再重載，確認選人、四位成員及 20,000 餘額保留。瀏覽器寫入時間依環境而異。見[四人住宅](m05-home.png)。
- PC 1280×720 滑鼠操作新增至 4 人、切換小禾、手動存檔及重載，確認 4/4、20,000 與控制人物一致。未驗 iPhone Safari 實機及所有衣飾動作組合，罕用字可能缺字。每床同時一人。
- [main 24d5f31](https://github.com/Lucypigr/sim4-pxiel/commit/24d5f3126a3c5ce0a94f066d8cce9586e70d4e3e) 已寫入。[Pages 38dcbf0](https://github.com/Lucypigr/sim4-pxiel/commit/38dcbf0f20c8e4009e2c8ebcf845e95735d3074d) [部署成功](https://github.com/Lucypigr/sim4-pxiel/actions/runs/50006951956)。正式站 version.txt、index.pck 與創角、家庭、住宅截圖核對一致。844×390 觸控模擬從正式住宅進入創角，成功加入阿澄，家庭顯示 2/4 及 20,000。

## 2026-12-17（台灣） v0.5.1｜畫面清晰度與 3D 渲染最佳化

- 原版 home.gd 以視窗高度除以 390 計算縮放，常把場景壓到 390 列。PC 1280×720 實際 693×390，手機模擬 844×390 DPR 3 的 2532×1170 畫布只有 844×390 場景。TextureRect 已使用最近鄰，3D 內部倍率 1，MSAA 與畫面空間抗鋸齒均關閉，未使用像素化或模糊後製。兩組家具圖集沒有產生 mipmaps。Web 使用自動調整的原生畫布，CSS 無額外縮放。舊版未針對 DPR 調整 UI 邏輯尺寸。
- 以實體畫布計算場景解析度，Web CanvasItems 對應邏輯尺寸，主介面獨立渲染。保留最近鄰輸出與 Compatibility，微調光照及陰影偏移。生活畫面右側切換畫質並記錄在 display.cfg。效能模式停用即時陰影。未更動素材或家庭存檔。
- [同鏡頭原圖及量測](https://lucypigr.github.io/sim4-pxiel/quality.html) 使用新住宅第 1 天 08:00，兩版測量包只於開場暫停並輸出視窗資訊。Linux Chromium 156、WebGL 2、SwiftShader，實際讀取 WebGL viewport。每檔暖機後量 24 個 requestAnimationFrame 間隔。下列單次短測有主機負載雜訊，不能推估手機硬體效能。

| 畫質 | PC 1280×720 · 場景 / FPS / ms | 手機模擬 844×390 DPR 3 · 場景 / FPS / ms |
|---|---|---|
| v0.5.0 | 693×390 / 2.30 / 435.7 | 844×390 / 1.37 / 731.9 |
| 精緻像素 | 1024×576 / 0.89 / 1126.4 | 1266×585 / 0.88 / 1135.8 |
| 高畫質 | 1280×720 / 0.90 / 1106.1 | 2532×1170 / 0.46 / 2196.3 |
| 效能模式 | 640×360 / 1.43 / 698.6 | 844×390 / 1.54 / 649.6 |

- Godot 4.7.2 全部 11 組回歸通過。三種畫質、四個方向檢查家具點選及格線投影。比較頁 8 張 PNG、三檔切換及滑桿正常。未驗證 iPhone Safari 真機和實體 GPU。
- 正式候選版使用 PC 滑鼠及 DPR 3 觸控模擬，驗證畫質切換、鏡頭轉向縮放、床鋪選單與建築模式。手機另測拖曳地板選區和雙指縮放。網頁重載後保留效能模式，PC 與手機場景分別為 640×360 和 844×390。
- [main d957bd0](https://github.com/Lucypigr/sim4-pxiel/commit/d957bd0cf9b62ac07176323b22a589846de3466d) 已寫入，[Pages 3c15aa1](https://github.com/Lucypigr/sim4-pxiel/actions/runs/50079266368) 部署成功。正式站 version.txt 及 index.pck 已核對。DPR 3 觸控模擬從精緻像素切到高畫質，確認畫面及 WebGL 尺寸。正式比較頁兩個裝置的三檔切換與全部原圖解碼通過。
