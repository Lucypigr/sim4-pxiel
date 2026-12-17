extends SceneTree
const Life = preload("res://life.gd")
const Plot = preload("res://plot.gd")
class Isolated extends "res://life.gd":
 func load_game(): return false
 func save_game(): return true

func _init():
 run.call_deferred()

func run():
 var ui = load("res://home.tscn").instantiate()
 ui.sim = Isolated.new()
 ui.persistent = false
 root.add_child(ui)
 await process_frame
 var s = ui.sim
 var p = s.plot
 var b = ui.builder
 var a = Vector2i(5,4)
 ui.enter_build()
 var before = s.minutes
 ui._process(2)
 assert(s.minutes==before and b.visible)
 b.land_action("blank",true)
 assert(s.occupied.is_empty() and p.state.cash==20000)
 b.store_menu()
 assert(b.shop_cards.get_child_count()==4)
 b.search.text = "單人床"
 b.filter_shop(0)
 assert(b.shop_cards.get_child_count()==1)
 b.price.select(1)
 b.filter_shop(0)
 assert(b.shop_cards.get_child_count()==0)
 b.price.select(3)
 b.category.select(1)
 b.filter_shop(0)
 assert(b.shop_cards.get_child_count()==1)
 b.choose("buy",25)
 b.mark(Vector2i(2,1),true)
 b.spin()
 b.cycle()
 b.confirm()
 assert(s.occupied[Vector2i(2,1)]==25)
 b.choose("buy",25)
 b.mark(Vector2i(9,2),true)
 b.confirm()
 var second = p.last_id
 assert(second>=37 and s.plot.role(second)==0)
 assert(p.state.cash==18240)
 ui.leave_build()
 s.set_auto(false)
 assert(s.interact(second))
 s.tick(6)
 assert(s.action()==0)
 s.home.dirt[4] = 1
 var sleeping = s.elapsed
 ui.enter_build()
 b.mark(Vector2i(9,2),true)
 b.mark(Vector2i(11,2),true)
 b.spin()
 b.confirm()
 ui.leave_build()
 assert(s.target==second and s.elapsed==sleeping and s.home.dirt[4]==1)
 s.tick(40)
 assert(s.uses[str(second)]==1 and s.cell==s.ITEMS[second][2])
 ui.enter_build()
 b.mark(Vector2i(11,2),true)
 b.sell_item()
 assert(p.state.cash==18900 and s.ITEMS[second]==null)
 b.history(false)
 assert(p.state.cash==18240)
 b.history(true)
 assert(p.state.cash==18900)
 ui.leave_build()
 assert(s.interact(25))
 s.tick(50)
 assert(s.cell==s.ITEMS[25][2])
 var prior = s.snapshot()
 prior.version = 3
 prior.erase("lot")
 prior.cell = [5,8]
 var legacy = Life.new()
 assert(legacy.restore(prior) and legacy.plot.state.cash==20000)
 var t = Life.new()
 var saved = t.snapshot()
 t.plot.sandbox = true
 assert(t.save_path()!=legacy.save_path())
 assert(t.plot.issue("blank",a,a,0,0,0,-1,t.cell))
 t.plot.state.cash = 0
 assert(t.plot.issue("buy",a,a,25,0,0,-1,t.cell))
 assert(t.plot.state.cash==0 and saved.lot.cash==20000)
 t.plot.sandbox = false
 assert(not t.plot.issue("buy",Vector2i(9,2),a,25,0,0,-1,t.cell))
 var count = 0
 var catalog = Life.new()
 for i in Plot.SHOP.size():
  if Plot.SHOP[i].is_empty(): continue
  count += 1
  for j in 4:
   var q = catalog.plot
   q.state = q.blank()
   assert(q.issue("buy",Vector2i(7,4),a,i,j,1,-1,catalog.cell))
   catalog.reindex()
   if catalog.ITEMS[i][3]>=0: assert(catalog.free_cell(catalog.ITEMS[i][2]))
 assert(count==34)
 print("PASS mode, shop, 34 x 4 orientations, duplicate beds, mid-sleep move, money, v3, sandbox")
 quit()
