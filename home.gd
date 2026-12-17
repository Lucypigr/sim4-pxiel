extends Control
var sim = preload("res://life.gd").new()
var house = preload("res://house.gd").new()
var actor
var scene = SubViewport.new()
var camera = Camera3D.new()
var screen = TextureRect.new()
const QUALITY = ["精緻像素","高畫質","效能模式"]
const DISPLAY_FILE = "user://display.cfg"
var quality = 0
var sun = DirectionalLight3D.new()
var quality_button
var display_config = ConfigFile.new()
var focus = Vector3(7.4,0.55,5)
var angle = PI/4
var zoom = 1.0
var top = HBoxContainer.new()
var bottom = HBoxContainer.new()
var clock
var status
var side = VBoxContainer.new()
var tasks = []
var toggle
var priority
var urgent = false
var hint
var alert
var icon
const HEIGHTS = {4:1.1,20:1.35,21:1.16,22:1.1,12:1.14,23:1.0,24:1.1,7:0.8,13:1.1,0:0.65,1:0.95,2:0.25,3:0.64,9:0.43,17:0.65,18:0.68,19:1.15}
var meters = []
var speeds = []
var timer = 0.0
var pressed = false
var origin
var dragged = false
var message = ""
var ttl = 0.0
var bars = []

# Commands below zero navigate, 0..6 use the original interactions, 7+ use household jobs.
const MENUS = {
 0:["床鋪",["睡覺",0],["小睡",18],["整理床鋪",17]],
 1:["餐桌",["坐下吃簡餐",1],["享用剩餐",-2]],
 2:["淋浴",["洗澡",2]],
 3:["沙發",["休息",3],["看電視",6]],
 7:["書櫃",["閱讀",5]],
 9:["茶几",["閱讀",5]],
 12:["料理台",["準備食材與料理",-1]],
 13:["浴室水槽",["洗手",12]],
 17:["庭院長椅",["坐下",3]],
 18:["馬桶",["如廁",4]],
 19:["電視",["看電視",6]],
 20:["冰箱",["拿食材做料理",-1],["簡單餐點",20],["享用剩餐",-2],["免費補給",19]],
 21:["爐具",["烹飪料理",-1]],
 22:["廚房水槽",["洗手",12],["洗碗",13]],
 23:["垃圾桶",["倒垃圾",14],["掃地",15]],
 24:["洗衣機",["清洗衣物",16]],
 -3:["家務",["洗碗",13],["倒垃圾",14],["掃地",15],["洗衣",16],["整理床鋪",17],["洗手",12]]
}
var props
var builder = preload("res://builder.gd").new()
var life_ui = []
var build_button
var overlay = ColorRect.new()
var sheet = VBoxContainer.new()
var page = -99
var clean_button

var family = preload("res://family.gd").new()
var actors = []
var all_props = []
var member_button
var persistent = true
var editor

func attach_actor(index):
 var person = family.members[index]
 var model = preload("res://resident.gd").new()
 var items = preload("res://props.gd").new()
 house.add_child(model)
 model.build(house)
 model.dress(house,person.profile,person.profile.wear)
 items.build(house,model,person,index==0)
 model.position = Vector3(person.cell.x,0.02,person.cell.y)
 model.book.hide()
 model.gem.hide()
 actors.append(model)
 all_props.append(items)

func select_member(index):
 family.selected = index
 sim = family.members[index]
 actor = actors[index]
 props = all_props[index]
 urgent = false
 ttl = 0
 close_menu()

func store_family():
 if not persistent: return true
 return family.save_game()

func apply_profile(p,creating):
 if creating:
  if not family.add_person(p): return false
  attach_actor(actors.size())
  select_member(actors.size()-1)
 else:
  sim.profile = p.duplicate(true)
  actor.dress(house,p,sim.Looks.outfit(p,sim.action()))
  close_menu()
 toast("已儲存" if store_family() else "無法存檔")
 return true

func new_sheet(id):
 page = id
 overlay.show()
 editor = null
 for child in sheet.get_children():
  sheet.remove_child(child)
  child.queue_free()

func edit_person(creating=false,tab=0):
 new_sheet(-5)
 editor = preload("res://creator.gd").new()
 sheet.add_child(editor)
 editor.create(self,creating,tab)
 fit_menu()

