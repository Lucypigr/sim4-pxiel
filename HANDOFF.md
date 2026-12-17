# Pixel Days M05 v0.5.0

從 main 4f0ecb3（M04）整合 m05-family d53d0ae 的人物功能。Godot 4.7.2 Compatibility，單執行緒 Web。入口 home.tscn。操作、字型及測試指令見 README。

- 右側「家庭」新增、切換或編輯 1～4 名成人。「衣櫃」可編輯四套衣服，睡眠與運動前後自動換裝。點床可指定給目前人物，移床後仍保留。外觀和三項相容特質由 profile.gd、creator.gd、resident.gd 管理。
- family.gd 統一時間步進、格位通行與床位。每人 life.gd 各有需求、AI 與佇列，共用 household.gd、plot.gd 和家具預約。進建築先 protect_cells，離開時 apply_layout 重建全家路徑。資金只由 plot.state.cash 管理。
- 家庭存檔 v5 保存一份 lot、house、view、selected 和 1～4 筆個人資料。沿用 days.json 與 sandbox.json。v1～4 原居民轉為首位成員。預覽分支沒有 lot 的 v5 保留其 funds。未知版本停止寫入。
- 10 組 Godot 回歸通過，包含四人七日、四床分配、舊宅遷移及 M04 建築交易。Web 驗證見 docs/DEVLOG.md。下一步優先驗證 iPhone Safari 中文輸入、長時間效能及罕用姓名字形。單層、單床同時一人，未加入戀愛婚育或職業。

Web 快速重整可能讀到上一筆存檔。離開前請手動存檔並預留瀏覽器寫入時間。

正式版 24d5f31 已部署至 gh-pages 38dcbf0，正式站檔案及新增成員流程已驗證。

## v0.5.1 畫面清晰度與 3D 渲染最佳化

- 基於 main 41efb4d。Godot 4.7.2 Compatibility，保留既有場景與素材。home.gd 的 sync_canvas 對齊 Web 邏輯尺寸與 DPR，render_size 只控制住宅 SubViewport，TextureRect 仍用最近鄰。投影需沿用實際 scene.size 及邏輯 size。
- 生活模式右側「家庭」下方切換三檔，預設精緻像素。獨立 user://display.cfg，不改 v5 家庭及沙盒存檔。效能模式關閉即時方向光陰影。
- tests/display_test.gd 驗證多檔尺寸、鏡頭、選取與建築格座標。docs/quality.html 提供同場景的 PC 與高 DPR 手機模擬截圖與量測。待補 iPhone Safari 真機、長時間 GPU 使用及耗電。

正式版本 d957bd0 已由 gh-pages 3c15aa1 發布，11 組回歸、正式遊戲檔、畫質切換與比較頁已驗證。詳見 docs/DEVLOG.md。
