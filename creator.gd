extends HBoxContainer
const Looks = preload("res://profile.gd")
var owner_ui
var draft
var creating = false
var mannequin = preload("res://resident.gd").new()
var world = preload("res://house.gd").new()
var cam = Camera3D.new()
var panel = VBoxContainer.new()
var field
var feedback
var tabs = []
var tab = 0
var fields = {}
var choices = []
var age_button

func button(parent,title,cb,color="21544e"):
 var b = owner_ui.chip(parent,title,cb,color)
 b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 return b

func create(ui,new_person,section):
 owner_ui = ui
 creating = new_person
 draft = Looks.make(ui.family.members.size()) if creating else ui.sim.profile.duplicate(true)
 var left = VBoxContainer.new()
 add_child(left)
 add_theme_constant_override("separation",12)
 var viewport = SubViewport.new()
 viewport.size = Vector2i(190,210)
 viewport.own_world_3d = true
 viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
 left.add_child(viewport)
 viewport.add_child(world)
 world.add_child(mannequin)
 mannequin.build(world)
 mannequin.gem.hide()
 mannequin.rotation.y = 0.28
 world.box(world,0,-0.09,0,1.61,0.17,1.61,"78b19f")
 viewport.add_child(cam)
 cam.projection = Camera3D.PROJECTION_ORTHOGONAL
 cam.size = 2.64
 cam.position = Vector3(0,1.84,5.7)
 cam.look_at(Vector3(0,0.96,0))
 cam.environment = ui.camera.environment
 var sun = DirectionalLight3D.new()
 viewport.add_child(sun)
 sun.rotation_degrees = Vector3(-39,26,0)
 sun.light_energy = 0.49
 var preview = TextureRect.new()
 preview.texture = viewport.get_texture()
 preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 preview.custom_minimum_size = Vector2(212,234)
 preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 left.add_child(preview)
 var row = HBoxContainer.new()
 left.add_child(row)
 button(row,"左轉",turn.bind(-PI/4))
 button(row,"右轉",turn.bind(PI/4))
 button(row,"＋",zoom.bind(0.84))
 button(row,"－",zoom.bind(1.19))
 row = HBoxContainer.new()
 left.add_child(row)
 button(row,"隨機",random_person,"875228")
 button(row,"重設外觀",reset,"875228")
 var right = VBoxContainer.new()
 add_child(right)
 right.custom_minimum_size.x = 446
 row = HBoxContainer.new()
 right.add_child(row)
 field = LineEdit.new()
 field.custom_minimum_size.x = 170
 field.max_length = 12
 field.text = draft.name
 field.placeholder_text = "姓名"
 field.tooltip_text = "姓名"
 field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 button(row,"姓名",null)
 row.add_child(field)
 button(row,"－",age.bind(-1))
 age_button = button(row,"",null)
 button(row,"＋",age.bind(1))
 row = HBoxContainer.new()
 right.add_child(row)
 for i in 3: tabs.append(button(row,["外觀","衣櫃","性格"][i],select_tab.bind(i)))
 right.add_child(panel)
 feedback = button(right,"",null,"36575f")
 row = HBoxContainer.new()
 right.add_child(row)
 button(row,"取消",ui.close_menu,"904637")
 button(row,"加入家庭" if creating else "儲存變更",apply_changes,"217161")
 select_tab(section)

func turn(n): mannequin.rotation.y += n
func zoom(k): cam.size = clampf(cam.size*k,1.75,3.4)
func age(n):
 draft.age = clampi(draft.age+n,18,100)
 refresh()

func random_person():
 Looks.randomize(draft)
 var ids = range(12)
 ids.shuffle()
 draft.traits = []
 for id in ids:
  if Looks.compatible(draft.traits,id): draft.traits.append(id)
 refresh()

func reset():
 var base = Looks.make()
 draft.features = base.features
 draft.sets = base.sets
 refresh()

func select_tab(i):
 tab = i
 for child in panel.get_children():
  panel.remove_child(child)
  child.queue_free()
 fields.clear()
 choices.clear()
 if tab==1:
  var row = HBoxContainer.new()
  panel.add_child(row)
  for j in 4: choices.append(button(row,Looks.TYPES[j],wear.bind(j)))
 var grid = GridContainer.new()
 panel.add_child(grid)
 grid.columns = 3 if tab==2 else 2
 if tab==2:
  for j in 12: fields[j] = button(grid,Looks.TRAITS[j],trait_click.bind(j))
 else:
  for j in (range(5) if tab==0 else range(5,13)):
   fields[j] = button(grid,"",cycle.bind(j))
 refresh()

func wear(i):
 draft.wear = i
 refresh()

func cycle(i):
 Looks.change(draft,i,(Looks.value(draft,i)+1)%Looks.limit(i))
 refresh()

func trait_click(i):
 if i in draft.traits: draft.traits.erase(i)
 elif Looks.compatible(draft.traits,i): draft.traits.append(i)
 else:
  feedback.text = "請先取消已選或衝突的特質"
  return
 refresh()
 feedback.text = Looks.TRAITS[i]+" · "+Looks.EFFECTS[i]

func refresh():
 age_button.text = "成人  %d 歲"%draft.age
 for j in 3: tabs[j].modulate = Color.WHITE if tab==j else Color("9ec5bb")
 for j in choices.size():
  choices[j].text = ("• " if j==draft.wear else "")+Looks.TYPES[j]
 for i in fields:
  if tab==2:
   fields[i].text = ("• " if i in draft.traits else "")+Looks.TRAITS[i]
   fields[i].modulate = Color("ffdd92") if i in draft.traits else (Color.WHITE if Looks.compatible(draft.traits,i) else Color("9db1ae"))
  else:
   var options = Looks.SKIN_NAMES if i==0 else Looks.STYLES.get(i,Looks.PALETTE)
   fields[i].text = Looks.FIELDS[i]+" · "+options[Looks.value(draft,i)]
 feedback.text = "  /  ".join(draft.traits.map(func(id): return Looks.TRAITS[id]))+"   %d/3"%draft.traits.size()
 mannequin.dress(world,draft,draft.wear)

func apply_changes():
 draft.name = field.text.strip_edges()
 if Looks.decode(draft)==null:
  feedback.text = "請輸入姓名並選滿三項相容特質"
  return
 if not owner_ui.apply_profile(draft,creating):
  feedback.text = "家庭已滿或沒有空位"