func family_menu():
 new_sheet(-4)
 chip(sheet,"家庭 · %d/4    資金 %d"%[actors.size(),family.funds],null,"153a38")
 var grid = GridContainer.new()
 grid.columns = 2
 sheet.add_child(grid)
 for i in actors.size():
  var person = family.members[i]
  var text = ("• " if i==family.selected else "")+person.profile.name
  text += " · "+("休息中" if person.current.is_empty() else person.title(person.current))
  chip(grid,text,select_member.bind(i))
 if actors.size()<4: chip(sheet,"新增成員",edit_person.bind(true,0),"217161")
 chip(sheet,"編輯人物 · "+sim.profile.name,edit_person.bind(false,0))
 chip(sheet,"衣櫃 · 換裝",edit_person.bind(false,1))
 chip(sheet,"庭院運動",exercise)
 chip(sheet,"返回住宅",close_menu,"904637")
 fit_menu()

func exercise():
 close_menu()
 sim.exercise(false,urgent)
 urgent = false

func open_kitchen():
 var id = sim.find_role(20)
 if id<0:
  toast("請先放置冰箱")
  return
 open_menu(id)

func open_menu(id):
 if sim.plot.role(id)==4:
  edit_person(false,1)
  return
 new_sheet(id)
 if id>=0: id = sim.plot.role(id)
 var data = sim.home
 var heading = "食譜 · 取材 → 備料 → 料理 → 盛盤 → 用餐" if id==-1 else ("剩餘餐點" if id==-2 else MENUS[id][0])
 chip(sheet,heading,null,"153a38")
 if id in [-1,20,12,21]:
  var stock = []
  for k in data.FOOD.size(): stock.append(data.FOOD[k]+" "+str(data.stock[k]))
  chip(sheet,"   ".join(stock),null,"376e60")
 if id in [-3,22,23,24,0]:
  var counts = []
  for k in 5: counts.append(data.DIRT[k]+" "+str(ceili(data.dirt[k])))
  chip(sheet,"   ".join(counts),null,"376e60")
 var grid = GridContainer.new()
 grid.columns = 2
 sheet.add_child(grid)
 if id==-1:
  for r in data.RECIPES.size():
   var recipe = data.RECIPES[r]
   var title = "%s · 爐上%d分 · %d份 · 飽足 %d"%[recipe[0],recipe[2],recipe[4],recipe[3]]
   title += "\n"+data.ingredients(r)+("" if data.can_pay(r) else " · 不足")
   chip(grid,title,request.bind(7,r,-1),"21544e" if data.can_pay(r) else "884630")
  chip(sheet,"免費補給",request.bind(19,-1,-1),"825432")
 elif id==-2:
  if data.meals.is_empty(): chip(grid,"沒有剩餐")
  for m in data.meals.slice(0,8):
   var text = "%s · %d份\n新鮮 %d · 品質 %d"%[data.RECIPES[m.r][0],m.left,data.freshness(m,sim.minutes),m.quality]
   chip(grid,text,request.bind(11,m.r,m.uid))
 else:
  for item in MENUS[id].slice(1):
   chip(grid,item[0],request.bind(item[1],-1,-1))
 if id==0:
  var label = "未分配"
  for s in family.members:
   if s.bed==page: label = s.profile.name
  chip(grid,"分配給我 · "+label,claim_bed.bind(page),"4c517f")
 for b in grid.get_children(): b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 chip(sheet,"關閉",close_menu,"994831")
 fit_menu()

func claim_bed(id):
 close_menu()
 if family.claim_bed(id): save_now()

func close_menu():
 if editor!=null:
  sheet.remove_child(editor)
  editor.queue_free()
  editor = null
 overlay.hide()
 page = -99

func fit_menu():
 sheet.reset_size()
 sheet.scale = Vector2.ONE*minf(1,minf((size.x-16)/sheet.size.x,(size.y-16)/sheet.size.y))
 sheet.position = ((size-sheet.size*sheet.scale)*0.5).round()

func request(op,r,uid):
 if op<0:
  open_menu(op)
  return
 var id = page
 close_menu()
 if op<7: sim.interact(id,urgent,sim.plot.role(id)==3 and op==6)
 else: sim.order(op,r,urgent,uid,id)
 urgent = false
 ttl = 0

