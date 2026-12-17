extends Control

const Plot = preload("res://plot.gd")
const House = preload("res://house.gd")
const TOOLS = {"move":"家具","room":"房間","wall":"牆壁","floor":"地板","door":"門","window":"窗","erase":"拆牆","pan":"平移"}
const VIEWS = ["自動牆","全牆","半牆","隱藏牆"]
const USE = {4:"換裝",0:"睡眠",1:"用餐",2:"洗澡",3:"休息",7:"閱讀",9:"閱讀",12:"備料",13:"洗手",17:"坐下",18:"如廁",19:"觀影",20:"取材",21:"烹飪",22:"洗碗",23:"倒垃圾",24:"洗衣"}
var ui
var top = HBoxContainer.new()
var bottom = HBoxContainer.new()
var options = HBoxContainer.new()
var palette = ColorRect.new()
var sheet = VBoxContainer.new()
var keys = {}
var funds
var status
var view
var shop_cards
var price
var category
var search
var paging
var page = 0
var tool = "move"
var kind = 0
var selected = -1
var turn = 0
var tint = 0
var start = Vector2i.ZERO
var finish = Vector2i.ZERO
var marked = false
var legal = false
var dragging = false
var fingers = {}
var pinch = false
var plot
var hint = ""
var ghost
var style
var accept
var rotate
var sell

func button(row,title,cb,color="21544e"):
 var b = ui.chip(row,title,cb,color)
 b.custom_minimum_size.y = 37
 return b

func setup(root):
 ui = root
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for row in [top,bottom,options]: add_child(row)
 button(top,"回生活",ui.leave_build,"9e4934")
 funds = button(top,"",null,"80512e")
 button(top,"地塊",land)
 button(top,"撤銷",history.bind(false))
 button(top,"重做",history.bind(true))
 view = button(top,"半牆",height)
 button(top,"轉向",ui.rotate_view)
 button(top,"－",ui.change_zoom.bind(0.84))
 button(top,"＋",ui.change_zoom.bind(1.19))
 button(top,"置中",ui.reset)
 button(bottom,"商城",store_menu,"a05232")
 for key in TOOLS: keys[key] = button(bottom,TOOLS[key],choose.bind(key,0))
 status = button(options,"選取家具",null,"214451")
 style = button(options,"配色",cycle)
 rotate = button(options,"旋轉",spin)
 sell = button(options,"出售",sell_item,"a64a36")
 accept = button(options,"確認",confirm,"18714d")
 button(options,"取消",choose.bind("move",0),"774b40")
 add_child(palette)
 palette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 palette.color = Color("112f35d9")
 palette.add_child(sheet)
 palette.hide()
 hide()

func enter():
 plot = ui.sim.plot
 fingers.clear()
 pinch = false
 ui.house.mode = plot.view
 ui.update_camera()
 palette.hide()
 show()
 choose("move",0)
 fit()

func fit():
 if not visible: return
 funds.text = "沙盒 ∞" if plot.sandbox else "$ "+str(plot.state.cash)
 view.text = VIEWS[plot.view]
 for row in [top,bottom,options]:
  row.reset_size()
  row.scale = Vector2.ONE*minf(1.0,(size.x-10)/row.size.x)
  var y = 6 if row==top else size.y-6-bottom.size.y*bottom.scale.y
  if row==options: y -= 5+row.size.y*row.scale.y
  row.position = Vector2((size.x-row.size.x*row.scale.x)/2,y).round()
 if palette.visible:
  sheet.reset_size()
  sheet.scale = Vector2.ONE*minf(1,minf((size.x-12)/sheet.size.x,(size.y-12)/sheet.size.y))
  sheet.position = ((size-sheet.size*sheet.scale)*0.5).round()
 queue_redraw()

func choose(key,id=0):
 dismiss()
 tool = key
 kind = id
 marked = false
 turn = 0
 tint = 0
 selected = -1
 if tool=="floor" and id==0: kind = 1
 hint = ""
 refresh()

