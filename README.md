# 像素日常 Pixel Days · M04

[開啟住宅](https://lucypigr.github.io/sim4-pxiel/) · [素材與授權](ASSET_CREDITS.md) · [交接](HANDOFF.md)

橫向開啟支援 WebGL 2 的瀏覽器。點空地走動，拖曳平移，滑鼠滾輪或「＋」「－」縮放。「旋轉」每次轉 90 度，「置中」重設位置與縮放。

點床、餐桌、淋浴底座、沙發、長椅、馬桶、茶几書本或電視。下排也可直接指定活動。五條需求依次為飢餓、精力、衛生、如廁、娛樂。橘紅色與頭頂驚嘆號表示需求偏低。

左側自主生活可切換。新遊戲預設開，舊存檔首次升級預設關。手動指令會取代自主活動。連續指定手動活動會依序執行，含當前任務最多六項。點左側任務的 × 取消。先點「優先插入」再選活動，會先做新活動，再接續原任務。滿六項時先取消一項。佇列等待時不預占家具。

上排可暫停、正常或加速四倍。五個數值越高代表需求滿足程度越高。每十秒及完成行為後自動存檔，離開前可手動存檔並等候瀏覽器寫入。存檔只保留在相同瀏覽器與來源，清除網站資料可能遺失。

## 單層建築

按右側「建築」暫停生活。先在「地塊」選「獨立沙盒」即可在另一份空地存檔試蓋，切回家庭會保留正式資金與住宅。清空地塊和四房範例都會移除舊屋及家具，不退款。範例用同一套建築交易逐步重建，花費 15,278。若居民擋住施工位置，請先回生活移開居民。原宅外框和圍欄在地塊選單整組切換。

- 選房間、牆壁、拆牆或地板，拖曳選區。門窗點現有牆格，按樣式切換後確認。牆 $30、改色 $8、門窗 $48、地板 $6，按變更格數計費。點上排牆面按鈕循環自動、全牆、半牆、隱藏。
- 商城依名稱、類別與價格查找，點縮圖再點地面。點家具底部可移動、配色、旋轉或出售。綠色可放置、紅色受阻、藍色為操作格。選「平移」拖動畫面，雙指縮放，按「轉向」旋轉鏡頭。
- 家庭初始 $20,000。移動、旋轉及配色免費，出售回收 75%。離開建築會儲存並結束本輪撤銷紀錄。PC 用 B 切換模式、M 商城、R 旋轉、Enter 確認、Delete 出售、Z 撤銷、Y 重做、Esc 返回。
- [建築畫面](docs/m04-build.png) · [商城](docs/m04-shop.png) · [入住後](docs/m04-home.png)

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
timeout 35 godot --headless -s tests/build_test.gd
timeout 35 godot --headless -s tests/site_test.gd
godot --headless --export-release Web build/index.html
python3 -m http.server 8080 --bind 127.0.0.1 --directory build
```

測試各須印出 PASS，且無 SCRIPT ERROR。用 Chromium 開啟 http://127.0.0.1:8080/，以 1280×720 和 844×390 觸控模擬分別驗證。點地面、家具、取消、快轉、旋轉及縮放，手動存檔後重新載入，核對位置、需求、時間與互動進度。發布至 gh-pages 前確認無阻斷錯誤。正式網址比對 version.txt 與 index.pck，再重測玩家入口。

更改文字時用 fonttools 與 Debian fonts-noto-cjk 重新建立字型

```sh
cat *.gd > /tmp/chars
echo '0123456789 /:+-×%·' >> /tmp/chars
pyftsubset /usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc --font-number=3 --text-file=/tmp/chars --output-file=art/Days.otf
```


## 自主生活測試

`godot --headless -s tests/scenario.gd -- 12 54 45 40 20 7` 依序指定飢餓、精力、衛生、如廁、娛樂初始值與天數。快速模擬 1 至 30 天並每天印出需求及累計使用次數，不讀寫玩家存檔。調整 life.gd 頂部的 DECAY、RATES、WARNING、TRIGGER、BENEFIT、GAIN 和 DURATION 可改變平衡。
