# Pixel Days M04 v0.4.0

基於 main 72fa224（M03）。Godot 4.7.2 Compatibility，單執行緒 Web。入口 home.tscn，操作與建置見 README。

- 右側「建築」或 B 暫停生活。「地塊」切換獨立沙盒、清空、四房範例。家庭初始 20,000，範例按各步計價後餘 4,722。重建會清除原宅，離開建築前可撤銷。
- plot.gd 保存 17×11 格線、家具實例及資金，issue 驗證並提交交易。builder.gd 控制輸入和預覽，house.gd 建模。life.gd 的 reindex 和 apply_layout 重建占用、尋路與行為，家庭存檔 v4 可讀 v1～3。沙盒另存 sandbox.json。庫存與髒污沿用 M03 家庭共用資料。
- 六組 Godot 測試通過。tests/build_test.gd 覆蓋四房建造、入住、讀檔與七日自主生活。tests/site_test.gd 檢查 34 件商品四向占地及睡眠中移床。Web 結果見 docs/DEVLOG.md。
- 範例建造會拒絕覆蓋居民，初始格 (5,8) 可施工。只支援單層，未驗 iPhone Safari。下一步先整合 m05-family 與此分支的存檔、預約與住戶站位，再做多人回歸。勿直接覆蓋兩端 life.gd。

正式版 [8fc885c](https://github.com/Lucypigr/sim4-pxiel/commit/8fc885cc771eac316e02439cc2f5928149b463fe) 已部署。gh-pages 7989448，正式站遊戲檔及商城入口已核對。
