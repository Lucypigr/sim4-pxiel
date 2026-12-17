extends RefCounted

const Looks = preload("res://profile.gd")
var profile = Looks.make()
var traffic = {}
var bed = -1
var blocked_for = 0
var hour = 8
const SIZE = Vector2i(17,11)
const FILE = "user://days.json"
const ACTIONS = ["睡覺","吃飯","洗澡","坐下","如廁","閱讀","看電視"]
const DURATION = [90,24,30,18,12,36,30]
const NAMES = ["飢餓","精力","衛生","如廁","娛樂"]
const ALERT = ["餓了","疲倦","不舒服","急需如廁","無聊"]
const WARNING = [25,25,22,25,20]
# Points per game minute. Rows correspond to ACTIONS, then walking and idle.
const DECAY = [0.119,0.086,0.074,0.14,0.092]
const RATES = [
 [0.6,0,0.6,0.7,0.4], [0,1,1,1.6,1], [1,1,0,1,1],
 [1,0,1,1,0.5], [1,1,1.6,0,1], [1,0.8,1,1,0],
 [1,0.7,1,1,0], [1.3,1.5,1.4,1,1], [1,1,1,1,1]
]
const BENEFIT = [1,0,2,1,3,4,4]
const GAIN = [78,55,65,15,80,46,40]
const TRIGGER = [55,43,45,43,55]
const LIMIT = 6
const STEP = 0.05
var INTERACTIVE = []
var home = preload("res://household.gd").new()
const DEFAULTS = [68.0,55.0,80.0,76.0,66.0]
# model, footprint, approach cell, action index, scale, yaw
const BASE = [
 ["bed_double_A",Rect2i(1,0,3,3),Vector2i(2,3),0,0.95,0],
 ["table_medium",Rect2i(9,7,2,2),Vector2i(9,9),1,0.92,0],
 ["shower",Rect2i(10,0,2,2),Vector2i(10,2),2,1.0,0],
 ["couch_pillows",Rect2i(1,6,3,2),Vector2i(2,8),3,0.98,0],
 ["cabinet_medium_decorated",Rect2i(4,0,2,1),null,-1,0.9,0],
 ["lamp_standing",Rect2i(0,0,1,1),null,-1,0.85,0],
 ["cactus_medium_A",Rect2i(5,4,1,1),null,-1,1.05,0],
 ["shelf_B_large_decorated",Rect2i(1,4,2,1),Vector2i(1,3),5,0.85,180],
 ["armchair_pillows",Rect2i(4,9,2,2),null,-1,0.86,-90],
 ["table_low",Rect2i(1,9,2,1),Vector2i(1,8),5,0.85,0],
 ["lamp_standing",Rect2i(0,6,1,1),null,-1,0.84,0],
 ["chair_A",Rect2i(11,8,1,1),null,-1,0.8,-90],
 ["kitchen",Rect2i(10,10,2,1),Vector2i(10,9),8,1.0,0],
 ["sink",Rect2i(7,0,2,1),Vector2i(8,1),12,1.0,0],
 ["cactus_medium_A",Rect2i(11,4,1,1),null,-1,1.2,0],
 ["tree",Rect2i(15,1,1,1),null,-1,1.0,0],
 ["tree",Rect2i(15,9,1,1),null,-1,0.8,0],
 ["bench",Rect2i(14,4,2,1),Vector2i(14,5),3,1.0,0],
 ["toilet",Rect2i(7,4,1,1),Vector2i(7,3),4,1.0,180],
 ["tv",Rect2i(4,6,2,1),Vector2i(5,7),6,1.0,0],
 ["fridge",Rect2i(7,6,1,2),Vector2i(8,6),7,1.0,90],
 ["stove",Rect2i(7,10,2,1),Vector2i(8,9),9,1.0,0],
 ["basin",Rect2i(9,10,1,1),Vector2i(9,9),12,1.0,0],
 ["bin",Rect2i(13,6,1,1),Vector2i(13,7),14,1.0,0],
 ["washer",Rect2i(11,3,1,1),Vector2i(10,3),16,1.0,-90]
]
var ITEMS = []
var plot = preload("res://plot.gd").new(BASE)
var grid = AStarGrid2D.new()
var walls = []
var occupied = {}
var cell = Vector2i(5,8)
var path = []
var fraction = 0.0
var minutes = 480.0
var needs = DEFAULTS.duplicate()
var uses = {}
var target = -1
var elapsed = 0.0
var speed = 1
var face = Vector2i.DOWN