func _ready():
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 if not persistent or not family.load_game(): family.attach(sim)
 sim = family.members[family.selected]
 add_child(scene)
 scene.own_world_3d = true
 scene.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 scene.add_child(house)
 house.build(sim)
 house.batch_static()
 for i in family.members.size(): attach_actor(i)
 actor = actors[family.selected]
 props = all_props[family.selected]
 scene.add_child(camera)
 camera.projection = Camera3D.PROJECTION_ORTHOGONAL
 camera.keep_aspect = Camera3D.KEEP_HEIGHT
 var env = Environment.new()
 env.background_mode = Environment.BG_COLOR
 env.background_color = Color("b4d9ce")
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color = Color("fff4f0")
 env.ambient_light_energy = 0.40
 camera.environment = env
 scene.add_child(sun)
 sun.rotation_degrees = Vector3(-56,-32,0)
 sun.light_energy = 0.37
 sun.light_color = Color("fff2dc")
 sun.shadow_enabled = true
 sun.directional_shadow_max_distance = 62
 sun.shadow_bias = 0.1
 sun.shadow_normal_bias = 0.65
 sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
 add_child(screen)
 screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 screen.texture = scene.get_texture()
 screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 screen.mouse_filter = MOUSE_FILTER_IGNORE
 theme = Theme.new()
 theme.default_font = preload("res://art/Days.otf")
 for row in [top,bottom]:
  add_child(row)
  row.add_theme_constant_override("separation",5)
 clock = chip(top,"",null,"18453f")
 for i in 5: meters.append(chip(top,"",null,["944732","705335","236768","455980","67477c"][i]))
 for i in 5:
  var bar = ColorRect.new()
  bar.color = Color(["ffb589","ffda76","87e7cc","abccff","ecc3ff"][i])
  meters[i].add_child(bar)
  bars.append(bar)
 for i in [0,1,4]:
  speeds.append(chip(top,["暫停","正常","加速"][speeds.size()],set_speed.bind(i)))
 for id in [0,1,2,3,18,9,19]:
  chip(bottom,sim.ACTIONS[sim.BASE[id][3]],start.bind(id))
 add_child(side)
 side.add_theme_constant_override("separation",4)
 toggle = chip(side,"自主",toggle_auto)
 priority = chip(side,"優先插入",toggle_priority,"805036")
 status = chip(side,"",stop,"a64a36")
 status.custom_minimum_size.x = 148
 for index in range(1,6):
  tasks.append(chip(side,"",drop.bind(index),"345766"))
 hint = chip(self,"",null,"805036")
 alert = chip(self,"",null,"a53b35")
 icon = chip(self,"!",null,"ffffff")
 icon.add_theme_font_size_override("font_size",14)
 icon.add_theme_color_override("font_color",Color.WHITE)
 var badge = icon.get_theme_stylebox("normal")
 badge.content_margin_left = 4
 badge.content_margin_right = 4
 icon.custom_minimum_size = Vector2(25,25)
 for node in [hint,alert,icon]:
  node.mouse_filter = Control.MOUSE_FILTER_IGNORE
  node.visible = false
 chip(bottom,"旋轉",rotate_view)
 chip(bottom,"－",change_zoom.bind(0.83))
 chip(bottom,"＋",change_zoom.bind(1.2))
 chip(bottom,"置中",reset)
 chip(bottom,"存檔",save_now)
 var kitchen = chip(self,"料理",open_kitchen,"874b30")
 kitchen.set_anchors_preset(Control.PRESET_TOP_RIGHT)
 kitchen.offset_left = -111
 kitchen.offset_right = -8
 kitchen.offset_top = 56
 kitchen.offset_bottom = 98
 clean_button = chip(self,"家務",open_menu.bind(-3))
 clean_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
 clean_button.offset_left = -111
 clean_button.offset_right = -8
 clean_button.offset_top = 103
 clean_button.offset_bottom = 145
 member_button = chip(self,"家庭",family_menu,"4c517f")
 member_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
 member_button.offset_left = -150
 member_button.offset_right = -8
 member_button.offset_top = 196
 member_button.offset_bottom = 238
 build_button = chip(self,"建築",enter_build,"805036")
 build_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
 build_button.offset_left = -111
 build_button.offset_right = -8
 build_button.offset_top = 150
 build_button.offset_bottom = 192
 if display_config.load(DISPLAY_FILE)==OK:
  var saved = display_config.get_value("display","quality",0)
  if saved is int and saved>=0 and saved<QUALITY.size(): quality = saved
 quality_button = chip(self,QUALITY[quality],cycle_quality,"305975")
 quality_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
 quality_button.offset_left = -150
 quality_button.offset_right = -8
 quality_button.offset_top = 242
 quality_button.offset_bottom = 284
 quality_button.tooltip_text = "畫質 · 點擊切換"
 life_ui = [quality_button,top,bottom,side,kitchen,clean_button,build_button,member_button,icon,hint,alert]
 add_child(builder)
 builder.setup(self)
 add_child(overlay)
 overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 overlay.color = Color("112f35b9")
 overlay.add_child(sheet)
 overlay.hide()
 if OS.has_feature("web"):
  get_window().size_changed.connect(sync_canvas)
  sync_canvas()
 resized.connect(layout)
 layout()
 set_speed(1)
 if not family.save_allowed: toast("未知存檔，已停止寫入")

