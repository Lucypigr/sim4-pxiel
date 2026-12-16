extends SceneTree

class TestLife extends "res://life.gd":
 func load_game(): return false
 func save_game(): return true

func _init():
 run.call_deferred()

func run():
 var home = load("res://home.tscn").instantiate()
 home.sim = TestLife.new()
 root.add_child(home)
 await process_frame
 for turn in 4:
  home.rotate_view()
  home.change_zoom(1.13)
  for i in [0,1,2,3,17]:
   var point = home.house.objects[i].position+Vector3.UP*[0.65,0.95,0.25,0.64][home.sim.ITEMS[i][3]]
   home.pick(home.camera.unproject_position(point)*home.size/Vector2(home.scene.size))
   assert(home.sim.target==i)
   home.set_speed(4)
   for j in 210:
    home._process(0.05)
    if home.sim.target<0: break
   assert(home.sim.uses[str(i)]==turn+1)
  home.reset()
 print("PASS projected furniture picks and animated interactions in four views")
 quit()
