from pathlib import Path
from lupa.lua51 import LuaRuntime

main = (Path(__file__).resolve().parents[1]/"SoloGoldAtlas/Main.lua").read_text(encoding="utf8")
queue = main[main.index(" -- Auction staging."):main.index(" local function portion(r,origin)")]
LuaRuntime().execute("""
local ZFV,db={}, {items={}}
local d,buttons,posted,source={},{},0,"first"
local frames,callbacks={},{}
local function data() return d end
local function time() return 50 end
local function paint() end
local function brass() end
local function zfMoney(n) return tostring(n) end
local function signature(link) return link end
local function InCombatLockdown() return false end
local function reserve(id) return db.keep end
local function assess()return "AH" end
local low,high,stale=43700,43900,false
local function market() return low,high,stale end
local i={itemID=7080,stackCount=5,isBound=false,hyperlink="item:7080"}
local function scan(fn) if source then fn(source,i,0,1) end end
local Theme={symbol=function()end}
local function noop()end
function CreateFrame(kind)
 local f=setmetatable({}, {__index=function()return noop end})
 function f:SetScript(k,v)self[k]=v end
 function f:SetText(t)self.text=t end
 function f:CreateFontString()return CreateFrame("label") end
 function f:Show()self.visible=true end
 function f:Hide()self.visible=false end
 frames[#frames+1]=f
 if kind=="Button" then buttons[#buttons+1]=f end
 return f
end
local total=5
local C_Item={GetItemInfo=function()return "Water",nil,nil,nil,nil,nil,nil,nil,nil,nil,13 end,GetItemCount=function()return total end}
local Enum={ItemCommodityStatus={Item=1,Commodity=2}}
local ItemLocation={CreateFromBagAndSlot=function()return "here" end}
local mode=2
local C_AuctionHouse={GetItemCommodityStatus=function()return mode end,
 PostCommodity=function(loc,dur,n,price)
  assert(loc=="here" and dur==1 and n==5 and price==low)
  posted=posted+1 return true
 end,
 ConfirmPostCommodity=function(loc,dur,n,price)assert(n==5 and price==low)posted=posted+1 end,
 PostItem=function(loc,dur,n,bid,price)assert(n==1 and price==low and bid==low)posted=posted+1 end}
local TakeInboxItem=noop
local function hooksecurefunc(name,fn)callbacks[name]=fn end
local AUCTION_EXPIRED_MAIL_SUBJECT="Expired: %s"
local subject="Cancelled: Water"
local mails=0
local function print(msg)assert(msg:find("3 sold, 5 expired, 5 cancelled",1,true)) mails=mails+1 end
local function GetInboxNumItems()return 3 end
local AUCTION_REMOVED_MAIL_SUBJECT="Cancelled: %s"
local function GetInboxInvoiceInfo(j)if j==2 then return "seller","Water",nil,nil,nil,nil,nil,nil,nil,nil,3 end end
local function GetInboxHeaderInfo(j)return nil,nil,nil,j==3 and "Expired: Water" or subject,j==2 and 100 or 0,0,nil,1,nil,nil,nil,false end
local function GetInboxItem()return "Water",7080,nil,5 end
local function GetInboxItemLink()return i.hyperlink end
""" + queue + """
local event=frames[1].OnEvent
ZFV.trackWater(5)
event(nil,"AUCTION_HOUSE_SHOW")
local post=buttons[1].OnClick
assert(frames[2].visible and posted==0)
low=43800 post() assert(posted==0)
post() assert(posted==1)
post() post() assert(posted==2)
event(nil,"AUCTION_HOUSE_POST_ERROR")
post() post() assert(posted==4)
source=nil
event(nil,"AUCTION_HOUSE_AUCTION_CREATED",91)
event(nil,"AUCTION_HOUSE_CLOSED")
assert(not d.farmAuctions.posted[91] and d.farmAuctions.ready.first)
C_AuctionHouse.GetNumOwnedAuctions=function()return 1 end
C_AuctionHouse.GetOwnedAuctionInfo=function()return {itemKey={itemID=7080},quantity=5,auctionID=91,unitPrice=low} end
source="first" event(nil,"OWNED_AUCTIONS_UPDATED")
assert(not d.farmAuctions.posted[91])
source=nil event(nil,"OWNED_AUCTIONS_UPDATED")
assert(d.farmAuctions.posted[91] and not d.farmAuctions.ready.first)
event(nil,"MAIL_INBOX_UPDATE") event(nil,"MAIL_INBOX_UPDATE") assert(mails==1)
callbacks.TakeInboxItem(1,1)
source="cancelled" event(nil,"BAG_UPDATE_DELAYED")
assert(not d.farmAuctions.ready.cancelled)
source=nil d.farmAuctions.posted[91].verified=nil subject="Expired: Water" callbacks.TakeInboxItem(1,1)
source="unknown" event(nil,"BAG_UPDATE_DELAYED") assert(not d.farmAuctions.ready.unknown)
C_AuctionHouse.GetNumOwnedAuctions=function()return 1 end
C_AuctionHouse.GetOwnedAuctionInfo=function()return {itemKey={itemID=7080},quantity=5,auctionID=91,unitPrice=low} end
d.farmAuctions.posted[91].verified=true
source=nil callbacks.TakeInboxItem(1,1)
source="returned" event(nil,"BAG_UPDATE_DELAYED")
assert(d.farmAuctions.ready.returned and not d.farmAuctions.posted[91])
event(nil,"AUCTION_HOUSE_SHOW")
assert(frames[2].visible and posted==4)
post() assert(posted==4 and buttons[1].text=="Approve return and post")
total=6 post() assert(not frames[2].visible and posted==4)
total=5 stale=true event(nil,"BAG_UPDATE_DELAYED") assert(not frames[2].visible)
stale=false high=60000 event(nil,"BAG_UPDATE_DELAYED") assert(not frames[2].visible)
high=low db.keep=true event(nil,"BAG_UPDATE_DELAYED") assert(not frames[2].visible)
db.keep=false event(nil,"BAG_UPDATE_DELAYED") assert(frames[2].visible)
buttons[2].OnClick() assert(not frames[2].visible)
mode=1 source="gear" i={itemID=999,stackCount=1,isBound=false,hyperlink="item:999"}
db.items.gear={id=999,n=1,link=i.hyperlink}
event(nil,"BAG_UPDATE_DELAYED") post() assert(posted==5)
event(nil,"AUCTION_HOUSE_CLOSED") post() assert(posted==5)
""")
print("Auction queue, reprice, consent, failure, return, mixed bags and gear passed")
