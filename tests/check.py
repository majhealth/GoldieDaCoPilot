from pathlib import Path
from lupa.lua51 import LuaRuntime
p=(Path(__file__).resolve().parent.parent/'SoloGoldAtlas/Main.lua').read_text(encoding='utf8')
L=LuaRuntime()
L.compile(p)
v=p[:p.index('do\n-- Map-space')]
L.execute("""local function no() return false end
local function yes() return true end
local function nilf() end
local items={}
GetProfessions=function()return 1 end GetProfessionInfo=function() return "Alchemy",nil,300,nil,nil,nil,171 end
local gold=100
GetMoney=function() return gold end
GetTime=function() return 1 end
time=GetTime
GetCoinTextureString=tostring
GetInstanceInfo=function() return 1,2,3,4,5,6,7,209 end
LOOT_ITEM_SELF_MULTIPLE="You receive loot: %sx%d."
LOOT_ITEM_SELF="You receive loot: %s."
SlashCmdList={}
local handler
local controls={}
UISpecialFrames={}
local function stub()
 local o=setmetatable({scripts={}}, {__index=function() return nilf end})
 function o:IsShown() return self.visible==true end
 function o:Show() self.visible=true end
 function o:Hide() self.visible=false end
 o.CreateTexture=stub o.CreateFontString=stub o.CreateLine=stub
 function o:SetText(t) controls[t]=self end
 function o:SetScript(k,v) if k=="OnEvent" then handler=v end self.scripts[k]=v end
 function o:SetPoint(pt,frame,_,x,y) if pt=="TOPLEFT" and frame==20 then controls[_]=self end end
 return o
end
CreateFrame=function(t,n) local o=stub() if n then controls[n]=o end return o end
local function click(k) local o=assert(controls[k],k) o.scripts.OnClick(o) end
C_Timer={After=function(t,f) f() end}
C_Item={DoesItemExist=function(l)return l and items[l]~=nil end,GetItemGUID=function(l)return items[l].g end,GetItemInfo=function(l) local o=items[l] return "item",nil,o.quality,nil,nil,nil,nil,nil,nil,nil,30,o.class,0,o.bind end}
C_Container={GetContainerNumSlots=function(b)return b==0 and 12 or 0 end,GetContainerItemInfo=function(b,s)return items[s] end,GetContainerItemPurchaseInfo=nilf,GetBackpackSellJunkDisabled=no,GetContainerItemQuestInfo=function(b,s)return items[s].q end,UseContainerItem=function(b,s)gold=gold+30*items[s].stackCount items[s]=nil end}
ItemLocation={CreateFromBagAndSlot=function(_,b,s)return s end,CreateFromEquipmentSlot=nilf}
NaowhForever=nil
C_EquipmentSet={GetEquipmentSetIDs=function() return {1} end,GetItemIDs=function() return {983} end}
MerchantFrame={IsShown=yes,selectedTab=1}
InCombatLockdown=no CursorHasItem=no UnitIsDeadOrGhost=no IsShiftKeyDown=no
local function put(s,id,q,c,bind,n)
 items[s]={itemID=id,quality=q,class=c,bind=bind,stackCount=n or 1,hyperlink=s,isBound=bind==1,g="guid"..s}
end
local function receipt(id,n)
 handler(nil,"CHAT_MSG_LOOT","You receive loot: |Hitem:"..id..":0|h[Example]|h"..(n and "x"..n or "")..".")
end
"""+v+"""
ZFV.register(209,"Zul'Farrak/Boss loop",{{}},{{}},"vendor")
data().openRun=7
put(1,18082,3,2,1)
handler(nil,"PLAYER_ENTERING_WORLD")
put(2,18082,3,2,1) receipt(18082)
put(3,9906,2,4,2) receipt(9906)
put(4,4338,1,7,0,8) receipt(4338,8)
assert(ZFV.category(4338,0,4)=="vendor")
TSM_API={GetCustomPriceValue=function()return 100 end}
assert(ZFV.category(4338,0,4)=="vendor")
TSM_API={GetCustomPriceValue=function()return 2000 end}
assert(ZFV.category(4338,0,4)=="AH")
SoloGoldAtlasLog.zfVendor.items.guid4.ah=nil
TSM_API=nil
SoloGoldAtlasLog.zfVendor.allMargins=true
put(5,1520,0,15,0,3) receipt(1520,3)
put(6,983,3,4,1) receipt(983)
put(7,925,1,0,0) items[7].q={isQuestItem=true} receipt(925)
put(8,100,0,4,0)
assert(ZFV.category(18082,0,2)=="vendor" and not ZFV.category(18082,0,1))
assert(ZFV.category(4338,0,4)=="check")
TSM_API={GetCustomPriceValue=function(source,key)
 if key=="i:4338" then return 100 end
 if key=="i:9906" then return source=="dbmarket" and 1000 or 10 end
end}
assert(ZFV.category(4338,0,4)=="AH" and ZFV.category(9906,0,3)=="hold")
SlashCmdList.SGAV("keep 4338")
assert(ZFV.category(4338,0,4)=="hold")
SlashCmdList.SGAV("allow 4338")
local normal=GetProfessionInfo
GetProfessionInfo=function()return "Tailoring",nil,300,nil,nil,nil,197 end
assert(ZFV.category(4338,0,4)=="hold")
GetProfessionInfo=function()return "First Aid",nil,240,nil,nil,nil,129 end
assert(ZFV.category(4338,0,4)=="hold")
GetProfessionInfo=function()return "First Aid",nil,300,nil,nil,nil,129 end
assert(ZFV.category(4338,0,4)=="AH")
GetProfessionInfo=normal
local pending,ah=ZFV.stock(7)
assert(pending==120 and ah==760)
items[4].stackCount=10 receipt(4338,2)
assert(ZFV.category(4338,0,4)=="AH")
local _,after=ZFV.stock(7) assert(after==950)
items[4].stackCount=11
handler(nil,"BAG_UPDATE_DELAYED")
assert(not ZFV.category(4338,0,4))
TSM_API=nil
C_Container.GetContainerNumFreeSlots=function(b) return b==0 and 3 or 5,b==0 and 0 or 32 end
put(9,121,0,15,0) receipt(121)
local free,rows,value=ZFV.space()
assert(free==3 and #rows==2 and rows[1].s==9 and rows[2].v==90 and value==150)
assert(rows[1].slots==1 and rows[1].loss==30 and rows[1].retained==120)
assert(rows[2].slots==2 and rows[2].loss==120 and rows[2].retained==30)
do
 local m=SoloGoldAtlasLog.zfVendor.items.guid5
 for _,field in ipairs({"manualReview","protectedByBags"}) do
  m[field]=true assert(#select(2,ZFV.space())==1) m[field]=nil
 end
 m.parts={[7]=1,[6]=2}
 local _,split,eligible=ZFV.space()
 assert(#split==1 and split[1].s==9 and eligible==90 and split[1].retained==60)
 m.parts=nil
 for _,class in ipairs({2,4}) do
  items[5].class=class assert(#select(2,ZFV.space())==1)
 end
 items[5].class=15
 assert(items[5].stackCount==3 and items[9].stackCount==1 and gold==100)
end
items[9].isLocked=true assert(#select(2,ZFV.space())==1)
items[9].isLocked=false items[9].q={isQuestItem=true} assert(#select(2,ZFV.space())==1)
items[9].q=nil items[9].stackCount=2 assert(#select(2,ZFV.space())==1)
items[9]=nil
data().openRun=8 assert(#select(2,ZFV.space())==0) data().openRun=7
print("Bag review, stack cost, provenance and exclusions passed")
SlashCmdList.SGAV("off") handler(nil,"MERCHANT_SHOW") assert(gold==100)
SlashCmdList.SGAV("on") IsShiftKeyDown=yes handler(nil,"MERCHANT_SHOW") assert(gold==100)
IsShiftKeyDown=no MerchantFrame.IsShown=no handler(nil,"MERCHANT_SHOW") assert(gold==100)
SlashCmdList.SGAV("review") MerchantFrame.IsShown=yes handler(nil,"MERCHANT_SHOW")
assert(gold==100)
click("SoloGoldAtlasMerchant")
assert(gold==100)
click(-80)
click("SoloGoldAtlasMerchant")
click("Sell checked stacks")
assert(gold==190 and items[2] and not items[5])
click("SoloGoldAtlasMerchant")
items[2]=nil
handler(nil,"BAG_UPDATE_DELAYED")
click("Sell checked stacks")
assert(gold==190 and items[1] and not items[2] and not items[5] and items[3] and items[4] and items[6] and items[7] and items[8])
assert(#SoloGoldAtlasLog.zfVendor.sales==1)
handler(nil,"MERCHANT_CLOSED")
SoloGoldAtlasLog.zfVendor.reviewOnly=nil
-- First copy was farmed and then worn. Its receipt must not survive.
put(13,12470,3,4,1)
SoloGoldAtlasLog.zfVendor.items.guid13={id=12470,n=1,at=1}
ItemLocation.CreateFromEquipmentSlot=function(_,slot) if slot==8 then return 13 end end
GetInventoryItemID=function(_,slot) if slot==8 then return 12470 end end
handler(nil,"PLAYER_EQUIPMENT_CHANGED")
assert(not SoloGoldAtlasLog.zfVendor.items.guid13)
put(10,12470,3,4,1) receipt(12470)
SlashCmdList.SGAV("keep 12470")
assert(ZFV.category(12470,0,10)=="hold")
SlashCmdList.SGAV("allow 12470")
C_EquipmentSet={GetEquipmentSetIDs=function()return {1} end,GetItemIDs=function()return {[8]=12470} end}
assert(ZFV.category(12470,0,10)=="hold")
items[12470]=items[10]
assert(select(2,ZFV.catalogValue(12470))=="Vendor")
C_EquipmentSet.GetEquipmentSetInfo=function(set)return "set",nil,set,set==1 end
assert(ZFV.category(12470,0,10)=="vendor")
C_EquipmentSet.GetEquipmentSetIDs=function() return {1,2} end
assert(ZFV.category(12470,0,10)=="hold")
C_EquipmentSet.GetEquipmentSetIDs=function() return {1} end
items[13].g="guid10"
assert(ZFV.category(12470,0,10)=="hold")
items[13].g="guid13"
SlashCmdList.SGAV("keep 12470")
assert(ZFV.category(12470,0,10)=="hold")
assert(select(2,ZFV.catalogValue(12470))=="Keep all copies")
items[12470]=nil
SlashCmdList.SGAV("allow 12470")
local equippedSet=C_EquipmentSet
C_EquipmentSet={GetEquipmentSetIDs=function() return {1} end,GetItemIDs=function() return {983} end}
assert(ZFV.category(12470,0,10)=="vendor")
local baselineSets=C_EquipmentSet
equippedSet.GetItemIDs=function()return {[8]=12470,[1]=983} end
C_EquipmentSet=equippedSet
put(11,155,0,15,0) receipt(155)
put(12,156,1,9,0) receipt(156)
local delayed
C_Timer.After=function(t,f) if t==1.8 then delayed=f else f() end end
handler(nil,"MERCHANT_SHOW") handler(nil,"MERCHANT_CLOSED") delayed()
assert(items[10] and items[11])
handler(nil,"MERCHANT_SHOW") items[11]=nil delayed()
assert(items[13] and items[13].g=="guid13")
items[13]=nil
ItemLocation.CreateFromEquipmentSlot=nilf
C_EquipmentSet=baselineSets
assert(gold==220 and not items[10] and items[12] and items[6] and items[1] and items[3])
assert(#SoloGoldAtlasLog.zfVendor.sales==2)
handler(nil,"MERCHANT_CLOSED")

SlashCmdList.SGAV("keep 156")
SlashCmdList.SGAV("keep 9906")
put(10,157,2,2,1) items[10].g="new10" receipt(157)
put(11,158,0,15,0) items[11].g="new11" receipt(158)
handler(nil,"MERCHANT_SHOW") delayed()
assert(gold==280 and not items[10] and not items[11] and items[12] and items[3])
handler(nil,"MERCHANT_CLOSED")
put(11,159,1,15,0,3) items[11].g="mat11" receipt(159,3)
put(10,160,2,4,2) items[10].g="boe10" receipt(160)
NaowhForever={AuctionPrice=function(id)return id==159 and 12 or 900 end,Market={Decisions={Baseline=function(id)return id==159 and 15 or 800,14 end}}}
do
 local oldServer,oldPrice=GetServerTime,NaowhForever.AuctionPrice
 local now,stamp=1700000000
 GetServerTime=function()return now end
 NaowhForever.AuctionPrice=function(id)return oldPrice(id),stamp end
 for _,bad in ipairs({now-86401,now+1,0,-1,0/0,math.huge,false,"invalid"}) do
  stamp=bad
  assert(ZFV.category(159,0,11)=="check" and ZFV.category(160,0,10)=="check",tostring(stamp))
  local _,quoted=ZFV.waterPrice() assert(not quoted)
 end
 stamp=now-86401
 handler(nil,"MERCHANT_SHOW") delayed()
 assert(gold==280 and items[11] and items[10])
 handler(nil,"MERCHANT_CLOSED")
 stamp=now-86400
 assert(ZFV.category(159,0,11)=="vendor" and ZFV.category(160,0,10)=="AH")
 stamp=now
 local _,quoted=ZFV.waterPrice() assert(quoted)
 GetServerTime,NaowhForever.AuctionPrice=oldServer,oldPrice
end
assert(ZFV.category(159,0,11)=="vendor" and ZFV.category(160,0,10)=="AH")
handler(nil,"MERCHANT_SHOW") delayed()
assert(gold==370 and not items[11] and items[10])
handler(nil,"MERCHANT_CLOSED")
NaowhForever=nil
assert(ZFV.category(160,0,10)=="check")
assert(#ZFV.auctions()==1 and ZFV.auctions()[1].id==160)
items[10]=nil
assert(#ZFV.auctions()==0)
put(10,4338,1,7,0,5) items[10].g="merged"
handler(nil,"PLAYER_ENTERING_WORLD")
items[10].stackCount=8 receipt(4338,3)
assert(#ZFV.auctions()==1 and ZFV.auctions()[1].where=="x3")
handler(nil,"MERCHANT_SHOW") delayed()
assert(items[10].stackCount==8 and gold==370)
handler(nil,"MERCHANT_CLOSED")
put(11,777,1,15,0) items[11].g="premium"
receipt(777)
TSM_API={GetCustomPriceValue=function() return 500 end}
assert(ZFV.category(777,0,11)=="AH")
TSM_API=nil
handler(nil,"MERCHANT_SHOW") delayed()
assert(items[11] and gold==370)
handler(nil,"MERCHANT_CLOSED")
data().openRun=8
items[10].stackCount=11 receipt(4338,3)
TSM_API={GetCustomPriceValue=function()return 100 end}
local _,ah8=ZFV.stock(8) assert(ah8==285)
assert(ZFV.auctions()[1].where=="x6")
TSM_API=nil
put(9,222,0,15,0,2) items[9].g="cross" receipt(222,2)
data().history={{id=8},{id=9}}
data().openRun=9
items[9].stackCount=5 receipt(222,3)
handler(nil,"MERCHANT_SHOW") delayed()
assert(not items[9] and data().history[1].sold==60 and data().history[2].sold==90)
assert(gold==520 and items[10] and items[11])
handler(nil,"MERCHANT_CLOSED")
local found={n=1,id=7777,at=1,link="|Hitem:7777:0|h[Example]|h",dungeon="ZulFarrak"}
local other={id=7778,at=2,link="|Hitem:7778:0|h[Other]|h",dungeon="Other"}
NaowhForever={Journal={Looted={Latest=function()return {found,other} end},Runs={List=function()return {{dungeon="ZulFarrak",loot={found}}} end}}}
SoloGoldAtlasLog.zfVendor.archive={old=found}
handler(nil,"PLAYER_ENTERING_WORLD") handler(nil,"PLAYER_ENTERING_WORLD")
local matches=0
for _,row in ipairs(ZFV.history()) do
 if row.id==7777 then assert(row.found==1 and row.carried==0) matches=matches+1 end
 assert(row.id~=7778)
end
assert(matches==1)
-- Cash follows the original run, including after leaving and resetting.
do
 local state=data()
 local history,origin,oldGold,oldItems,oldDB=state.history,state.openRun,gold,items,state.zfVendor
 local first={id=81,rares={[10082]={dead=true}}}
 state.history={first} state.openRun=81 items={} state.zfVendor=nil
 handler(nil,"PLAYER_ENTERING_WORLD")
 local prior=ZFV.rareReceipt
 ZFV.rareReceipt=function(r,id,n)
  assert(r==first)
  if id==502 or (id==503 and n==2) then return 10082 end
 end
 put(1,502,0,15,0,2) receipt(502,2)
 put(2,503,0,15,0,2) receipt(503,2)
 items[2].stackCount=3 receipt(503)
 put(3,504,0,15,0) receipt(504)
 local ledger=state.zfVendor
 assert(ledger.items.guid1.rare==10082 and not ledger.items.guid2.rare and not ledger.items.guid3.rare)
 receipt(505)
 state.openRun=82 table.insert(state.history,1,{id=82,rares={[10082]={}}})
 put(4,505,0,15,0) handler(nil,"BAG_UPDATE_DELAYED")
 assert(not ledger.items.guid4)
 handler(nil,"MERCHANT_SHOW") delayed() handler(nil,"MERCHANT_CLOSED")
 assert(first.sold==180 and first.rares[10082].sold==60 and earned(first)==180)
 assert(not state.history[1].sold and not state.history[1].rares[10082].sold)
 local attributed=0
 for _,sale in ipairs(ledger.sales) do
  if sale.rare then assert(sale.run==81 and sale.id==502) attributed=attributed+sale.copper end
 end
 assert(attributed==60 and #ledger.sales==3)
 ZFV.rareReceipt=prior
 state.history,state.openRun,gold,items,state.zfVendor=history,origin,oldGold,oldItems,oldDB
 handler(nil,"PLAYER_ENTERING_WORLD")
 print("Prior-run rare sales, mixed provenance and no double-counting passed")
end
-- Five historical finds. Only the original intact unprotected receipt may sell.
do
 local oldItems,oldGold,oldDB,info=items,gold,SoloGoldAtlasLog.zfVendor,C_Item.GetItemInfo
 local byLink={}
 items={}
 SoloGoldAtlasLog.zfVendor=nil
 handler(nil,"PLAYER_ENTERING_WORLD")
 local db=SoloGoldAtlasLog.zfVendor
 assert(not db.pause and not db.reviewOnly)
 SlashCmdList.SGAV("keep 504")
 put(1,501,3,4,1) receipt(501)
 put(4,504,3,4,1) receipt(504)
 delayed=nil
 handler(nil,"MERCHANT_SHOW")
 assert(delayed and gold==oldGold)
 delayed()
 handler(nil,"MERCHANT_CLOSED")
 assert(gold==oldGold+30 and not items[1] and items[4])
 assert(#db.sales==1 and db.sales[1].id==501 and db.sales[1].copper==30)
 gold=oldGold items={}
 db.items={} db.sales={}
 handler(nil,"PLAYER_ENTERING_WORLD")
 db.archive={}
 for n=1,5 do
  local id=500+n
  local link="|Hitem:"..id..":0|h[History]|h"
  db.archive[n]={id=id,n=1,link=link,at=1}
  if n~=2 then
   put(n,id,3,4,1,n==3 and 2 or 1)
   items[n].hyperlink=link byLink[link]=n
  end
  if n~=5 then db.items["guid"..n]={id=id,n=1,at=1,map=209,link=link} end
 end
 db.sales={{id=505,n=1,copper=30,at=1}}
 C_Item.GetItemInfo=function(l)return info(byLink[l])end
 local function audit()
  assert(#ZFV.history()==5)
  assert(ZFV.category(501,0,1)=="vendor")
  local merged=ZFV.category(503,0,3)
  assert(not items[2] and (merged==nil or merged=="hold"))
  assert(ZFV.category(504,0,4)=="hold" and not ZFV.category(505,0,5))
 end
 audit()
 for _,choice in ipairs({"off","review"}) do
  SlashCmdList.SGAV(choice)
  handler(nil,"PLAYER_ENTERING_WORLD")
  audit()
  assert(choice=="off" and db.pause or choice=="review" and db.reviewOnly)
  handler(nil,"MERCHANT_SHOW") handler(nil,"MERCHANT_CLOSED")
  assert(gold==oldGold)
 end
 SlashCmdList.SGAV("on")
 handler(nil,"PLAYER_ENTERING_WORLD")
 audit()
 handler(nil,"MERCHANT_SHOW") delayed() handler(nil,"MERCHANT_CLOSED")
 assert(gold==oldGold+30 and not items[1] and items[3] and items[4] and items[5])
 assert(#db.sales==2 and db.sales[1].id==501 and db.sales[1].n==1 and db.sales[1].copper==30)
 handler(nil,"PLAYER_ENTERING_WORLD")
 handler(nil,"MERCHANT_SHOW") delayed() handler(nil,"MERCHANT_CLOSED")
 assert(gold==oldGold+30 and #db.sales==2 and #ZFV.history()==5)
 items,gold,SoloGoldAtlasLog.zfVendor,C_Item.GetItemInfo=oldItems,oldGold,oldDB,info
 print("Five historical receipts, vendor modes and repeat sale protection passed")
end
"""+Path(__file__).with_name("merchant.lua").read_text(encoding="utf8")+"""
-- New character with one live receipt and unrelated external records.
do
 local state=SoloGoldAtlasLog
 local save={items,state.history,state.zfVendor,GetProfessions,GetProfessionInfo,TSM_API,AucAdvanced,NaowhForever}
 local function sample(id,n,class)
  items={}
  state.history={}
  state.zfVendor={items={},sales={},marketNotice=true}
  handler(nil,"PLAYER_ENTERING_WORLD")
  put(1,id,1,class or 7,0,n)
  local link="|Hitem:"..id..":0|h[Sample]|h"
  items[1].hyperlink=link items[link]=items[1] items[id]=items[1]
  state.zfVendor.items.guid1={id=id,n=n,map=209,run=23,link=link,at=1}
  return state.zfVendor
 end
 local function info(id,expected,phrase)
  assert(ZFV.category(id,0,1)==expected)
  local text=ZFV.history()[1].sale
  assert(text:find(phrase,1,true),text)
  local sale=ZFV.auctions()
  if expected=="AH" or expected=="check" then
   assert(#sale==1 and text:find(sale[1].sale,1,true))
  else assert(#sale==0) end
  local out,original={},print
  print=function(m) out[#out+1]=m end
  SlashCmdList.SGAV("list")
  print=original
  assert(out[1]:find(phrase,1,true),out[1])
  return text
 end
 TSM_API,AucAdvanced,NaowhForever=nil,nil,nil
 GetProfessions=function() return nil,nil,nil,nil,nil,6 end
 for id,threshold in pairs({[4306]=240,[4338]=260,[14047]=300}) do
  local d=sample(id,10)
  GetProfessionInfo=function()return "First Aid",nil,threshold-1,nil,nil,nil,129 end
  info(id,"hold","Cloth reserved")
  assert(select(2,ZFV.catalogValue(id))=="Reserve")
  GetProfessionInfo=function()return "First Aid",nil,threshold,nil,nil,nil,129 end
  info(id,"vendor","Spare cloth without a quote")
  assert(select(2,ZFV.catalogValue(id))=="Vendor")
  d.keep={[id]=true}
  info(id,"hold","Keep all copies")
  d.keep=nil
  GetProfessionInfo=function()return "Tailoring",nil,300,nil,nil,nil,197 end
  info(id,"hold","Cloth reserved")
  GetProfessionInfo=function()return nil end
  info(id,"hold","Cloth reserved")
  GetProfessionInfo=function()error("no profession data") end
  info(id,"hold","Cloth reserved")
  assert(select(2,ZFV.catalogValue(id))=="Reserve")
 end
 GetProfessions,GetProfessionInfo=save[4],save[5]
 local d=sample(4338,10)
 local price=1084
 TSM_API={GetCustomPriceValue=function() return price end}
 info(4338,"vendor","Below 1g extra per stack")
 price=1085
 AucAdvanced={API={GetMarketValue=function() return 1084 end}}
 info(4338,"hold","Conflicting prices")
 AucAdvanced=nil
 local text=info(4338,"AH","Sell at AH  x10")
 assert(text:find("Vendor 0g 03s 00c",1,true) and text:find("AH net after 5% fee  1g 03s 00c",1,true))
 assert(text:find("Gain over vendor  1g 00s 00c",1,true) and text:find("1g minimum",1,true))
 TSM_API=nil
 info(4338,"check","AH net unavailable")
 d=sample(4338,5)
 d.items.guid1.map=nil
 info(4338,"vendor","Spare cloth without a quote")
 d=sample(8170,10)
 info(8170,"check","No usable quote")
 TSM_API={GetCustomPriceValue=function() return 33 end}
 d.allMargins=true
 info(8170,"AH","Any profit")
 d.items.guid1.mixed=7
 info(8170,"AH","Sell at AH  x3")
 assert(ZFV.auctions()[1].value==93)
 items,state.history,state.zfVendor=save[1],save[2],save[3]
 TSM_API,AucAdvanced,NaowhForever=save[6],save[7],save[8]
 print("Cloth thresholds, per-stack prices, conflicts, merchant command and sale history agree")
end
items={}
local state=SoloGoldAtlasLog
state.zfVendor={items={},sales={}}
state.history={}
local loot={}
GetInventoryItemID=function(_,n) if n==5 then return 405 end end
local original=C_Item.GetItemInfo
local index={}
C_Item.GetItemInfo=function(l) return original(index[l]) end
for n=1,9 do
 local id=400+n
 put(n,id,3,4,n==9 and 2 or 1)
 local link="|Hitem:"..id.."::::::::60:11::1|h[Example]|h"
 items[n].hyperlink=link index[link]=n
 loot[n]={n=1,id=id,at=n==7 and -604810 or 1,link=link,dungeon="ZulFarrak"}
end
items[8].hyperlink="|Hitem:408:2:::::::60:11::1|h[Example]|h"
items[6].q={isQuestItem=true}
state.zfVendor.items.guid1={id=401,n=1,at=1,map=209}
NaowhForever.Journal.Looted.Latest=function()return loot end
AucAdvanced={API={GetMarketValue=function(link) assert(link==items[9].hyperlink) return 31 end}}
handler(nil,"PLAYER_ENTERING_WORLD") handler(nil,"PLAYER_ENTERING_WORLD")
assert(ZFV.category(401,0,1)=="vendor")
for n=2,9 do assert(not ZFV.category(400+n,0,n)) end
state.zfVendor.items.guid2={id=402,n=1,at=1,map=209,protectedByBags=true}
handler(nil,"PLAYER_ENTERING_WORLD")
assert(ZFV.category(402,0,2)=="vendor" and state.zfVendor.items.guid2.manualReview)
assert(not (state.zfVendor.keep and state.zfVendor.keep[402]))
state.zfVendor.keep={[402]=true,[403]=true}
state.zfVendor.items.guid2.reviewed=true
handler(nil,"PLAYER_ENTERING_WORLD") handler(nil,"PLAYER_ENTERING_WORLD")
assert(ZFV.category(402,0,2)=="hold")
SlashCmdList.SGAV("reconcile 402 403")
assert(state.zfVendor.keep[403] and not state.zfVendor.keep[402])
SlashCmdList.SGAV("keep 402")
SlashCmdList.SGAV("reconcile 402")
assert(state.zfVendor.keep[402])
SlashCmdList.SGAV("allow 403")
SlashCmdList.SGAV("allow 402")
assert(ZFV.category(402,0,2)=="vendor")
state.zfVendor.items.guid9={id=409,n=1,at=1,map=209}
assert(#ZFV.auctions()==0)
AucAdvanced.API.GetMarketValue=function() return 50 end
assert(ZFV.auctions()[1].value==47)
TSM_API={GetCustomPriceValue=function() return 30 end}
assert(#ZFV.auctions()==0)
AucAdvanced=nil
state.zfVendor.items.guid9={id=409,n=1,at=1,map=209}
assert(ZFV.category(409,0,9)=="vendor")
TSM_API.GetCustomPriceValue=function() return 100 end
assert(ZFV.category(409,0,9)=="AH")
local before=gold
handler(nil,"MERCHANT_SHOW") delayed()
assert(gold==before+30 and #state.zfVendor.sales==1 and items[9] and items[2])
handler(nil,"MERCHANT_CLOSED")
put(1,402,3,4,1) items[1].hyperlink=loot[2].link
state.zfVendor.items.guid1={id=402,n=1,at=1,map=209}
handler(nil,"MERCHANT_SHOW") delayed()
assert(gold==before+60 and #state.zfVendor.sales==2 and items[9] and items[2] and not items[1])
handler(nil,"MERCHANT_CLOSED")
put(2,402,3,4,1) items[2].g="replacement" items[2].hyperlink=loot[2].link
handler(nil,"PLAYER_ENTERING_WORLD")
assert(not ZFV.category(402,0,2))
state.zfVendor.archive={old=loot[2]}
GetInventoryItemLink=function(_,slot) if slot==8 then return loot[2].link end end
local worn=false
for _,row in ipairs(ZFV.history()) do if row.id==402 then worn=row.task=="Worn +1" and row.carried==1 end end
assert(worn)
-- Login outside the farm with a formerly tracked item equipped, then switch it into bags.
GetInstanceInfo=function() return nil,nil,nil,nil,nil,nil,nil,1 end
put(13,12470,3,4,1)
ItemLocation.CreateFromEquipmentSlot=function(_,slot) if slot==8 then return 13 end end
state.zfVendor.items.guid13={id=12470,n=1,at=1}
handler(nil,"PLAYER_ENTERING_WORLD")
assert(not state.zfVendor.items.guid13)
items[2],items[13]=items[13],nil
handler(nil,"PLAYER_EQUIPMENT_CHANGED")
assert(not ZFV.category(12470,0,2))
print("Legacy hold migration, replacement exclusion and provider price tests passed")
print("Simulated vendor, archive isolation, market checks, mixed stacks and cross-run attribution passed")
""")
L.execute("""function UnitClass() return "Druid","DRUID" end local m={}
local function stub() return setmetatable({handlers={}}, {__index=function(_,k) return m[k] or function() end end}) end
m.CreateMaskTexture=stub m.CreateTexture=stub m.CreateFontString=stub m.CreateLine=stub
function m:Hide() self.visible=false end function m:Show() self.visible=true end
function m:SetScript(k,f) self.handlers[k]=f end
function m:SetText(t) self.txt=t end function m:GetCenter() return 1200,800 end
function m:GetWidth() return 3400 end
function m:GetHeight() return 1440 end
function m:SetEndPoint(_,_,x,y) self.x=x self.y=y end
local ZFV={openDesk=function() end}
UIParent=stub()
CreateFrame=stub
function InCombatLockdown() return false end
function GetTime() return 100 end
function IsFalling() return false end
""" +p[p.index('local Theme='):p.index('local ZFV={}')] +p[p.index('-- The Journal can browse'):p.index('-- Only the positioning preview')] +p[p.index('function ZFV.sameRoute'):p.index('local function averages(')]+p[p.index('local entrance={'):p.index('local function update(_,dt)')]+"""
UnitPosition=function() return 1212,842,9,209 end
GetPlayerFacing=function()return 0 end
IsMounted=function()return false end
assert(pos().x==1516 and math.abs(pos().y-2909)<1)
UnitPosition=function()error("no location") end assert(not pos())
UnitPosition=function()return 1212,842,9,1 end assert(not pos())
UnitPosition=function() return nil,nil,nil,209 end
GetPlayerFacing=function()return nil end
assert(not pos())
UnitPosition=function() return 1212,842,9,209 end
assert(not pos())
GetPlayerFacing=function()return 0 end
assert(pos().x==1516)
UnitPosition=nil assert(not pos())
-- Replay measured viewport offsets inside ZF. Side-edge data must be discarded.
do
 local readings={[37]={1202.95959,15},[22]={2112.78687,15},[66]={3303.7522,15},[10]={817.44873,15},[23]={3398.333,352.89566},[28]={2534.27319,1425},[27]={1706.83728,1425},[13]={2832.96704,15},[11]={3398.333,1300.89417},[38]={859.31708,15},[29]={933.56293,15},[26]={1777.84546,1425},[48]={2052.57397,1425},[61]={3398.333,695.50671},[58]={1614.18396,1425},[33]={1263.40759,1425}}
 local rays={}
 for _,node in ipairs(locator.nodes) do
  local r=readings[node[1]]
  if r then rays[#rays+1]=locator.bearing(node,r[1]-1706.6666,r[2]-720,1706.6666,720,15,90) end
 end
 do
 local oldTime=GetTime
 local pin,quest,t= nil,123,20
 local kind,areaReads=2,0
 local function scale() return 1 end
 local f={GetCenter=function() return unpack(readings[pin]) end,GetWidth=function()return 30 end,GetEffectiveScale=scale,IsAnchoringRestricted=function()return false end}
 WorldFrame={GetCenter=function()return 1706.6666,720 end,GetEffectiveScale=scale,GetWidth=function()return 3413.3332 end,GetHeight=function()return 1440 end}
 GetCameraZoom=function()return 26.4237 end
 GetCVar=function()return "90" end
 Enum={SuperTrackingType={Quest=0},SuperTrackingMapPinType={AreaPOI=1}}
 C_Navigation={HasValidScreenPosition=function()return true end,GetFrame=function()return f end}
 C_SuperTrack={GetSuperTrackedMapPin=function()if pin then return kind,pin end end,
 GetHighestPrioritySuperTrackingType=function()return pin and 6 or quest and 0 end,
 GetSuperTrackedQuestID=function()return quest end,SetSuperTrackedQuestID=function(q)quest=q end,
 SetSuperTrackedMapPin=function(k,id)kind=k pin=id quest=nil if k==1 then areaReads=areaReads+1 end end,ClearSuperTrackedMapPin=function()pin=nil end}
 GetTime=function()return t end
 GetUnitSpeed=function()return 0 end
 """+p[p.index('local locator={}'):p.index('local function nativePosition()')]+"""
 for i=1,27 do t=t+.01 locator.poll(209) if locator.read(209) then break end end
 local first=assert(locator.display(209))
 for _,ray in ipairs(rays) do
  local yaw=locator.heading(ray,locator.fix,GetCameraZoom())
  if yaw then assert(math.abs((yaw-locator.fix.yaw+math.pi)%(2*math.pi)-math.pi)<.02) end
 end
 local raw=locator.fix
 local spike={n=raw.n+24,w=raw.w-10}
 local stamp=raw.at
 assert(not locator.confirm(spike,209,t,false))
 assert(locator.fix==raw and raw.at==stamp)
 assert(locator.confirm(raw,209,t+.1,false) and not locator.pending)
 assert(not locator.confirm(spike,209,t+.2,false))
 assert(locator.confirm(spike,209,t+.4,false))
 assert(locator.confirm(spike,209,t+.5,true))
 assert(locator.confirm(spike,1,t+.6,false))
 assert(locator.confirm(spike,209,t+3,false))
 local bad={n=raw.n-30,w=raw.w+149}
 local rays={{back=true},{back=true},{back=false}}
 assert(not locator.confirm(bad,209,t+.5,false,rays))
 assert(not locator.confirm(bad,209,t+3,false,rays))
 assert(locator.confirm(bad,209,t+.5,true,rays))
 rays[4]={back=false}
 assert(not locator.confirm(bad,209,t+.5,false,rays))
 assert(locator.confirm(bad,209,t+.65,false,rays))
 local selected={}
 for i=1,24 do
  local a={yaw=i*math.pi/12}
  local plan=locator.plan(raw,a,true,0)
  local used={}
  assert(#plan==#locator.nodes)
  for j,node in ipairs(plan) do
   assert(not used[node[1]])
   used[node[1]]=true
   if j<=9 then selected[node[1]]=true end
  end
  local retry=locator.plan(raw,a,false,9)
  for j=1,9 do assert(retry[j]==locator.nodes[j]) end
 end
 local count=0
 for _ in pairs(selected) do count=count+1 end
 assert(count>12)
 IsMouselooking=function() return true end
 raw.apron=true
 assert(not locator.read(209) and locator.display(209))
 raw.apron=nil
 t=t+.04
 locator.poll(209)
 local oldZoom=GetCameraZoom
 GetCameraZoom=function()return 15 end
 locator.poll(209)
 assert(not pin and locator.read(209)==raw and locator.display(209)==first)
 GetCameraZoom=oldZoom
 first.yaw=math.pi-.05
 raw.yaw=-math.pi+.05
 raw.w=raw.w+2
 t=t+.03
 local frame=locator.display(209)
 assert(frame.yaw>math.pi-.05 and frame.yaw<math.pi+.05 and frame.w<raw.w and frame.w>raw.w-2)
 C_Navigation.HasValidScreenPosition=function()return false end
 for i=1,1+2*#locator.nodes do t=t+.01 locator.poll(209) end
 assert(locator.fix==raw and locator.lastReason and not pin)
 assert(areaReads>0)
 assert(locator.read(209) and not locator.read(1))
 assert(quest==123 and not pin)
 t=t+1
 assert(not locator.read(209))
 for i=1,360 do
  t=t+1/60
  local a=math.rad((i<=180 and i or 360-i)*3)
  local ray={1,raw.n-1500*math.cos(a),raw.w-1500*math.sin(a),raw.z,back=true,x=0,y=1}
  local yaw=assert(locator.heading(ray,raw,26))
  -- Camera pitch changes during mouse drag. A distant rear bearing
  -- still resolves a continuous heading across the wrap boundary.
  local delta=.35
  local pitch=raw.pitch+.08*math.sin(i/25)
  local a2=a+math.pi-delta
  local dx=-math.sin(delta)*1500
  local dy=math.cos(pitch)*math.cos(delta)*1500-26
  local mouseRay={1,raw.n+1500*math.cos(a2),raw.w+1500*math.sin(a2),raw.z,back=true,x=dx/math.sqrt(dx^2+dy^2),y=dy/math.sqrt(dx^2+dy^2)}
  local mouseYaw=assert(locator.heading(mouseRay,raw,26))
  assert(math.abs((mouseYaw-a+math.pi)%(2*math.pi)-math.pi)<.08)
  locator.turn={yaw=mouseYaw,at=t}
  local screen=assert(locator.display(209))
  assert(not locator.read(209))
  assert(math.abs((screen.yaw-a+math.pi)%(2*math.pi)-math.pi)<.22)
  assert(math.abs((yaw-a+math.pi)%(2*math.pi)-math.pi)<.001)
 end
 locator.moving=true
 assert(not locator.display(209))
 locator.moving=false
 t=t+.3
 assert(not locator.display(209))
 locator.poll(209)
 assert(pin)
 pin=999
 locator.poll(209)
 assert(pin==999)
 t=t+2
 locator.poll(209)
 assert(pin==999)
 pin=nil
 t=t+2
 locator.poll(209)
 assert(pin)
 locator.stop()
 assert(not pin)
 GetTime=oldTime
end
 assert(#rays==12)
 local p=assert(locator.solve(rays,26.4237))
 assert(math.abs(p.n-1216)<1 and math.abs(p.w-842)<1 and math.abs(p.yaw)<.01)
 assert(not locator.solve({},26))
 rays[1].x=-rays[1].x
 assert(not locator.solve(rays,26))
end
do
 for _,place in ipairs({{1216,842,16},{-4800,-1300,350},{-9000,250,22},{3900,220,20},{-150,75,50}}) do
  local n,w,z=unpack(place)
  local rows={}
  for _,a in ipairs(locator.nodes) do
   local r,h= w-a[3],a[2]-n
   local u,d=math.sin(.65)*h+math.cos(.65)*(a[4]-z),math.cos(.65)*h-math.sin(.65)*(a[4]-z)+20
   if d<0 then
    local theta=math.atan2(r,-d)
    rows[#rows+1]=locator.bearing(a,1691.66667*theta/math.rad(89),-705,1706.66667,720,15,90)
   elseif u>0 then rows[#rows+1]=locator.bearing(a,r*705/u,705,1706.66667,720,15,90) end
  end
  local p=locator.solve(rows,20)
  assert(p and math.abs(p.n-n)<.01 and math.abs(p.w-w)<.01 and math.abs(p.z-z)<.01)
 end
end


-- Shallow portal view, observed in the entrance corridor. Rear only.
do
local angles={[28]=-.52339811,[27]=.09967857,[65]=-.41330024,[33]=.51347405,[62]=-.36299137,[58]=.18019091,[52]=-.68903519,[26]=.04439453,[559]=-.6812648,[3242]=-.74940751,[48]=-.19942272,[84]=-1.05500099,[44]=-1.04607513}
local rays={}
for _,pool in ipairs({locator.nodes,locator.plan({n=1237,w=826,z=16,pitch=.15,yaw=3.045},nil,false,0)}) do
 for _,a in ipairs(pool) do
  local t=angles[a[1]]
  if t then angles[a[1]]=nil rays[#rays+1]={a[1],a[2],a[3],a[4],x=math.sin(t),y=math.cos(t),angle=t,back=true} end
 end
end
assert(#rays==13)
local p=assert(locator.acquire(rays,25.423666,nil,209))
assert(p.apron and math.abs(p.n-1237.23)<.1 and math.abs(p.w-826.25)<.1)
for _,a in ipairs(rays) do a[3]=a[3]+40 end
assert(not locator.acquire(rays,25.423666,nil,209))
end
-- Standalone shallow view at the entrance shoulder, no other addons loaded.
do
 local angles={[37]=-0.73631647,[22]=0.01309539,[66]=1.13964975,[10]=-1.06343280,[13]=0.63778704,[38]=-0.98435986,[29]=-1.00808764,[72]=-0.30153303,[43]=0.94677440,[2]=-0.26524741,[32]=0.51366390,[18]=-0.27911220,[77]=0.34270127,[20]=-0.24966094,[8]=0.21390719,[12]=-0.12359356}
 local rays={}
 for _,pool in ipairs({locator.nodes,locator.plan({n=1254,w=818,z=16,pitch=.034,yaw=.298},nil,false,0)}) do
  for _,a in ipairs(pool) do
   local t=angles[a[1]]
   if t then angles[a[1]]=nil rays[#rays+1]={a[1],a[2],a[3],a[4],x=math.sin(t),y=math.cos(t),angle=t,back=true} end
  end
 end
 assert(#rays>=12)
 local p=assert(locator.acquire(rays,25.42367,nil,209))
 assert(p.apron and math.abs(p.n-1254.37)<.5 and math.abs(p.w-818.15)<.5)
end
-- Cold acquisition around the entrance, including the portal-facing view.
do
 for _,pitch in ipairs({.12,.35,.65,1,1.35}) do
  local hits,adaptive=0,0
  for i=0,23 do
   local yaw=i*math.pi/12
   local function observe(nodes)
   local rows={}
   for _,a in ipairs(nodes) do
    local dn,dw,dz=a[2]-1216,a[3]-842,a[4]-16
    local h=math.cos(yaw)*dn+math.sin(yaw)*dw
    local r=math.sin(yaw)*dn-math.cos(yaw)*dw
    local u,d=math.sin(pitch)*h+math.cos(pitch)*dz,math.cos(pitch)*h-math.sin(pitch)*dz+20
    if d<0 then
     rows[#rows+1]=locator.bearing(a,1691.66667*math.atan2(r,-d)/math.rad(89),-705,1706.66667,720,15,90)
    elseif u>0 then rows[#rows+1]=locator.bearing(a,r*705/u,705,1706.66667,720,15,90) end
   end
   return rows
   end
   local rows=observe(locator.nodes)
   local seed={n=1216,w=842,z=16,pitch=pitch,yaw=yaw}
   local planned=observe(locator.plan(seed,nil,true,0))
   local result=locator.acquire(planned,20,seed,209)
   if result then
    assert(math.abs(result.n-1216)<.1 and math.abs(result.w-842)<.1)
    adaptive=adaptive+1
   end
   local p=locator.acquire(rows,20,nil,209)
   if not p then
    for _,ray in ipairs(rows) do assert(ray.back,"mixed camera acquisition failed") end
   end
   if p and p.apron then
    assert(not locator.acquire(rows,20,nil,1))
    local far={}
    for _,ray in ipairs(rows) do
     far[#far+1]={ray[1],ray[2]+100,ray[3],ray[4],back=true,x=ray.x,y=ray.y,angle=ray.angle}
    end
    assert(not locator.acquire(far,20,nil,209))
   end
   if p then
    assert(math.abs(p.n-1216)<.1 and math.abs(p.w-842)<.1)
    hits=hits+1
   end
  end
  assert(adaptive==24,tostring(pitch).." adaptive "..adaptive)
  assert(hits==24, tostring(pitch).." hits "..hits)
 end
end
db={} live=true run={}
build()
live=false preview=true
stage(1)
function m:IsShown() return self.visible==true end
function m:SetShown(show) self.visible=show end
stage(1) assert(not panel.back.visible)
local previewTitles={}
for i=1,9 do
 stage(i)
 previewTitles[i]=Theme.labels[title]
 assert(title.txt:find(steps[i][1],1,true))
end
stage(1)
for i=2,9 do
 nextBtn.handlers.OnClick()
 assert(panel.routeStage==i and not mark.visible and not save.visible and not panel.space.visible and options.visible)
 local aid=panel.wallAid
 assert(aid.layer:IsShown()==(i==4))
 if i==4 then
  assert(nextBtn.txt=="Next" and aid.image:IsShown() and aid.toggle.txt=="Map")
  local bindings=#Theme.bindings
  for _,name in ipairs(Theme.names) do
   Theme.apply(name)
   aid.toggle.handlers.OnClick()
   assert(not aid.image:IsShown() and aid.toggle.txt=="Jump aid" and step==4)
   aid.toggle.handlers.OnClick()
   assert(aid.image:IsShown() and #Theme.bindings==bindings and not mark.visible)
  end
 end
end
assert(not nextBtn.visible)
for i=8,1,-1 do
 panel.back.handlers.OnClick()
 assert(panel.routeStage==i and not mark.visible and not save.visible and not panel.space.visible)
 assert(panel.wallAid.image:IsShown()==(i==4))
 assert(nextBtn.visible and nextBtn.txt=="Next" and options.visible)
end
for _,theme in ipairs(Theme.names) do Theme.apply(theme) assert(panel.routeStage==1) end
live=true preview=false
stage(4) assert(mark.visible and save.visible and options.visible and panel.space.visible and nextBtn.txt=="Landed")
do
 local aid=panel.wallAid
 assert(aid.layer:IsShown() and not aid.image:IsShown())
 aid.near(5) assert(not aid.image:IsShown())
 aid.near(4) assert(aid.image:IsShown())
 aid.near(6) assert(aid.image:IsShown())
 aid.near(13) assert(not aid.image:IsShown())
 aid.near(1) aid.toggle.handlers.OnClick()
 aid.near(0) assert(not aid.image:IsShown() and step==4 and run.stage==4)
 stage(5) assert(not aid.layer:IsShown() and not aid.image:IsShown())
 stage(4) assert(aid.choice==nil and not aid.image:IsShown())
end
do
 local before,fix=pos,locator.fix
 local oldRun,oldSplit,oldPath,oldJump,oldCandidate=run,run.splits,db.jumpApproach,db.jump,candidate
 pos=function() return {x=912,y=1662,f=1} end
 assert(panel.inspect:IsShown())
 panel.inspect.handlers.OnClick()
 local f=panel.lookAhead
 assert(f:IsShown() and f.index==4 and f.player:IsShown())
 assert(f.aid.image:IsShown() and f.aid~=panel.wallAid)
 f.aid.toggle.handlers.OnClick() assert(not f.aid.image:IsShown())
 for i=5,9 do f.forward.handlers.OnClick() assert(f.index==i and step==4) end
 assert(not f.forward:IsShown())
 for i=8,1,-1 do f.back.handlers.OnClick() assert(f.index==i and step==4) end
 assert(not f.back:IsShown())
 pos=function()end
 locator.fix={map=209,n=1830,w=1144,yaw=0,at=GetTime(),apron=true}
 f.handlers.OnUpdate(f,.2) assert(f.player:IsShown())
 locator.fix.at=GetTime()-2
 f.handlers.OnUpdate(f,.2) assert(not f.player:IsShown())
 f.resume.handlers.OnClick()
 assert(not f:IsShown() and run.stage==4 and step==4 and run==oldRun and run.splits==oldSplit)
 assert(db.jumpApproach==oldPath and db.jump==oldJump and candidate==oldCandidate)
 panel.inspect.handlers.OnClick() assert(f.index==4)
 stage(5) assert(f.index==4 and run.stage==5)
 local combat=InCombatLockdown
 InCombatLockdown=function() return true end
 f.handlers.OnUpdate(f,.01) assert(not f:IsShown())
 InCombatLockdown=combat
 pos,locator.fix=before,fix
end
for i=1,9 do stage(i) guide({x=1200,y=1800,err=1,age=.1,f=0}) end
panel.handlers.OnDragStart(panel) panel.handlers.OnDragStop(panel)
assert(db.zfCard)
resetLayout()
assert(not db.zfCard)
function InCombatLockdown() return true end
local enemy
function UnitName()return enemy end
function UnitExists(u)return u=="target" end
function UnitIsDeadOrGhost()return false end
function GetInstanceInfo()return nil,nil,nil,nil,nil,nil,nil,209 end
stage(1)
watcher.handlers.OnEvent(nil,"ENCOUNTER_END",595,"Antu'sul",1,5,0)
assert(not completed)
watcher.handlers.OnEvent(nil,"ENCOUNTER_END",595,"Antu'sul",1,5,1)
assert(completed==1) completed=nil
stage(3)
watcher.handlers.OnEvent(nil,"ENCOUNTER_END",597,"Witch Doctor Zum'rah",1,5,1)
guide({x=1200,y=1800,err=1,age=.1,f=0})
assert(completed==3 and note.txt:find("surviving undead"))
completed=nil stage(5)
watcher.handlers.OnEvent(nil,"ENCOUNTER_START",600,"Chief Ukorz Sandscalp",1,5)
guide(nil) assert(note.txt:find("Ruuzlu") and step==5)
UnitGUID=function()return "Creature-0-1-209-1-7797-0001" end
UnitIsDeadOrGhost=function()return true end
watcher.handlers.OnEvent(nil,"UNIT_HEALTH","target")
assert(run.killed[7797])
UnitIsDeadOrGhost=function()return false end
enemy="Chief Ukorz Sandscalp"
UnitCanAttack=function()return true end UnitHealthMax=function()return 100 end UnitHealth=function()return 35 end
guide(nil) assert(step==6 and note.txt:find("Sandfury"))
watcher.handlers.OnEvent(nil,"ENCOUNTER_END",600,enemy,1,5,1)
guide(nil) assert(completed==6 and note.txt:find("Chief down"))
enemy=nil panel.cleanup=nil
completed=nil stage(1)
do
 local oldGuid,priorCombat=UnitGUID,InCombatLockdown
 InCombatLockdown=function()return false end
 UnitGUID=nil
 local oldRun,oldLive,oldDead,oldTime=run,live,UnitIsDeadOrGhost,time
 live=true run={} time=function() return 10 end
 for id,name in pairs(rare.names) do
  enemy=name rare.check()
  assert(rare.id==id and step==1 and run.rares[id].stage==1)
  assert(note.txt:find(name))
 end
 -- A detour may change the note but must preserve the baseline path and stage.
 for i=1,9 do
  enemy=nil rare.check() stage(i)
  local original,heading,split=note.txt,title.txt,run.splitAt
  local before=ZFV.overview(.136,168,24)
  for id,name in pairs(rare.names) do
   enemy=name rare.check()
   assert(rare.id==id and step==i and run.stage==i and run.splitAt==split)
   if i==4 or i==5 then assert(note.txt==original) else assert(note.txt:find(name,1,true)) end
   enemy=nil rare.check()
   assert(not rare.id and note.txt==original and title.txt==heading)
   local after=ZFV.overview(.136,168,24)
   for k,path in ipairs(before) do assert(table.concat(path,",")==table.concat(after[k],",")) end
  end
 end
 stage(1)
 enemy="Zerillis" rare.check()
 stage(4) assert(note.txt:find("seam"))
 stage(1)
 UnitIsDeadOrGhost=function() return true end
 rare.check() assert(not rare.id and run.rares[10082].dead)
 do
  local exists,name,combat=UnitExists,UnitName,InCombatLockdown
  UnitExists=function(u) return u=="target" or u=="nameplate2" end
  UnitName=function(u) return u=="target" and "Zerillis" or "Dustwraith" end
  UnitIsDeadOrGhost=function(u) return u=="target" end
  InCombatLockdown=function()return false end
  rare.check()
  assert(rare.id==10081 and run.rares[10082].dead and not run.rares[10081].dead and step==1)
  rare.check() assert(rare.id==10081)
  UnitExists,UnitName,InCombatLockdown=exists,name,combat
 end
 enemy=nil
 RARESCANNER_BUTTON={entityID=10082,IsShown=function() return true end}
 rare.check() assert(not rare.id)
 RARESCANNER_BUTTON.entityID=10081
 rare.check() assert(not rare.id)
 RARESCANNER_BUTTON=nil rare.check() assert(not rare.id and step==1)
 do
  local oldExists,oldCombat,oldGroup=UnitExists,InCombatLockdown,IsInGroup
  run={} panel:Show() db.fullUI=false
  local n,busy,combat,group,dead=0,true,false,false,false
  IsInGroup=function()return group end
  InCombatLockdown=function()return combat end
  UnitExists=function(u)return u=="nameplate6" end
  UnitGUID=function()return "Creature-0-1-209-1-10082-0002" end
  UnitIsDeadOrGhost=function()return dead end
  ZFV.noticeBusy=function()return busy end
  ZFV.warn=function(msg)assert(msg:find("Zerillis")) n=n+1 end
  local function sight()watcher.handlers.OnEvent(nil,"NAME_PLATE_UNIT_ADDED","nameplate6")end
  group=true sight() assert(not run.rares)
  group=false combat=true sight() assert(not run.rares)
  combat=false sight() assert(n==0 and run.rares[10082])
  busy=false stage(4) sight() assert(n==0 and note.txt:find("seam"))
  stage(1) sight() sight() assert(n==1 and note.txt:find("gap along the slope") and note.txt:find("Antu"))
  dead=true watcher.handlers.OnEvent(nil,"UNIT_HEALTH","nameplate6")
  assert(run.rares[10082].deadAt and not rare.id and note.txt==steps[1][3])
  dead=false sight() assert(not rare.id and n==1)
  run={} sight() assert(n==2)
  rare.id=nil ZFV.warn=nil ZFV.noticeBusy=nil
  UnitExists,InCombatLockdown,IsInGroup=oldExists,oldCombat,oldGroup
 end
 UnitGUID,InCombatLockdown=oldGuid,priorCombat
 run,live,UnitIsDeadOrGhost,time=oldRun,oldLive,oldDead,oldTime
 print("Rare targets, scanner independence, wall priority and corpse suppression passed")
end
stage(4) assert(note.txt:find("seam"))
stage(8) assert(note.txt==steps[8][3])
stage(1) assert(note.txt==steps[1][3])
do
 local oldRun,oldTime=run,time
 local now=100
 time=function()return now end
 run={time=100}
 stage(1) now=150 stage(2)
 assert(run.splits[1]==50)
 now=170 stage(2)
 run.baseTime=70 run.time=250 now=250 stage(2)
 now=265 stage(3)
 assert(run.splits[2]==35)
 now=280 stage(5,true) assert(not run.splits[3])
 run,time=oldRun,oldTime
end
function InCombatLockdown() return false end
stage(2)
function InCombatLockdown()return true end
guide(nil) assert(nav.txt:find("Last known position") and note.txt:find("scarabs"))
panel.mechanicUntil=GetTime()+5 panel.mechanic="Ward"
guide(nil) assert(nav.txt=="Ward")
panel.mechanicUntil=nil
function InCombatLockdown()return false end
guide({err=5,age=.8})
assert(nav.txt:find("Route preview") and panel.waitStage==2)
guide({x=914,y=1663,err=1,age=.1,f=0,at=100})
assert(not nav.txt:find("Route preview"))
stage(1)
for _,wide in ipairs({true,false}) do
 db.zfWide=wide
 ribbon({x=1460,y=2842,f=0},1532,2842,36,1,1532,2842,false)
 assert(plot.rejoinDots>0)
 ribbon({x=1532,y=2842,f=0},1532,2842,0,1,1532,2842,false)
 assert(plot.rejoinDots==0)
end
stage(4)
local function fixAt(x,y)
 locator.fix={map=209,at=GetTime(),w=(3200-x)/2,n=(16000/3-y)/2,yaw=0}
 waiting()
end
stage(1)
fixAt(1500,2842)
assert(nav.txt:find("ravine") and plot.rejoinDots>0)
-- Expired anchors can rotate the camera, never steer with stale dots.
locator.fix.at=GetTime()-1
locator.turn={at=GetTime(),yaw=.5}
locator.moving=false
assert(locator.display(209) and not locator.read(209,true))
waiting()
assert(nav.txt=="Checking position" and dot:IsShown() and not plot.goal:IsShown())
assert(plot.rejoinDots==0 and used==0 and jcount==0)
locator.turn=nil
fixAt(1500,2842)
assert(plot.rejoinDots>0)
locator.fix=nil
waiting()
assert(nav.txt=="Checking position" and dot:IsShown() and not plot.goal:IsShown())
assert(plot.rejoinDots==0 and used==0 and jcount==0)
fixAt(1500,2842)
assert(plot.rejoinDots>0)
assert(not landmarkCue(16,5) and not landmarkCue(26,1))
guide({x=1500,y=2842,err=.2,age=.1,f=0,at=100})
assert(nav.txt:find("ravine") and plot.rejoinDots>0)
stage(4)
fixAt(1166,1551)
assert(nav.txt:find("scarabs") and panel.zoom:IsShown())
locator.fix=nil
waiting()
assert(nav.txt=="Checking position" and dot:IsShown() and panel.zoom:IsShown())
-- Free look with no usable bearings for several seconds. No held
-- position may be used to infer progress or a jump.
for i=1,240 do
 waiting()
 assert(dot:IsShown() and hud:IsShown() and panel.zoom:IsShown() and step==4)
 assert(not plot.goal:IsShown() and nav.txt=="Checking position")
end
fixAt(1150,1574)
assert(nav.txt:find("scarabs") and dot:IsShown())
fixAt(1091,1626)
assert(nav.txt:find("barred gate"))
fixAt(886,1618)
assert(nav.txt:find("pot"))
do
 local wide=db.zfWide
 for _,zoom in ipairs({false,true}) do
  db.zfWide=zoom
  -- A rejoin target must be on the perpendicular, not farther around the bend.
  local tx,ty,off,k,sx,sy=nearest({0,0,100,0,100,50},80,-30)
  assert(tx==80 and ty==0 and off==15 and tx==sx and ty==sy)
  for _,angle in ipairs({0,math.pi*.5,math.pi,-math.pi*.5}) do
   stage(4)
   for _,spot in ipairs({{914,1605},{894,1611},{886,1618},{888,1628}}) do
    local x,y=unpack(spot)
    guide({x=x,y=y,at=100,f=angle,err=.2,age=0})
    assert(nav.txt:find("pot") and used>0 and dot:IsShown() and step==4,nav.txt)
    locator.visual=nil
    fixAt(x,y)
    assert(nav.txt:find("pot") and used>0 and dot:IsShown() and step==4,nav.txt)
   end
   stage(8)
   guide({x=1070,y=1950,f=angle,err=.2,age=0,at=100})
   assert(nav.txt:find("gong") and plot.rejoinDots==0)
   locator.visual=nil
   fixAt(1070,1950)
   assert(nav.txt:find("gong") and plot.rejoinDots==0)
  end
 end
 locator.visual=nil db.zfWide=wide stage(4)
end
for _,a in ipairs({0,math.pi/2,math.pi,-math.pi/2}) do
 local proj=locator.project({x=10,y=20,f=a},1)
 local x,y=proj(10,20)
 local u,v=proj(10-20*math.sin(a),20-20*math.cos(a))
 assert(math.abs(x-u)<.001 and v<y)
end
do
 local failed=209810
 function m:SetTexture(id) if id==failed then error("missing tile") end self.boundID=id end
 function m:GetTextureFileID() return rawget(self,"boundID") end
 local frame=stub()
 local function overview() return ZFV.ground(frame,348,232,.136,168,24) end
 assert(#overview()==0)
 local p={x=1067,y=1067,f=.6}
 for _,zoom in ipairs({.38,1.05}) do
  locator.tiles={}
  local function draw() locator.terrain(p,zoom,locator.project(p,zoom)) end
  draw()
  assert(#locator.tiles==4)
  for _,tile in ipairs(locator.tiles) do assert(tile.visible==false) end
  failed=nil
  draw()
  for _,tile in ipairs(locator.tiles) do assert(tile.visible) end
  failed=209810
 end
 failed=nil
 assert(#overview()==6)
 m.SetTexture=nil m.GetTextureFileID=nil
end
fixAt(912,1662)
assert(nav.txt:find("Higher block") and not candidate)
locator.stop()
stage(2)
print("Checkpoints, reload continuity and leg splits passed")
for _,s in ipairs({2,5,6,7,8}) do
 stage(s)
 for _,spot in ipairs({{1516,2908},{1544,2796},{1551,2645},{1532,2266},{1436,2081}}) do
  local x,y=spot[1],spot[2]
  fixAt(x,y)
  assert(nav.txt:find("ravine") and dot:IsShown() and step==s,nav.txt)
  guide({x=x,y=y,err=.2,age=.1,f=0,at=100})
  assert(nav.txt:find("ravine") and step==s,nav.txt)
 end
 -- Theka has a recorded re-entry path around the fork. No surveyed
 -- crossing extends to the terrace or the pool from this point.
 if s==2 then assert(locator.recovery(s,1427,2013)==locator.toTheka)
 else assert(not locator.recovery(s,1427,2013)) end
 assert(not locator.recovery(s,850,2650))
end
assert(not locator.recovery(9,1516,2908))
for i=3,4 do
 stage(i)
 for _,spot in ipairs({{1516,2908},{1532,2266},{1536,1973}}) do
  guide({x=spot[1],y=spot[2],err=.2,age=.1,f=0,at=100})
  assert(nav.txt:find("Return via scarabs"))
 end
end
do
 for i,word in pairs({[5]="braziers",[6]="chief",[7]="pool",[9]="Exit"}) do
  stage(i)
  local prev=paths[i-1]
  local x,y=prev[#prev-1],prev[#prev]
  if i==6 then x=x+60 end
  fixAt(x,y)
  local msg=nav.txt
  assert(msg:find(word) and not msg:find("Rejoin"),msg)
  if i==9 then
   assert(msg:find("southeast") and msg:find("huts") and not msg:lower():find("estimate"))
   assert(landmarkCue(0,19):find("rocks right"))
   assert(not landmarkCue(0,#paths[9]-27))
  end
  guide({x=x,y=y,err=.2,age=.1,f=0,at=100})
  assert(nav.txt==msg and step==i)
  local p=paths[i]
  if i==9 then fixAt(p[1],p[2]) else fixAt(p[#p-1],p[#p]) end
  if i==9 then assert(not nav.txt:find("Find the south")) else assert(nav.txt:find("Boss area")) end
 end
 locator.fix=nil
end
do
 local methods,active=0,0
 for id,method in pairs(ZFV.methods) do
  methods=methods+1
  assert(id==method.place.."/"..method.method and method.version>0)
  if method.profile then
   active=active+1
   assert(method.profile.method==method and method.profile.paths==paths and method.profile.encounters==steps)
  end
 end
 assert(methods>=51 and active==1 and ZFV.profile(209).sales=="vendor")
 assert(not ZFV.profile(0) and not ZFV.profile(nil))
 assert(not ZFV.profile(209,"Dire Maul East/Lasher packs"))
 for _,id in ipairs({"A","B"}) do
  ZFV.methods[id]={id=id}
  ZFV.register(-1,id,{{1,2}},{{id}},id)
 end
 assert(not ZFV.profile(-1) and ZFV.profile(-1,"A").sales=="A" and ZFV.profile(-1,"B").encounters[1][1]=="B")
 ZFV.methods.A=nil ZFV.methods.B=nil ZFV.profiles[-1]=nil
 local listings=ZFV.listings
 assert(#ZFV.guides()==1 and ZFV.guides()[1].farm==ZFV.activeGuide.method)
 ZFV.listings={}
 assert(#ZFV.guides()==0)
 local key="Dire Maul North/Mol'dar key and reduced tribute"
 local bypass="Dire Maul North/Tribute with inner-door bypass"
 ZFV.listings[key]="approved"
 assert(#ZFV.guides()==0)
 ZFV.register(-2,key,{{1}},{{1}},"vendor")
 ZFV.register(-2,bypass,{{2}},{{2}},"vendor")
 ZFV.listings[bypass]="excluded"
 local shown=ZFV.guides()
 assert(#shown==1 and shown[1][2]=="Take the key" and shown[1].farm.id==key)
 ZFV.listings[bypass]="approved"
 assert(#ZFV.guides()==2 and ZFV.guides()[1][2]=="Spare the guard")
 ZFV.methods[key].profile=nil ZFV.methods[bypass].profile=nil ZFV.profiles[-2]=nil
 -- Exercise every registered strategy without exposing test profiles to the game.
 local expected=0
 ZFV.listings={}
 for id,method in pairs(ZFV.methods) do
  ZFV.listings[id]="approved"
  if method.objectives then expected=expected+1 end
  if not method.profile then ZFV.register(-3,id,{{1}},{{1}},"test") end
 end
 local checked={}
 for _,entry in ipairs(ZFV.guides()) do
  assert(entry.farm.objectives and not checked[entry.farm.id])
  checked[entry.farm.id]=true
 end
 assert(#ZFV.guides()==expected and expected>=48)
 for id,method in pairs(ZFV.methods) do
  assert(checked[id]==(method.objectives and true or nil))
  if method.profile.map==-3 then method.profile=nil end
 end
 ZFV.profiles[-3]=nil
 ZFV.listings=listings
 for _,row in ipairs(ZFV.directory) do
  local first=assert(ZFV.method(row))
  assert((first.profile~=nil)==(row[3]=="Guide"))
  local options=ZFV.options[row[1].."/"..row[2]]
  if options then
   assert(ZFV.method(row,2) and ZFV.method(row,2)~=first and not ZFV.method(row,#options+1))
  end
 end
end
do
 local function replay(id,sequence)
  local method=assert(ZFV.methods[id])
  assert(method.stages and not method.profile and not ZFV.listings[id])
  local log={"tribute","loot","other"}
  for i,event in ipairs(sequence) do
   local step,n=ZFV.replay(id,log)
   assert(n==i-1 and step[1]==event and #step[2]>0 and #step[3]>0)
   log[#log+1]=event
   log[#log+1]=event
  end
  local step,n=ZFV.replay(id,log)
  assert(not step and n==#sequence)
 end
 replay("Lower Blackrock Spire/Two bosses",{"entry","spider","zigris","potions","pillar","loot"})
 replay("Lower Blackrock Spire/Wyrmthalak only",{"entry","spider","skip","pillar","loot"})
 replay("Maraudon/Princess loop",{"entry","bridge","princess","loot"})
 replay("Maraudon/Three bosses and herbs",{"entry","overlook","tag","gizlock","gizlock-loot","ridge","arena","rotgrip","princess","loot","bank"})
 replay("Dire Maul North/Tribute with inner-door bypass",{"entry","skip","courtyard","trap","ramp","unlock","captain","king","tribute","outside"})
 replay("Dire Maul North/Mol'dar key and reduced tribute",{"entry","key","courtyard","trap","ramp","open","captain","king","tribute","outside"})
 replay("Dire Maul East/Lasher packs",{"entry","garden","pack","circuit","loot"})
 replay("Dire Maul East/Lasher packs with Herbalism",{"entry","garden","pack","circuit","loot"})
end
do
 local id="Zul'Farrak/Boss loop"
 local now=1800000000
 local function check(value,source,n,private)
  local v,s,count=ZFV.benchmark(id,now,private)
  assert(math.abs(v-value)<0.00001 and s==source and count==n)
 end
 local published=ZFV.reports[id]
 ZFV.reports[id]=nil
 for _,entry in ipairs(ZFV.guides()) do assert(ZFV.forecast(entry.farm.id),"Missing rate: "..entry.farm.id) end
 local seed=54.09630165
 check(seed,"Estimate",0)
 local r={version=1,net=18000000,seconds=108000,loops=29,batches=5,asof=now}
 ZFV.reports[id]=r
 check(seed,"Estimate",0)
 r.loops=30 r.batches=4 check(seed,"Estimate",0)
 r.batches=5 check(60,"Community",30)
 check(seed,"Estimate",0,true)
 r.version=2 check(seed,"Estimate",0)
 r.version=1 r.asof=now-91*86400 check(seed,"Estimate",0)
 r.asof=now r.net=0 check(0,"Community",30)
 r.net=-300000 check(-1,"Community",30)
 ZFV.reports[id]=published
 assert(ZFV.forecast("Dire Maul North/Tribute with inner-door bypass")==66)
 assert(math.abs(ZFV.forecast("Dire Maul North/Mol'dar key and reduced tribute")-54.65268)<.001)
 local east=ZFV.forecast("Dire Maul East/Lasher packs")
 assert(math.abs(east-350*(840*2*1728+558*1.5*3070+347*6142)/8168/10000)<0.0001)
 assert(east==ZFV.forecast("Dire Maul East/Lasher packs with Herbalism"))
 local boss=ZFV.forecast("Lower Blackrock Spire/Wyrmthalak only")
 assert(boss>0 and boss<ZFV.forecast("Lower Blackrock Spire/Two bosses"))
 for name,method in pairs(ZFV.methods) do if method.stages then assert(ZFV.forecast(name),name) end end
 assert(not ZFV.forecast("unknown"))
end
assert(#ZFV.stopStages==7)
for i,number in ipairs({1,2,3,0,4,5,6,7,0}) do
 stage(i)
 assert((ZFV.stopNumbers[i] or 0)==number)
 assert(Theme.labels[title]==previewTitles[i],"preview and live headings differ")
 if number>0 then
  assert(ZFV.stopStages[number]==i and title.txt:find(string.format("%02d",number),1,true))
 end
end
for _,spec in ipairs({{.082,151,12,322,139},{.136,168,24,348,232}}) do
 local routes,stops,links=ZFV.overview(unpack(spec))
 assert(#routes==9 and #stops==9 and links[5] and not links[7] and not links[9] and not links[2])
 for i,p in ipairs(paths) do
  assert(#routes[i]==#p)
  for j=1,#p,2 do
   local x,y=routes[i][j],routes[i][j+1]
   assert(x>=0 and x<=spec[4] and y>=0 and y<=spec[5])
   assert(math.abs((x-spec[2])/spec[1]+1300-p[j])<.001)
   assert(math.abs((y-spec[3])/spec[1]+1500-p[j+1])<.001)
  end
 end
end
do
 local checked=0
 for pass=1,2 do
  db.zfWide=pass==2
  for s,path in ipairs(paths) do
   stage(s) demo()
   assert(mark.visible==(s==4) and save.visible==(s==4) and panel.space.visible==(s==4))
   for i=1,#path,2 do
    local n=i<#path-1 and 4 or 1
    for j=0,n-1 do
     local x,y=path[i],path[i+1]
     if n>1 then x,y=x+(path[i+2]-x)*j/n,y+(path[i+3]-y)*j/n end
     local f=math.sin(checked/8)*math.pi
     guide({x=x,y=y,err=.2,age=.1,f=f,at=100})
     assert(step==s and dot:IsShown() and not nav.txt:find("Rejoin"),s.." native "..nav.txt)
     locator.visual=nil
     locator.fix={map=209,at=GetTime(),w=(3200-x)/2,n=(16000/3-y)/2,yaw=f}
     waiting()
     assert(step==s and dot:IsShown() and not nav.txt:find("Rejoin"),s.." camera "..nav.txt)
     if s==9 then
      if i<13 then assert(nav.txt:find("huts"),nav.txt)
      elseif i<=#path-28 then assert(nav.txt:find("rocks right"),nav.txt)
      else assert(not nav.txt:find("huts") and not nav.txt:find("rocks right"),nav.txt) end
     end
     checked=checked+2
    end
   end
  end
 end
 locator.stop()
 print("Mapped route replay passed",checked)
end
do
 local prior,view=run.trace,panel.overview
 stage(1) run.trace={}
 for _,overview in ipairs({false,true}) do
  panel.overview=overview
  local x=overview and 1540 or 1516
  local p={x=x,y=2908,err=.2,age=.1,at=GetTime(),f=0}
  locator.observeRoute(p) locator.observeRoute(p)
  assert(#run.trace==(overview and 2 or 1))
  assert(run.trace[#run.trace][1]==x)
  p.x=x+50 p.age=.36 locator.observeRoute(p)
  assert(run.trace[#run.trace][1]==x)
 end
 stage(4)
 wall.attempt={} wall.crossing=true wall.ride={}
 locator.observeRoute(nil)
 assert(not wall.attempt and not wall.crossing and not wall.ride and #run.trace==2)
 panel.overview=view run.trace=prior
end
do
 local aid=panel.wallAid
 local track={{894,1611},{886,1618},{888,1628},{894,1637},{898,1646},{901,1656},{908,1664},{918,1666}}
 local function approach(i)
  guide({x=track[i][1],y=track[i][2],err=.25,age=.05,at=GetTime(),f=0,mount=true,z=5})
 end
 stage(4)
 for i=1,#track do
  approach(i)
  assert(aid.image:IsShown()==(i>=7),"Wall aid timing "..i)
 end
 aid.toggle.handlers.OnClick()
 approach(7)
 assert(not aid.image:IsShown() and aid.toggle.txt=="Jump aid")
 aid.toggle.handlers.OnClick()
 assert(aid.image:IsShown())
 stage(5)
 assert(not aid.layer:IsShown() and not aid.image:IsShown())
 stage(4)
 approach(1)
 assert(not aid.image:IsShown() and aid.choice==nil)
 approach(8)
 assert(aid.image:IsShown())
 approach(2)
 assert(not aid.image:IsShown())
 print("Recorded block approach, diagram, dismissal, retreat and stage cleanup passed")
end
stage(4)
candidate={x=912,y=1662,f=0,err=1,at=98}
nextBtn.handlers.OnClick()
assert(step==5 and db.jump)
stage(4)
guide({x=914,y=1663,err=1,age=.1,f=0,at=100})
resetWall()
local actual=pos
local function point(x,y,face)
 return {x=x,y=y,z=5,f=face or 0,age=.05,err=.25,at=100,mount=true}
end
local here=point(950,1662)
pos=function()return here end
gateOrRetry()
recordApproach(point(938,1662))
recordApproach(point(926,1664))
here=point(912,1662)
capture()
assert(wall.markedPath and #wall.markedPath==8)
here.mount=true trackWall(here)
local flight=point(912,1656)
function IsFalling()return true end
trackWall(flight)
flight.mount=false trackWall(flight)
assert(wall.crossing and candidate.manual)
function IsFalling()return false end
guide(point(912,1650))
assert(nav.txt:find("Checking height"))
confirm()
here=point(910,1640)
nextBtn.handlers.OnClick()
assert(step==5 and db.jumpGate.x==950 and db.jumpApproach[7]==912)
guide(here) assert(nav.txt:find("opening"))
guide(point(950,1640)) assert(not wall.landing)
stage(4)
guide(point(974,1662)) assert(nav.txt:find("Gate"))
assert(not panel.wallAid.image:IsShown())
guide(point(950,1662)) assert(nav.txt:find("Saved path"))
guide(point(912,1662)) assert(wall.phase=="launch")
assert(panel.wallAid.image:IsShown() and panel.wallAid.toggle.txt=="Map")
panel.wallAid.toggle.handlers.OnClick()
guide(point(914,1662,math.pi/2)) assert(nav.txt:find("Fwd 1.0") and nav.txt:find("Turn R 90"))
assert(not panel.wallAid.image:IsShown() and panel.wallAid.toggle.txt=="Jump aid")
here=point(912,1684)
capture() guide(here)
assert(nav.txt:find("Marked") and db.jump.y==1662)
guide(point(912,1688))
assert(nav.txt:find("Fwd 2.0"))
wall.crossing=true guide(point(910,1640))
gateOrRetry()
assert(not wall.crossing and not candidate and db.jump.x==912 and db.jumpApproach)
assert(wall.phase=="climb" and panel.wallText:find("Return to the carved slab"))
wall.track={950,1662} recordApproach(point(910,1662)) assert(not wall.track)
pos=actual
-- No calls to gate, capture, confirm or Landed throughout these flights.
do
 local clock,oldtime=100,GetTime
 function GetTime()return clock end
 local function sample(x,y,z,mount,falling,dt,age,err)
  clock=clock+(dt or .1)
  local v=point(x,y,0)
  v.at=clock v.z=z v.mount=mount v.age=age or 0 v.err=err or .2
  IsFalling=function()return falling end
  trackWall(v)
  return v
 end
 local function start()
  for y=1698,1662,-4 do sample(912,y,10,true,false) end
  sample(912,1658,11,true,true)
  sample(912,1654,12,false,true)
  assert(wall.crossing)
 end
 local function flat(z,mount)
  for i=1,6 do sample(912,1650,z,mount,false) end
 end
 db={} resetWall()
 start() flat(7,false)
 assert(step==4 and not wall.crossing and not db.jump)
 start() flat(10,false)
 assert(step==4 and not db.jump)
 sample(912,1650,10,true,false)
 assert(not wall.crossing)
 start() flat(nil,false)
 assert(step==4 and not db.jump)
 start() sample(912,1650,14,false,false,.9) flat(14,false)
 assert(step==4 and not db.jump)
 start() for i=1,6 do sample(912,1650,14,false,false,.1,.45,3) end
 assert(step==4 and not db.jump)
 start() sample(912,1650,14,false,false)
 for i=1,5 do sample(912,1650,14,false,false,.04,i*.04) end
 assert(step==4 and not db.jump)
 sample(912,1650,15,false,true)
 flat(14,false)
 assert(step==5 and run.stage==5 and db.jump.auto and db.jump.y==1662 and db.jumpLanding.z==14)
 local good,route=db.jump,db.jumpApproach
 assert(route and #route>=6 and route[#route]==1662)
 stage(4)
 guide(point(912,1694))
 assert(nav.txt:find("Saved path"))
 start() flat(5,false)
 assert(step==4 and db.jump==good and db.jumpApproach==route)
 start() guide(point(912,1653)) assert(nav.txt:find("Saved landing"))
 flat(14,false)
 assert(step==5)
 SlashCmdList.SGAUNDOJUMP()
 assert(step==4 and db.jump==good and db.jumpApproach==route and not db.jumpBackup)
 stage(4)
 db={} resetWall()
 candidate=sample(912,1662,10,false,false)
 candidate.manual=true
 confirm()
 local pinned=db.jump
 assert(pinned and wall.confirmed)
 start() flat(7,false)
 assert(step==4 and db.jump==pinned and not db.jumpLanding)
 start() flat(14,false)
 assert(step==5 and db.jump==pinned and not pinned.auto and db.jumpLanding.z==14)
 stage(4)
 resetWall()
 for y=1698,1662,-4 do sample(912,y,10,true,false) end
 sample(912,1658,11,true,true)
 local gap
 for i=1,80 do gap=sample(912,1650,12,true,false) end
 guide(gap)
 assert(step==4 and wall.attempt.waiting and nav.txt:find("Dismount"))
 sample(912,1650,12,false,false)
 assert(wall.crossing)
 sample(912,1649,13,false,true)
 flat(14,false)
 assert(step==5 and db.jump==pinned and db.jumpLanding.z==14)
 stage(4)
 local manual=point(936,1660)
 db.jump=manual db.jumpApproach=nil
 start() flat(14,false)
 assert(step==5 and db.jump==manual)
 stage(4) db={} resetWall()
 start() sample(912,1650,16,false,false)
 function InCombatLockdown()return true end
 flat(16,false)
 function InCombatLockdown()return false end
 assert(step==4 and not db.jump)
 -- G066: death at the last settling sample must cancel the crossing.
 -- A resurrected player standing on the upper ledge is not a fresh jump.
 local oldDead=UnitIsDeadOrGhost
 start()
 for i=1,4 do sample(912,1650,14,false,false) end
 assert(wall.attempt and wall.attempt.samples==4 and step==4)
 UnitIsDeadOrGhost=function(unit)return unit=="player" end
 sample(912,1650,14,false,false)
 assert(not wall.crossing and not wall.attempt and not wall.ride and not candidate)
 UnitIsDeadOrGhost=oldDead
 flat(14,false)
 assert(step==4 and not db.jump and not db.jumpApproach and not db.jumpLanding)
 start() flat(14,false)
 assert(step==5 and db.jump.auto and db.jumpLanding.z==14 and db.jumpApproach)
 print("Wall learning rejected death before confirmation and recovered on a fresh jump")
 -- G066: simulate the native position path rather than injecting trackWall
 -- fixes. A different instance can return identical player coordinates.
 do
  local oldPos,oldFace,oldMounted,oldFall=UnitPosition,GetPlayerFacing,IsMounted,IsFalling
  local function observe(y,z,mounted,falling,map)
   clock=clock+.1
   UnitPosition=function()return (16000/3-y)/2,1144,z,map or 209 end
   GetPlayerFacing=function()return .21 end
   IsMounted=function()return mounted end
   IsFalling=function()return falling end
   locator.observeRoute(pos())
  end
  local function settle()
   for i=1,6 do observe(1650,14,false,false) end
  end
  for _,mode in ipairs({"other instance","reset","clean"}) do
   stage(4) db={} resetWall() run.trace={}
   for y=1698,1662,-4 do observe(y,10,true,false) end
   observe(1658,11,true,true)
   observe(1654,12,false,true)
   assert(wall.crossing and #run.trace>=3)
   for i=1,4 do observe(1650,14,false,false) end
   assert(step==4 and wall.attempt.samples==4)
   if mode=="other instance" then
    local n=#run.trace
    observe(1650,14,false,false,1)
    observe(1600,14,false,false,1)
    assert(#run.trace==n and not wall.attempt and not candidate)
   elseif mode=="reset" then
    resetWall()
    assert(not wall.attempt and not wall.crossing and not candidate and not wall.ride)
   end
   settle()
   if mode~="clean" then
    assert(step==4 and not db.jump and not db.jumpLanding and not db.jumpBackup,mode)
   end
  end
  UnitPosition,GetPlayerFacing,IsMounted,IsFalling=oldPos,oldFace,oldMounted,oldFall
  assert(step==5 and db.jump.auto and db.jump.f==.21 and db.jumpLanding.z==14)
  -- Rebuild the saved fields as detached tables, dropping all runtime state.
  local function copy(t)
   if type(t)~="table" then return t end
   local c={}
   for k,v in pairs(t) do c[k]=copy(v) end
   return c
  end
  db=copy(db) stage(4) resetWall()
  guide(point(912,1694))
  assert(nav.txt:find("Saved path") and math.abs(db.jumpApproach[#db.jumpApproach]-1662)<1e-6,nav.txt)
  local blockFix=point(912,1662,0)
  blockFix.at,blockFix.z=clock,10
  guide(blockFix)
  assert(wall.phase=="climb" and nav.txt:find("12 deg"),nav.txt)
  blockFix.f=.21
  guide(blockFix)
  assert(wall.phase=="launch" and db.jump.f==.21,wall.phase)
  SlashCmdList.SGAUNDOJUMP()
  assert(step==4 and not db.jump and not db.jumpApproach and not db.jumpLanding and not db.jumpBackup)
  print("Native wall replay rejected wrong instance and reset, restored facing and path, then undid first save")
  -- Replay changing the method, run, or revision before the final sample.
  local profile=ZFV.activeGuide
  local method=profile.method
  local savedRun=run
  run={trace={}}
  stage(4) resetWall()
  start()
  run={trace={}}
  flat(14,false)
  assert(step==4 and not db.jump and not wall.attempt)
  start() flat(14,false)
  local legacy=db.jump
  assert(legacy and db.jumpBackup)
  stage(4)
  start()
  run.method,run.routeVersion="Dire Maul North/Tribute with inner-door bypass",1
  flat(14,false)
  guide(point(912,1694))
  assert(not nav.txt:find("Saved path"))
  SlashCmdList.SGAUNDOJUMP()
  assert(step==4 and db.jump==legacy and db.jumpBackup and not wall.attempt)
  run.method,run.routeVersion=method.id,1
  start()
  method.version=2
  flat(14,false)
  assert(not locator.wallData() and step==4 and db.jump==legacy)
  run.routeVersion=2
  assert(not locator.wallData().jump)
  start() flat(16,false)
  assert(step==5 and locator.wallData().jumpLanding.z==16 and db.jumpLanding.z==14)
  -- Carry only values saved by the addon into a separate Lua runtime below.
  _jumpFixture=copy(db)
  db=copy(db) stage(4) resetWall()
  SlashCmdList.SGAUNDOJUMP()
  assert(not locator.wallData().jump and db.jumpLanding.z==14 and db.jumpBackup)
  method.version=1 run=savedRun
  assert(locator.wallData()==db and db.jumpLanding.z==14)
  SlashCmdList.SGAUNDOJUMP()
  assert(not db.jump and not db.jumpBackup)
  print("Wall calibration and undo isolated across run, method and version changes")
 end
 GetTime=oldtime
 print("Hands-free wall learning, failed jumps, replay, stale fixes and manual calibration passed")
end
print("Passed all 9 stages, gate replay, dismount, retry, turn and gap rejection")
""")
# Restore saved values in a clean Lua VM with no prior closures or wall state.
from lupa.lua51 import lua_type
def detached(value):
    if lua_type(value) == "table":
        return {k: detached(v) for k,v in value.items()}
    assert isinstance(value, (str, int, float, bool))
    return value

