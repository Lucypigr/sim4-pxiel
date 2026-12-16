extends SceneTree
const Life = preload("res://life.gd")

func fresh():
 var s = Life.new()
 s.set_auto(false)
 s.needs[0] = 10.0
 return s

func reload_save(s):
 var copy = Life.new()
 assert(copy.restore(JSON.parse_string(JSON.stringify(s.snapshot()))))
 return copy

func _init():
 for r in 8:
  var s = fresh()
  var stock = s.home.stock.duplicate()
  assert(s.order(7,r))
  var phases = []
  for j in 1500:
   if s.current.is_empty(): break
   var a = s.action()
   if a>=0 and a not in phases and s.elapsed>0.2:
    phases.append(a)
    s = reload_save(s)
    var cancelled = reload_save(s)
    cancelled.cancel()
    assert(cancelled.current.is_empty() and cancelled.reservations.is_empty())
    if a<11: assert(cancelled.home.stock==stock and cancelled.home.meals.is_empty())
    else: assert(cancelled.home.meals[0].left==s.home.RECIPES[r][4])
   s.tick(0.05)
  assert(phases==[7,8,9,10,11] and s.current.is_empty())
  for k in s.home.RECIPES[r][1]: stock[k] -= 1
  assert(s.home.stock==stock and s.home.dirt[0]==1 and s.needs[0]>20)
  for j in s.home.RECIPES[r][4]-1:
   assert(s.order(11))
   s.tick(10)
  assert(s.home.meals.is_empty() and s.home.dirt[0]==s.home.RECIPES[r][4])
  assert(not s.order(11))
 var s = fresh()
 s.home.stock.fill(0)
 assert(not s.order(7,1))
 assert(s.order(19))
 s.tick(10)
 assert(s.home.can_pay(1))
 s.home.dirt = [2,3,5.0,2,1]
 for a in s.home.CHORES:
  var before = s.home.clean()
  assert(s.order(a))
  s.tick(0.3)
  s.cancel()
  assert(s.reservations.is_empty() and s.home.dirt[a-13]>0)
  assert(s.order(a))
  s.tick(16)
  assert(s.home.clean()>before)
 var old = s.snapshot()
 old.version = 2
 old.cell = [7,6]
 old.erase("house")
 assert(s.restore(old) and s.cell==Vector2i(8,6))
 assert(s.order(7,0))
 s.tick(4)
 assert(s.order(12,-1,true))
 s = reload_save(s)
 s.tick(50)
 assert(s.home.meals.size()==1 and s.home.meals[0].left==1)
 s.tick(150)
 assert(s.home.meals.is_empty() and s.home.dirt[1]>=2)
 s = fresh()
 s.needs.fill(85.0)
 s.needs[0] = 45
 s.set_auto(true)
 s.tick(0.1)
 assert(s.current.op==7)
 s.tick(35)
 assert(s.home.meals.size()==1)
 s = fresh()
 s.needs.fill(80.0)
 s.home.dirt[0] = 5
 s.set_auto(true)
 s.tick(0.1)
 assert(s.current.op==13)
 s.needs[3] = 2
 s.tick(0.1)
 assert(s.target==18 and not s.busy(22))
 print("PASS 8 recipes, 40 stage reloads and cancels, leftovers, expiry, chores, v2, emergency")
 quit()
