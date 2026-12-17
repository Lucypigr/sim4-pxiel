extends SceneTree
const Family = preload("res://family.gd")
const Life = preload("res://life.gd")
const Looks = preload("res://profile.gd")

func _init():
 var legacy = Life.new()
 legacy.set_auto(false)
 var plot = legacy.plot
 var p = Vector2i(1,1)
 assert(plot.issue("blank",p,p,0,0,0,-1,legacy.cell))
 assert(plot.issue("buy",p,p,25,0,2,-1,legacy.cell))
 legacy.apply_layout()
 assert(legacy.interact(25))
 legacy.tick(4)
 var f = Family.new()
 assert(f.restore(JSON.parse_string(JSON.stringify(legacy.snapshot()))))
 var first = f.members[0]
 assert(is_equal_approx(first.elapsed,legacy.elapsed) and first.plot.state==plot.state and first.target==25)
 for i in range(1,4): assert(f.add_person(Looks.make(i)))
 var second = f.members[1]
 for s in f.members: s.set_auto(false)
 assert(not second.interact(25))
 f.protect_cells()
 plot = first.plot
 assert(not plot.issue("wall",second.cell,second.cell,0,0,0,-1,first.cell))
 for x in [5,9,13]:
  assert(plot.issue("buy",Vector2i(x,1),p,25,0,0,-1,first.cell))
 f.apply_layout()
 assert(is_equal_approx(first.elapsed,legacy.elapsed) and f.funds==16480)
 f.selected = 1
 assert(f.claim_bed(25))
 assert(first.bed==37 and second.bed==25)
 first.cancel()
 for s in f.members:
  assert(s.interact(s.find_role(0)))
 f.tick(8)
 for s in f.members:
  assert(s.action()==0 and s.target==s.bed)
  assert(s.reservations[s.bed]==s.get_instance_id())
 var saved = JSON.parse_string(JSON.stringify(f.snapshot()))
 assert(f.restore(saved))
 assert(f.selected==1 and f.members[1].bed==25)
 assert(f.members[0].bed==37)
 for s in f.members: assert(s.action()==0 and s.target==s.bed)
 f.protect_cells()
 assert(f.members[0].plot.issue("move",Vector2i(0,1),p,25,0,1,25,f.members[0].cell))
 f.apply_layout()
 f.tick(2)
 assert(f.members[1].action()==0 and f.members[1].bed==25)
 assert(f.funds==16480)
 print("PASS v4 furnished lot, occupied bed, 4 beds, assignment swap, cross-member protection, reload and move")
 quit()