var autonomous = true
var current = {}
var queue = []
var reservations = {}
var history = []
var next_choice = 490.0
var cooldown = {}
var remainder = 0.0
var notice = ""
var decisions = 0

func _init(shared_reservations = {}):
 reservations = shared_reservations
 reindex()

func reindex():
 grid = AStarGrid2D.new()
 grid.region = Rect2i(Vector2i.ZERO,SIZE)
 grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
 grid.update()
 walls.clear()
 occupied.clear()
 INTERACTIVE.clear()
 ITEMS.clear()
 for k in plot.state.walls.size():
  var w = plot.state.walls[k]
  if w!=null and w[0] not in [2,3,4]:
   var p = plot.point(k)
   walls.append(p)
   grid.set_point_solid(p)
 for i in plot.state.pieces.size():
  var piece = plot.state.pieces[i]
  if piece==null:
   ITEMS.append(null)
   continue
  var data = plot.item(piece)
  ITEMS.append(data)
  var rect = data[1]
  for x in range(rect.position.x,rect.end.x):
   for z in range(rect.position.y,rect.end.y):
    var p = Vector2i(x,z)
    occupied[p] = i
    grid.set_point_solid(p)
  if data[3]>=0: uses[str(i)] = uses.get(str(i),0)
  if data[3] in [0,1,2,3,4,5,6]: INTERACTIVE.append(i)

func find_role(role,preferred=-1):
 if role<0: return -1
 if role==0 and preferred<0 and plot.role(bed)==0 and not busy(bed): return bed
 if preferred>=0 and plot.role(preferred)==role: return preferred
 var fallback = -1
 for i in ITEMS.size():
  if plot.role(i)!=role: continue
  if not busy(i): return i
  fallback = i
 return fallback

func apply_layout(shared=false):
 var pending = queue.duplicate(true)
 if not current.is_empty():
  var job = current.duplicate()
  job.elapsed = elapsed
  pending.push_front(job)
 current = {}
 path = []
 fraction = 0.0
 target = -1
 elapsed = 0.0
 queue.clear()
 if not shared: reservations.clear()
 cooldown.clear()
 reindex()
 for job in pending:
  var i = job.id
  if i<0:
   if free_cell(Vector2i(job.x,job.z)): queue.append(job)
  elif plot.role(i)>=0 and plot.role(i)==job.get("role",plot.role(i)):
   job.x = ITEMS[i][2].x
   job.z = ITEMS[i][2].y
   queue.append(job)
  else: home.refund(job)
 advance()
 plot.past.clear()
 plot.future.clear()

func free_cell(p):
 return grid.region.has_point(p) and not grid.is_point_solid(p)

func low_need():
 var worst = -1
 for i in needs.size():
  if needs[i]<=WARNING[i] and (worst<0 or needs[i]<needs[worst]): worst = i
 return worst

func busy(i):
 return reservations.has(i) or reservations.has(ITEMS[i][2])

func task(i,p,automatic=false):
 return {"role":plot.role(i),"id":i,"x":p.x,"z":p.y,"auto":automatic,"elapsed":0.0,"state":"等待"}

func duration(job):
 if job.get("op")==21: return 24
 if job.get("sofa",false): return DURATION[6]
 var a = job.get("op",-1)
 if a==9: return home.RECIPES[job.r][2]
 if a>=7: return home.TIMES[a-7]
 return DURATION[ITEMS[job.id][3]]

func work(op,r=-1,uid=-1,automatic=false,station=-1):
 var role = 13 if plot.role(station)==13 and op==12 else home.STATIONS[op-7]
 var i = find_role(role,station)
 if i<0: return {}
 var job = task(i,ITEMS[i][2],automatic)
 job.merge({"op":op,"r":r,"uid":uid})
 return job

