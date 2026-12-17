extends RefCounted

const SIZE = Vector2i(17,11)
const CATEGORIES = ["臥室","客廳","廚房","餐廳","浴室","娛樂","收納","照明","庭院","裝飾"]
const COLORS = ["原色","桃紅","海藍","橄欖","蜂蜜","紫藤"]
const TINTS = ["ffffff","ffa5ab","91c2ff","a2da82","ffc473","d7a7ff"]
const FLOOR = ["草地","橡木","胡桃","海鹽磚","奶油磚","桃木","灰岩","竹編","赤陶"]
const PAINT = ["杏仁","海玻璃","鼠尾草","霧藍","蜜桃","薰衣草","奶油","赤磚"]
const FINISH = ["ffebcc","bce4dc","aec791","9cbedd","ffb89d","c8b3dd","ffdb85","c57b63"]
const TILES = [["98c965","abd779"],["eeb880","f6c48b"],["a76843","b67956"],["9cd4ce","d1eee4"],["fff1c9","eac799"],["db9677","e5ae87"],["9ba6ae","c6c8c5"],["d6c67b","c5b670"],["c67752","da8d69"]]
const DOORS = ["白橡門","拱門","和風門"]
const WINDOWS = ["十字窗","百葉窗","花台窗"]
# Display name, price, department, original interaction role.
const SHOP = [
 ["晨光雙人床",1500,0,0],["方形餐桌",720,3,1],["雨淋花灑",820,4,2],["抱枕沙發",960,1,3],
 ["衣櫃",480,6,4],["落地燈",240,7,-1],["陶盆仙人掌",120,9,-1],["閱讀書櫃",440,6,7],
 ["抱枕扶手椅",460,1,3],["閱讀茶几",320,1,9],[],["木餐椅",180,3,17],
 ["料理台",640,2,12],["鏡面洗手台",360,4,13],[],["蘋果樹",320,8,-1],[],
 ["庭院長椅",340,8,17],["陶瓷馬桶",420,4,18],["海景電視",840,5,19],
 ["薄荷冰箱",980,2,20],["雙爐灶",760,2,21],["洗碗水槽",440,2,22],["分類桶",160,8,23],["滾筒洗衣機",820,4,24],
 ["雲朵單人床",880,0,0],["休閒扶手椅",400,1,3],["三人沙發",780,1,3],["靠背椅",200,3,17],
 ["迷你書架",280,5,7],["床頭燈",140,7,-1],["窄展示櫃",320,6,-1],["迷你盆栽",60,9,-1],
 ["沙漠盆景",100,9,-1],["床頭小桌",160,0,-1],["矮衣櫃",300,6,4],["家庭長餐桌",980,3,1]
]
const EXTRA = [
 ["bed_single_A",2,3,0,3,0,0.96],["armchair",2,2,0,2,3,0.9],["couch",3,2,1,2,3,0.96],
 ["chair_B",1,1,0,1,3,0.9],["shelf_B_small_decorated",1,1,0,1,5,0.95],["lamp_table",1,1,0,0,-1,0.9],
 ["cabinet_small_decorated",1,1,0,0,-1,0.88],["cactus_small_A",1,1,0,0,-1,1.0],
 ["cactus_medium_B",1,1,0,0,-1,0.95],["table_small",1,1,0,0,-1,0.94],["cabinet_medium",2,1,0,0,-1,0.95],["table_medium_long",3,2,1,2,1,0.95]
]
var defs = []
var state = {}
var past = []
var future = []
var sandbox = false
var residents = []
var error = ""
var view = 0
var last_id = -1

func _init(base):
 defs = base.duplicate(true)
 defs[8][2] = Vector2i(3,9)
 defs[8][3] = 3
 defs[11][2] = Vector2i(11,9)
 defs[11][3] = 3
 for row in EXTRA:
  defs.append([row[0],Rect2i(0,0,row[1],row[2]),Vector2i(row[3],row[4]) if row[5]>=0 else null,row[5],row[6],0])
 state = blank()
 state.shell = true
 for i in base.size():
  var p = base[i][1].position
  state.pieces[i] = [{10:5,14:6,16:15}.get(i,i),p.x,p.y,0,0]
 for z in SIZE.y:
  for x in SIZE.x:
   var k = z*SIZE.x+x
   state.floor[k] = 1 if x<=6 else ((3 if z<5 else 4) if x<=12 else 0)
   if x in [6,12] and not ((x==6 and z in [3,8]) or (x==12 and z==7)): state.walls[k] = [1,1,0]
   elif z==5 and x<12 and x not in [3,9]: state.walls[k] = [1,0,0]

