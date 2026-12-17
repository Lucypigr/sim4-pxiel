extends RefCounted
const Life = preload("res://life.gd")
const Looks = preload("res://profile.gd")
const FILE = "user://days.json"
var members = []
var selected = 0
var funds:
 get: return members[0].plot.state.cash
 set(amount): members[0].plot.state.cash = amount
var sandbox = false
var traffic = {}
var remainder = 0.0
var save_allowed = true

func save_path():
 return "user://sandbox.json" if sandbox else FILE

func protect_cells():
 var plot = members[0].plot
 plot.residents.clear()
 for s in members: plot.residents.append(s.cell)

func assign_beds():
 var beds = []
 var taken = []
 var first = members[0]
 for i in first.ITEMS.size():
  if first.plot.role(i)==0: beds.append(i)
 # Keep existing assignments when beds move. Two beds with the same
 # approach tile cannot be occupied simultaneously.
 for s in members:
  if not s.bed in beds or first.ITEMS[s.bed][2] in taken:
   s.bed = -1
  else:
   taken.append(first.ITEMS[s.bed][2])
 for s in members:
  if s.bed>=0: continue
  for id in beds:
   if first.ITEMS[id][2] not in taken:
    s.bed = id
    taken.append(first.ITEMS[id][2])
    break

func claim_bed(id):
 var owner = members[selected]
 if owner.plot.role(id)!=0: return false
 for s in members:
  if s!=owner and s.bed>=0 and owner.ITEMS[s.bed][2]==owner.ITEMS[id][2]:
   s.bed = owner.bed
 owner.bed = id
 assign_beds()
 return true

func apply_layout():
 traffic.clear()
 members[0].reservations.clear()
 for s in members:
  traffic[s.cell] = s.get_instance_id()
  s.apply_layout(true)
 assign_beds()


func attach(s):
 members.append(s)
 s.plot.sandbox = sandbox
 assign_beds()
 s.traffic = traffic
 traffic[s.cell] = s.get_instance_id()

func add_person(p):
 if members.size()>=4 or members.is_empty(): return false
 var first = members[0]
 var data = Looks.decode(p)
 if data==null: return false
 var s = Life.new(first.reservations)
 s.home = first.home
 s.plot = first.plot
 s.reindex()
 s.profile = data
 s.minutes = first.minutes
 s.speed = first.speed
 s.next_choice = s.minutes+members.size()*2
 for k in 17:
  var x = (4+k)%17
  for z in [8,7,3,5,6,4,2,1,9,0,10]:
   var point = Vector2i(x,z)
   if s.free_cell(point) and not traffic.has(point) and not s.reservations.has(point):
    s.cell = point
    attach(s)
    return true
 return false

func tick(delta):
 remainder += delta*members[selected].speed
 while remainder+0.0000001>=Life.STEP:
  remainder -= Life.STEP
  for s in members:
   s.step()
   if not s.path.is_empty() and s.blocked_for==7:
    var stuck = traffic.get(s.path[0])
    for other in members:
     if other.get_instance_id()==stuck and other.current.is_empty():
      for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
       var aside = other.cell+d
       if other.free_cell(aside) and not traffic.has(aside) and not other.reservations.has(aside) and not s.path.has(aside):
        other.begin(other.task(-1,aside,true))
        break

func snapshot():
 var data = {"version":5,"members":[],"selected":selected,"lot":members[0].plot.state.duplicate(true),"view":members[0].plot.view,"house":members[0].home.snapshot()}
 for s in members:
  var item = s.snapshot(false)
  item.bed = s.bed
  item.profile = s.profile.duplicate(true)
  data.members.append(item)
 return data

func restore(data):
 if not data is Dictionary: return false
 var old = data.get("version")!=5
 if not old and (not data.has("lot") and not data.has("funds") or not data.has("selected")): return false
 var rows = [data] if old else data.get("members")
 if not rows is Array or rows.is_empty() or rows.size()>4: return false
 if not Looks.valid_index(data.get("selected",0),rows.size()) or not Looks.valid_index(data.get("funds",0),1000000000): return false
 var loaded = []
 var locks = {}
 var cells = []
 for row in rows:
  if not row is Dictionary: return false
  var s = Life.new(locks)
  var state = row.duplicate(true)
  if not old:
   state.house = data.get("house")
   if data.has("lot"):
    if state.get("version")!=4: return false
    state.lot = data.lot
    state.view = data.get("view",0)
   var p = Looks.decode(row.get("profile"))
   if p==null: return false
   s.profile = p
  if not s.restore(state,null if loaded.is_empty() else loaded[0].home) or s.cell in cells: return false
  if not loaded.is_empty():
   s.plot = loaded[0].plot
   s.minutes = loaded[0].minutes
  cells.append(s.cell)
  loaded.append(s)
 members.clear()
 traffic.clear()
 for s in loaded: attach(s)
 if not old:
  for i in loaded.size():
   var bed = rows[i].get("bed",-1)
   loaded[i].bed = int(bed) if Looks.valid_index(bed,loaded[i].ITEMS.size()) else -1
  assign_beds()
 selected = int(data.get("selected",0))
 if not old and not data.has("lot"): funds = int(data.funds)
 remainder = 0.0
 return true

func load_game():
 if not FileAccess.file_exists(save_path()): return false
 save_allowed = restore(JSON.parse_string(FileAccess.get_file_as_string(save_path())))
 return save_allowed

func save_game():
 if not save_allowed or members.is_empty(): return false
 var f = FileAccess.open(save_path(),FileAccess.WRITE)
 if not f: return false
 f.store_string(JSON.stringify(snapshot()))
 f.close()
 return true
