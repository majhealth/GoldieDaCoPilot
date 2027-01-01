"""G056 integrated replay. Simulates every wallet and inventory event locally."""
import ast
from pathlib import Path
from lupa.lua51 import LuaRuntime

root = Path(__file__).resolve().parents[1]
src = (root / "SoloGoldAtlas/Main.lua").read_text(encoding="utf8")
tree = ast.parse((root / "tests/ui.py").read_text(encoding="utf8"))
stub, = [n.value for n in ast.walk(tree) if isinstance(n, ast.Constant)
         and isinstance(n.value, str) and "function CreateFrame(kind,name" in n.value]
runtime = LuaRuntime()
runtime.execute('cls="MAGE" standalone=true\n' + stub.split("SoloGoldAtlasLog={fight=")[0])
runtime.execute("""
function print() end
now=1000 wallet=100000 map=209 dead=false bags={}
function GetMoney() return wallet end
function time() return now end
GetTime=time
function GetInventoryItemID() end
function GetInstanceInfo() return nil,"party",nil,nil,nil,nil,nil,map end
function IsInInstance() return map==209 end
function UnitIsDeadOrGhost() return dead end
function UnitExists() return false end
function CursorHasItem() return false end
function UnitAffectingCombat() return false end
INSTANCE_RESET_SUCCESS="%s has been reset."
LOOT_ITEM_SELF_MULTIPLE="You receive loot: %sx%d."
LOOT_ITEM_SELF="You receive loot: %s."
MerchantFrame=CreateFrame() MerchantFrame.selectedTab=1
ItemLocation={CreateFromEquipmentSlot=function()end, CreateFromBagAndSlot=function(_,b,s)return s end}
function C_Container.GetContainerNumSlots(b) return b==0 and 8 or 0 end
function C_Container.GetContainerItemInfo(b,s) return bags[s] end
function C_Container.GetBackpackSellJunkDisabled() return false end
function C_Container.GetContainerItemQuestInfo() end
function C_Container.GetContainerItemPurchaseInfo() end
function C_Container.UseContainerItem(b,s)
 assert(b==0 and bags[s].itemID==600)
 payment=1000*bags[s].stackCount
 bags[s]=nil
end
function C_Item.DoesItemExist(s) return bags[s]~=nil end
function C_Item.GetItemGUID(s) return "bag"..s end
function C_Item.GetItemInfo(item)
 local id=tonumber(item) or tonumber(item:match("item:(%d+)"))
 return "Sample",nil,3,nil,nil,nil,nil,nil,nil,nil,1000,4,0,id==600 and 1 or 2
end
TSM_API={GetCustomPriceValue=function(_,item) if item=="i:601" then return 5000 end end}
function pickup(s,id,n)
 local link="|Hitem:"..id..":0|h[Sample]|h"
 bags[s]={hyperlink=link,itemID=id,stackCount=n,isBound=id==600}
 event("CHAT_MSG_LOOT","You receive loot: "..link.."x"..n..".")
end
function zone(dest)
 event("PLAYER_LEAVING_WORLD")
 map=dest
 event("PLAYER_ENTERING_WORLD",false,false)
end
""")
boundary = src.index("end\n\ndo\n local bandages=")
runtime.execute(src[:boundary] + """
audit={step=stage,avg=averages,earned=earned,duration=elapsedTime,stock=ZFV.stock,
       sale=recordSale,money=zfMoney,finished=ZFV.finished,
       sheet=function()dashboard() redraw() return sheet end}
""" + src[boundary:])
runtime.execute("""
event("PLAYER_LOGIN")
event("PLAYER_ENTERING_WORLD",true,false)
d=SoloGoldAtlasLog
r=d.history[1]
assert(r.id==1 and r.stage==1 and d.openRun==1)
now=1060 wallet=110000 event("PLAYER_MONEY")
audit.step(2)
assert(r.splits[1]==60 and r.raw==10000)
now=1090
dead=true event("PLAYER_DEAD") event("PLAYER_DEAD")
assert(r.deaths==1 and r.deathPending and #d.resets==0)
zone(1)
assert(r.seconds==90 and d.openRun==1 and #d.resets==0)
now=1130 wallet=112000
zone(209)
assert(d.history[1]==r and #d.entries==1)
event("PLAYER_DEAD") assert(r.deaths==1)
dead=false event("PLAYER_UNGHOST")
dead=true event("PLAYER_DEAD")
dead=false event("PLAYER_ALIVE")
assert(r.deaths==2 and not r.deathPending)
assert(audit.money(-1)=="-0g 00s 01c" and audit.money(-12345)=="-1g 23s 45c")
now=1160 wallet=122000 event("PLAYER_MONEY")
audit.step(3)
assert(r.raw==20000 and r.splits[2]==60)
for n=4,9 do now=now+60 audit.step(n) end
pickup(1,600,2)
pickup(2,601,3)
pickup(3,602,1)
assert(r.finds["600|Sample"].n==2)
zone(1)
assert(not audit.finished(r) and r.seconds==480)
event("CHAT_MSG_SYSTEM","Zul'Farrak has been reset.")
event("CHAT_MSG_SYSTEM","Zul'Farrak has been reset.")
assert(audit.finished(r) and #d.resets==1 and not d.openRun)
local v,a,u=audit.stock(1)
assert(v==2000 and a==14250 and u==1)
assert(audit.earned(r)==20000)
local cmd=SlashCmdList.SGA
cmd("account 1 5000 15000 120")
cmd("account 1 5000 15000 120")
cmd("account 1 1 1 604801")
cmd("trim 1 60")
assert(not r.excludedSeconds and audit.duration(r)==600 and audit.earned(r)==30000)
assert(audit.earned(r)*.36/audit.duration(r)==18)
local sheet=audit.sheet()
assert(sheet.avg.text:find("10:00") and sheet.estimate.text:find("27.8g/h",1,true),sheet.estimate.text)
assert(sheet.rows.text:find("Finished") and sheet.rows.text:find("Deaths 2"))
assert(sheet.adjust.text:find("Extra time 120s",1,true))
for i=1,8 do assert(r.splits[i]==60 and sheet.split[i].text:find("1:00",1,true)) end
local after=C_Timer.After
local settle
C_Timer.After=function(t,f) if t==.15 then settle=f else f() end end
event("MERCHANT_SHOW")
assert(settle and payment==2000 and r.sold==0)
wallet=wallet+payment event("PLAYER_MONEY")
settle()
event("MERCHANT_CLOSED")
C_Timer.After=after
assert(r.sold==2000 and #d.zfVendor.sales==1 and r.raw==20000)
assert(audit.earned(r)==32000 and audit.earned(r)*.36/audit.duration(r)==19.2)
v,a,u=audit.stock(1)
assert(v==0 and a==14250 and u==1 and audit.earned(r)+v+a==46250)
assert(audit.sheet().estimate.text:find("27.8g/h",1,true))
audit.sale(nil,900000)
audit.sale(999,900000)
assert(r.sold==2000)
cmd("account 1 34000 0 120")
assert(audit.earned(r)==-12000)
cmd("account 1 0 0 0")
assert(audit.earned(r)==22000 and audit.duration(r)==480)
local history={r,{seconds=180,overhead=60,stage=9,resetAt=2,splits={[1]=40}},
 {seconds=100,stage=9,resetAt=2,partial=true},
 {seconds=100,stage=9,resetAt=2,skipped=true},
 {seconds=100,stage=9},{seconds=100,resetAt=2,stage=8},
 {seconds=100,stage=9,resetAt=2,method=r.method,routeVersion=99}}
local mean,n,splits=audit.avg(history)
assert(mean==360 and n==2 and splits[1]==50 and splits[2]==60)
-- Death outside the farm cannot alter a finished attempt. A reload
-- while dead inside the next attempt cannot count the same death twice.
dead=true event("PLAYER_DEAD") dead=false event("PLAYER_ALIVE")
assert(r.deaths==2)
now=now+30 zone(209)
local nextRun=d.history[1]
assert(nextRun.id==2 and nextRun.deaths==0)
now=now+40 dead=true event("PLAYER_DEAD")
event("PLAYER_LEAVING_WORLD")
now=now+5 event("PLAYER_ENTERING_WORLD",false,true)
event("PLAYER_DEAD")
assert(nextRun.deaths==1 and nextRun.seconds==45)
dead=false event("PLAYER_UNGHOST")
now=now+15 audit.step(2)
assert(nextRun.splits[1]==60 and d.openRun==2)
assert(audit.sheet().rows.text:find("Open"))
zone(1)
event("CHAT_MSG_SYSTEM","Zul'Farrak has been reset.")
assert(audit.sheet().rows.text:find("Partial"))
local average,finished=audit.avg(d.history)
assert(average==480 and finished==1 and #d.resets==2)
""")
print("Ledger wallet, splits, reset, delayed receipts, potential, expenses and averages passed")
