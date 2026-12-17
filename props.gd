extends RefCounted

var tools = {}
var mess = []
var dishes = []
var washer
var steam = []
var pan_food = []
var hand
var previous = -1
var held
var table
var last_meal = -2

func build(h,actor,s,shared=true):
 hand = h.group(actor.body,0,1.08,0.69)
 for a in [7,8,9,12,13,14,15,16,17]:
  tools[a] = h.group(hand,0,0,0)
 h.model(tools[7],"restaurant/food_ingredient_carrot",0.16,0,0,0.58).rotation.z = 0.72
 h.model(tools[7],"restaurant/food_ingredient_lettuce",-0.12,0,0,0.42)
 h.model(tools[8],"restaurant/knife",0.18,0.05,0,0.61).rotation.z = PI/2
 h.model(tools[8],"restaurant/food_ingredient_carrot",-0.1,0,0,0.51).rotation.z = PI/2
 h.model(tools[9],"restaurant/pan_A",0,0.08,0.13,0.76).rotation.y = PI
 for r in 8:
  var food = h.group(tools[9],0,0.19,0.14)
  pan_food.append(food)
  if r==7: h.model(food,"restaurant/food_ingredient_steak",0,0,0,0.4)
  elif r in [1,3]: h.model(food,"restaurant/food_ingredient_bun",0,0,0,0.51)
  elif r==2:
   h.box(food,0,0,0,0.36,0.05,0.33,"fff6d7")
   h.box(food,0,0.05,0,0.19,0.08,0.16,"ffae2b")
  else:
   for j in 6: h.box(food,cos(j)*0.12,0,sin(j)*0.12,0.13,0.1,0.12,["80b746","fff1d4","eba746","d7874f"][r%4])
 for j in 4: steam.append(h.box(tools[9],sin(j*2)*0.2,0,0.19,0.08,0.11,0.09,"fff0d9"))
 for j in 5: h.box(tools[12],sin(j)*0.25,j*0.07,0,0.13,0.13,0.13,"bdf2ff")
 h.model(tools[13],"restaurant/plate_dirty",0,0,0,0.78).rotation.x = 0.7
 h.box(tools[14],0,-0.1,0,0.56,0.54,0.58,"424053")
 h.box(tools[14],0,0.23,0,0.22,0.18,0.23,"677085")
 h.box(tools[15],0,-0.06,0,0.08,1.86,0.08,"b66d3a")
 h.box(tools[15],0,-0.94,0,0.7,0.29,0.27,"f6c14c")
 for a in [16,17]:
  for j in 3: h.box(tools[a],0,j*0.12,0,0.73,0.12,0.55,["f29c85","85afc3","ffdd95"][j])
 if not shared: return
 var dining = anchor(h,s,1)
 table = h.group(dining,0.32,0.96,0.05)
 for j in 3: dishes.append(h.model(dining,"restaurant/plate_dirty",-0.45,0.96+j*0.09,-0.03,0.8))
 for role in [1,23,3,24,0]: mess.append(h.group(anchor(h,s,role),0,0,0))
 h.box(mess[1],0,1.33,0,0.54,0.45,0.51,"414658")
 h.box(mess[1],0,1.64,0,0.16,0.14,0.17,"ec9168")
 for j in 12: h.box(mess[2],0.3+sin(j*7)*0.6,0.03,1.7+cos(j*2)*0.54,0.15,0.07,0.14,"937b6e")
 for j in 3: h.box(mess[3],0,1.4+j*0.15,0,0.72,0.16,0.58,["e08468","61b8b0","ffca72"][j]).rotation.y = j*0.3
 h.box(mess[4],0.15,0.81,0.76,1.13,0.24,0.92,"789cc4").rotation.y = 0.4
 washer = h.box(anchor(h,s,24),-0.55,0.57,0,0.06,0.13,0.32,"8de4e0")

func anchor(h,s,role):
 var root = h.group(h,0,0,0)
 var id = s.find_role(role)
 if id<0:
  root.hide()
 else:
  root.position = h.objects[id].position
  root.rotation.y = s.plot.state.pieces[id][3]*PI/2
 return root

func dish(h,parent,r):
 var n = h.group(parent,0,0,0)
 h.model(n,"restaurant/plate",0,0,0,0.88)
 match r:
  0: h.model(n,"restaurant/food_ingredient_lettuce",0,0.08,0,0.5)
  1,3:
   h.model(n,"restaurant/food_ingredient_bun",0,0.08,0,0.75)
   if r==3: h.box(n,0,0.25,0,0.54,0.09,0.55,"91bb49")
  2:
   h.box(n,0,0.1,0,0.55,0.08,0.51,"fffad3")
   h.box(n,0,0.17,0,0.24,0.1,0.22,"ffa925")
  4,5:
   for j in 8: h.box(n,sin(j)*0.16,0.14+j*0.012,cos(j)*0.16,0.19,0.14,0.2,"f0b056" if r==4 else "d85827")
  6: h.model(n,"restaurant/stew_bowl",0,0,0,0.78)
  7: h.model(n,"restaurant/food_ingredient_steak",0,0.11,0,0.61)
  _: h.model(n,"restaurant/food_dinner",0,0.07,0,0.54)
 return n

func update(h,s,t):
 var op = s.current.get("op",-1)
 var a = s.action()
 var shown = a
 if a<0 and op in [8,9]: shown = 7
 for k in tools: tools[k].visible = k==shown
 var r = s.current.get("r",-1) if op in [10,11] else (-1 if a in [1,20] else -2)
 if r!=previous:
  if is_instance_valid(held): held.queue_free()
  if r!=-2: held = dish(h,hand,r)
  previous = r
 hand.position.y = 1.11+sin(t*6)*0.06
 hand.rotation.z = sin(t*4)*0.45 if a==15 else 0.0
 if a==8: tools[8].rotation.z = sin(t*10)*0.4
 if a==9:
  for k in 8: pan_food[k].visible = k==s.current.r
  tools[9].rotation.x = sin(t*6)*0.18
  for j in steam.size(): steam[j].position.y = 0.22+fmod(t+j*0.22,0.82)
 if table==null: return
 if a==16: washer.rotation.z = t*5
 for j in 5: mess[j].visible = s.home.dirt[j]>0
 for j in 3: dishes[j].visible = s.home.dirt[0]>j
 var recipe = -2
 for m in s.home.meals:
  if m.uid!=s.current.get("uid",-1) or m.left>1:
   recipe = m.r
   break
 if recipe!=last_meal:
  for child in table.get_children(): child.queue_free()
  if recipe>=0: dish(h,table,recipe)
  last_meal = recipe