func order(op,r=-1,urgent=false,uid=-1,station=-1):
 if op<7 or op>20 or op in [8,9,10]: return false
 if op==7 and (r<0 or r>=home.RECIPES.size()): return false
 if op==11:
  var m = home.meal(uid)
  if m.is_empty():
   notice = "沒有剩餐"
   return false
  uid = m.uid
  r = m.r
 if op==7:
  for role in [20,12,21,1]:
   if find_role(role)<0:
    notice = "需冰箱、料理台、爐具和餐桌"
    return false
 var job = work(op,r,uid,false,station)
 if job.is_empty():
  notice = "缺少家具"
  return false
 var reason = home.reason(job)
 if reason!="":
  notice = reason
  return false
 return submit(job,urgent)

func available(role):
 var i = find_role(role)
 if i<0: return false
 var p = ITEMS[i][2]
 return not busy(i) and cooldown.get(i,0)<=minutes and free_cell(p) and not grid.get_id_path(cell,p).is_empty()

func exercise(automatic=false,urgent=false):
 var i = 17 if plot.role(17)==17 and not busy(17) else find_role(17)
 if i<0:
  notice = "請先放置長椅或餐椅"
  return false
 var job = task(i,ITEMS[i][2],automatic)
 job.op = 21
 job.r = -1
 job.uid = -1
 return submit(job,urgent)

func recipe_order():
 if 4 in profile.traits: return [7,5,4,3,6,0,2,1]
 if 10 in profile.traits: return [6,4,0,3,5,7,1,2]
 return [4,5,7,3,6,0,2,1]

func routine(best,score):
 var hungry = needs[0]<TRIGGER[0]
 if hungry and (plot.role(best)==1 or best<0 or (needs[0]<=WARNING[0] and needs[0]==needs.min())):
  if available(1) and not home.meals.is_empty():
   var m = home.meals[0]
   for dish in home.meals:
    if 4 in profile.traits and dish.quality>m.quality: m = dish
    elif 10 in profile.traits and dish.expiry<m.expiry: m = dish
   begin(work(11,m.r,m.uid,true))
   return true
  if available(20):
   if needs.min()>28 and available(12) and available(21) and available(1):
    for r in recipe_order():
     if home.can_pay(r):
      begin(work(7,r,-1,true))
      return true
   if plot.role(best)!=1:
    begin(work(20,-1,-1,true))
    return true
 if low_need()>=0 or needs.min()<32 or score>=18: return false
 var value = 0.0
 var pick = -1
 for a in home.CHORES:
  var priority = Looks.chore_weight(profile.traits)*home.dirt[a-13]*[5,4,2,6,8][a-13]
  if priority>=4 and priority>value and available(home.STATIONS[a-7]):
   value = priority
   pick = a
 if pick<0:
  if 7 in profile.traits and needs[1]>58 and minutes>=cooldown.get("exercise",0) and available(17):
   cooldown.exercise = minutes+480
   return exercise(true)
  return false
 begin(work(pick,-1,-1,true))
 return true

func title(job):
 if job.get("op")==21: return "運動"
 if job.has("op"):
  return home.LABELS[job.op-7]+(home.RECIPES[job.r][0] if job.r>=0 else "")
 if job.get("sofa",false): return "看電視"
 return ACTIONS[ITEMS[job.id][3]] if job.id>=0 else "移動"

func select(p,urgent=false):
 if occupied.has(p): return interact(occupied[p],urgent)
 if not free_cell(p):
  notice = "無法抵達"
  return false
 # A new ground click replaces a previous walking destination.
 if not current.is_empty() and target<0:
  finish("取消")
  urgent = true
 return submit(task(-1,p),urgent)

func interact(i,urgent=false,sofa=false):
 if i not in INTERACTIVE:
  notice = "無法使用"
  return false
 var job = task(i,ITEMS[i][2])
 if sofa and plot.role(i)==3 and find_role(19)>=0: job.sofa = true
 return submit(job,urgent)

func submit(job,urgent):
 if not current.is_empty() and current.auto: finish("取消")
 if not current.is_empty() and queue.size()>=LIMIT-1:
  notice = "佇列已滿"
  return false
 if urgent and not current.is_empty():
  var paused = current.duplicate()
  paused.elapsed = elapsed
  paused.state = "等待"
  finish("中斷")
  queue.push_front(paused)
 if current.is_empty():
  var ok = begin(job)
  if not ok: advance()
  return ok
 queue.append(job)
 return true

