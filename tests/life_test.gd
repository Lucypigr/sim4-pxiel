extends SceneTree
const Life = preload("res://life.gd")
func _init():
 var s = Life.new()
 s.set_auto(false)
 for x in s.SIZE.x:
  for z in s.SIZE.y:
   var p = Vector2i(x,z)
   if s.free_cell(p): assert(s.select(p))
 s.cancel()
 for i in [0,1,2,3,17]:
  assert(s.select(s.ITEMS[i][1].position))
  for p in s.path: assert(s.free_cell(p))
  var prev = s.minutes
  s.speed = 0
  s.tick(10)
  assert(s.minutes==prev)
  s.speed = 4
  for j in 120:
   if s.action()>=0: break
   s.tick(0.05)
  assert(s.cell==s.ITEMS[i][2])
  s.tick(0.1)
  var copy = Life.new()
  assert(copy.restore(JSON.parse_string(JSON.stringify(s.snapshot()))))
  assert(copy.cell==s.cell and copy.target==i and is_equal_approx(copy.minutes,s.minutes))
  s.cancel()
  assert(s.action()==-1 and s.uses[str(i)]==0)
  s = copy
  s.needs.fill(10.0)
  for j in 620: s.tick(0.05)
  assert(s.uses[str(i)]==1 and s.needs[[1,0,2,1][s.ITEMS[i][3]]]>15)
 assert(not s.restore({"version":2}))
 assert(not s.select(Vector2i(6,2)))
 print("PASS routes, actions, pause, cancel, recovery")
 quit()