func blank():
 var floors = []
 var walls = []
 var pieces = []
 floors.resize(SIZE.x*SIZE.y)
 floors.fill(0)
 walls.resize(floors.size())
 pieces.resize(defs.size())
 return {"floor":floors,"walls":walls,"pieces":pieces,"cash":20000,"shell":false}

func point(k):
 return Vector2i(k%SIZE.x,int(k/SIZE.x))

func item(piece):
 var d = defs[piece[0]].duplicate()
 var size = d[1].size
 var entry = null if d[2]==null else d[2]-d[1].position
 for j in piece[3]:
  if entry!=null: entry = Vector2i(entry.y,size.x-1-entry.x)
  size = Vector2i(size.y,size.x)
 var p = Vector2i(piece[1],piece[2])
 d[1] = Rect2i(p,size)
 d[2] = null if entry==null else p+entry
 d[5] += 90*piece[3]
 return d

func role(i):
 if i<0 or i>=state.pieces.size() or state.pieces[i]==null: return -1
 return SHOP[state.pieces[i][0]][3]

func valid(s,cell):
 var bounds = Rect2i(Vector2i.ZERO,SIZE)
 var blocked = {}
 var slots = {}
 var doors = {}
 for k in s.walls.size():
  var w = s.walls[k]
  if w==null: continue
  if w[0] in [2,3,4]: doors[point(k)] = true
  else: blocked[point(k)] = true
 for piece in s.pieces:
  if piece==null: continue
  var d = item(piece)
  var r = d[1]
  if not bounds.encloses(r): return "超出地界"
  for x in range(r.position.x,r.end.x):
   for z in range(r.position.y,r.end.y):
    var p = Vector2i(x,z)
    if blocked.has(p) or doors.has(p): return "位置重疊"
    blocked[p] = true
  if d[2]!=null: slots[d[2]] = true
 if blocked.has(cell) or not bounds.has_point(cell): return "人物站在這裡"
 for resident in residents:
  if blocked.has(resident): return "有家庭成員站在這裡"
 for p in slots:
  if blocked.has(p) or not bounds.has_point(p): return "需保留互動格"
 var seen = {}
 seen[cell] = true
 var todo = [cell]
 while not todo.is_empty():
  var p = todo.pop_back()
  for v in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
   var q = p+v
   if bounds.has_point(q) and not blocked.has(q) and not seen.has(q):
    seen[q] = true
    todo.append(q)
 if seen.size()+blocked.size()!=SIZE.x*SIZE.y: return "通道中斷，請留門口"
 return ""

func issue(tool,p,end,kind,turn,tint,id,cell,commit=true):
 error = ""
 var s = state.duplicate(true)
 var cost = 0
 var chosen = -1
 if tool=="blank":
  s = blank()
  s.cash = state.cash
 elif tool=="shell":
  s.shell = not s.shell
 elif tool=="buy":
  if kind<0 or kind>=SHOP.size() or SHOP[kind].is_empty(): return fail("無此家具")
  chosen = kind
  if s.pieces[chosen]!=null:
   chosen = defs.size()
   while chosen<s.pieces.size() and s.pieces[chosen]!=null: chosen += 1
   if chosen==s.pieces.size(): s.pieces.append(null)
  s.pieces[chosen] = [kind,p.x,p.y,turn,tint]
  cost = SHOP[kind][1]
 elif tool in ["move","sell"]:
  if id<0 or id>=s.pieces.size() or s.pieces[id]==null: return fail("請先選家具")
  var type = s.pieces[id][0]
  if tool=="sell":
   cost = -int(SHOP[type][1]*0.75)
   s.pieces[id] = null
  else:
   s.pieces[id] = [type,p.x,p.y,turn,tint]
   chosen = id
 else:
  var rect = Rect2i(p.min(end),(p-end).abs()+Vector2i.ONE)
  if not Rect2i(Vector2i.ZERO,SIZE).encloses(rect): return fail("超出地界")
  for x in range(rect.position.x,rect.end.x):
   for z in range(rect.position.y,rect.end.y):
    var k = z*SIZE.x+x
    var w = s.walls[k]
    if tool=="floor":
     if s.floor[k]!=kind:
      s.floor[k] = kind
      cost += 6
    elif tool=="erase": s.walls[k] = null
    elif tool in ["window","door"]:
     if w==null: return fail("請點選牆壁")
     var style = kind+(2 if tool=="door" else 5)
     if w[0]!=style:
      w[0] = style
      cost += 48
    elif tool in ["wall","room"]:
     var vertical = rect.size.y>rect.size.x
     if tool=="room":
      if rect.size.x<3 or rect.size.y<3: return fail("房間至少三格寬高")
      vertical = x in [rect.position.x,rect.end.x-1]
      if not vertical and z not in [rect.position.y,rect.end.y-1]: continue
     elif rect.size.x>1 and rect.size.y>1: return fail("牆壁請直線拖曳")
     elif rect.size==Vector2i.ONE: vertical = turn%2==1
     if w==null:
      var door = tool=="room" and z<10 and z==rect.end.y-1 and x==rect.get_center().x
      if tool=="room" and rect.end.y==SIZE.y and rect.position.y>0:
       door = z==rect.position.y and x==rect.get_center().x
      s.walls[k] = [2 if door else 1,int(vertical),kind]
      cost += 78 if door else 30
     elif w[2]!=kind:
      w[2] = kind
      cost += 8
    else: return fail("無效操作")
 if not sandbox: s.cash -= cost
 if s.cash<0: return fail("資金不足")
 var reason = valid(s,cell)
 if reason!="": return fail(reason)
 if commit and s!=state:
  past.append(state)
  if past.size()>80: past.pop_front()
  future.clear()
  state = s
  last_id = chosen
 return true

