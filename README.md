# 像素日常 Pixel Days · M05 人物功能預覽

[正式站 M03](https://lucypigr.github.io/sim4-pxiel/) · [素材與授權](ASSET_CREDITS.md) · [交接](HANDOFF.md)

本分支以遠端 main 的 M03 為基準。尚未取得 M04，請使用獨立預覽測試。右側「家庭」可新增或切換最多四名成人，點「編輯人物」修改姓名、年齡、外觀與特質。點屬性按鈕循環選項，可旋轉、縮放、隨機或重設外觀。特質頁點已選項取消，再補滿三項。

臥室衣櫃或家庭選單可編輯及穿上日常、睡衣、運動、正式四套服裝。睡眠、小睡與庭院運動臨時覆蓋選擇，結束後恢復原穿著。家庭共用庫存與資金欄位，M04 建築與收支流程待整合。

橫向開啟支援 WebGL 2 的瀏覽器。點空地走動，拖曳平移，滑鼠滾輪或「＋」「－」縮放。「旋轉」每次轉 90 度，「置中」重設位置與縮放。

點床、餐桌、淋浴底座、沙發、長椅、馬桶、茶几書本或電視。下排也可直接指定活動。五條需求依次為飢餓、精力、衛生、如廁、娛樂。橘紅色與頭頂驚嘆號表示需求偏低。

左側自主生活可切換。新遊戲預設開，舊存檔首次升級預設關。手動指令會取代自主活動。連續指定手動活動會依序執行，含當前任務最多六項。點左側任務的 × 取消。先點「優先插入」再選活動，會先做新活動，再接續原任務。滿六項時先取消一項。佇列等待時不預占家具。

上排可暫停、正常或加速四倍。三個數值越高代表需求滿足程度越高。每十秒及完成行為後自動存檔，離開前可手動存檔並等候瀏覽器寫入。存檔只保留在相同瀏覽器與來源，清除網站資料可能遺失。

## 料理和家務

點家具開選單，選單開啟時暫停模擬。點右側「料理」或冰箱，選「拿食材做料理」再選食譜。料理台和爐具也能直接選食譜。一道菜占一個任務位置，角色會前往冰箱、料理台和爐具，盛盤後坐下吃一份。食譜顯示爐上時間，不含其他步驟。

取材完成後扣庫存，盛盤前取消會退還。盛盤後取消用餐會保留成品。冰箱及餐桌可挑選剩餐。品質受整潔度影響，新鮮度依遊戲時間減少，過期轉為垃圾。缺料可選免費補給或簡餐。原有下排「吃飯」仍可快速吃簡餐。

「家務」顯示整潔度，點開可查看髒污量並指定工作。也可點水槽、洗衣機、床或庭院入口旁的垃圾桶。髒亂會加快娛樂消耗。自主模式會優先照顧緊急生理需求。

## 開發與驗證

安裝 Godot 4.7.2 stable 及同版 Web 模板。使用 Linux 執行

```sh
mkdir -p build
touch build/.gdignore
godot --headless --import
timeout 20 godot --headless -s tests/life_test.gd
timeout 30 godot --headless -s tests/home_test.gd
timeout 20 godot --headless -s tests/ai_test.gd
timeout 20 godot --headless -s tests/household_test.gd
timeout 30 godot --headless -s tests/traits_test.gd
timeout 30 godot --headless -s tests/family_test.gd
timeout 30 godot --headless -s tests/creator_test.gd
godot --headless --export-release Web build/index.html
python3 -m http.server 8080 --bind 127.0.0.1 --directory build
```

測試各須印出 PASS，且無 SCRIPT ERROR。用 Chromium 開啟 http://127.0.0.1:8080/，以 1280×720 和 844×390 觸控模擬分別驗證。點地面、家具、取消、快轉、旋轉及縮放，手動存檔後重新載入，核對位置、需求、時間與互動進度。發布至 gh-pages 前確認無阻斷錯誤。正式網址比對 version.txt 與 index.pck，再重測玩家入口。

更改文字時用 fonttools 與 Debian fonts-noto-cjk 重新建立字型

```sh
sh tools/font.sh
```


## 自主生活測試

`godot --headless -s tests/scenario.gd -- 12 54 45 40 20 7` 依序指定飢餓、精力、衛生、如廁、娛樂初始值與天數。快速模擬 1 至 30 天並每天印出需求及累計使用次數，不讀寫玩家存檔。調整 life.gd 頂部的 DECAY、RATES、WARNING、TRIGGER、BENEFIT、GAIN 和 DURATION 可改變平衡。