func styles():
 match tool:
  "floor": return Plot.FLOOR
  "wall","room": return Plot.PAINT
  "window": return Plot.WINDOWS
  "door": return Plot.DOORS
 return []

func cycle():
 if styles().is_empty(): tint = (tint+1)%Plot.COLORS.size()
 else: kind = (kind+1)%styles().size()
 refresh()

func spin():
 turn = (turn+1)%4
 refresh()

func height():
 plot.view = (plot.view+1)%4
 ui.house.mode = plot.view
 ui.update_camera()

func issue(commit):
 return plot.issue(tool,start,finish,kind,turn,tint,selected,ui.sim.cell,commit)

func refresh():
 if ghost!=null and is_instance_valid(ghost):
  ghost.hide()
  ghost.queue_free()
 ghost = null
 var furniture = tool=="buy" or (tool=="move" and selected>=0)
 var label = TOOLS.get(tool,"")
 if furniture: label = Plot.SHOP[kind][0]
 if tool=="buy": label += " $"+str(Plot.SHOP[kind][1])
 if tool=="floor": label += " $6/格"
 if tool=="wall": label += " $30/格"
 if tool in ["window","door"]: label += " $48"
 if tool=="move" and selected<0: label = "點家具移動或出售"
 if tool in ["room","floor","wall","erase"] and not marked: label += " · 拖曳選區"
 if marked:
  legal = issue(false)
  label = (label+" · 可放置") if legal else plot.error
  if furniture:
   var d = plot.item([kind,start.x,start.y,turn,tint])
   ghost = ui.house.furniture(d,kind,tint)
   ghost.position.y += 0.09
   for mesh in ghost.find_children("*","MeshInstance3D",true,false):
    var mat = StandardMaterial3D.new()
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.albedo_color = Color("56e7ac88" if legal else "ff554caa")
    mesh.material_override = mat
 for key in keys: keys[key].modulate = Color.WHITE if key==tool else Color("bad3ca")
 style.visible = furniture or not styles().is_empty()
 style.text = Plot.COLORS[tint] if styles().is_empty() else styles()[kind]
 rotate.visible = furniture or tool=="wall"
 rotate.text = "旋轉 "+str(turn*90)+"°"
 sell.visible = selected>=0
 if sell.visible: sell.text = "出售 +"+str(int(Plot.SHOP[kind][1]*0.75))
 status.text = hint if hint!="" else label
 accept.visible = marked
 accept.modulate = Color.WHITE if legal else Color("ff9292")
 fit()

func changed():
 ui.sim.reindex()
 ui.rebuild()
 choose("move",0)

func confirm():
 if not marked: return
 if issue(true): changed()
 else:
  hint = plot.error
  refresh()

func sell_item():
 if selected>=0 and plot.issue("sell",start,start,kind,turn,tint,selected,ui.sim.cell): changed()

func history(redo):
 if plot.undo(redo): changed()
 else:
  hint = "沒有可重做的操作" if redo else "沒有可撤銷的操作"
  refresh()

func clear(parent):
 for c in parent.get_children():
  parent.remove_child(c)
  c.queue_free()

func dismiss():
 palette.hide()
 clear(sheet)
 dragging = false

func land():
 dismiss()
 palette.show()
 button(sheet,"單層地塊 · 17 × 11",null)
 button(sheet,"切回家庭" if plot.sandbox else "獨立沙盒 · 無限資金",ui.switch_plot)
 button(sheet,"切換原宅外框與庭院圍欄",land_action.bind("shell"))
 button(sheet,"四房範例 · 從空地建造 $15278",land_action.bind("example"))
 button(sheet,"清空地塊 · 清除家具不退款",land_action.bind("blank"),"a64a36")
 button(sheet,"返回",dismiss)