reload_vm=LuaRuntime()
reload_vm.globals().SoloGoldAtlasLog=reload_vm.table_from(detached(L.globals()._jumpFixture),recursive=True)
reload_vm.execute("""
local db,locator,wall,live,step,run=SoloGoldAtlasLog,{},{},true,5,{}
local id="Zul'Farrak/Boss loop"
local method={id=id,version=1}
local ZFV={methods={[id]=method},activeGuide={map=209,method=method}}
SlashCmdList={}
function InCombatLockdown() return false end
"""+p[p.index("function ZFV.sameRoute"):p.index("local function averages(")]
   +p[p.index("function locator.wallData()"):p.index("local function gateOrRetry()")]
   +p[p.index("SlashCmdList.SGAUNDOJUMP=function()"):p.index("local function landing(p,")]+"""
assert(locator.wallData().jumpLanding.z==14)
method.version=2
assert(not locator.wallData())
run.method,run.routeVersion=id,2
assert(locator.wallData().jumpLanding.z==16)
SlashCmdList.SGAUNDOJUMP()
assert(not locator.wallData().jump and db.jumpLanding.z==14)
method.version,run.routeVersion=1,1
SlashCmdList.SGAUNDOJUMP()
assert(not db.jump)
print("Wall calibration survived a fresh VM with independent rollback")
""")
L.execute("""local now=0
function time() return now end
SoloGoldAtlasLog=nil
"""+p[p.index('local function data()'):p.index('local function zfMoney')]+"""
local d=data()
for i=1,5 do
 now=i*600 local r=newEntry(d,now,500)
 r.raw=100 r.last=now+10 r.vendor=35000
 assert(newEntry(d,now+20,600)==r)
 recordSale(r.id,200)
 assert(earned(r)==300)
 confirmReset(d,now+40) confirmReset(d,now+41)
end
local n,wait,resets=capacity()
assert(n==5 and wait==1240 and resets==5)
now=3939 assert(slotTime(1,now)=="05:01")
now=3940 assert(slotTime(1,now)=="05:00")
now=4239 assert(capacity()==5 and slotTime(1,now)=="00:01")
now=4240 assert(capacity()==4 and slotTime(5,now)=="Ready")
SoloGoldAtlasLog=nil now=5000
d=data()
newEntry(d,now,1000)
ForeverAIOCharDB={instances={entries={{id=209,t=1400},{id=209,t=1490},{id=209,t=3000},{id=33,t=4900}},current={id=209,counted=true,start=3000}}}
NaowhForever={InstanceTracker={HourEntries=function() return {{map=209,at=3002},{map=209,at=1493}} end}}
local n,w,r,left=capacity() assert(n==0 and w==0 and left==5)
local first=d.history[1]
now=5090 assert(newEntry(d,now,1000)==first and capacity()==0)
now=9000 assert(newEntry(d,now,1000)==first and capacity()==0)
confirmReset(d,now)
assert(first.resetAt==now and capacity()==1)
assert(newEntry(d,now+5,1000)~=first and capacity()==1)
do
 local fixture={history={},entries={},resets={}}
 local r=newEntry(fixture,100,900)
 r.seconds=37 r.last=137 r.stage=3
 assert(newEntry(fixture,150,900,true)==r and r.seconds==50 and r.stage==3)
 assert(newEntry(fixture,150,900,true)==r and r.seconds==50)
 assert(newEntry(fixture,190,900,false)==r and r.seconds==50)
 assert(#fixture.history==1 and #fixture.resets==0)
end
local prior=d.history[1]
local fresh=newEntry(d,now+7205,3000)
assert(prior.closedForInactivity and fresh~=prior and fresh.seconds==0 and fresh.baseTime==0)
assert(fresh.start==3000 and fresh.raw==0 and #d.resets==1 and not prior.resetAt)
assert(newEntry(d,now+7206,3000)==fresh)
assert(newEntry(d,now+17206,3000)~=fresh and #d.resets==1)
local old={id=1,started=1,time=50000,seconds=1330,baseTime=1000,splitAt=1000,baseCash=0,stage=1,last=50330,raw=15}
local fixture={history={old},openRun=1}
assert(newEntry(fixture,50340,500)==old and old.baseTime==330 and old.priorSeconds==1000 and old.baseCash==15)
assert(newEntry(fixture,50345,500).baseTime==330)
for _,first in ipairs({49999,50100}) do
 local v={id=2,started=1,time=50000,seconds=1600,baseTime=1000,splitAt=1580,baseCash=0,stage=2,last=50600,raw=60,finds={{first=first}}}
 newEntry({history={v},openRun=2},50602,560)
 assert(v.baseTime==(first<50000 and 1600 or 600) and v.splitAt==v.baseTime-20 and v.raw==60)
end
print("Run continuity, unrelated tracker entries, reset-only slots and rolling expiry passed")
""")