func chip(row,title,callback=null,color="21544e"):
 var b = Button.new()
 b.text = title
 b.focus_mode = FOCUS_NONE
 b.custom_minimum_size = Vector2(42,42)
 var style = StyleBoxFlat.new()
 style.bg_color = Color(color)
 style.set_corner_radius_all(10)
 style.content_margin_left = 10
 style.content_margin_right = 10
 style.shadow_size = 2
 style.shadow_offset = Vector2(0,2)
 style.shadow_color = Color("183b3b40")
 for state in ["normal","hover","pressed"]:
  var st = style.duplicate()
  if state=="hover": st.bg_color = st.bg_color.lightened(0.12)
  if state=="pressed": st.bg_color = Color("ca673b")
  b.add_theme_stylebox_override(state,st)
  b.add_theme_color_override("font_"+state+"_color",Color.WHITE)
 b.add_theme_stylebox_override("disabled",style)
 b.add_theme_color_override("font_disabled_color",Color("fff7dd"))
 b.add_theme_color_override("font_color",Color("fff7dd"))
 row.add_child(b)
 if callback!=null: b.pressed.connect(callback)
 return b

func sync_canvas():
 # Keep controls in CSS coordinates. CanvasItems renders their glyphs at
 # the physical output resolution, without stretching a low-res UI bitmap.
 var win = get_window()
 var dpr = maxf(1.0,float(JavaScriptBridge.eval("window.devicePixelRatio || 1")))
 var logical = Vector2i((Vector2(win.size)/dpr).round())
 if logical.x<=0 or logical.y<=0: return
 if win.content_scale_size!=logical: win.content_scale_size = logical
 if win.content_scale_mode!=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS:
  win.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
 layout()

static func render_size(output,level):
 # Prefer whole pixel blocks on dense displays, with a bounded cost on 4K.
 var pixels = Vector2(output)
 var scale = 1.0
 if level==0: scale = 0.5 if output.x>=2400 else clampf(540.0/maxf(output.y,1),0.8,1.0)
 if level==2: scale = 1.0/3.0 if output.x>=2400 else 0.5
 scale = minf(scale,[1440.0,2880.0,960.0][level]/maxf(pixels.x,pixels.y))
 return Vector2i((pixels*scale).round()).maxi(2)

func cycle_quality():
 quality = (quality+1)%QUALITY.size()
 quality_button.text = QUALITY[quality]
 layout()
 display_config.set_value("display","quality",quality)
 if persistent and display_config.save(DISPLAY_FILE)!=OK: toast("無法儲存畫質設定")

func layout():
 if size.x<=0 or size.y<=0: return
 theme.default_font_size = clampi(int(size.x/49),12,18)
 scene.size = render_size(get_window().size,quality)
 sun.shadow_enabled = quality!=2
 update_camera()

func update_camera():
 var direction = Vector3(sin(angle),1.02,cos(angle))
 camera.position = focus+direction*28
 camera.look_at(focus)
 camera.size = maxf(21.6 if get_window().size.y<510 else 18.6,22.4*size.y/size.x)/zoom
 house.cutaway(direction)

