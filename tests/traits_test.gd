extends SceneTree
const Life = preload("res://life.gd")
const Looks = preload("res://profile.gd")
func scenario(traits):
 var s = Life.new()
 s.profile.traits = traits
 s.needs.fill(75.0)
 s.set_auto(true)
 return s

func _init():
 for pair in [[0,1],[2,3],[5,6]]:
  assert(not Looks.compatible([pair[0]],pair[1]))
  assert(not Looks.compatible([pair[1]],pair[0]))
 for id in [0,1,2,3]:
  var s = scenario([id])
  var threshold = 3.0 if id in [0,2] else 5.0
  s.home.dirt[2] = threshold/2
  s.tick(0.1)
  assert((s.current.get("op")==15)==(id in [0,2]))
 for id in [4,10]:
  var s = scenario([id])
  s.needs[0] = 50
  s.tick(0.1)
  assert(s.current.r==(7 if id==4 else 6))
 for id in [5,6,7,8]:
  var s = scenario([id])
  s.tick(0.1)
  if id==5: assert(s.target==17 and s.current.get("op",-1)!=21)
  if id==6: assert(s.target in [7,9])
  if id==7: assert(s.current.op==21)
  if id==8: assert(s.target in [7,9,19])
 var night = scenario([11])
 var positive = scenario([9])
 var base = scenario([])
 for s in [night,positive,base]:
  s.minutes = 1200
  s.set_auto(false)
  s.tick(8)
 assert(night.needs[1]>base.needs[1] and positive.needs[4]>base.needs[4])
 assert(Looks.bias([11],0,21)<Looks.bias([11],0,10))
 for id in 12:
  var s = scenario([id])
  s.needs[3] = 3
  s.tick(0.1)
  assert(s.target==18)
 print("PASS 12 traits, opposition pairs, critical needs")
 quit()
