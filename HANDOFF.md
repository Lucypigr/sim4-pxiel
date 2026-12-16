# M02 交接 · v0.2.0

Godot 4.7.2 Compatibility，main 原始碼，gh-pages 單執行緒 Web。正式入口 https://lucypigr.github.io/sim4-pxiel/ ，發布對應見 version.txt。

- home.tscn → home.gd。左側開關、優先插入及任務取消，下方七種活動。橘紅需求條及頭頂驚嘆號提示低需求。
- life.gd 管理資料、固定步進、效用評分、佇列與存檔。共用 reservations 字典可跨居民預約家具編號及操作格。只有一名居民，尚未實作多人移動避讓。house.gd 和 resident.gd 負責電視、書及動畫。
- user://days.json v2 保存五項需求、格子、分鐘、使用次數、自主開關和活動。載入時重建路徑及占用，恢復正常速度。v1 補如廁 76、娛樂 66，保留既有三項需求及執行進度，自主預設關。
- 閱讀 README 重跑自訂情境及完整回歸。七日情境、四向互動、手動優先、替代選擇、占用、取消與存檔測試通過。驗收與部署詳見 docs/DEVLOG.md。
- 下一步先驗證 iPhone Safari 實機觸控與效能。建築與多人需求待確認。

已發布 main 4f474aa → gh-pages ed9c058，正式站觸控驗證通過。其後僅補驗收文件。
