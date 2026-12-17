extends SceneTree

class TestLife extends "res://life.gd":
 func load_game(): return false
 func save_game(): return true

func _init():
 run.call_deferred()

func run():
 var home = load("res://home.tscn").instantiate()
 home.sim = TestLife.new()
 home.persistent = false
 root.add_child(home)
 await process_frame
 for turn in 4:
  home.rotate_view()
  home.change_zoom(1.13)
  for i in [0,1,2,3,17,9,18,19]:
   var point = home.house.objects[i].position+Vector3.UP*home.HEIGHTS[i]
   home.pick(home.camera.unproject_position(point)*home.size/Vector2(home.scene.size))
   assert(home.page==i)
   home.sheet.get_child(2 if i==0 else 1).get_child(0).pressed.emit()
   assert(home.sim.target==i)
   home.set_speed(4)
   for j in 210:
    home._process(0.05)
    if home.sim.target<0: break
   assert(home.sim.uses[str(i)]==turn+1)
  for i in [7,12,13,20,21,22,23,24]:
   var point = home.house.objects[i].position+Vector3.UP*home.HEIGHTS[i]
   home.pick(home.camera.unproject_position(point)*home.size/Vector2(home.scene.size))
   assert(home.page==i)
   home.close_menu()
  home.reset()
 home.sim.set_auto(false)
 home.open_menu(20)
 home.sheet.get_child(2).get_child(0).pressed.emit()
 assert(home.page==-1)
 home.sheet.get_child(2).get_child(4).pressed.emit()
 var phases = []
 for j in 400:
  home._process(0.05)
  var a = home.sim.action()
  if a>=7 and a not in phases:
   phases.append(a)
   if a<10: assert(home.props.tools[a].visible)
   else: assert(home.props.held.visible)
  if home.sim.current.is_empty(): break
 assert(phases==[7,8,9,10,11] and home.sim.home.meals[0].left==2)
 home.open_menu(-3)
 home.sheet.get_child(2).get_child(0).pressed.emit()
 for j in 60: home._process(0.05)
 assert(home.sim.home.dirt[0]==0 and not home.props.dishes[0].visible)
 print("PASS projected furniture picks and animated interactions in four views")
 quit()
