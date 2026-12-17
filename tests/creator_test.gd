extends SceneTree
const Looks = preload("res://profile.gd")
func _init():
 run.call_deferred()

func run():
 var ui = load("res://home.tscn").instantiate()
 ui.persistent = false
 root.add_child(ui)
 await process_frame
 ui.sim.interact(0)
 ui.sim.interact(9)
 ui.sim.tick(6)
 var state = ui.sim.snapshot()
 var specimen = Looks.make()
 for i in Looks.FIELDS.size():
  for value in Looks.limit(i):
   Looks.change(specimen,i,value)
   ui.actor.dress(ui.house,specimen,0)
   assert(ui.actor.parts.size()==5)
   for j in 2:
    assert(ui.actor.parts[1+j*2].get_parent()==ui.actor.arms[j])
    assert(ui.actor.parts[2+j*2].get_parent()==ui.actor.legs[j])
   for part in ui.actor.parts: assert(part.global_transform.is_finite())
 ui.actor.dress(ui.house,ui.sim.profile,1)
 var actor = ui.actor
 var arm = actor.arms[0]
 ui.open_menu(4)
 var editor = ui.editor
 editor.wear(3)
 for i in range(5,13): editor.cycle(i)
 editor.field.text = "小雨"
 editor.select_tab(2)
 editor.trait_click(8)
 editor.trait_click(1)
 assert(editor.draft.traits.size()==2)
 editor.trait_click(10)
 editor.apply_changes()
 assert(ui.sim.profile.name=="小雨" and ui.sim.profile.wear==3)
 assert(ui.sim.snapshot()==state and ui.actor.arms[0]==arm)
 assert(ui.actor.wearing==1)
 ui.sim.cancel()
 ui._process(0.1)
 assert(ui.actor.wearing==3)
 for i in range(1,4):
  ui.edit_person(true,0)
  ui.editor.random_person()
  ui.editor.turn(PI)
  ui.editor.zoom(1.1)
  ui.editor.apply_changes()
  assert(ui.family.selected==i)
  ui.sim.set_auto(false)
 for i in 4: ui.select_member(i)
 ui.select_member(0)
 ui.sim.cancel()
 ui.exercise()
 for i in 80:
  ui._process(0.1)
  if ui.sim.action()==21: break
 assert(ui.actor.wearing==2)
 var active = ui.sim
 var moving = active.snapshot()
 ui.select_member(1)
 assert(active.snapshot()==moving)
 ui.enter_build()
 ui._process(2)
 assert(active.snapshot()==moving)
 ui.leave_build()
 assert(active.action()==21)
 for i in 100: ui._process(0.1)
 assert(ui.actors[0].wearing==3)
 print("PASS creator wardrobe traits selection animation continuity and exercise")
 quit()