func land_action(op,confirmed=false):
 if not confirmed and op!="shell":
  clear(sheet)
  button(sheet,"將移除現有建物及家具，不退費",null)
  button(sheet,"確認重建",land_action.bind(op,true),"a64a36")
  button(sheet,"取消",dismiss)
  return
 dismiss()
 var ok = plot.example(ui.sim.cell) if op=="example" else plot.issue(op,start,finish,0,0,0,-1,ui.sim.cell)
 if ok: changed()
 else:
  hint = plot.error
  refresh()

func store_menu():
 dismiss()
 palette.show()
 var row = HBoxContainer.new()
 sheet.add_child(row)
 category = OptionButton.new()
 price = OptionButton.new()
 search = LineEdit.new()
 search.placeholder_text = "搜尋家具"
 search.custom_minimum_size.x = 172
 row.add_child(search)
 for dropdown in [category,price]:
  row.add_child(dropdown)
  dropdown.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  dropdown.item_selected.connect(filter_shop)
 for title in ["全部分類"]+Plot.CATEGORIES: category.add_item(title)
 for title in ["全部價格","$300 以下","$301～700","$701 以上"]: price.add_item(title)
 search.text_changed.connect(filter_shop)
 button(row,"關閉",dismiss,"a64a36")
 shop_cards = HBoxContainer.new()
 shop_cards.custom_minimum_size = Vector2(644,196)
 sheet.add_child(shop_cards)
 row = HBoxContainer.new()
 sheet.add_child(row)
 button(row,"上一頁",flip.bind(-1))
 paging = button(row,"",null)
 paging.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 button(row,"下一頁",flip.bind(1))
 filter_shop(0)

func filter_shop(_unused):
 page = 0
 flip(0)

func flip(offset):
 clear(shop_cards)
 var matches = []
 var term = search.text.strip_edges()
 for id in Plot.SHOP.size():
  var info = Plot.SHOP[id]
  if info.is_empty(): continue
  if category.selected>0 and category.selected-1!=info[2]: continue
  if term!="" and not info[0].contains(term): continue
  if price.selected!=0 and price.selected!=(1 if info[1]<=300 else (2 if info[1]<=700 else 3)): continue
  matches.append(id)
 var count = maxi(1,ceili(matches.size()/4.0))
 page = posmod(page+offset,count)
 paging.text = "%d 件    %d / %d"%[matches.size(),page+1,count]
 for id in matches.slice(page*4,page*4+4):
  var info = Plot.SHOP[id]
  var d = plot.item([id,0,0,0,0])
  var col = VBoxContainer.new()
  col.custom_minimum_size.x = 158
  shop_cards.add_child(col)
  var viewport = SubViewport.new()
  col.add_child(viewport)
  viewport.own_world_3d = true
  viewport.size = Vector2i(158,124)
  viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
  var world = House.new()
  viewport.add_child(world)
  var model = world.furniture(d,id,0)
  var cam = Camera3D.new()
  viewport.add_child(cam)
  cam.environment = ui.camera.environment
  cam.projection = Camera3D.PROJECTION_ORTHOGONAL
  var lamp = DirectionalLight3D.new()
  viewport.add_child(lamp)
  lamp.rotation_degrees = Vector3(-49,-30,0)
  lamp.light_energy = 0.55
  var bounds = AABB()
  var initial = true
  for mesh in model.find_children("*","MeshInstance3D",true,false):
   var region = mesh.global_transform*mesh.get_aabb()
   bounds = region if initial else bounds.merge(region)
   initial = false
  cam.size = maxf(1.2,bounds.size.length()*1.07)
  cam.position = bounds.get_center()+Vector3(4,4,7)
  cam.look_at(bounds.get_center())
  var preview = TextureButton.new()
  preview.texture_normal = viewport.get_texture()
  preview.pressed.connect(choose.bind("buy",id))
  col.add_child(preview)
  var dims = d[1].size
  var nameplate = "%s  $%d\n%d×%d · %s"%[info[0],info[1],dims.x,dims.y,USE.get(info[3],Plot.CATEGORIES[info[2]])]
  var buy = button(col,nameplate,choose.bind("buy",id))
  buy.add_theme_font_size_override("font_size",15)