func detour(dest):
 var obstacles = []
 for p in traffic:
  if traffic[p]!=get_instance_id() and free_cell(p):
   obstacles.append(p)
   grid.set_point_solid(p)
 var route = [] if dest in obstacles else grid.get_id_path(cell,dest)
 for p in obstacles: grid.set_point_solid(p,false)
 if route.size()>1:
  route.pop_front()
  path = route
  return true
 return false

func begin(job):
 if job.is_empty():
  notice = "缺少家具"
  return false
 current = job
 blocked_for = 0
 target = job.id
 var failure = home.reason(job)
 if failure!="":
  finish("失敗",failure)
  return false
 var p = Vector2i(job.x,job.z)
 if target>=0 and busy(target):
  finish("失敗","已占用")
  return false
 if not free_cell(p) or reservations.has(p):
  finish("失敗","無法抵達")
  return false
 var steps = grid.get_id_path(cell,p)
 if steps.is_empty():
  finish("失敗","無法抵達")
  return false
 if target>=0:
  reservations[target] = get_instance_id()
  reservations[p] = get_instance_id()
 steps.pop_front()
 path = steps
 elapsed = job.elapsed
 current.state = "執行" if path.is_empty() else "尋路"
 return true

func finish(state,reason=""):
 if current.is_empty(): return
 if target>=0:
  for key in [target,ITEMS[target][2]]:
   if reservations.get(key)==get_instance_id(): reservations.erase(key)
  cooldown[target] = minutes+(60 if state=="失敗" else 12)
 if not path.is_empty() and traffic.get(path[0])==get_instance_id(): traffic.erase(path[0])
 if state in ["取消","失敗"]: home.refund(current)
 current.state = state
 if state=="失敗": notice = title(current)+"失敗 · "+reason
 if state=="完成" and target>=0:
  uses[str(target)] += 1
  notice = title(current)+"完成"
 remember(current)
 current = {}
 path = []
 target = -1
 elapsed = 0.0
 fraction = 0.0
 next_choice = minutes+8

func remember(job):
 history.append(job)
 if history.size()>12: history.pop_front()

func advance():
 while current.is_empty() and not queue.is_empty():
  begin(queue.pop_front())

func cancel(index=0):
 if index==0:
  finish("取消")
  advance()
 elif index>0 and index<=queue.size():
  var job = queue.pop_at(index-1)
  home.refund(job)
  job.state = "取消"
  remember(job)

func set_auto(value):
 autonomous = value
 if not current.is_empty() and current.auto and not value: cancel()
 next_choice = minutes

func action():
 if target<0 or not path.is_empty(): return -1
 if current.get("sofa",false): return 6
 return current.get("op",ITEMS[target][3])

func choose():
 decisions += 1
 next_choice = minutes+15
 var best = -1
 var score = 0.0
 for i in INTERACTIVE:
  if busy(i) or cooldown.get(i,0)>minutes: continue
  var a = ITEMS[i][3]
  var k = BENEFIT[a]
  var deficit = TRIGGER[k]-needs[k]
  var idle = a in [3,5,6] and needs[k]<83 and minutes>=cooldown.get("leisure",0)
  if deficit<0 and not idle: continue
  var dest = ITEMS[i][2]
  if not free_cell(dest):
   cooldown[i] = minutes+90
   continue
  var steps = grid.get_id_path(cell,dest)
  if steps.is_empty():
   cooldown[i] = minutes+90
   continue
  var value = minf(GAIN[a],100-needs[k])
  var utility = 6+maxf(0,deficit)*2+value*0.45-steps.size()*0.35
  if deficit<0: utility = 9-steps.size()*0.25
  if a==3 and plot.state.pieces[i][0] in [8,11,26,28]: utility -= 1.5
  if i==bed: utility += 10
  if needs[k]<=WARNING[k]: utility += 220
  elif low_need()<0: utility += Looks.bias(profile.traits,plot.state.pieces[i][0] if plot.role(i)==17 else plot.role(i),hour)
  if a==3 and deficit>=0 and needs[k]>WARNING[k]: utility *= 0.38
  if not history.is_empty() and history.back().id==i: utility -= 6
  if utility>score:
   score = utility
   best = i
 if routine(best,score): return
 if best>=0:
  if ITEMS[best][3] in [3,5,6]: cooldown.leisure = minutes+165
  begin(task(best,ITEMS[best][2],true))

