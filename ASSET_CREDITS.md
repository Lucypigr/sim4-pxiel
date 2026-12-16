# M01 素材紀錄

- [KayKit Furniture Bits 1.0](https://github.com/KayKit-Game-Assets/KayKit-Furniture-Bits-1.0/tree/96d5930a8dbdb363409bbc2d3341718b00e17c9c)，作者 Kay Lousberg。已核對來源 LICENSE.txt，CC0 1.0，副本見 art/KayKit-LICENSE.txt。art 只收錄實際使用的 12 組 glTF、對應 bin 與共用 furniturebits_texture.png。Godot 直接匯入。
- Pixel Days M01 原創程式建模。resident.gd 為戴綠帽的居民及關節動畫，house.gd 製作住宅、庭院、淋浴、廚具與衛浴等場景物件。沿用本專案權利設定，未宣告為 CC0。
- Quaternius [Ultimate Modular Men](https://quaternius.com/packs/ultimatemodularcharacters.html) 及 [Women](https://quaternius.com/packs/ultimatemodularwomen.html) 官網標示 CC0。官方 Drive 的 Casual_Hoodie、Casual_2、Casual.gltf 下載均回報配額超限。未匯入，未核對骨架，未套用 KayKit Character Animations。
- [Noto Sans CJK TC Regular](https://github.com/notofonts/noto-cjk) 2.004，Google，SIL OFL 1.1，已依介面文字製作 art/Days.otf 子集，見 art/OFL.txt。
- [Godot 4.7.2 授權與第三方聲明](https://godotengine.org/license/)，MIT。使用官方單執行緒 Web 匯出模板。

## M02

重用 M01 的 KayKit Furniture Bits 1.0（Kay Lousberg，CC0）茶几與 book_set，以及原創馬桶。電視、櫃架、螢幕風景、手持書和新動作由 Pixel Days 以 GDScript 建模製作。KayKit 1.0 清單無電視模型，沒有再次下載素材。沿用 Noto Sans CJK TC 2.004，依新增介面重建字型子集。

## M03 · KayKit Restaurant Bits 1.0

Kay Lousberg，[作者頁](https://kaylousberg.itch.io/restaurant-bits) 與 [官方儲存庫固定版本](https://github.com/KayKit-Game-Assets/KayKit-Restaurant-Bits-1.0/tree/153c8a7535b48237854cb54ff6890679f8c574d1)。已核對 CC0 1.0，副本見 art/restaurant/LICENSE.txt。

只從 addons/kaykit_restaurant_bits/Assets/gltf 選取 13 個 glTF 模型、13 個相依 bin 及 1 張共用 restaurantbits_texture.png。逐檔核對 Git blob。Godot 4.7.2 直接匯入。

- 冰箱、砧板、爐具、煎鍋、切菜工具使用 fridge_A、cuttingboard、stove_multi_countertop、pan_A、knife。
- 餐盤、髒餐盤、餐點、湯碗使用 plate、plate_dirty、food_dinner、stew_bowl。
- 食材使用 food_ingredient_carrot、food_ingredient_steak、food_ingredient_lettuce、food_ingredient_bun。

洗衣機、垃圾桶、掃具、其餘配菜與髒污由本專案程式建模。沿用原居民關節製作動作，沒有新增第三方動畫。依新增選單重建既有 Noto 字型子集。

## M05 人物模組預覽

沿用 Pixel Days 原創程序式 3D 居民與手臂、腿部關節。profile.gd 和 resident.gd 組合 4 種髮型、3 種臉部、3 種體型、4 種上衣、3 種褲裝、3 種鞋款與 3 種配件，另可不戴配件。共 23 種造型選項，不包含 6 種膚色及 12 種配色。新增運動關節動作。

再次核對 Quaternius [Modular Men](https://quaternius.com/packs/ultimatemodularcharacters.html) 和 [Modular Women](https://quaternius.com/packs/ultimatemodularwomen.html) 的 CC0 標示。官方 Drive 的 Casual_Hoodie 和 Casual 仍回報配額超限。未改用非官方轉載。已查閱 [KayKit Character Animations](https://kaylousberg.itch.io/kaykit-character-animations) 的 CC0 標示，原創關節可直接驅動本次動作，未匯入外部骨架或動畫。新增外部人物素材 0 件。

Noto Sans CJK TC 子集加入 Big5 常用漢字與可列印 ASCII，以支援自訂姓名。部分罕用字和表情符號仍可能缺字。
