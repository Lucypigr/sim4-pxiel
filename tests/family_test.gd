extends SceneTree
const Family = preload("res://family.gd")
const Life = preload("res://life.gd")
const Looks = preload("res://profile.gd")

func _init():
 var f = Family.new()
 var first = Life.new()
 f.attach(first)
 first.set_auto(false)
 first.order(7,0)
 first.tick(4)
 var old = first.snapshot()
 assert(f.restore(old))
 assert(f.members[0].snapshot().jobs==old.jobs)
 for j in range(1,4): assert(f.add_person(Looks.make(j)))
 assert(not f.add_person(Looks.make()))
 f.funds = 758
 var saved = f.snapshot()
 assert(f.restore(JSON.parse_string(JSON.stringify(saved))))
 assert(f.members.size()==4 and f.funds==758)
 assert(f.members[2].plot.issue("buy",Vector2i(16,0),Vector2i.ZERO,32,0,0,-1,f.members[0].cell))
 assert(f.members[3].plot.state.cash==698)
 assert(f.members[0].plot.undo())
 assert(not f.restore({"version":4}) and f.funds==758)
 var positions = {}
 for s in f.members:
  assert(is_same(s.home,f.members[0].home))
  s.set_auto(true)
 for tick in 33600:
  f.selected = tick%4
  positions.clear()
  f.tick(0.1)
  for s in f.members:
   assert(not positions.has(s.cell))
   positions[s.cell] = true
   assert(f.traffic[s.cell]==s.get_instance_id())
   if not s.path.is_empty() and s.fraction>0: assert(f.traffic[s.path[0]]==s.get_instance_id())
 for s in f.members:
  print(s.profile.name," ",s.needs.map(func(n): return roundi(n))," ",s.uses," decisions ",s.decisions)
  assert(s.minutes>10080 and s.decisions>10 and s.uses["0"]>0 and s.uses["1"]>0)
 print("PASS family")
 quit()