func tick(delta):
 if speed==0: return
 remainder += delta*speed
 while remainder+0.0000001>=STEP:
  remainder -= STEP
  step()

func step():
 var dt = STEP*3
 minutes += dt
 hour = int(minutes/60)%24
 home.age(minutes)
 if current.get("auto",false) and (current.get("op",-1) in home.CHORES or current.get("op")==21) and low_need()>=0:
  finish("取消")
  next_choice = minutes
 if current.is_empty() and autonomous and minutes>=next_choice: choose()
 var a = action()
 var rates = RATES[a if a>=0 and a<7 else (8 if path.is_empty() else 7)]
 for i in needs.size(): needs[i] = maxf(0,needs[i]-dt*DECAY[i]*rates[i]*Looks.decay(profile.traits,i,hour))
 if home.clean()<70: needs[4] = maxf(0,needs[4]-dt*(70-home.clean())*0.001)
 if current.is_empty(): return
 if not path.is_empty():
  if not free_cell(path[0]):
   finish("失敗","路線受阻")
   advance()
   return
  if not traffic.is_empty():
   if traffic.get(path[0],get_instance_id())!=get_instance_id():
    blocked_for += 1
    if blocked_for%6==1 and detour(Vector2i(current.x,current.z)): return
    if blocked_for>=60:
     finish("失敗","通道繁忙")
     advance()
    return
   blocked_for = 0
   traffic[path[0]] = get_instance_id()
  fraction += STEP*3.4
  if fraction>=1:
   if not traffic.is_empty(): traffic.erase(cell)
   face = path[0]-cell
   cell = path.pop_front()
   fraction = 0.0
   if path.is_empty():
    fraction = 0.0
    current.state = "執行"
  return
 if a==21:
  elapsed += dt
  needs[1] = maxf(0,needs[1]-dt*0.38)
  needs[2] = maxf(0,needs[2]-dt*0.5)
  needs[4] = minf(100,needs[4]+dt*1.4)
  if elapsed<24: return
  home.dirt[3] += 1
 elif a>=7:
  elapsed += dt
  if elapsed+0.000001<duration(current): return
  var failure = home.reason(current)
  if failure!="":
   finish("失敗",failure)
   advance()
   return
  home.complete(current,needs,minutes)
  if a in [7,8,9,10]:
   var follow = work(a+1,current.r,current.uid,current.auto)
   finish("階段完成")
   if follow.is_empty():
    if a in [7,8,9]: home.refund({"op":a+1,"r":history.back().r})
    notice = "缺少家具"
    advance()
   elif not begin(follow): advance()
   return
 elif a>=0:
  var k = BENEFIT[a]
  var part = minf(dt,DURATION[a]-elapsed)
  elapsed += part
  needs[k] = minf(100,needs[k]+part*GAIN[a]/DURATION[a])
  if elapsed+0.000001<DURATION[a]: return
  if a==0: home.dirt[4] = 1
  if a==1: home.dirt[0] += 1
  if a==2: home.dirt[3] += 1
 finish("完成")
 advance()

func snapshot(include_house=true):
 var jobs = queue.duplicate(true)
 if not current.is_empty():
  jobs.push_front(current.duplicate())
  jobs[0].elapsed = elapsed
 var result = {"version":4,"cell":[cell.x,cell.y],"minutes":minutes,"needs":needs.duplicate(),
  "uses":uses.duplicate(),"auto":autonomous,"jobs":jobs,"delay":maxf(0,next_choice-minutes)}

 if include_house:
  result.lot = plot.state.duplicate(true)
  result.view = plot.view
  result.house = home.snapshot()
 return result

func number(v):
 return typeof(v) in [TYPE_INT,TYPE_FLOAT] and is_finite(v)

