extends RefCounted

const TRAITS = ["勤勞","慵懶","愛乾淨","不拘小節","美食家","外向","內向","運動愛好者","藝術愛好者","樂觀","節儉","夜貓子"]
const EFFECTS = ["較常做家務","偏好休息","提早清潔","較少整理","偏好高品質料理","偏好庭院長椅","偏好獨自閱讀","偏好運動","偏好閱讀與觀賞","娛樂消耗較慢","優先剩餐與多份料理","晚睡，夜間精力消耗較慢"]
const TYPES = ["日常","睡衣","運動","正式"]
const SKINS = ["ffc495","ffe0c2","d89060","a76548","754433","503132"]
const COLORS = ["e45a39","264361","fff0c9","008a85","573234","d59752","86385c","799b58","729cd1","403244","cf7b98","282528"]
const FIELDS = ["膚色","髮型","髮色","臉型","體型","上衣","褲裝","鞋子","配件","衣色","褲色","鞋色","配色"]
const STYLES = {1:["短髮","長髮","丸子頭","捲髮"],3:["圓眼","微笑","雀斑"],4:["標準","纖細","健壯"],5:["口袋衫","條紋衫","背心","西裝"],6:["長褲","短褲","寬褲"],7:["布鞋","短靴","拖鞋"],8:["帽子","眼鏡","耳環","無"]}
const PALETTE = ["橘紅","藏青","米白","湖綠","栗棕","琥珀","莓紫","草綠","天藍","深紫","粉紅","墨黑"]
const SKIN_NAMES = ["蜜桃","象牙","小麥","古銅","栗色","深棕"]

static func make(index=0):
 var p = {"name":["小禾","阿澄","小夏","子安"][index],"age":24+index,"features":[0,0,4,0,0],
 "traits":[[0,8,9],[2,4,6],[5,7,9],[3,10,11]][index],"wear":0,
 "sets":[[0,0,0,0,0,1,2,3],[1,2,2,3,8,8,2,2],[2,1,0,0,3,1,2,0],[3,0,1,1,1,1,11,6]]}
 if index>0:
  p.features = [index,index,4+index,index%3,index%3]
  p.sets[0] = [index,index%3,index%3,index,5+index,index+2,2,index]
 return p

static func compatible(traits,id):
 if traits.has(id): return true
 for pair in [[0,1],[2,3],[5,6]]:
  if id in pair and (traits.has(pair[0]) or traits.has(pair[1])): return false
 return traits.size()<3

static func limit(i):
 if i==0: return SKINS.size()
 return STYLES[i].size() if STYLES.has(i) else COLORS.size()

static func value(p,i):
 return p.features[i] if i<5 else p.sets[p.wear][i-5]

static func change(p,i,v):
 if i<5: p.features[i] = v
 else: p.sets[p.wear][i-5] = v

static func randomize(p):
 for i in FIELDS.size(): change(p,i,randi()%limit(i))

static func valid_index(v,n):
 return typeof(v) in [TYPE_FLOAT,TYPE_INT] and is_finite(v) and v>=0 and v<n and int(v)==v

static func decode(raw):
 if not raw is Dictionary or not raw.get("name") is String or raw.name.strip_edges().is_empty(): return null
 if not valid_index(raw.get("age"),101) or raw.age<18 or not valid_index(raw.get("wear"),4): return null
 for k in ["traits","features","sets"]:
  if not raw.get(k) is Array: return null
 if raw.traits.size()!=3 or raw.features.size()!=5 or raw.sets.size()!=4: return null
 var p = make()
 p.name = raw.name.strip_edges().left(12)
 p.age = int(raw.age)
 p.traits = []
 for v in raw.traits:
  if not valid_index(v,12) or int(v) in p.traits or not compatible(p.traits,int(v)): return null
  p.traits.append(int(v))
 for j in 4:
  if not raw.sets[j] is Array or raw.sets[j].size()!=8: return null
  p.wear = j
  var values = raw.features+raw.sets[j]
  for i in values.size():
   if not valid_index(values[i],limit(i)): return null
   change(p,i,int(values[i]))
 p.wear = int(raw.wear)
 return p

static func outfit(p,a):
 if a in [0,18]: return 1
 if a==21: return 2
 return p.wear

static func bias(traits,id,hour):
 var bonus = 0.0
 if 1 in traits and id in [3,17]: bonus += 13
 if 5 in traits and id==17: bonus += 12
 if 6 in traits and id in [7,9]: bonus += 11
 if 8 in traits and id in [7,9,19]: bonus += 9
 if 11 in traits and id==0 and hour>=18: bonus -= 19
 return bonus

static func chore_weight(traits):
 return (1.6 if 0 in traits else (0.56 if 1 in traits else 1.0))*(2.1 if 2 in traits else (0.48 if 3 in traits else 1.0))

static func decay(traits,k,hour):
 if k==4 and 9 in traits: return 0.65
 if k==1 and 11 in traits and (hour>=18 or hour<4): return 0.65
 if k==1 and 7 in traits: return 0.88
 return 1.0