func grid_point(p):
 var hit = ui.floor_at(p)
 return Vector2i(roundi(hit.x),roundi(hit.z))

func project(x,z):
 return ui.camera.unproject_position(Vector3(x,0.04,z))*size/Vector2(ui.scene.size)

func outline(rect,color):
 var p = rect.position
 var e = rect.end
 var points = PackedVector2Array([project(p.x-0.5,p.y-0.5),project(e.x-0.5,p.y-0.5),project(e.x-0.5,e.y-0.5),project(p.x-0.5,e.y-0.5)])
 draw_colored_polygon(points,color)
 points.append(points[0])
 draw_polyline(points,Color(color,0.95),2)

func _draw():
 if not visible or palette.visible: return
 for x in 18: draw_line(project(x-0.5,-0.5),project(x-0.5,10.5),Color("473e4c45"))
 for z in 12: draw_line(project(-0.5,z-0.5),project(16.5,z-0.5),Color("473e4c45"))
 if marked:
  var rect = Rect2i(start.min(finish),(start-finish).abs()+Vector2i.ONE)
  if tool in ["buy","move"]:
   var d = plot.item([kind,start.x,start.y,turn,tint])
   rect = d[1]
   if d[2]!=null: outline(Rect2i(d[2],Vector2i.ONE),Color("1e83dd88"))
  outline(rect,Color("158f6255" if legal else "de323688"))

func mark(p,first):
 hint = ""
 if tool=="move" and selected<0:
  selected = ui.sim.occupied.get(p,-1)
  if selected<0:
   hint = "請點家具底部"
   refresh()
   return
  var piece = plot.state.pieces[selected]
  kind = piece[0]
  turn = piece[3]
  tint = piece[4]
  p = Vector2i(piece[1],piece[2])
 if first or tool in ["buy","move","door","window"]: start = p
 finish = p
 marked = true
 refresh()

func _gui_input(e):
 if palette.visible or pinch: return
 if e is InputEventMouseButton and e.button_index==1:
  dragging = e.pressed
  if dragging and tool!="pan": mark(grid_point(e.position),true)
 elif e is InputEventMouseMotion and dragging:
  if tool=="pan":
   ui.focus += ui.floor_at(e.position-e.relative)-ui.floor_at(e.position)
   ui.update_camera()
  elif grid_point(e.position)!=finish: mark(grid_point(e.position),false)
 elif e is InputEventMouseButton and e.pressed and e.button_index in [4,5]:
  ui.change_zoom(1.12 if e.button_index==4 else 0.89)

func _input(e):
 if not visible: return
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_ESCAPE:
   if palette.visible: dismiss()
   else: choose("move")
  elif not palette.visible:
   match e.keycode:
    KEY_R: spin()
    KEY_Z: history(false)
    KEY_Y: history(true)
    KEY_ENTER: confirm()
    KEY_DELETE: sell_item()
    KEY_M: store_menu()
    KEY_B:
     get_viewport().set_input_as_handled()
     ui.leave_build()
 if e is InputEventScreenTouch:
  if e.pressed: fingers[e.index] = e.position
  else: fingers.erase(e.index)
  if fingers.size()==2:
   pinch = true
   dragging = false
  if fingers.is_empty(): pinch = false
 if e is InputEventScreenDrag and fingers.has(e.index):
  if fingers.size()==2 and not palette.visible:
   var other = fingers.values()[1 if fingers.keys()[0]==e.index else 0]
   ui.change_zoom(clampf(e.position.distance_to(other)/maxf(1,fingers[e.index].distance_to(other)),0.8,1.25))
  fingers[e.index] = e.position