func restore(data,shared_home=null):
 if not data is Dictionary or (data.get("version")!=1 and data.get("version")!=2 and data.get("version")!=3 and data.get("version")!=4): return false
 var legacy = data.version==1
 var pos = data.get("cell")
 var values = data.get("needs")
 if not pos is Array or pos.size()!=2 or not values is Array or values.size()!=(3 if legacy else 5): return false
 if not data.get("uses") is Dictionary: return false
 for v in values+pos+[data.get("minutes")]+data.uses.values():
  if not number(v): return false
 var p = Vector2i(int(pos[0]),int(pos[1]))
 if data.version<3 and occupied.get(p,-1) in [20,23,24]: p = ITEMS[occupied[p]][2]
 var candidate = preload("res://plot.gd").new(BASE)
 if data.version==4:
  if not candidate.restore(data.get("lot"),p): return false
  if not candidate.integer(data.get("view",0),4): return false
  candidate.view = int(data.get("view",0))
 elif candidate.valid(candidate.state,p)!="": return false
 var jobs = data.get("jobs",[])
 if not jobs is Array or not data.get("auto",false) is bool or not number(data.get("delay",0)): return false
 if legacy:
  jobs = []
  if number(data.get("target")) and int(data.target) in INTERACTIVE:
   var old = int(data.target)
   if ITEMS[old][2]==p: jobs.append({"id":old,"elapsed":data.get("elapsed",0)})
 var restored = preload("res://household.gd").new()
 restored.next_hour = data.minutes+60
 if shared_home!=null: restored = shared_home
 elif data.version>=3 and not restored.restore(data.get("house")): return false
 finish("取消")
 candidate.sandbox = plot.sandbox
 plot = candidate
 uses.clear()
 reindex()
 home = restored
 queue.clear()
 history.clear()
 cooldown.clear()
 remainder = 0
 cell = p
 minutes = maxf(0,data.minutes)
 needs = DEFAULTS.duplicate()
 for i in values.size(): needs[i] = clampf(values[i],0,100)
 for key in uses: uses[key] = maxi(0,int(data.uses.get(key,0)))
 autonomous = data.get("auto",false)
 next_choice = minutes+clampf(data.get("delay",8),0,15)
 for raw in jobs.slice(0,LIMIT):
  if not raw is Dictionary or not number(raw.get("id")) or not number(raw.get("elapsed",0)): continue
  var i = int(raw.id)
  var dest
  var op = -1
  var recipe = -1
  var uid = -1
  if data.version>=3 and raw.has("op"):
   if not number(raw.op) or not number(raw.get("r")) or not number(raw.get("uid")): continue
   op = int(raw.op)
   recipe = int(raw.r)
   uid = int(raw.uid)
   if op==21 and plot.role(i)==17: pass
   elif op<7 or op>20: continue
   elif home.STATIONS[op-7]!=plot.role(i) and not (op==12 and plot.role(i)==13):
    if op in [8,9,10] and recipe>=0 and recipe<home.RECIPES.size(): home.refund({"op":op,"r":recipe})
    continue
   if op<=11 and (recipe<0 or recipe>=home.RECIPES.size()): continue
   if op>11: recipe = -1
   dest = ITEMS[i][2]
  elif i in INTERACTIVE: dest = ITEMS[i][2]
  elif i==-1 and number(raw.get("x")) and number(raw.get("z")):
   dest = Vector2i(int(raw.x),int(raw.z))
  else: continue
  if not free_cell(dest): continue
  var automatic = raw.get("auto",false)==true
  if automatic and (not autonomous or jobs.size()>1): continue
  var job = task(i,dest,automatic)
  if op==21: job.merge({"op":21,"r":-1,"uid":-1})
  elif op>=7: job = work(op,recipe,uid,automatic,i)
  if plot.role(i)==3 and raw.get("sofa",false)==true: job.sofa = true
  if i>=0: job.elapsed = clampf(raw.get("elapsed",0),0,30 if job.has("sofa") else duration(job))
  queue.append(job)
 advance()
 return true

func save_path():
 return "user://sandbox.json" if plot.sandbox else FILE

func save_game():
 var f = FileAccess.open(save_path(),FileAccess.WRITE)
 if not f: return false
 f.store_string(JSON.stringify(snapshot()))
 f.close()
 return true

func load_game():
 if not FileAccess.file_exists(save_path()): return false
 return restore(JSON.parse_string(FileAccess.get_file_as_string(save_path())))