func fail(reason):
 error = reason
 return false

func undo(redo=false):
 var source = future if redo else past
 var dest = past if redo else future
 if source.is_empty(): return false
 dest.append(state)
 state = source.pop_back()
 return true

func restore(raw,cell):
 if not raw is Dictionary or not raw.get("shell") is bool: return false
 if not integer(raw.get("cash"),1000000000): return false
 for k in ["pieces","floor","walls"]:
  if not raw.get(k) is Array: return false
 if raw.pieces.size()<defs.size() or raw.pieces.size()>defs.size()+187 or raw.floor.size()!=187 or raw.walls.size()!=187: return false
 var s = raw.duplicate(true)
 s.cash = int(s.cash)
 for k in 187:
  if not integer(s.floor[k],9): return false
  s.floor[k] = int(s.floor[k])
  var w = s.walls[k]
  if w==null: continue
  if not row_ok(w,[8,2,8]) or w[0]==0: return false
 for piece in s.pieces:
  if piece!=null and (not row_ok(piece,[SHOP.size(),17,11,4,6]) or SHOP[piece[0]].is_empty()): return false
 if valid(s,cell)!="": return false
 state = s
 past.clear()
 future.clear()
 return true

func integer(v,n):
 return typeof(v) in [TYPE_INT,TYPE_FLOAT] and is_finite(v) and v>=0 and v<n and int(v)==v

func row_ok(row,limits):
 if not row is Array or row.size()!=limits.size(): return false
 for j in limits.size():
  if not integer(row[j],limits[j]): return false
  row[j] = int(row[j])
 return true

func example(cell):
 # Reuse the same cost, geometry and path checks as individual edits.
 var original = state
 var undo_list = past.duplicate()
 var redo_list = future.duplicate()
 var edits = [
  ["blank",0,0,0,0,0],
  ["room",0,0,8,5,0],["door",8,3,8,3,1],
  ["room",8,0,16,5,1],["door",10,5,10,5,0],["erase",12,5,12,5,0],["wall",12,5,12,5,1],["room",0,5,8,10,4],["door",8,8,8,8,2],
  ["room",8,5,16,10,2],
  ["floor",0,0,8,5,1],["floor",9,0,16,5,3],["floor",0,6,8,10,5],["floor",9,6,16,10,4],
  ["window",2,0,3,0,0],["window",10,0,11,0,1],["window",0,7,0,8,2],["window",14,10,15,10,0]
 ]
 for data in [[0,2,1],[5,1,1],[7,5,4],[4,5,1],[2,13,1],[18,11,4],[24,15,4],[13,9,1],
  [3,1,6],[9,1,9],[19,5,6],[6,7,6],[1,11,6],[20,9,6],[21,14,9],[12,12,9],[22,10,9],[23,15,6]]:
  edits.append(["buy",data[1],data[2],data[1],data[2],data[0]])
 for e in edits:
  if not issue(e[0],Vector2i(e[1],e[2]),Vector2i(e[3],e[4]),e[5],0,0,-1,cell):
   state = original
   past = undo_list
   future = redo_list
   error += " · "+str(e[1])+","+str(e[2])
   return false
 past = undo_list
 past.append(original)
 future.clear()
 return true