# Reload while carrying loot, followed by another wallet gain in combat.
L.execute(p[:p.index('local function confirmReset')] + """
local db={entries={},history={}}
local ZFV={methods={["Zul'Farrak/Boss loop"]={version=1}}}
""" +p[p.index('-- Optional numeric reporting'):p.index('-- Only the positioning preview')] + """
local cash,count=3000,3
local live,run,baseline,delta=true
function time() return 102 end
function GetMoney() return cash end
function GetInventoryItemID()end
C_Container={GetContainerNumSlots=function(b)return b==0 and 1 or 0 end,
 GetContainerItemInfo=function()return {itemID=1,stackCount=count} end}
C_Item={GetItemInfo=function() return nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,125 end}
""" +p[p.index('local function inventory()'):p.index('local function summary(')] + """
local frame={SetScript=function()end}
local function enter()
""" +p[p.index('  local serial=db.serial'):p.index('  frame:SetScript("OnUpdate",update)')] + """
end
enter() cash=3100 count=5 tally()
assert(run.raw==100 and run.vendor==250 and not run.share and run.routeVersion==1)
enter() tally()
assert(run.raw==100 and run.vendor==250 and #db.history==1)
cash=3250
local ev="PLAYER_MONEY"
local function inside()return true end
""" +p[p.index(' if ev=="PLAYER_MONEY"'):p.index(' elseif ev=="PLAYER_LEAVING_WORLD" then',p.index(' if ev=="PLAYER_MONEY"'))]+"""
end
assert(run.raw==250)
db.openRun=nil enter() tally()
assert(run.raw==0 and run.vendor==0)
""")

