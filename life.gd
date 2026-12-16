extends RefCounted

const SIZE = Vector2i(17,11)
const FILE = "user://days.json"
const ACTIONS = ["睡覺","吃飯","洗澡","坐下"]
const DURATION = [90,24,30,18]
# model, footprint, approach cell, action index, scale, yaw
const ITEMS = [
 ["bed_double_A",Rect2i(1,0,3,3),Vector2i(2,3),0,0.95,0],
 ["table_medium",Rect2i(9,7,2,2),Vector2i(9,9),1,0.92,0],
 ["shower",Rect2i(10,0,2,2),Vector2i(10,2),2,1.0,0],
 ["couch_pillows",Rect2i(1,6,3,2),Vector2i(2,8),3,0.98,0],
 ["cabinet_medium_decorated",Rect2i(4,0,2,1),null,-1,0.9,0],
 ["lamp_standing",Rect2i(0,0,1,1),null,-1,0.85,0],
 ["cactus_medium_A",Rect2i(5,4,1,1),null,-1,1.05,0],
 ["shelf_B_large_decorated",Rect2i(1,4,2,1),null,-1,0.85,180],
 ["armchair_pillows",Rect2i(4,9,2,2),null,-1,0.86,-90],
 ["table_low",Rect2i(1,9,2,1),null,-1,0.85,0],
 ["lamp_standing",Rect2i(0,6,1,1),null,-1,0.84,0],
 ["chair_A",Rect2i(11,8,1,1),null,-1,0.8,-90],
 ["kitchen",Rect2i(7,10,5,1),null,-1,1.0,0],
 ["sink",Rect2i(7,0,2,1),null,-1,1.0,0],
 ["cactus_medium_A",Rect2i(11,4,1,1),null,-1,1.2,0],
 ["tree",Rect2i(15,1,1,1),null,-1,1.0,0],
 ["tree",Rect2i(15,9,1,1),null,-1,0.8,0],
 ["bench",Rect2i(14,4,2,1),Vector2i(14,5),3,1.0,0],
 ["toilet",Rect2i(7,4,1,1),null,-1,1.0,180]
]
var grid = AStarGrid2D.new()
var walls = []
var occupied = {}
var cell = Vector2i(5,8)
var path = []
var fraction = 0.0
var minutes = 480.0
var needs = [68.0,55.0,80.0]
var uses = {}
var target = -1
var elapsed = 0.0
var speed = 1
var face = Vector2i.DOWN

func _init():
 grid.region = Rect2i(Vector2i.ZERO,SIZE)
 grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
 grid.update()
 for z in SIZE.y:
  if z not in [3,8]: walls.append(Vector2i(6,z))
  if z != 7: walls.append(Vector2i(12,z))
 for x in 12:
  if x not in [3,9]: walls.append(Vector2i(x,5))
 for p in walls: grid.set_point_solid(p)
 for i in ITEMS.size():
  var rect = ITEMS[i][1]
  for x in range(rect.position.x,rect.end.x):
   for z in range(rect.position.y,rect.end.y):
    var p = Vector2i(x,z)
    occupied[p] = i
    grid.set_point_solid(p)
  if ITEMS[i][3]>=0: uses[str(i)] = 0

func free_cell(p):
 return grid.region.has_point(p) and not grid.is_point_solid(p)

func select(p):
 if occupied.has(p): return interact(occupied[p])
 return route(p,-1)

func interact(i):
 if i<0 or i>=ITEMS.size() or ITEMS[i][3]<0: return false
 return route(ITEMS[i][2],i)

func route(p,i):
 if not free_cell(p): return false
 var steps = grid.get_id_path(cell,p)
 if steps.is_empty(): return false
 cancel()
 steps.pop_front()
 path = steps
 target = i
 return true

func cancel():
 path = []
 target = -1
 elapsed = 0.0
 fraction = 0.0

func action():
 return ITEMS[target][3] if target>=0 and path.is_empty() else -1

func tick(delta):
 var dt = delta*speed
 if dt<=0: return
 minutes += dt*3
 for i in 3: needs[i] = maxf(0,needs[i]-dt*[0.29,0.19,0.23][i])
 if not path.is_empty():
  fraction += dt*3.4
  while not path.is_empty() and fraction>=1:
   face = path[0]-cell
   cell = path.pop_front()
   fraction -= 1
  if path.is_empty(): fraction = 0.0
  return
 var a = action()
 if a<0: return
 var index = [1,0,2,1][a]
 var gain = minf(dt*3,DURATION[a]-elapsed)
 elapsed += gain
 needs[index] = minf(100,needs[index]+gain*[78,55,65,15][a]/DURATION[a])
 if elapsed>=DURATION[a]:
  uses[str(target)] += 1
  cancel()

func snapshot():
 return {"version":1,"cell":[cell.x,cell.y],"minutes":minutes,"needs":needs.duplicate(),"uses":uses.duplicate(),"target":target if action()>=0 else -1,"elapsed":elapsed}

func restore(data):
 if not data is Dictionary or data.get("version")!=1: return false
 var pos = data.get("cell")
 var values = data.get("needs")
 if not pos is Array or pos.size()!=2 or not values is Array or values.size()!=3: return false
 if not data.get("uses") is Dictionary: return false
 for v in values+pos+[data.get("minutes"),data.get("target"),data.get("elapsed")]+data.uses.values():
  if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(v): return false
 var p = Vector2i(int(pos[0]),int(pos[1]))
 if not free_cell(p): return false
 cancel()
 cell = p
 minutes = maxf(0,data.minutes)
 for i in 3: needs[i] = clampf(values[i],0,100)
 for key in uses: uses[key] = maxi(0,int(data.uses.get(key,0)))
 var i = int(data.target)
 if uses.has(str(i)) and ITEMS[i][2]==cell:
  target = i
  elapsed = clampf(data.elapsed,0,DURATION[action()])
 return true

func save_game():
 var f = FileAccess.open(FILE,FileAccess.WRITE)
 if not f: return false
 f.store_string(JSON.stringify(snapshot()))
 f.close()
 return true

func load_game():
 if not FileAccess.file_exists(FILE): return false
 return restore(JSON.parse_string(FileAccess.get_file_as_string(FILE)))
