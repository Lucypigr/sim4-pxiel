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

## M04 建築及商城

- Kay Lousberg，[KayKit Furniture Bits 1.0](https://github.com/KayKit-Game-Assets/KayKit-Furniture-Bits-1.0/tree/96d5930a8dbdb363409bbc2d3341718b00e17c9c)，CC0 1.0，見 art/KayKit-LICENSE.txt。從已核對的快取新增下列 12 組 glTF 與同名 bin，沿用共用貼圖。
- bed_single_A、armchair、couch、chair_B、shelf_B_small_decorated、lamp_table、cabinet_small_decorated、cactus_small_A、cactus_medium_B、table_small、cabinet_medium、table_medium_long。
- 沿用 M03 Restaurant Bits。地板、牆、門窗由 house.gd 原創程序建模，商城縮圖由 builder.gd 即時渲染。更新 Noto Sans CJK TC 字型子集。

## M05 人物創建與換裝

沿用 Pixel Days 原創程序式 3D 居民、身體及四肢關節。resident.gd 依 profile.gd 組合 4 髮型、3 臉部、3 體型、4 上衣、3 褲裝、3 鞋款與 3 配件，另可不戴配件。23 種造型選項不含 6 種膚色及 12 種配色。運動動作由現有關節驅動。衣櫃重用既有 KayKit 櫃體。

本次未匯入外部人物模型、骨架或動畫。Quaternius、KayKit Character Animations 未打包。tools/font.sh 依原 Noto Sans CJK TC 授權產生 Big5 常用漢字、介面字元及可列印 ASCII 的字型子集，部分罕用人名及表情符號可能缺字。
