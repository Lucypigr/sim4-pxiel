extends RefCounted
const Life = preload("res://life.gd")
const Looks = preload("res://profile.gd")
const FILE = "user://days.json"
var members = []
var selected = 0
var funds:
 get: return members[0].home.funds
 set(amount): members[0].home.funds = amount
var traffic = {}
var remainder = 0.0
var save_allowed = true

func attach(s):
 members.append(s)
 s.traffic = traffic
 traffic[s.cell] = s.get_instance_id()

func add_person(p):
 if members.size()>=4 or members.is_empty(): return false
 var first = members[0]
 var data = Looks.decode(p)
 if data==null: return false
 var s = Life.new(first.reservations)
 s.home = first.home
 s.profile = data
 s.minutes = first.minutes
 s.speed = first.speed
 s.next_choice = s.minutes+members.size()*2
 for x in range(4,16):
  for z in [8,7,3,5]:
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
 var data = {"version":5,"members":[],"selected":selected,"funds":funds,"house":members[0].home.snapshot()}
 for s in members:
  var item = s.snapshot()
  item.erase("house")
  item.profile = s.profile.duplicate(true)
  data.members.append(item)
 return data

func restore(data):
 if not data is Dictionary: return false
 var old = data.get("version")!=5
 if not old and (not data.has("funds") or not data.has("selected")): return false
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
   var p = Looks.decode(row.get("profile"))
   if p==null: return false
   s.profile = p
  if not s.restore(state) or s.cell in cells: return false
  if not loaded.is_empty():
   s.home = loaded[0].home
   s.minutes = loaded[0].minutes
  cells.append(s.cell)
  loaded.append(s)
 members.clear()
 traffic.clear()
 for s in loaded: attach(s)
 selected = int(data.get("selected",0))
 funds = int(data.get("funds",0))
 return true

func load_game():
 if not FileAccess.file_exists(FILE): return false
 save_allowed = restore(JSON.parse_string(FileAccess.get_file_as_string(FILE)))
 return save_allowed

func save_game():
 if not save_allowed or members.is_empty(): return false
 var f = FileAccess.open(FILE,FileAccess.WRITE)
 if not f: return false
 f.store_string(JSON.stringify(snapshot()))
 f.close()
 return true