func set_speed(value):
 for person in family.members: person.speed = value
 for j in 3:
  speeds[j].modulate = Color.WHITE if [0,1,4][j]==value else Color("bed6d5")
  speeds[j].text = ("• " if [0,1,4][j]==value else "")+["暫停","正常","加速"][j]

func rotate_view():
 angle += PI/2
 update_camera()

func change_zoom(factor):
 zoom = clampf(zoom*factor,0.7,2.6)
 update_camera()

func reset():
 focus = Vector3(7.4,0.55,5)
 zoom = 1
 update_camera()

func toggle_auto():
 sim.set_auto(not sim.autonomous)
 toast("自主生活已開啟" if sim.autonomous else "自主生活已關閉")

func toggle_priority():
 urgent = not urgent
 if urgent: toast("選擇優先活動")

func drop(index):
 sim.cancel(index)
 toast("已取消")

func start(i):
 sim.interact(sim.find_role(i),urgent)
 urgent = false
 ttl = 0

func stop():
 sim.cancel()
 toast("已取消")

func toast(t):
 message = t
 ttl = 1.2

func save_now():
 toast("已存檔" if store_family() else "存檔失敗")

func floor_at(p):
 var v = p/size*Vector2(scene.size)
 return Plane(Vector3.UP,0).intersects_ray(camera.project_ray_origin(v),camera.project_ray_normal(v))

func pick(p):
 var hit = floor_at(p)
 # Check elevated interactive surfaces before resolving the floor cell.
 for i in sim.ITEMS.size():
  var role = sim.plot.role(i)
  if not HEIGHTS.has(role): continue
  var height = HEIGHTS[role]
  var point = hit+camera.global_basis.z*height/camera.global_basis.z.y
  if sim.ITEMS[i][1].has_point(Vector2i(roundi(point.x),roundi(point.z))):
   open_menu(i)
   return
 var cell = Vector2i(roundi(hit.x),roundi(hit.z))
 if sim.grid.region.has_point(cell):
  if sim.plot.role(sim.occupied.get(cell,-1)) in HEIGHTS:
   open_menu(sim.occupied[cell])
   return
  sim.select(cell,urgent)
  urgent = false

func _unhandled_input(e):
 if builder.visible or overlay.visible: return
 if e is InputEventKey and e.pressed and e.keycode==KEY_B: enter_build()
 if e is InputEventMouseButton:
  if e.button_index==MOUSE_BUTTON_LEFT and e.pressed:
   origin = e.position
   pressed = true
   dragged = false
  elif e.pressed and e.button_index in [4,5]: change_zoom(1.12 if e.button_index==4 else 0.89)

func _input(e):
 if not pressed: return
 if e is InputEventMouseMotion:
  if e.position.distance_to(origin)>6: dragged = true
  if dragged:
   focus += floor_at(e.position-e.relative)-floor_at(e.position)
   focus.x = clampf(focus.x,1,15)
   focus.z = clampf(focus.z,0,10)
   update_camera()
 if e is InputEventMouseButton and e.button_index==1 and not e.pressed:
  pressed = false
  if not dragged: pick(e.position)

func _notification(what):
 if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_CLOSE_REQUEST:
  store_family()

func enter_build():
 pressed = false
 for control in life_ui: control.hide()
 family.protect_cells()
 builder.enter()

func leave_build():
 builder.dismiss()
 builder.hide()
 family.apply_layout()
 rebuild()
 for control in life_ui: control.show()
 build_button.text = "沙盒建築" if sim.plot.sandbox else "建築"
 save_now()

func switch_plot():
 family.apply_layout()
 if not store_family():
  builder.dismiss()
  builder.hint = "無法存檔"
  builder.refresh()
  return
 var other = preload("res://family.gd").new()
 other.sandbox = not family.sandbox
 if FileAccess.file_exists(other.save_path()):
  if not other.load_game():
   builder.dismiss()
   builder.hint = "無法讀檔"
   builder.refresh()
   return
 else:
  var first = preload("res://life.gd").new()
  if other.sandbox:
   first.plot.state = first.plot.blank()
   first.reindex()
  other.attach(first)
 family = other
 sim = family.members[family.selected]
 set_speed(1)
 rebuild()
 family.protect_cells()
 builder.enter()

