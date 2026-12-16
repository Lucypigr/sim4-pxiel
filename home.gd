extends Control
var sim = preload("res://life.gd").new()
var house = preload("res://house.gd").new()
var actor = preload("res://resident.gd").new()
var scene = SubViewport.new()
var camera = Camera3D.new()
var screen = TextureRect.new()
var focus = Vector3(7.4,0.55,5)
var angle = PI/4
var zoom = 1.0
var top = HBoxContainer.new()
var bottom = HBoxContainer.new()
var clock
var status
var meters = []
var speeds = []
var timer = 0.0
var pressed = false
var origin
var dragged = false
var message = ""
var ttl = 0.0
var bars = []

func _ready():
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 sim.load_game()
 add_child(scene)
 scene.own_world_3d = true
 scene.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 scene.add_child(house)
 house.build(sim)
 house.batch_static()
 house.add_child(actor)
 actor.build(house)
 scene.add_child(camera)
 camera.projection = Camera3D.PROJECTION_ORTHOGONAL
 camera.keep_aspect = Camera3D.KEEP_HEIGHT
 var env = Environment.new()
 env.background_mode = Environment.BG_COLOR
 env.background_color = Color("b4d9ce")
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color = Color("fff4f0")
 env.ambient_light_energy = 0.45
 camera.environment = env
 var sun = DirectionalLight3D.new()
 scene.add_child(sun)
 sun.rotation_degrees = Vector3(-56,-32,0)
 sun.light_energy = 0.38
 sun.light_color = Color("fff2dc")
 sun.shadow_enabled = true
 sun.directional_shadow_max_distance = 62
 sun.shadow_bias = 0.1
 sun.shadow_normal_bias = 1.0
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
 for i in 3: meters.append(chip(top,"",null,["944732","705335","236768"][i]))
 for i in 3:
  var bar = ColorRect.new()
  bar.color = Color(["ffb589","ffda76","87e7cc"][i])
  meters[i].add_child(bar)
  bars.append(bar)
 for i in [0,1,4]:
  speeds.append(chip(top,["暫停","正常","加速"][speeds.size()],set_speed.bind(i)))
 for i in 4: chip(bottom,sim.ACTIONS[i],start.bind(i))
 status = chip(bottom,"取消",stop,"a64a36")
 status.custom_minimum_size.x = 148
 chip(bottom,"旋轉",rotate_view)
 chip(bottom,"－",change_zoom.bind(0.83))
 chip(bottom,"＋",change_zoom.bind(1.2))
 chip(bottom,"置中",reset)
 chip(bottom,"存檔",save_now)
 resized.connect(layout)
 layout()
 set_speed(1)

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

func layout():
 theme.default_font_size = clampi(int(size.x/49),12,18)
 var ratio = clampf(size.y/390.0,1.0,3.0)
 scene.size = Vector2i(size/ratio)
 update_camera()

func update_camera():
 var direction = Vector3(sin(angle),1.02,cos(angle))
 camera.position = focus+direction*28
 camera.look_at(focus)
 camera.size = maxf(21.6 if size.y<510 else 18.6,22.4*size.y/size.x)/zoom
 house.cutaway(direction)

func set_speed(value):
 sim.speed = value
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

func start(i):
 sim.interact(i)
 ttl = 0

func stop():
 sim.cancel()
 toast("已取消")

func toast(t):
 message = t
 ttl = 1.2

func save_now():
 toast("已存檔" if sim.save_game() else "存檔失敗")

func floor_at(p):
 var v = p/size*Vector2(scene.size)
 return Plane(Vector3.UP,0).intersects_ray(camera.project_ray_origin(v),camera.project_ray_normal(v))

func pick(p):
 var hit = floor_at(p)
 # Check elevated interactive surfaces before resolving the floor cell.
 for i in [0,1,2,3,17]:
  var height = {0:0.65,1:0.95,2:0.25,3:0.64,17:0.65}[i]
  var point = hit+camera.global_basis.z*height/camera.global_basis.z.y
  if sim.ITEMS[i][1].has_point(Vector2i(roundi(point.x),roundi(point.z))):
   start(i)
   return
 var cell = Vector2i(roundi(hit.x),roundi(hit.z))
 if sim.grid.region.has_point(cell) and not sim.select(cell): toast("無法抵達")

func _unhandled_input(e):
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
  sim.save_game()

func _process(delta):
 var old = sim.target
 sim.tick(minf(delta,0.15))
 actor.animate(sim,house,delta)
 timer += delta
 ttl -= delta
 if old>=0 and sim.target<0:
  toast(sim.ACTIONS[sim.ITEMS[old][3]]+"完成")
  timer = 10
 if timer>=10:
  sim.save_game()
  timer = 0
 var m = int(sim.minutes)
 clock.text = ("第%d天 %02d:%02d"%[1+int(m/1440),int(m/60)%24,m%60])
 for i in 3:
  meters[i].text = ["飢餓","精力","衛生"][i]+" "+str(roundi(sim.needs[i]))
  bars[i].size = Vector2((meters[i].size.x-18)*sim.needs[i]/100,3)
  bars[i].position = Vector2(9,meters[i].size.y-7)
 status.text = "取消"
 if sim.target>=0:
  var a = sim.action()
  status.text = "取消 "+("移動" if a<0 else sim.ACTIONS[a]+" %d%%"%int(100*sim.elapsed/sim.DURATION[a]))
 elif ttl>0: status.text = message
 else: status.text = "像素日常"
 status.disabled = sim.target<0
 for row in [top,bottom]:
  row.reset_size()
  row.scale = Vector2.ONE*minf(1,(size.x-12)/row.size.x)
  row.position = Vector2((size.x-row.size.x*row.scale.x)/2,8 if row==top else size.y-8-row.size.y*row.scale.y).round()
