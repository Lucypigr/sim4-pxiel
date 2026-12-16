extends RefCounted

var funds = 0

func spend(amount):
 if not amount is int or amount<=0 or amount>funds: return false
 funds -= amount
 return true


const FOOD = ["菜","麵包","蛋","米","麵","肉"]
# Name, ingredient indices, stove minutes, hunger, portions, shelf minutes, quality
const RECIPES = [
 ["沙拉",[0,0],4,38,2,360,82],
 ["吐司",[1],5,30,1,480,74],
 ["煎蛋",[2],7,42,1,300,81],
 ["三明治",[1,0,2],6,53,2,420,86],
 ["炒飯",[3,2,0],14,67,3,720,88],
 ["義大利麵",[4,0],18,64,2,600,90],
 ["蔬菜湯",[0,0,0],22,49,4,900,84],
 ["牛排",[5,0],25,85,2,540,96]
]
const LABELS = ["拿食材","備料","烹飪","盛盤","用餐","洗手","洗碗","倒垃圾","掃地","洗衣","整理床鋪","小睡","免費補給","簡餐"]
const TIMES = [4,8,0,3,20,5,14,9,22,28,8,35,5,12]
const STATIONS = [20,12,21,12,1,22,22,23,3,24,0,0,20,20]
const CHORES = [13,14,15,16,17]
const DIRT = ["餐具","垃圾","灰塵","髒衣","床鋪"]
var stock = [8,4,4,3,3,3]
var dirt = [0,0,0.0,0,0]
var meals = []
var serial = 0
var next_hour = 540.0

func clean():
 return clampi(100-int(dirt[0]*5+dirt[1]*4+dirt[2]*2+dirt[3]*6+dirt[4]*8),0,100)

func can_pay(r):
 for k in RECIPES[r][1]:
  if stock[k]<RECIPES[r][1].count(k): return false
 return true

func ingredients(r):
 var result = []
 for k in FOOD.size():
  var count = RECIPES[r][1].count(k)
  if count>0: result.append(FOOD[k]+"×"+str(count))
 return " ".join(result)

func freshness(m,now):
 return clampi(ceili(100.0*(m.expiry-now)/RECIPES[m.r][5]),0,100)

func meal(id=-1):
 for m in meals:
  if id==-1 or m.uid==id: return m
 return {}

func age(now):
 if now>=next_hour:
  next_hour += 60
  dirt[2] = minf(15,dirt[2]+0.5)
  if int(now/60)%8==0: dirt[3] += 1
  if int(now/60)%12==0: dirt[1] += 1
 for i in range(meals.size()-1,-1,-1):
  if now>=meals[i].expiry:
   dirt[1] += meals[i].left
   meals.remove_at(i)

func reason(job):
 var a = job.get("op",-1)
 if a==7 and not can_pay(job.r): return "食材不足"
 if a==11 and meal(job.uid).is_empty(): return "無剩餐"
 if a in CHORES and dirt[a-13]<=0: return "已整潔"
 return ""

func refund(job):
 if job.get("op",-1) in [8,9,10]:
  for k in RECIPES[job.r][1]: stock[k] += 1

func complete(job,needs,now):
 var a = job.op
 var r = job.r
 match a:
  7:
   for k in RECIPES[r][1]: stock[k] -= 1
  10:
   serial += 1
   var recipe = RECIPES[r]
   meals.append({"uid":serial,"r":r,"left":recipe[4],"expiry":now+recipe[5],"quality":maxi(50,recipe[6]-int((100-clean())*0.2))})
   job.uid = serial
   dirt[1] += 1
  11:
   var m = meal(job.uid)
   var value = RECIPES[m.r][3]*(0.6+0.002*m.quality+0.002*freshness(m,now))
   needs[0] = minf(100,needs[0]+value)
   m.left -= 1
   if m.left==0: meals.erase(m)
   dirt[0] += 1
  12: needs[2] = minf(100,needs[2]+18)
  13,14,15,16,17: dirt[a-13] = 0
  18:
   needs[1] = minf(100,needs[1]+32)
   dirt[4] = 1
  19:
   for k in stock.size(): stock[k] = maxi(stock[k],[8,4,4,3,3,3][k])
  20:
   needs[0] = minf(100,needs[0]+44)
   dirt[1] += 1

func snapshot():
 return {"stock":stock.duplicate(),"dirt":dirt.duplicate(),"meals":meals.duplicate(true),"serial":serial,"hour":next_hour}

func valid(v):
 return typeof(v) in [TYPE_FLOAT,TYPE_INT] and is_finite(v) and v>=0 and v<1e10

func restore(d):
 if not d is Dictionary or not d.get("stock") is Array or not d.get("dirt") is Array or not d.get("meals") is Array: return false
 if d.stock.size()!=6 or d.dirt.size()!=5: return false
 for n in d.stock+d.dirt+[d.get("serial"),d.get("hour")]:
  if not valid(n): return false
 serial = int(d.serial)
 next_hour = d.hour
 stock = d.stock.map(func(v): return int(v))
 dirt = d.dirt.duplicate()
 for m in d.meals:
  if not m is Dictionary: return false
  for k in ["uid","r","left","expiry","quality"]:
   if not valid(m.get(k)): return false
  var r = int(m.r)
  if r>=RECIPES.size() or m.uid>serial or m.uid<1 or not meal(int(m.uid)).is_empty(): return false
  if m.left<1 or m.left>RECIPES[r][4] or m.quality>100: return false
  meals.append({"uid":int(m.uid),"r":r,"left":int(m.left),"expiry":m.expiry,"quality":int(m.quality)})
 return true
