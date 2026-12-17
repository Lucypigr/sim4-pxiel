extends SceneTree

func _init():
 run.call_deferred()

func run():
 var ui = load("res://home.tscn").instantiate()
 ui.persistent = false
 root.add_child(ui)
 await process_frame
 ui.set_speed(0)
 var state = ui.family.snapshot()
 var sizes = [Vector2i(1024,576),Vector2i(1280,720),Vector2i(640,360)]
 var dense = [Vector2i(1266,585),Vector2i(2532,1170),Vector2i(844,390)]
 assert(ui.screen.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST)
 for j in 3:
  assert(ui.render_size(Vector2i(1280,720),j)==sizes[j])
  assert(ui.render_size(Vector2i(2532,1170),j)==dense[j])
  var before = ui.camera.transform
  var zoom = ui.camera.size
  ui.quality_button.pressed.emit()
  assert(ui.camera.transform==before and ui.camera.size==zoom)
  assert(ui.scene.size==ui.render_size(root.size,ui.quality))
  assert(ui.sun.shadow_enabled==(ui.quality!=2))
  assert(state==ui.family.snapshot())
  for turn in 4:
   ui.rotate_view()
   ui.change_zoom(1.08)
   for id in [0,1,2,3,20]:
    var hit = ui.house.objects[id].position+Vector3.UP*ui.HEIGHTS[id]
    ui.pick(ui.camera.unproject_position(hit)*ui.size/Vector2(ui.scene.size))
    assert(ui.page==id)
    ui.close_menu()
   ui.enter_build()
   for pos in [Vector2i(1,1),Vector2i(6,7),Vector2i(16,10)]:
    assert(ui.builder.grid_point(ui.builder.project(pos.x,pos.y))==pos)
   ui.leave_build()
   ui.reset()
 print("PASS display, isolated settings, 3 scales x 4 turns, furniture hits and build grid")
 quit()
