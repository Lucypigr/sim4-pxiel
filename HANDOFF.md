# M03 交接 · v0.3.0

Godot 4.7.2 Compatibility，main 為原始碼，gh-pages 保存單執行緒 Web。正式入口 https://lucypigr.github.io/sim4-pxiel/ ，建置來源見 version.txt。

- home.tscn → home.gd。點家具或右側「料理」「家務」，開選單時暫停。MENUS 管理家具指令，保留 M02 底列快捷鍵、六項佇列與自主開關。
- life.gd 管理路線、預約、佇列、AI 和存檔。household.gd 管理食譜、庫存、餐點批次、時間和髒污。取材扣庫存，備料至盛盤前取消退料。盛盤產生唯一批次，吃完才扣份數並新增髒餐具。餐點過期轉垃圾。
- house.gd、props.gd、resident.gd 管理靜態家具、動態道具與角色。素材清單見 ASSET_CREDITS.md。
- user://days.json v3 可讀 v1、v2，保留舊需求、時間、可恢復的行為與佇列。舊角色在新增占地時移到對應操作格。讀檔會重新尋路並恢復正常速度。
- README 有完整回歸指令。tests/household_test.gd 涵蓋八道料理共 40 個階段的重載與取消、剩餐、髒污、舊存檔及緊急需求。詳見 docs/DEVLOG.md。
- 下一步補 iPhone Safari 實機驗證。單人原型，M07 前免費補給，尚無正式經濟。

正式站已核對 e9d1161 → gh-pages 88ef54e，後續提交只補驗收紀錄。
