# 像素日常 Pixel Days · M01

[開啟住宅](https://lucypigr.github.io/sim4-pxiel/) · [素材與授權](ASSET_CREDITS.md) · [交接](HANDOFF.md)

橫向開啟支援 WebGL 2 的瀏覽器。點空地走動，拖曳平移，滑鼠滾輪或「＋」「－」縮放。「旋轉」每次轉 90 度，「置中」重設位置與縮放。

點床、餐桌、淋浴底座、沙發或庭院長椅。下排也可直接選四種行為，點中央進度取消。上排可暫停、正常或加速四倍。三個數值越高代表需求滿足程度越高。每十秒及完成行為後自動存檔，離開前可手動存檔並等候瀏覽器寫入。存檔只保留在相同瀏覽器與來源，清除網站資料可能遺失。

## 開發與驗證

安裝 Godot 4.7.2 stable 及同版 Web 模板。使用 Linux 執行

```sh
mkdir -p build
touch build/.gdignore
godot --headless --import
timeout 20 godot --headless -s tests/life_test.gd
timeout 20 godot --headless -s tests/home_test.gd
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