func rebuild():
 scene.remove_child(house)
 house.queue_free()
 house = preload("res://house.gd").new()
 actors.clear()
 all_props.clear()
 scene.add_child(house)
 house.build(sim)
 house.batch_static()
 for i in family.members.size(): attach_actor(i)
 actor = actors[family.selected]
 props = all_props[family.selected]
 for i in actors.size(): all_props[i].update(house,family.members[i],0)
 update_camera()

func _process(delta):
 if builder.visible:
  builder.fit()
  return
 if overlay.visible: fit_menu()
 else: family.tick(minf(delta,0.15))
 clean_button.text = "家務 "+str(sim.home.clean())+"%"
 member_button.text = "家庭 · "+sim.profile.name.left(3)
 overlay.color = Color("102e31f7") if editor!=null else Color("112f35b9")
 for drop_node in house.drops: drop_node.hide()
 for i in family.members.size():
  var person = family.members[i]
  var model = actors[i]
  model.animate(person,house,0.0 if overlay.visible else delta)
  model.gem.visible = false
  all_props[i].update(house,person,model.time)
 timer += delta
 ttl -= delta
 if sim.notice!="":
  toast(sim.notice)
  sim.notice = ""
  timer = 10
 if timer>=10:
  store_family()
  timer = 0
 var m = int(sim.minutes)
 clock.text = ("第%d天 %02d:%02d"%[1+int(m/1440),int(m/60)%24,m%60])
 for i in 5:
  meters[i].modulate = Color("ff9573") if sim.needs[i]<=sim.WARNING[i] else Color.WHITE
  meters[i].text = sim.NAMES[i]+" "+str(roundi(sim.needs[i]))
  bars[i].size = Vector2((meters[i].size.x-18)*sim.needs[i]/100,3)
  bars[i].position = Vector2(9,meters[i].size.y-7)
 toggle.text = "自主生活 · "+("開" if sim.autonomous else "關")
 priority.text = "優先中 · 取消" if urgent else "優先插入"
 status.disabled = sim.current.is_empty()
 status.text = "像素日常"
 if not status.disabled:
  var a = sim.action()
  var progress = "前往" if a<0 else ""
  if sim.target<0: progress = ""
  status.text = "× "+progress+sim.title(sim.current)
  if a>=0: status.text += " %d%%"%int(100*sim.elapsed/sim.duration(sim.current))
 for j in tasks.size():
  tasks[j].visible = j<sim.queue.size()
  if tasks[j].visible: tasks[j].text = "×  %d  %s"%[j+2,sim.title(sim.queue[j])]
 var low = sim.low_need()
 alert.visible = low>=0
 icon.visible = low>=0 or not status.disabled
 if low>=0: alert.text = "! "+sim.ALERT[low]
 if icon.visible:
  icon.text = "!"
  if low<0:
   var act = sim.action()
   icon.text = ["Z","食","浴","坐","廁","書","視","取","備","煮","盤","食","手","洗","丟","掃","衣","床","Z","補","食","動","步"][act]
  icon.get_theme_stylebox("normal").bg_color = Color("b73724") if low>=0 else Color("21544e")
  icon.reset_size()
  var head = camera.unproject_position(actor.gem.position)*size/Vector2(scene.size)
  icon.position = (head-Vector2(icon.size.x*0.5,icon.size.y+3)).round()
 actor.gem.visible = not icon.visible
 hint.visible = ttl>0
 hint.text = message
 for row in [top,bottom]:
  row.reset_size()
  row.scale = Vector2.ONE*minf(1,(size.x-12)/row.size.x)
  row.position = Vector2((size.x-row.size.x*row.scale.x)/2,8 if row==top else size.y-8-row.size.y*row.scale.y).round()
 var offset = top.position.y+top.size.y*top.scale.y+6
 side.reset_size()
 side.scale = Vector2.ONE*minf(1,(bottom.position.y-offset-5)/side.size.y)
 side.position = Vector2(7,offset)
 for node in [alert,hint]:
  node.reset_size()
  var y = 288+(46 if node==hint and alert.visible else 0)
  if y+node.size.y>bottom.position.y:
   node.position = Vector2((size.x-node.size.x)*0.5,bottom.position.y-node.size.y-5).round()
  else: node.position = Vector2(size.x-node.size.x-8,y)