L.execute("local ZFV={}\n"+p[p.index("local function elapsedTime"):p.index("local function zfMoney")]+p[p.index("local function duration(s)"):p.index("local function redraw()")]+"""
local loop="Zul'Farrak/Boss loop"
local alt="Dire Maul North/Tribute with inner-door bypass"
ZFV.methods={[loop]={version=1},[alt]={version=1}}
local avg,n,s=averages({{resetAt=1,stage=9,seconds=100,splits={10,50}},{stage=1,seconds=12},{resetAt=2,stage=9,seconds=200,splits={30}}})
local mixed,count=averages({{resetAt=1,stage=9,seconds=900,partial=true},{resetAt=2,stage=9,seconds=300,excludedSeconds=300},{resetAt=3,stage=9,seconds=200,excludedSeconds=40,overhead=20}})
assert(mixed==180 and count==1)
local attempts={
 {resetAt=1,stage=9,seconds=400,splits={41}},
 {resetAt=2,stage=9,seconds=200,method=loop,routeVersion=1,class=11,splits={21}},
 {resetAt=3,stage=9,seconds=300,method=loop,routeVersion=1,class=1,splits={31}},
 {resetAt=4,stage=9,seconds=500,method=alt,routeVersion=1,class=11,splits={51}},
 {resetAt=5,stage=9,seconds=600,method=loop,routeVersion=2,class=11,splits={61}},
 {stage=5,seconds=800,splits={999}},
 {resetAt=6,stage=9,seconds=900,method=loop,splits={999}}
}
local function match(id,seconds,num,split)
 local mean,runs,splits=averages(attempts,id)
 assert(mean==seconds and runs==num and splits[1]==split)
end
match(loop,300,3,31) match(alt,500,1,51) match("unknown",nil,0,nil)
ZFV.methods[loop].version=2
match(loop,600,1,61) match(alt,500,1,51)
assert(attempts[1].method==nil and attempts[2].routeVersion==1 and attempts[2].seconds==200)
ZFV.methods[loop].version=1
match(loop,300,3,31)
print("Method, class, partial, legacy and version rollback isolation passed")
assert(avg==150 and n==2 and s[1]==20 and s[2]==50 and duration(avg)=="2:30")
""")
