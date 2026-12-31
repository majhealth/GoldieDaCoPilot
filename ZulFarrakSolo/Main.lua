-- English WoW Forever client. Optional integrations read local history only.
local function data()
 ZFSoloLog=ZFSoloLog or {}
 local db=ZFSoloLog
 db.history=db.history or {}
 db.resets=db.resets or {}
 db.entries=db.entries or {}
 return db
end
local function window(t,now)
 for i=#t,1,-1 do if now-t[i]>=3600 then table.remove(t,i) end end
 return #t,math.max(0,3600-(now-(t[1] or now-3600)))
end
local function otherTracker()
 local a=ForeverAIOCharDB and ForeverAIOCharDB.instances
 if type(a)=="table" then return a end
end
local function copyStart(a,now)
 local c=a and a.current
 if c and c.id==209 and c.counted and type(c.start)=="number" and c.start>0 and c.start<=now then return c.start end
end
local function importHistory(db,now)
 local a=otherTracker()
 local r=db.history[1]
 local started=copyStart(a,now)
 if r and r.id==db.openRun and started and started>=(db.lastReset or 0) and not r.anchored and started<=r.started+12 then
  for i,t in ipairs(db.entries) do
   if t==r.started then table.remove(db.entries,i) break end
  end
  r.anchored=started
  if now-started<3600 then
   local exists=false
   for _,v in ipairs(db.entries) do if math.abs(v-started)<3 then exists=true end end
   if not exists then table.insert(db.entries,started) end
  end
 end
 local function add(t,tolerance)
  if type(t)~="number" or t>now or now-t>=3600 then return end
  for _,v in ipairs(db.entries) do if math.abs(t-v)<=tolerance then return end end
  table.insert(db.entries,t)
 end
 if a then
  for _,v in ipairs(a.entries or {}) do
   if v.id==209 then add(v.t,2) end
  end
 end
 local it=NaowhForever and NaowhForever.InstanceTracker
 if it and it.HourEntries and (not it.Enabled or it.Enabled()) then
  local ok,list=pcall(it.HourEntries)
  if ok and type(list)=="table" then
   for _,v in ipairs(list) do if v.map==209 then add(v.at,12) end end
  end
 end
 table.sort(db.entries)
end
local function capacity()
 local db=data()
 local now=time()
 if db.checkedAt~=now then
  pcall(importHistory,db,now)
  db.checkedAt=now
 end
 local n,wait=window(db.entries,now)
 local resets=window(db.resets,now)
 if n>5 then wait=math.max(0,db.entries[n-4]+3600-now) end
 return n,wait,resets,math.max(0,5-n)
end
local function newEntry(db,at,gold)
 local r=db.history[1]
 local seen=copyStart(otherTracker(),at)
 if r and r.anchored and seen and seen>r.anchored+2 then db.openRun=nil end
 db.checkedAt=nil
 if not r or not db.openRun or r.id~=db.openRun or (at-(r.last or 0))>=3600 then
  db.serial=(db.serial or 0)+1
  r={id=db.serial,started=at,raw=0,sold=0,vendor=0,seconds=0,trace={}}
  db.openRun=r.id
  table.insert(db.entries,at)
  table.insert(db.history,1,r)
  db.history[51]=nil
  if db.history[4] then db.history[4].trace=nil end
 end
 r.trace=r.trace or {}
 r.baseCash=r.raw r.baseTime=r.seconds r.time=at r.start=gold r.last=at
 return r
end
local function confirmReset(db,now)
 if db.lastReset and now-db.lastReset<2 then return end
 db.lastReset=now
 db.openRun=nil
 table.insert(db.resets,now)
end
local function recordSale(id,v)
 if not id then return end
 for _,r in ipairs(data().history) do
  if r.id==id then r.sold=(r.sold or 0)+v return end
 end
end
local function earned(r)
 return (r.raw or 0)+(r.sold or 0)
end
local function zfMoney(c)
 return string.format("%dg %02ds %02dc", math.floor(c/10000),math.floor(c/100)%100,c%100)
end
local ZFV={}
do
 local f=CreateFrame("Frame")
 local db,tracking,known,requests,added,ready,open,seq=nil,false,{},{},{},false,false,0
 local function guid(b,s)
  if not C_Item.GetItemGUID or not ItemLocation then return end
  local loc=ItemLocation:CreateFromBagAndSlot(b,s)
  if C_Item.DoesItemExist(loc) then return C_Item.GetItemGUID(loc) end
 end
 local function scan(fn)
  for b=0,5 do
   for s=1,C_Container.GetContainerNumSlots(b) or 0 do
    local i=C_Container.GetContainerItemInfo(b,s)
    if i and i.itemID then
     local g=guid(b,s)
     if g and fn(g,i,b,s) then return end
    end
   end
  end
 end
 local function rememberEquipment()
  for n=1,19 do
   local loc=ItemLocation:CreateFromEquipmentSlot(n)
   if C_Item.DoesItemExist(loc) then
    local g=C_Item.GetItemGUID(loc)
    if g then known[g]=true db.items[g]=nil added[g]=nil end
   end
  end
 end
 local function fresh()
  if not db or not tracking then return end
  rememberEquipment()
  local now=GetTime()
  local changed=false
  scan(function(g,i,b,s)
   if not known[g] then
    if ready then added[g]=now end
    known[g]=true
   end
   local id=i.itemID
   local r=requests[id]
   if r and now-r.at<4 and added[g] and math.abs(added[g]-r.at)<4 and not db.items[g] and i.stackCount<=r.n then
    db.items[g]={id=id,n=i.stackCount,at=time(),run=data().openRun}
    r.n=r.n-i.stackCount
    added[g]=nil
    if r.n==0 then requests[id]=nil end
    changed=true
   end
   local m=db.items[g]
   if m and (m.id~=id or m.n~=i.stackCount) then db.items[g]=nil changed=true end
  end)
  ready=true
  if changed and not InCombatLockdown() and EUI_Bags and EUI_Bags:IsShown() and EUI_Bags.RefreshInventory then EUI_Bags:RefreshInventory() end
 end
 local patterns={}
 for _,fmt in ipairs({LOOT_ITEM_SELF_MULTIPLE,LOOT_ITEM_SELF}) do
  local p=fmt:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])","%%%1")
  patterns[#patterns+1]="^"..p:gsub("%%%%s","(.+)"):gsub("%%%%d","(%%d+)").."$"
 end
 local function receipt(msg)
  if not ready or not tracking or select(8,GetInstanceInfo())~=209 or (issecretvalue and issecretvalue(msg)) then return end
  for _,pat in ipairs(patterns) do
   local link,n=msg:match(pat)
   local id=link and tonumber(link:match("|Hitem:(%d+)"))
   if id then
    local r=requests[id]
    local now=GetTime()
    requests[id]={n=(tonumber(n) or 1)+(r and now-r.at<4 and r.n or 0),at=now}
    C_Timer.After(.18,fresh)
    return
   end
  end
 end
 local function assess(g,i,b,s)
  local r=db and db.items[g]
  if not r or not i or r.id~=i.itemID or r.n~=i.stackCount then return end
  local id,link=i.itemID,i.hyperlink
  if id==9240 or id==9241 then return "hold" end
  if not link or i.hasNoValue or i.isLocked then return "hold" end
  local cm,bags=EUI_CategoryManager,EUI_Bags
  if cm or bags then
   if not (cm and bags and bags.IsItemProtected and bags.IsItemPinned and bags.PinnedItems) then return "hold" end
  if bags.IsItemProtected(id) or bags.IsItemPinned(bags.PinnedItems(),link,id) or cm:IsJunkBlocked(id) then return "hold" end
  local gear=cm:GetSetGearLookup()
  if not gear or gear[b*1000+s] then return "hold" end
  end
  local locks=NaowhForever and NaowhForever.AccountSettings and NaowhForever.AccountSettings().bagsLocked
  if locks and locks[id] then return "hold" end
  if b==0 then
   if C_Container.GetBackpackSellJunkDisabled() then return "hold" end
  elseif C_Container.GetBagSlotFlag(b,Enum.BagSlotFlags.ExcludeJunkSell) then return "hold" end
  local q=C_Container.GetContainerItemQuestInfo and C_Container.GetContainerItemQuestInfo(b,s)
  if q and (q.isQuestItem or q.questID or q.isActive) then return "hold" end
  local ref=C_Container.GetContainerItemPurchaseInfo(b,s,false)
  if ref and (ref.refundSeconds or 0)>0 then return "hold" end
  local name,_,quality,_,_,_,_,_,_,_,price,c,sc,bind=C_Item.GetItemInfo(link)
  if not name or not price or price<=0 or not quality or not c then return "hold" end
  if c==12 or c==13 or c==9 or c==7 or c==3 or c==1 or c==11 or c==17 or c==18 or bind==4 or quality>=4 then return "hold" end
  if not cm and quality~=0 then return "hold" end
  local a=cm and cm:GetAssignment(id)
  if a=="Custom_1" or a=="Custom_2" or a=="Custom_3" then return "hold" end
  if quality==0 or ((c==2 or c==4) and (quality<2 or (bind==1 and i.isBound==true))) or
    (quality==1 and (c==0 or c==6 or (c==15 and sc==0)) and bind==0) then
   return "vendor",price*i.stackCount
  end
  return "hold"
 end
 function ZFV.category(id,b,s)
  if not db or not next(db.items) or not b or not s or b<0 or b>5 then return end
  local g=guid(b,s)
  if not g or not db.items[g] or db.items[g].id~=id then return end
  local ok,kind=pcall(assess,g,C_Container.GetContainerItemInfo(b,s),b,s)
  return ok and kind or "hold"
 end
 local function valid(token)
  return db and not db.pause and open and token==seq and MerchantFrame and MerchantFrame:IsShown()
   and (not MerchantFrame.selectedTab or MerchantFrame.selectedTab==1) and not InCombatLockdown()
   and not CursorHasItem() and not IsShiftKeyDown() and not UnitIsDeadOrGhost("player")
 end
 local merchant,busy,refresh
 local function sell(token,approved)
  if not valid(token) then return end
  busy=token
  merchant:SetText("Selling ZF loot...")
  local seen,total,count={},0,0
  local function finish()
   if busy==token then busy=nil refresh() end
   if count>0 then print("ZF Solo: "..count.." stacks sold for "..zfMoney(total)) end
  end
  local function step()
   if not valid(token) or not EUI_Bags or EUI_Bags._junkSelling then finish() return end
   local sent=false
   scan(function(g,i,b,s)
    if not approved[g] or seen[g] or not db.items[g] then return end
    local ok,kind,price=pcall(assess,g,i,b,s)
    if not ok or kind~="vendor" or approved[g]~=price then return end
    local again=C_Container.GetContainerItemInfo(b,s)
    if not again or again.isLocked or again.itemID~=i.itemID or again.stackCount~=i.stackCount or not valid(token) or guid(b,s)~=g then return end
    seen[g]=true
    sent=true
    local origin=db.items[g].run
    local before=GetMoney()
    C_Container.UseContainerItem(b,s)
    local tries=0
    local function settle()
     tries=tries+1
     if guid(b,s)~=g and GetMoney()-before>=price then
      db.items[g]=nil
      recordSale(origin,price)
      total=total+price count=count+1
      table.insert(db.sales,1,{run=origin,id=i.itemID,link=i.hyperlink,n=i.stackCount,copper=price,at=time()})
      db.sales[101]=nil
      C_Timer.After(.12,step)
     elseif tries<9 and valid(token) then C_Timer.After(.12,settle)
     else finish() end
    end
    C_Timer.After(.15,settle)
    return true
   end)
   if not sent then finish() end
  end
  step()
 end
 local review,selected,page,draw,previewOnly
 local function totals(list,chosen)
  local count,copper,approved=0,0,{}
  for _,r in ipairs(list) do
   if chosen[r.g]==r.price then
    count=count+1 copper=copper+r.price approved[r.g]=r.price
   end
  end
  return count,copper,approved
 end
 local function inventoryList()
  local list={}
  scan(function(g,i,b,s)
   if not db.items[g] then return end
   local ok,k,v=pcall(assess,g,i,b,s)
   if ok and k=="vendor" then
    list[#list+1]={g=g,link=i.hyperlink,n=i.stackCount,price=v}
   end
  end)
  return list
 end
 -- Read-only: only tracked, unchanged stacks in general-purpose bags.
 function ZFV.space()
  local free,bag,rows,value=0,{},{},0
  local run=data().openRun
  for b=0,4 do
   local n,family=C_Container.GetContainerNumFreeSlots(b)
   if n and (family==0 or b==0) then free=free+n bag[b]=true end
  end
  if db and run then
   scan(function(g,i,b,s)
    local m=db.items[g]
    if not bag[b] or not m or m.run~=run or not C_Container.GetContainerItemQuestInfo then return end
    local ok,k,v=pcall(assess,g,i,b,s)
    if ok and k=="vendor" then
     value=value+v
     if i.quality==0 and select(3,C_Item.GetItemInfo(i.hyperlink))==0 then
      rows[#rows+1]={b=b,s=s,link=i.hyperlink,n=i.stackCount,v=v,icon=i.iconFileID}
     end
    end
   end)
  end
  table.sort(rows,function(a,b)
   if a.v~=b.v then return a.v<b.v end
   return a.b*1000+a.s<b.b*1000+b.s
  end)
  return free,rows,value
 end
 local desk
 function ZFV.refreshDesk()
  if not desk or not desk:IsShown() then return end
  if InCombatLockdown() then desk:Hide() return end
  local free,rows,value=ZFV.space()
  local r=data().history[1]
  local _,wait,_,left=capacity()
  local gold,sec=0,0
  for i=1,5 do
   local v=data().history[i]
   if v then gold=gold+earned(v) sec=sec+v.seconds end
  end
  desk.slots:SetText((free<=3 and "|cffffae57" or "|cff61e5cb")..free.." free|r    /    "..left.." entries left"..(left==0 and ("   •   ~"..math.ceil(wait/60).." min") or ""))
  desk.raw:SetText(zfMoney(r and r.raw or 0))
  desk.sold:SetText(zfMoney(r and r.sold or 0))
  desk.rate:SetText(sec>=60 and string.format("%.2f g/h",gold*.36/sec) or "Timing…")
  desk.pending:SetText("This run   /   Eligible vendor stock    |cfff4cd86"..zfMoney(value).."|r    •    excluded from cash")
  local sum=0
  for i,row in ipairs(desk.rows) do
   local v=rows[i]
   if v then
    sum=sum+v.v
    row.icon:SetTexture(v.icon or 134400)
    row.item:SetText(v.link)
    row.count:SetText("×"..v.n)
    row.loc:SetText(v.b.."  /  "..v.s)
    row.price:SetText(zfMoney(v.v))
    row:Show()
   else row:Hide() end
  end
  desk.empty:SetShown(#rows==0)
  desk.loss:SetText(#rows==0 and "No suggestions   •   Keep protected and uncertain items" or
   ("Free "..math.min(5,#rows).." slots manually   /   Give up "..zfMoney(sum).." in vendor sales"))
 end
 function ZFV.toggleDesk()
  if InCombatLockdown() then return end
  if desk then
   if desk:IsShown() then desk:Hide() else desk:Show() ZFV.refreshDesk() end
   return
  end
  desk=CreateFrame("Frame","ZFSoloSpace",UIParent)
  desk:SetSize(532,422) desk:SetPoint("CENTER")
  desk:SetFrameStrata("DIALOG") desk:SetClampedToScreen(true)
  desk:SetMovable(true) desk:EnableMouse(true) desk:RegisterForDrag("LeftButton")
  desk:SetScript("OnDragStart",desk.StartMoving) desk:SetScript("OnDragStop",desk.StopMovingOrSizing)
  table.insert(UISpecialFrames,"ZFSoloSpace")
  local function bg(parent,r,g,b)
   local t=parent:CreateTexture(nil,"BACKGROUND") t:SetAllPoints() t:SetColorTexture(r,g,b,.99)
  end
  local function txt(parent,x,y,w,label,font,right)
   local t=parent:CreateFontString(nil,"OVERLAY",font or "GameFontHighlightSmall")
   t:SetPoint("TOPLEFT",x,-y) t:SetWidth(w) t:SetJustifyH(right and "RIGHT" or "LEFT")
   t:SetWordWrap(false) t:SetText(label or "") return t
  end
  bg(desk,.025,.052,.081)
  txt(desk,20,19,205,"|cff66ead3ZF   /   Field ledger|r","GameFontNormalLarge")
  desk.slots=txt(desk,210,22,275,nil,nil,true)
  CreateFrame("Button",nil,desk,"UIPanelCloseButton"):SetPoint("TOPRIGHT",-4,-6)
  for i,key in ipairs({"raw","sold","rate"}) do
   local x=20+165*(i-1)
   txt(desk,x,61,155,"|cff90acc1"..({"LATEST   /   CASH","CONFIRMED SALES","LAST 5   /   ACTIVE"})[i].."|r")
   desk[key]=txt(desk,x,80,159,nil,"GameFontNormalLarge")
  end
  desk.pending=txt(desk,20,115,494)
  txt(desk,20,153,252,"|cff66ead3LOWEST VALUE   /   GREYS|r")
  txt(desk,302,153,205,"BAG / SLOT               STACK VALUE",nil,true)
  desk.rows={}
  for i=1,5 do
   local row=CreateFrame("Frame",nil,desk)
   row:SetSize(496,35) row:SetPoint("TOPLEFT",18,-174-(i-1)*37)
   bg(row,.05,.097,.14)
   row.icon=row:CreateTexture(nil,"ARTWORK") row.icon:SetSize(25,25) row.icon:SetPoint("LEFT",6,0)
   row.item=txt(row,40,10,213,nil,"GameFontHighlight")
   row.count=txt(row,255,11,38)
   row.loc=txt(row,301,11,62)
   row.price=txt(row,367,11,119,nil,nil,true)
   desk.rows[i]=row
  end
  desk.empty=txt(desk,20,240,485,"No eligible grey stacks tracked this run.","GameFontHighlight")
  desk.loss=txt(desk,20,371,495,nil,"GameFontHighlight")
  txt(desk,20,396,495,"|cff98b4c9Review only    •    Bag 0 is your backpack    •    Prices exclude auction value|r")
  desk:RegisterEvent("PLAYER_REGEN_DISABLED")
  desk:RegisterEvent("BAG_UPDATE_DELAYED")
  desk:SetScript("OnEvent",ZFV.refreshDesk)
  desk:SetScript("OnUpdate",function(self,dt)
   self.elapsed=(self.elapsed or 0)+dt
   if self.elapsed>=2 then self.elapsed=0 ZFV.refreshDesk() end
  end)
  ZFV.refreshDesk()
 end
 SLASH_ZFSOLOSPACE1="/zfsbags"
 SlashCmdList.ZFSOLOSPACE=ZFV.toggleDesk
 local function makeReview()
  review=CreateFrame("Frame","ZFSoloReview",UIParent)
  review:SetSize(498,446)
  review:SetPoint("CENTER")
  review:SetFrameStrata("DIALOG")
  review:EnableMouse(true)
  review:Hide()
  table.insert(UISpecialFrames,"ZFSoloReview")
  local function bg(b,r,g,bl)
   local t=b:CreateTexture(nil,"BACKGROUND")
   t:SetAllPoints() t:SetColorTexture(r,g,bl,1)
  end
  bg(review,.014,.034,.058)
  local function txt(b,x,y,w,font)
   local t=b:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
   t:SetPoint("TOPLEFT",x,-y) t:SetWidth(w) t:SetJustifyH("LEFT") t:SetWordWrap(false)
   return t
  end
  local function button(x,y,w,h,label,fn,accent)
   local b=CreateFrame("Button",nil,review)
   b:SetPoint("TOPLEFT",x,-y) b:SetSize(w,h)
   b:SetNormalFontObject("GameFontHighlight") b:SetText(label)
   b:SetScript("OnClick",fn)
   bg(b,.04,accent and .35 or .09,accent and .3 or .13)
   local t=b:CreateTexture(nil,"HIGHLIGHT") t:SetAllPoints() t:SetColorTexture(.2,.85,.79,.13)
   return b
  end
  txt(review,20,19,440,"GameFontNormalLarge"):SetText("|cff56dfc6ZF|r   |cffffffffReview vendor sale|r")
  txt(review,20,50,458):SetText("Uncheck anything you want to keep. Only checked stacks sell.")
  local rows={}
  for i=1,8 do
   local b=button(20,80+32*(i-1),458,29,"",function(self)
    local r=self.record
    if r then if self.checked then selected[r.g]=false else selected[r.g]=r.price end
     draw()
    end
   end)
   b.box=txt(b,9,8,24)
   b.name=txt(b,39,8,266)
   b.price=txt(b,310,8,137) b.price:SetJustifyH("RIGHT")
   b:SetScript("OnEnter",function(self)
    if self.record and not previewOnly then GameTooltip:SetOwner(self,"ANCHOR_RIGHT") GameTooltip:SetHyperlink(self.record.link) end
   end)
   b:SetScript("OnLeave",function() GameTooltip:Hide() end)
   rows[i]=b
  end
  local prev=button(20,348,39,24,"<",function()page=page-1 draw()end)
  local pages=txt(review,70,354,65)
  local more=button(135,348,39,24,">",function()page=page+1 draw()end)
  local total=txt(review,176,353,302) total:SetJustifyH("RIGHT")
  button(20,390,116,35,"Cancel",function()review:Hide()end)
  local confirm=button(218,390,260,35,"Sell checked stacks",function()
   if previewOnly or busy or not valid(seq) then return end
   local n,_,approved=totals(inventoryList(),selected)
   if n==0 then draw() return end
   review:Hide()
   sell(seq,approved)
  end,true)
  draw=function()
   local list=previewOnly or inventoryList()
   local max=math.max(1,math.ceil(#list/8))
   page=math.min(max,math.max(1,page))
   for i,b in ipairs(rows) do
    local r=list[(page-1)*8+i]
    b.record=r b:SetShown(r~=nil)
    if r then
     b.checked=selected[r.g]==r.price
     b.box:SetText(b.checked and "|cff56dfc6[X]|r" or "[  ]")
     b.name:SetText(r.n.." x  "..r.link)
     b.price:SetText(zfMoney(r.price))
    end
   end
   pages:SetText(page.." / "..max)
   prev:SetEnabled(page>1) more:SetEnabled(page<max)
   local n,v=totals(list,selected)
   total:SetText(n.." checked     |cffffd58e"..zfMoney(v).."|r")
   confirm:SetEnabled(not previewOnly and n>0 and valid(seq) and not busy)
   confirm:SetText(previewOnly and "Preview only" or "Sell checked stacks")
  end
 end
 local function showReview(demo)
  if not review then makeReview() end
  previewOnly=demo
  selected={} page=1
  for _,r in ipairs(demo or inventoryList()) do selected[r.g]=r.price end
  draw() review:Show()
 end
 refresh=function()
  if not open or busy then return end
  if not merchant and not next(db.items) then return end
  if not merchant then
   merchant=CreateFrame("Button","ZFSoloMerchant",UIParent)
   merchant:SetPoint("TOPLEFT",MerchantFrame,"BOTTOMLEFT",16,-4)
   merchant:SetClampedToScreen(true)
   merchant:SetFrameStrata("DIALOG")
   merchant:SetSize(306,34)
   merchant:SetNormalFontObject("GameFontHighlight")
   local bg=merchant:CreateTexture(nil,"BACKGROUND")
   bg:SetAllPoints() bg:SetColorTexture(.015,.15,.17,1)
   local hl=merchant:CreateTexture(nil,"HIGHLIGHT")
   hl:SetAllPoints() hl:SetColorTexture(.1,.8,.67,.25)
   merchant:SetScript("OnClick",function()
    if busy or not valid(seq) then return end
    showReview(nil)
   end)
  end
  local n,value=0,0
  scan(function(g,i,b,s)
   if db.items[g] then
    local ok,k,v=pcall(assess,g,i,b,s)
    if ok and k=="vendor" then n=n+1 value=value+v end
   end
  end)
  merchant:SetText(db.pause and "ZF sales paused" or (n>0 and ("Review ZF loot    "..n.." stacks    "..zfMoney(value)) or "No eligible ZF loot"))
  merchant:SetEnabled(n>0 and not db.pause)
  merchant:Show()
  if review and review:IsShown() and not previewOnly then draw() end
 end
 local queued=false
 local function later()
  if queued then return end
  queued=true
  C_Timer.After(.15,function() queued=false fresh() end)
 end
 for _,e in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD","CHAT_MSG_LOOT","BAG_UPDATE_DELAYED","PLAYER_EQUIPMENT_CHANGED","MERCHANT_SHOW","MERCHANT_CLOSED"}) do f:RegisterEvent(e) end
 f:SetScript("OnEvent",function(_,e,msg)
  if e=="PLAYER_ENTERING_WORLD" then
   data()
   ZFSoloLog.zfVendor=ZFSoloLog.zfVendor or {items={},sales={}}
   db=ZFSoloLog.zfVendor
   tracking=select(8,GetInstanceInfo())==209
   known,added,requests,ready={},{},{},false
   if tracking then fresh() end
   for g,r in pairs(db.items) do if time()-(r.at or 0)>604800 then db.items[g]=nil end end
  elseif e=="PLAYER_LEAVING_WORLD" or e=="MERCHANT_CLOSED" then
   open=false seq=seq+1 busy=nil
   if merchant then merchant:Hide() end
   if review then review:Hide() end
   if e=="PLAYER_LEAVING_WORLD" then tracking=false end
  elseif db then
   if e=="MERCHANT_SHOW" then
    seq=seq+1
    open=true busy=nil
    C_Timer.After(1.8,refresh)
    refresh()
   elseif e=="BAG_UPDATE_DELAYED" and open then refresh()
   elseif e=="CHAT_MSG_LOOT" then receipt(msg)
   elseif e=="PLAYER_EQUIPMENT_CHANGED" then rememberEquipment()
   elseif tracking then later() end
  end
 end)
 SLASH_ZFSOLOV1="/zfsvendor"
 SlashCmdList.ZFSOLOV=function(arg)
  if not db then return end
  if arg=="preview" then showReview({{g=1,link="Sample armor",n=1,price=12345},{g=2,link="Sample trinket",n=2,price=3750}}) return end
  if arg=="off" then db.pause=true seq=seq+1 elseif arg=="on" then db.pause=nil end
  if open then refresh() end
  local n,h,v=0,0,0
  scan(function(g,i,b,s)
   if db.items[g] then
    local ok,k,price=pcall(assess,g,i,b,s)
    if ok and k=="vendor" then n=n+1 v=v+price else h=h+1 end
    if arg=="list" then print((i.hyperlink or i.itemID).." x"..i.stackCount.."  "..(ok and k or "hold")) end
   end
  end)
  print("ZF Solo vendor "..(db.pause and "paused" or "click to sell").." | "..n.." stacks, "..zfMoney(v).." | "..h.." held | "..(tracking and ready and "ZF tracking" or "outside ZF"))
  if arg=="sales" then for i,r in ipairs(db.sales) do if i<=10 then print(date("%m/%d %H:%M",r.at).."  "..(r.link or r.id).." x"..r.n.." "..zfMoney(r.copper)) end end end
 end
end

do
-- Map-space landmarks and a simplified entrance run. Single points are bearings.
local entrance={1516,2908,1532,2842,1540,2768,1547,2695,1554,2621,1580,2555,1585,2479,1561,2407,1536,2338,1532,2266,1494,2215,1458,2150,1436,2081,1427,2013,1465,1967,1536,1973,1608,1968,1581,1906,1539,1849,1493,1794,1530,1734,1586,1723,1657,1729,1711,1708,1786,1708,1850,1706}
local exit={}
for i=27,1,-2 do exit[#exit+1]=entrance[i] exit[#exit+1]=entrance[i+1] end
local paths={entrance,{1850,1706,1711,1708,1586,1723,1530,1734,1493,1794,1462,1767},
 {1462,1767,1412,1755,1385,1700,1332,1661,1275,1634,1215,1589,1165,1576,1166,1507},
 {1166,1507,1166,1575},{1162,1871},{1158,1871},{850,1947},{850,1947,853,1934,814,1943,774,1943},exit}
local steps={
 {"Antu'sul",8127,"Clear the ravine first. Fight on cleared ground.\nKill wards, then servants before Petrify."},
 {"Theka",7272,"Avoid fresh scarabs. Stop Fevered Plague.\nTransform blocks physical and shadow damage."},
 {"Zum'rah",7271,"Stay clear of graves. Break the summoning ward.\nStop Healing Wave, then Shadow Bolt Volley."},
 {"Wall jump",0,"Mount on the block. Auto-recording.\nDismount midair. Steady on the wall."},
 {"Ruuzlu",7797,"Clear the terrace patrol first. Pull at full health.\nKill Ruuzlu first. Stay above Execute range."},
 {"Chief Ukorz",7267,"Keep distance from Wide Slash. Defend on\nEnrage. Loot both, then drop toward the pool."},
 {"Velratha",7795,"Isolate the patrol before ringing the gong.\nStop heals and volleys. Break the ward."},
 {"Gahz'rilla",7273,"Bring the mallet. Pull under the arch for Slam.\nTop off before Freeze Solid. Stop Icicle."},
 {"Exit",0,"Ride south to the entrance. Check rare spawns.\nLeave the instance before resetting."}
}
local class=select(2,UnitClass("player"))
local tips={
 DRUID={"Bash in Bear Form if ready","Use Wrath through Transform","Use Barkskin before heavy hits"},
 MAGE={"Counterspell the priority cast","Use Frostbolt through Transform","Nova, then Blink to open space"},
 PALADIN={"Stun with Hammer of Justice","Use Holy damage through Transform","Use Divine Shield to recover"},
 WARLOCK={"Spell Lock with a Felhunter","Use fire through Transform","Keep your pet on the pack"},
 HUNTER={"Use Scatter Shot if trained","Use Arcane Shot through Transform","Mend Pet before burst damage"},
 ROGUE={"Kick in melee range","Focus scarabs during Transform","Use Evasion against melee pressure"},
 WARRIOR={"Pummel or Shield Bash if ready","Focus scarabs during Transform","Use Shield Wall with a shield"},
 SHAMAN={"Earth Shock the priority cast","Use lightning through Transform","Slow the pack with Earthbind"},
 PRIEST={"Silence if trained or break sight","Use Smite through Transform","Shield before casting a heal"}
}
local tip=tips[class] or {"Stop casts where possible","Avoid physical and shadow damage","Use a defensive early"}
local clockText,combatCard,headline,detail,tag,vitals,options,rateText
local pulse=0
local dashboard
local frame=CreateFrame("Frame")
local panel,title,note,nav,mark,save,nextBtn,plot,dot
local db,step,live,preview,owned,run,baseline,delta,paused
local last,candidate,air,elapsed,slow=nil,nil,false,0,0
local function label(x,y,w,font)
 local t=panel:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
 t:SetPoint("TOPLEFT",x,-y)
 t:SetWidth(w)
 t:SetJustifyH("LEFT")
 return t
end
local function pos()
 local l=DungeonNavLocator
 if not l or not DungeonNavData or not DungeonNavData[209] or not l.IsRunning() then return end
 local x,y,z,face,age,_,err=l.Shown()
 if not x or age>1.5 or not err or err>6 then return end
 local a,b,c,_,rawAge,_,spread=l.Get()
 local f=(GetPlayerFacing and GetPlayerFacing()) or face
 if not f then return end
 local t=DungeonNavData[209].w2p
 if a and rawAge<.4 and spread<3 then x,y,z,age,err=a,b,c,rawAge,spread end
 return {x=t[1]*x+t[2]*y+t[3],y=t[4]*x+t[5]*y+t[6],z=z,f=f,err=err,age=age,at=GetTime(),mount=IsMounted()}
end
local function nearest(p,x,y)
 local best,bx,by,k=math.huge,p[1],p[2],1
 if #p==2 then return bx,by,math.sqrt((x-bx)^2+(y-by)^2)/2 end
 for i=1,#p-2,2 do
  local ax,ay=p[i],p[i+1]
  local u,v=p[i+2]-ax,p[i+3]-ay
  local t=math.max(0,math.min(1,((x-ax)*u+(y-ay)*v)/math.max(1,u*u+v*v)))
  local a,b=ax+t*u,ay+t*v
  local d=(x-a)^2+(y-b)^2
  if d<=best then best,bx,by,k=d,a,b,i end
 end
 local gap=math.sqrt(best)/2
 local ax,ay=bx,by
 local reach=gap>24 and 0 or math.min(30,20+gap*.8)
 for i=k+2,#p,2 do
  local dx,dy=p[i]-bx,p[i+1]-by
  local dist=math.sqrt(dx*dx+dy*dy)
  if dist>reach then return bx+dx*reach/dist,by+dy*reach/dist,gap,k,ax,ay end
  bx,by=p[i],p[i+1]
  reach=reach-dist
  if dist>8 and i+2<=#p then
   local u,v=p[i+2]-bx,p[i+3]-by
   if u*u+v*v>=64 and dx*u+dy*v<.50*dist*math.sqrt(u*u+v*v) then break end
  end
 end
 return bx,by,gap,k,ax,ay
end
local hud
local bars={}
local function fill(f,r,g,b,a)
 local t=f:CreateTexture(nil,"BACKGROUND")
 t:SetAllPoints()
 t:SetColorTexture(r,g,b,a)
 return t
end
local function combatView()
 local c=CreateFrame("Frame",nil,panel)
 c:SetPoint("TOPLEFT",14,-53)
 c:SetSize(322,166)
 fill(c,.033,.075,.109,1)
 local function line(y,font,r,g,b)
  local t=c:CreateFontString(nil,"OVERLAY",font)
  t:SetPoint("TOPLEFT",14,-y) t:SetWidth(294) t:SetJustifyH("LEFT") t:SetTextColor(r,g,b)
  return t
 end
 tag=line(14,"GameFontHighlightSmall",.38,.93,.81)
 headline=line(40,"GameFontNormalLarge",1,.83,.53)
 detail=line(72,"GameFontHighlight",.89,.94,1)
 panel.resourceText=line(109,"GameFontHighlightSmall",.95,.79,.46)
 panel.resourceText:SetWordWrap(false)
 vitals=line(134,"GameFontHighlight",.65,.85,1)
 c:Hide()
 return c
end
local function anchor(f,key,x,y)
 local a=db[key]
 f:ClearAllPoints()
 if a then x,y=a[1]*UIParent:GetWidth(),a[2]*UIParent:GetHeight() end
 f:SetPoint("CENTER",UIParent,"CENTER",x,y)
end
local function moveable(f,key,x,y)
 f:SetMovable(true)
 f:SetClampedToScreen(true)
 f:EnableMouse(true)
 f:RegisterForDrag("LeftButton")
 anchor(f,key,x,y)
 f:SetScript("OnDragStart",function(self)
  if not InCombatLockdown() then self.moving=true self:StartMoving() end
 end)
 local function finish(self)
  if not self.moving then return end
  self:StopMovingOrSizing()
  self.moving=nil
  local cx,cy=self:GetCenter()
  local w,h=UIParent:GetWidth(),UIParent:GetHeight()
  if cx and cy then db[key]={cx/w-.5,cy/h-.5} end
  anchor(self,key,x,y)
  if self.realign then self.realign() end
 end
 f:SetScript("OnDragStop",finish)
 f:SetScript("OnHide",finish)
end
local function resetLayout()
 db.zfCard=nil db.zfArrow=nil
 if panel then
  anchor(panel,"zfCard",-math.min(490,UIParent:GetWidth()*.29),UIParent:GetHeight()/2-235)
 end
end
local tiles,ink,used={}, {},0
local W,H=322,166
local function buildMap()
 plot=CreateFrame("Frame",nil,panel)
 plot:SetSize(W,H)
 plot:SetPoint("TOPLEFT",14,-53)
 plot:SetClipsChildren(true)
 fill(plot,.035,.068,.09,1)
 hud=CreateFrame("Frame",nil,plot)
 hud:SetAllPoints()
 dot=hud:CreateTexture(nil,"OVERLAY")
 dot:SetTexture("Interface\\Minimap\\MinimapArrow")
 dot:SetSize(40,40)
 dot:SetPoint("CENTER")
 plot.goal=hud:CreateTexture(nil,"ARTWORK")
 plot.goal:SetSize(11,11)
 plot.goal:SetColorTexture(1,.73,.25,1)
 local north=plot:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
 north:SetPoint("TOPRIGHT",-9,-8)
 north:SetTextColor(.98,.98,1)
 north:SetText("N")
 hud:Hide()
end
local function stroke(x,y,u,v,w,layer,r,g,b,a,flow,len)
 if math.max(x,u)<-9 or math.min(x,u)>W+9 or math.max(y,v)<-9 or math.min(y,v)>H+9 or (x-u)^2+(y-v)^2<.01 then return end
 used=used+1
 local slot=ink[used]
 if not slot then slot={} ink[used]=slot end
 local key=flow and "chevron" or layer
 local l=slot[key]
 if not l then l=plot:CreateLine(nil,layer) slot[key]=l end
 if slot.active and slot.active~=l then slot.active:Hide() end
 slot.active=l
 if flow then
  l:SetTexture("Interface\\AddOns\\DungeonNav\\Media\\Art\\RouteArrow","REPEAT","CLAMP")
  l:SetTexCoord(flow/26,(flow+len)/26,0,1)
  l:SetVertexColor(1,1,1,1)
 else
  l:SetVertexColor(1,1,1,1)
  l:SetColorTexture(r,g,b,a)
 end
 l:SetThickness(w)
 l:SetStartPoint("TOPLEFT",plot,x,-y)
 l:SetEndPoint("TOPLEFT",plot,u,-v)
 l:Show()
end
local function terrain(left,top,z)
 local data=DungeonNavData and DungeonNavData[209]
 local n=0
 for _,t in ipairs(data and data.terrain or {}) do
  local size=t[4]*z
  local x,y=(t[2]-left)*z,(t[3]-top)*z
  local a,b,c,d=math.max(0,x),math.max(0,y),math.min(W,x+size),math.min(H,y+size)
  if c-a>.01 and d-b>.01 then
   n=n+1
   local tex=tiles[n] or plot:CreateTexture(nil,"BACKGROUND",nil,1)
   tiles[n]=tex
   tex:SetTexture(t[1])
   tex:SetVertexColor(.46,.53,.62,1)
   tex:SetTexCoord((a-x)/size,(c-x)/size,(b-y)/size,(d-y)/size)
   tex:ClearAllPoints()
   tex:SetPoint("TOPLEFT",plot,a,-b)
   tex:SetSize(c-a,d-b)
   tex:Show()
  end
 end
 for i=n+1,#tiles do tiles[i]:Hide() end
end
local joins,jcount={},0
local function joint(x,y,size,layer,r,g,b)
 if x< -9 or y< -9 or x>W+9 or y>H+9 then return end
 jcount=jcount+1
 local t=joins[jcount]
 if not t then
  t=plot:CreateTexture(nil,layer)
  local m=plot:CreateMaskTexture()
  m:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
  m:SetAllPoints(t)
  t:AddMaskTexture(m)
  joins[jcount]=t
 end
 t:SetDrawLayer(layer)
 t:SetSize(size,size)
 t:SetColorTexture(r,g,b,1)
 t:ClearAllPoints()
 t:SetPoint("CENTER",plot,"TOPLEFT",x,-y)
 t:Show()
end
-- Trim at most two yards from either leg of a bend. Steering keeps the exact source path.
local bends={}
for stageID,path in ipairs(paths) do
 local out={}
 bends[stageID]=out
 local function add(x,y) out[#out+1]=x out[#out+1]=y end
 add(path[1],path[2])
 for i=3,#path-2,2 do
  local x,y=path[i],path[i+1]
  local ax,ay,bx,by=path[i-2]-x,path[i-1]-y,path[i+2]-x,path[i+3]-y
  local la,lb=math.sqrt(ax*ax+ay*ay),math.sqrt(bx*bx+by*by)
  local radius=math.min(4,.36*la,.36*lb)
  if radius>.5 and (ax*bx+ay*by)>-.995*la*lb and (ax*bx+ay*by)<.8*la*lb then
   for n=0,3 do
    local t=n/3
    local a,b=(1-t)^2*radius/la,t*t*radius/lb
    add(x+a*ax+b*bx,y+a*ay+b*by)
   end
  else add(x,y) end
 end
 if #path>2 then add(path[#path-1],path[#path]) end
end
local function clearMap()
 for i=1,jcount do joins[i]:Hide() end
 jcount=0
 for _,t in ipairs(tiles) do t:Hide() end
 for i=1,used do ink[i].active:Hide() end
 used=0
 hud:Hide()
end
local function ribbon(p,tx,ty,gap,k,ax,ay,free,recorded)
 local path=recorded or bends[step]
 local previous=jcount
 jcount=0
 local z=db.zfWide and .38 or 1.05
 local left,top=p.x-W/(2*z),p.y-H/(2*z)
 terrain(left,top,z)
 local old=used
 used=0
 local function px(x,y) return (x-left)*z,(y-top)*z end
 local width=db.zfWide and 7 or 10
 local total,nextChevron=0,0
 local function road(x,y,u,v,before)
  local a,b=px(x,y)
  local c,d=px(u,v)
  local dx,dy=c-a,d-b
  local len=math.sqrt(dx*dx+dy*dy)
  if len<.01 then return end
  local entered=total
  total=total+len
  if before then nextChevron=total+22 end
  if math.max(a,c)<-14 or math.min(a,c)>W+14 or math.max(b,d)<-14 or math.min(b,d)>H+14 then return end
  dx,dy=dx/len,dy/len
  local pad=.55
  local x1,y1,x2,y2=a-dx*pad,b-dy*pad,c+dx*pad,d+dy*pad
  if before then
   stroke(x1,y1,x2,y2,4,"BORDER",.45,.59,.65,1)
   joint(c,d,4,"BORDER",.45,.59,.65)
   return
  end
  stroke(x1,y1,x2,y2,width+4,"BORDER",.015,.085,.11,1)
  stroke(x1,y1,x2,y2,width,"ARTWORK",.035,.82,.69,1)
  joint(a,b,width+4,"BORDER",.015,.085,.11)
  joint(a,b,width,"ARTWORK",.035,.82,.69)
  local interval=db.zfWide and 24 or 30
  local at=math.max(entered,nextChevron)
  at=at+(interval-(at-12)%interval)%interval
  while at<total do
   local mx,my=a+dx*(at-entered),b+dy*(at-entered)
   if mx>7 and mx<W-7 and my>7 and my<H-7 and (mx-W/2)^2+(my-H/2)^2>260 then
    local half=width*.95
    stroke(mx-dx*half,my-dy*half,mx+dx*half,my+dy*half,width,"OVERLAY",1,1,1,1,0,26)
   end
   at=at+interval
  end
 end
 if not free then
  local _,_,_,leg,sx,sy=nearest(path,p.x,p.y)
  for i=1,#path-2,2 do
   local x,y,u,v=path[i],path[i+1],path[i+2],path[i+3]
   if i==leg then
    road(x,y,sx,sy,true)
    road(sx,sy,u,v,false)
   else road(x,y,u,v,i<leg) end
  end
 end
 local gx,gy=px(path[#path-1],path[#path])
 if (free or gap>12) and not InCombatLockdown() then
  gx,gy=px(tx,ty)
  local dx,dy=gx-W/2,gy-H/2
  local length=math.sqrt(dx*dx+dy*dy)
  if length>1 then
   dx,dy=dx/length,dy/length
   for s=16,math.min(length-2,190),13 do
    local e=math.min(length,s+7)
    stroke(W/2+s*dx,H/2+s*dy,W/2+e*dx,H/2+e*dy,4,"OVERLAY",1,.75,.29,1)
   end
  end
 end
 for i=jcount+1,previous do joins[i]:Hide() end
 for i=used+1,old do ink[i].active:Hide() end
 plot.goal:ClearAllPoints()
 plot.goal:SetPoint("CENTER",plot,"TOPLEFT",gx,-gy)
 plot.goal:SetShown(gx>=4 and gy>=4 and gx<=W-4 and gy<=H-4)
 dot:SetRotation(p.f)
 dot:Show()
 hud:Show()
end
local function demo()
 local path=paths[step]
 local i=#path>=12 and 5 or 1
 local p={x=path[i],y=path[i+1],f=0}
 local x,y,g,k,a,b=nearest(path,p.x,p.y)
 ribbon(p,x,y,g,k,a,b,#path==2)
end
local function inventory()
 local t={}
 for slot=1,19 do
  local id=GetInventoryItemID("player",slot)
  if id then t[id]=(t[id] or 0)+1 end
 end
 for bag=0,(NUM_BAG_SLOTS or 4) do
  for slot=1,C_Container.GetContainerNumSlots(bag) do
   local i=C_Container.GetContainerItemInfo(bag,slot)
   if i and i.itemID then t[i.itemID]=(t[i.itemID] or 0)+i.stackCount end
  end
 end
 return t
end
local function tally()
 local v=0
 for id,n in pairs(inventory()) do
  local gain=n-(baseline[id] or 0)
  if gain>0 then v=v+gain*(select(11,C_Item.GetItemInfo(id)) or 0) end
 end
 local current=GetMoney()
 if not current or (current==0 and run.start>0 and v==0) then return end
 delta=(run.baseCash or 0)+current-run.start
 run.raw,run.vendor,run.seconds=delta,v,(run.baseTime or 0)+math.max(1,time()-run.time)
end
local function summary(r)
 if not r then return "No ZF runs logged yet." end
 if r.start and r.start>0 and r.raw==-r.start and r.vendor==0 then return "Incomplete inventory at exit. Earnings unavailable." end
 local sec=r.seconds or 1
 return string.format("%d:%02d   Cash %.2fg   Sold %.2fg   %.1fg/h",math.floor(sec/60),sec%60,(r.raw or 0)/10000,(r.sold or 0)/10000,earned(r)*.36/math.max(1,sec))
end
-- Approximate center of the blocks from the observed position dot (about 5 yd/pixel).
local block={x=912,y=1662}
local function nearBlocks(p)
 return p and (p.x-block.x)^2+(p.y-block.y)^2<70^2
end
-- Landmark cues only. A recording cannot establish world coordinates.
local moonRoute={
 {"Enter the cave in Moonkin. Prep trinket.\nStack adds on boss. Watch healing wards.",
  "Stay on Antu'sul","DoTs, Wrath, paired Starfires, Wrath.\nUse AoE if the pack builds."},
 {"Travel past the scarabs to the brazier.\nAvoid new pulls. Face Theka.",
  "Fight beside the brazier","Keep casting through Transform. Avoid nearby scarabs."},
 {"Stay on the graveyard edge above the pots.\nCast down at Zum'rah. Leave graves shut.",
  "Hold the upper edge","Check line of sight. Cast between wards and heals."},
 {"Mount on the carved block. Auto-recording.\nJump into the seam. Steady on top."},
 {"Follow the seam to the gap in the wall.\nClear both guards by the gong first.",
  "Clear guards, then Ruuzlu","DoT both guards manually. Recover fully before engaging the pair."},
 {"Finish Ukorz on the cleared terrace.\nLoot both. Drop toward the pool.",
  "Wrath and Starfire","Use Starfire while planted. Recover before the final burst."},
 {"Clear the patrol from the pool rim.\nFinish Velratha before the gong."},
 {"Ring the gong with the mallet. Enter pool.\nStay in the water and face Gahz'rilla.",
  "Fight in the pool","Keep DoTs up in the water. Heal before Freeze Solid."},
 {"Exit and reset outside. Check free slots.\nAt lockout, vendor before starting again."}
}
local function moonStage()
 return panel and panel.moonRoute==true and moonRoute[step]
end
-- Optional sightings never advance a boss or take control of targeting.
local rare={names={[10080]="Sandarr Dunereaver",[10081]="Dustwraith",[10082]="Zerillis"}}
function rare.cave(p)
 if InCombatLockdown() or not panel then return end
 local armed=step==1 and p~=nil and p.age<.55 and p.err<=3 and
  (p.x-1850)^2+(p.y-1706)^2<=(panel.cavePull==true and 84 or 72)^2
 if (panel.cavePull==true)~=armed then
  panel.cavePull=armed
  if panel.realign then panel.realign() end
 end
end
local function routeNote()
 if not step or not note then return end
 if type(panel.wallText)=="string" and (step==4 or step==5) then note:SetText(panel.wallText) return end
 if rare.id and step~=4 and step~=5 then
  note:SetText("|cffffcc66Optional rare   /   "..rare.names[rare.id].."|r\n"..rare.source.."   /   Isolate or follow the route.")
  return
 end
 local row=moonStage()
 note:SetText(row and row[1] or steps[step][3])
end
function rare.unit(u)
 if not UnitExists(u) then return end
 local n=UnitName(u)
 if (issecretvalue and issecretvalue(n)) or not n then return end
 for id,name in pairs(rare.names) do
  if n==name then
   local dead=UnitIsDeadOrGhost(u)
   if issecretvalue and issecretvalue(dead) then return end
   return id,dead
  end
 end
end
function rare.check()
 if not live or not run then return end
 local scanner=_G.RARESCANNER_BUTTON
 local id,dead=rare.unit("target")
 if not id and not InCombatLockdown() then
  for i=1,40 do
   local ok,n,d=pcall(rare.unit,"nameplate"..i)
   if ok and n and not d then id=n break end
  end
 end
 local source=id and "Seen" or "Scanner"
 if not id and scanner and scanner:IsShown() then id=tonumber(scanner.entityID) end
 if not rare.names[id] then id=nil end
 if id then
  run.rares=run.rares or {}
  local r=run.rares[id] or {stage=step,at=time()}
  run.rares[id]=r
  if dead then r.dead=true end
  if r.dead then id=nil end
 end
 if rare.id~=id or rare.source~=source then
  rare.id,rare.source=id,source
  if step~=4 and step~=5 then routeNote() end
 end
end
function rare.layout()
 local b=_G.RARESCANNER_BUTTON
 if not b or InCombatLockdown() then return end
 if live and panel:IsShown() then
  if rare.anchor or b:GetNumPoints()~=1 then return end
  local x,y=b:GetCenter()
  local a,c=panel:GetCenter()
  if not x or not a or math.abs(x-a)>380 or math.abs(y-c)>430 then return end
  rare.anchor={b:GetPoint(1)}
  b:ClearAllPoints()
  b:SetPoint("CENTER",UIParent,"CENTER",UIParent:GetWidth()*.15,UIParent:GetHeight()*.22)
 elseif rare.anchor then
  b:ClearAllPoints()
  b:SetPoint(unpack(rare.anchor))
  rare.anchor=nil
 end
end
-- The gate, launch block and landing are distinct. Store only player-confirmed fixes.
local wall={}
local function distance(a,b)
 return math.sqrt((a.x-b.x)^2+(a.y-b.y)^2)/2
end
local function wallHint(phase)
 if wall.phase==phase then return end
 wall.phase=phase
 local hints={
  gate="Ride past scarabs to the barred gate.\nTurn right past the pot into the slot.",
  climb="Climb the carved slab to the higher block.\nWall left, rock right. Auto-recording.",
  launch="Ride down the seam. Jump off the lip.\nDismount in the gap. Hop onto the wall.",
  seam="Hop out of the seam onto the flat top.\nHold still briefly on top. Auto-checking.",
  exit="Remount on top. Drop between the pillars.\nRide between the jars to the two guards."
 }
 panel.wallText=hints[phase]
 note:SetText(panel.wallText)
 if panel.space then
  panel.space:SetText(phase=="exit" and "Field ledger" or (phase=="seam" or phase=="launch") and "Retry" or "Pin gate")
 end
end
local function resetWall()
 wall={} panel.wallText=nil
 candidate,last,air=nil,nil,false
 save:SetText("Save")
 if panel.space then panel.space:SetText("Field ledger") end
end
local function gateOrRetry()
 if not live or step~=4 then return ZFV.toggleDesk() end
 if InCombatLockdown() or IsFalling() then return end
 if wall.phase=="seam" or wall.phase=="launch" then
  local gate=wall.gate
  resetWall() wall.gate=gate wall.passed=true
  wallHint("climb")
  return
 end
 local p=pos()
 if not p or p.age>=.25 or p.err>1.5 or distance(p,block)>85 then
  print("ZF: wait for a stable position at the barred gate.") return
 end
 wall.gate=p wall.passed=true wall.track={p.x,p.y} wall.markedPath=nil
 wallHint("climb")
 print("ZF: gate pinned for this attempt. Landed saves the approach.")
end
local function recordApproach(p,finish)
 local path=wall.track
 if not path or not p or not live or wall.confirmed or wall.crossing then return end
 if p.err>1.5 or p.age>=.25 then return end
 local n=#path
 local ds=(path[n-1]-p.x)^2+(path[n]-p.y)^2
 if ds>24^2 or n>=160 then wall.track=nil return end
 if ds>=16 or (finish and ds>.04) then
  path[n+1]=p.x path[n+2]=p.y
 end
 if finish and #path>=6 then wall.markedPath=path wall.track=nil end
end
local function stage(s)
 step=math.min(9,math.max(1,s))
 if live then run.stage=step end
 if step==4 and panel.routeStage~=4 then resetWall() if live then panel.space:SetText("Pin gate") end end
 if step~=4 and panel.routeStage==4 then
  local landed=step==5 and wall.landing
  resetWall() wall.landing=landed
 elseif step~=4 and step~=5 then wall.landing=nil panel.wallText=nil end
 title:SetText("|cff56dfc6"..string.format("%02d",step).."|r   "..steps[step][1])
 if options then options:SetShown(step~=4) end
 for i,t in ipairs(bars) do
  if i<step then t:SetColorTexture(.08,.54,.49,1)
  elseif i==step then t:SetColorTexture(.28,1,.81,1)
  else t:SetColorTexture(.16,.23,.30,1) end
 end
 local changed=panel.routeStage~=step
 panel.routeStage=step
 routeNote()
 if changed and step~=1 then panel.cavePull=false end
 if changed and panel.realign and not InCombatLockdown() then panel.realign() end
 mark:SetShown(step==4)
 save:SetShown(step==4)
 nextBtn:SetText(step==4 and "Landed" or "Next")
 nav:SetText(preview and "Preview    Drag window to move" or "Finding position...")
 clearMap()
 if preview then demo() end
end
local function precise(p)
 return p and p.age<.25 and p.err<=1.5 and GetTime()-p.at<.16
end
local function capture()
 local p=pos()
 if live and step==4 and precise(p) and not IsFalling() then
  wall.markedPath=nil
  recordApproach(p,true)
  candidate=p
  candidate.manual=true
  wall.passed=true wall.crossing=nil wall.confirmed=nil wallHint("launch")
  save:SetText("Save *")
  print("ZF: manual point pinned for 120s. Mark again to replace it. Save after success.")
 else print("ZF: stand at takeoff in step 4 and wait for a stable fix.") end
end
local function confirm()
 if live and step==4 and candidate and not IsFalling() and GetTime()-candidate.at<120 then
  db.jump=candidate
  db.jumpApproach=wall.markedPath
  if wall.markedPath then db.jumpGate=wall.gate end
  db.jumpLanding=nil db.jumpBackup=nil
  wall.confirmed=true
  save:SetText("Save")
  candidate=nil
  print("ZF: takeoff and facing saved.")
 else print("ZF: no recent stable takeoff. Mark on the block or jump mounted.") end
end
local function button(txt,x,y,w,fn)
 local b=CreateFrame("Button",nil,panel)
 b:SetSize(w,26)
 b:SetPoint("TOPLEFT",x,-y)
 local accent=txt=="Next" or txt=="Save"
 if accent then fill(b,.045,.36,.32,1) else fill(b,.105,.163,.22,1) end
 b:SetNormalFontObject("GameFontHighlight")
 b:SetText(txt)
 local hi=b:CreateTexture(nil,"HIGHLIGHT")
 hi:SetAllPoints()
 hi:SetColorTexture(.35,.95,.87,.18)
 b:SetScript("OnClick",fn)
 return b
end
local function build()
 panel=CreateFrame("Frame","ZFSoloGuide",UIParent)
 panel.updateRouteNote=routeNote
 panel:SetSize(350,354)
 local function syncExtra() if ZFSoloLayout then ZFSoloLayout() end end
 panel:HookScript("OnShow",syncExtra)
 panel:HookScript("OnHide",syncExtra)
 moveable(panel,"zfCard",-math.min(490,UIParent:GetWidth()*.29),UIParent:GetHeight()/2-235)
 fill(panel,.018,.039,.064,.965)
 buildMap()
 for i=1,9 do
  local t=panel:CreateTexture(nil,"ARTWORK")
  t:SetPoint("TOPLEFT",15+(i-1)*36,-12)
  t:SetSize(32,3)
  bars[i]=t
 end
 title=label(15,25,320,"GameFontNormalLarge")
 title:SetTextColor(.94,1,1)
 clockText=label(209,25,126,"GameFontHighlight")
 clockText:SetJustifyH("RIGHT")
 clockText:SetText("ZUL'FARRAK")
 panel.castTip=label(15,300,320,"GameFontHighlightSmall")
 panel.castTip:SetTextColor(1,.82,.52)
 panel.space=button("Field ledger",14,295,119,gateOrRetry)
 panel.space:SetHeight(19)
 rateText=label(140,300,190,"GameFontHighlightSmall")
 rateText:SetJustifyH("RIGHT")
 combatCard=combatView()
 note=label(15,263,320,"GameFontHighlight")
 note:SetSpacing(2)
 note:SetTextColor(.82,.88,.94)
 nav=label(15,227,320,"GameFontHighlight")
 nav:SetTextColor(.32,1,.83)
 local stats=CreateFrame("Button",nil,panel)
 stats:SetSize(118,25) stats:SetPoint("TOPRIGHT",-12,-20)
 stats:SetScript("OnClick",function() dashboard() end)
 button("Back",14,316,49,function() stage(step-1) end)
 nextBtn=button("Next",67,316,62,function()
  if step==4 and live then
   if IsFalling() or InCombatLockdown() then return end
   local p=pos()
   if precise(p) then wall.landing=p end
   if wall.gate and distance(wall.gate,db.jump or candidate or block)>5 and not db.jumpApproach then db.jumpGate=wall.gate end
  end
  if step==4 and live and (not db.jump or (wall.markedPath and candidate and candidate.manual)) and candidate and (candidate.manual or nearBlocks(candidate)) and GetTime()-candidate.at<120 and not IsFalling() then
   confirm()
  end
  stage(step+1)
 end)
 mark=button("Mark",133,316,49,capture)
 save=button("Save",186,316,61,confirm)
 options=button("Controls",133,316,114,function() SlashCmdList.ZFSOLOKEY() end)
 local zoom
 zoom=button(db.zfWide and "Near" or "Far",251,316,41,function()
  db.zfWide=not db.zfWide
  zoom:SetText(db.zfWide and "Near" or "Far")
  if preview then demo() end
 end)
 button("Hide",296,316,41,function() panel:Hide() end)
end

local function wrap(a) return (a+math.pi)%(2*math.pi)-math.pi end
local focus={
 {"Clear the adds","Finish broodlings and servants. Break Earthgrab if rooted. Save a stop for the heal."},
 {"Watch for Transform","Skip fresh scarabs. Stop Fevered Plague."},
 {"Control the graveyard","Keep graves closed. Kill summoned skeletons before they build up."},
 {"Clear combat before jumping","Return to the takeoff block after combat."},
 {"Focus Ruuzlu","Avoid cleaves. Heal early to stay out of Execute range."},
 {"Kite the enrage","Create space for Wide Slash. Defend before the next melee burst."},
 {"Separate the patrol","Stop Healing Wave and Shadow Bolt Volley. Save the gong for after the kill."},
 {"Fight under the arch","Limit Slam fall damage. Heal before Freeze Solid. Stop Icicle when possible."},
 {"Clear the way out","Avoid new packs. Leave combat before mounting."}
}
local priority={["Healing Wave"]=99,["Healing Wave of Antu'sul"]=99,["Flash Heal"]=99,["Shadow Bolt Volley"]=88,["Fevered Plague"]=85,["Icicle"]=70,["Healing Ward"]=96,["Ward of Zum'rah"]=96}
local urgent={["Greater Healing Ward"]={95,"Destroy the healing ward","Switch now to prevent healing on the pack."},["Healing Ward"]={95,"Destroy the healing ward","Switch now to prevent healing on the pack."},["Ward of Zum'rah"]={95,"Destroy the ward","Stop the skeleton spawns before returning to the boss."},["Earthgrab Totem"]={65,"Break Earthgrab","Free yourself before the next wave."},["Servant of Antu'sul"]={78,"Kill the servant","Focus it before Petrify. Keep space behind you."},["Sul'lithuz Broodling"]={60,"Clear the broodlings","Group them on cleared ground and use area damage."}}
local function renderVitals()
 if UnitHealthPercent and CurveConstants then
  if class=="ROGUE" or class=="WARRIOR" then
   vitals:SetFormattedText("Health   %.0f%%",UnitHealthPercent("player",true,CurveConstants.ScaleTo100))
  else
   vitals:SetFormattedText("Health   %.0f%%      Mana   %.0f%%",UnitHealthPercent("player",true,CurveConstants.ScaleTo100),UnitPowerPercent("player",0,true,CurveConstants.ScaleTo100))
  end
 else
  vitals:SetText("Health   "..math.ceil(100*UnitHealth("player")/math.max(1,UnitHealthMax("player"))).."%")
 end
end
local function packCount()
 local count,brood,unclear=0,0,false
 panel.onAntu=false
 if moonStage() and step==1 then
  pcall(function()
   local name=UnitName("target")
   if not (issecretvalue and issecretvalue(name)) and name==steps[1][1] and not UnitIsDeadOrGhost("target") then panel.onAntu=true end
  end)
 end
 -- Count visible plates once. Some clients hide unit comparisons and threat
 -- during combat. In solo play report combat-only sightings as estimates.
 local function read(fn,...)
  if not fn then return nil end
  local ok,v=pcall(fn,...)
  if ok and not (issecretvalue and issecretvalue(v)) then return v end
 end
 local solo=IsInGroup and read(IsInGroup)==false
 local function scan(u)
  if not read(UnitExists,u) or read(UnitIsDeadOrGhost,u)~=false or not read(UnitCanAttack,"player",u) or not read(UnitAffectingCombat,u) then return end
  local name=read(UnitName,u)
  if name=="Greater Healing Ward" or name=="Healing Ward" or name=="Ward of Zum'rah" or name=="Earthgrab Totem" then return end
  local function fighting(who)
   if read(UnitIsUnit,u.."target",who) or read(UnitThreatSituation,who,u)~=nil then return true end
   if UnitDetailedThreatSituation then
    local ok,t,status=pcall(UnitDetailedThreatSituation,who,u)
    local function present(v) return not (issecretvalue and issecretvalue(v)) and v~=nil end
    if ok and (present(status) or present(t)) then return true end
   end
  end
  if not fighting("player") and not (read(UnitExists,"pet") and fighting("pet")) then
   if not solo then return end
   unclear=true
  end
  if name=="Sul'lithuz Broodling" then brood=brood+1 end
  count=count+1
 end
 local seen={}
 local plates=read(C_NamePlate and C_NamePlate.GetNamePlates)
 if type(plates)=="table" then
  for _,plate in ipairs(plates) do
   local u=read(function() return plate.namePlateUnitToken end) or read(function() return plate.UnitFrame.unit end)
   if type(u)=="string" and not seen[u] then seen[u]=true scan(u) end
  end
 end
 if not next(seen) then
  for j=1,40 do scan("nameplate"..j) end
 end
 if count==0 then scan("target") end
 return count,brood,unclear
end
local function observe()
 local score,h,d,advice=0,focus[step][1],focus[step][2],step==2 and tip[2] or tip[3]
 panel.wardSeen=nil panel.wardSelected=false
 panel.onAntu=false
 if moonStage() and step==1 then
  pcall(function()
   local name=UnitName("target")
   if not (issecretvalue and issecretvalue(name)) and name==steps[1][1] and not UnitIsDeadOrGhost("target") then panel.onAntu=true end
  end)
 end
 local function scan(u)
  if not UnitExists(u) or UnitIsDeadOrGhost(u) or not UnitCanAttack("player",u) then return end
  local n=UnitName(u)
  if issecretvalue and issecretvalue(n) then return end
  -- Passive healing wards may have no combat flag or cast bar.
  if n=="Greater Healing Ward" or n=="Healing Ward" or n=="Ward of Zum'rah" then
   panel.wardSeen=n
   if u=="target" then panel.wardSelected=true end
   local cue=urgent[n]
   if score<cue[1] then score,h,d=cue[1],cue[2],cue[3] end
  elseif u~="target" and UnitAffectingCombat and not UnitAffectingCombat(u) then return end
  local v=urgent[n]
  if moonStage() and step==1 and panel.onAntu and (n=="Servant of Antu'sul" or n=="Sul'lithuz Broodling" or n=="Earthgrab Totem") then v=nil end
  if v and score<v[1] then score,h,d=v[1],v[2],v[3] end
  local cast,_,_,_,_,_,_,locked=UnitCastingInfo(u)
  if issecretvalue and issecretvalue(cast) then return end
  if cast and priority[cast] and score<priority[cast] then
   score=priority[cast]
   h=cast
   d=(n or "Enemy")..(locked and "   •   Cannot interrupt" or "   •   Stop this cast")
   advice=locked and tip[3] or tip[1]
  end
 end
 pcall(scan,"target")
 for i=1,40 do pcall(scan,"nameplate"..i) end
 panel.packSize,panel.brood,panel.incomplete=packCount()
 panel.priority=score>=78
 if panel.packCue then
  local cue=panel.packCue(panel.packSize,panel.brood,panel.priority)
  if cue then tag:SetText((panel.packSize>0 and (panel.packSize..(panel.incomplete and " est." or "").." seen") or "Count unknown").."    /    "..cue.."    /    Route "..step) end
 end
 if score>0 then headline:SetText(h) detail:SetText(d) nav:SetText(advice) end
end
local function drawTarget()
 if not UnitExists("target") or UnitIsDeadOrGhost("target") or not UnitCanAttack("player","target") then
  if type(panel.targetLabel)~="string" then return end
  local auto=panel.targetLabel~="Manual"
  headline:SetText(auto and "Next press finds an enemy" or "Choose a living enemy")
  detail:SetText(auto and "Check the new target before continuing." or "Select a hostile target to resume.")
  return
 end
 local n=UnitName("target")
 if n then
  headline:SetText(n)
  if step==1 and panel.cavePull==true then
   detail:SetText("Watch for Greater Healing Ward.\nKill it first, then return to boss.")
  else
   detail:SetText("Face your target. Check for healing wards.\nKeep the main enemy selected.")
  end
  if not (issecretvalue and issecretvalue(n)) and (n==steps[step][1] or n:find(steps[step][1],1,true)) then
   local row=moonStage()
   detail:SetText(row and row[3] or focus[step][2])
  end
 end
end
local function encounter(dt)
 local inFight=InCombatLockdown() and step~=4
 if not inFight and panel.wasFighting==true then routeNote() end
 panel.wasFighting=inFight and true or false
 combatCard:SetShown(inFight and true or false)
 plot:SetShown(not inFight)
 rateText:SetShown(not inFight)
 if panel.space then panel.space:SetShown(not inFight) end
 panel.castTip:SetShown(inFight and true or false)
 if not inFight then if panel.packCue and panel.packSize and type(panel.packSize)=="number" and panel.packSize>0 then panel.packCue(0,0,false) end panel.packSize=0 panel.brood=0 panel.priority=false return end
 pulse=pulse-dt
 if pulse<=0 then
  pulse=.18
  tag:SetText("IN COMBAT     /     ROUTE  "..step.."  OF  9")
  local row=moonStage()
  headline:SetText(row and row[2] or focus[step][1]) detail:SetText(row and row[3] or focus[step][2]) nav:SetText(step==2 and tip[2] or tip[3]) vitals:SetText("")
  pcall(renderVitals)
  pcall(drawTarget)
  local ok,id,dead=pcall(rare.unit,"target")
  if ok and id and not dead then
   headline:SetText("Rare   /   "..rare.names[id])
   detail:SetText("Isolate from patrols. Finish the rare.\nLoot, then resume route "..step..".")
  end
  pcall(observe)
  if panel.dotCard and not panel.priority and not panel.wardSeen and not (ok and id and not dead) and panel.targetLabel~="Ward > Servant" and panel.targetLabel~="Ward of Zum'rah" then
   local safe,text=pcall(panel.dotCard)
   if safe and text then note:SetText(text) end
  elseif type(panel.targetLabel)=="string" and not (ok and id and not dead) then
   note:SetText("|cff56dfc6Targeting    /    "..panel.targetLabel.."|r\n"..(panel.targetLabel=="Ward > Servant" and "Keep tapping. Watch mana and stuns." or panel.targetLabel=="Manual" and "Select your next enemy." or "Check the target before continuing."))
  end
 end
 return true
end
local function guide(p)

 if p.err>3 or p.age>.55 then clearMap() nav:SetText("Waiting for a stronger position fix") return end
 local x,y,gap,k,ax,ay=nearest(paths[step],p.x,p.y)
 local j=step==4 and db.jump
 local approach=step==4 and (p.y>=1550 or p.x<1120 or wall.passed)
 local gate=step==4 and db.jumpGate
 local toGate=false
 if step==4 then
  if candidate and GetTime()-candidate.at>=120 then
   candidate=nil wall.markedPath=nil wall.crossing=nil save:SetText("Save")
  end
  if wall.crossing or wall.confirmed then
   wallHint("seam")
   if wall.confirmed or not wall.attempt then note:SetText("Already on top? Click Landed.\nIf below the wall, remount and retry.") end
   -- Never point back at takeoff during the crossing.
   local dest=db.jumpLanding
   if dest and wall.attempt and not wall.confirmed and distance(dest,p)<22 then
    ribbon(p,dest.x,dest.y,0,nil,nil,nil,true)
    nav:SetText(string.format("Saved landing   /   %.1f yd   /   Checking",distance(p,dest)))
   else
    ribbon(p,p.x,p.y,0,nil,nil,nil,true)
    plot.goal:Hide()
    nav:SetText(wall.attempt and not wall.confirmed and "Flat top   /   Checking height" or "Manual confirmation   /   Landed")
   end
   return
  end
  if gate and distance(p,gate)<5 then wall.passed=true end
  if wall.passed then approach=true end
  local dest=j or block
  local path=db.jumpApproach
  if j and path and not gate and not wall.passed and not wall.gate then
   local _,_,off=nearest(path,p.x,p.y)
   if off<=8 then wall.passed=true approach=true
   elseif approach and distance(p,j)>18 then
    gate={x=path[1],y=path[2]}
   end
  end
  if j and wall.passed and path and #path>=6 and not wall.gate and distance(p,j)>6 and not wall.aligned then
   local tx,ty,off,leg,sx,sy=nearest(path,p.x,p.y)
   if off<=10 then
    ribbon(p,tx,ty,off,leg,sx,sy,false,path)
    local angle=math.deg(wrap(math.atan2(p.x-tx,p.y-ty)-p.f))
    local steer=math.abs(angle)<14 and "Ahead" or (angle>0 and "Left " or "Right ")..math.floor(math.abs(angle)+.5).." deg"
    wallHint("climb")
    nav:SetText(string.format("%s  /  Saved path   %.1f yd to block",steer,distance(p,j)))
    return
   end
  end
  if distance(p,dest)<(j and 6 or 10) then wall.passed=true approach=true wall.aligned=true end
  if not approach then wallHint("gate")
  elseif gate and not wall.passed and distance(p,gate)<distance(p,dest)+10 then
   x,y=gate.x,gate.y toGate=true wallHint("gate")
  else
   x,y=dest.x,dest.y
   local aligned=j and precise(p) and distance(p,j)<=2.5 and math.abs(wrap(j.f-p.f))<.16 and math.abs((p.z or 0)-(j.z or 0))<=5
   wallHint((aligned or candidate and candidate.manual) and "launch" or (wall.passed or distance(p,dest)<18) and "climb" or "gate")
  end
 elseif step==5 and wall.landing then
  if distance(p,wall.landing)<14 then
   wallHint("exit")
   ribbon(p,p.x,p.y,0,nil,nil,nil,true)
   plot.goal:Hide()
   nav:SetText("Through the opening   /   Follow the jars")
   return
  end
  wall.landing=nil panel.wallText=nil routeNote()
 end
 ribbon(p,x,y,gap,k,ax,ay,approach or not k)
 if step~=4 and InCombatLockdown() then
  nav:SetText("In combat    /    Guidance resumes after combat")
  return
 end
 local dx,dy=(x-p.x)/2,(y-p.y)/2
 local d=math.sqrt(dx*dx+dy*dy)
 local turn=wrap(math.atan2(-dx,-dy)-p.f)
 local text=string.format("%.0f yd  %s",d,gap>30 and "Bearing only" or "Next point")
 if step==4 then
  local direction=math.abs(turn)<.24 and "Ahead" or (turn>0 and "Left " or "Right ")..math.floor(math.abs(math.deg(turn))+.5).." deg"
  if not approach then text=direction.."  /  Graveyard exit"
  elseif toGate then text=string.format("%s  /  %s %.1f yd",direction,db.jumpGate and "Gate" or "Join trail",d)
  elseif not j then
   if d<12 or (candidate and candidate.manual) then
    nav:SetText(candidate and candidate.manual and "Marked   /   Jump along the seam" or "Higher block   /   Auto-recording")
    return
   end
   text=string.format("%s  /  Blocks ~%.0f yd",direction,d)
  elseif d<15 then
   if not precise(p) or math.abs((p.z or 0)-(j.z or 0))>5 then nav:SetText("Check height or wait for a better fix.") return end
   turn=wrap(j.f-p.f)
   local along=-dx*math.sin(p.f)-dy*math.cos(p.f)
   local side=dx*math.cos(p.f)-dy*math.sin(p.f)
   text=string.format("%s %.1f yd   %s %.1f yd\n%s %.0f deg   +/- %.1f yd",
      along>=0 and "Fwd" or "Back",math.abs(along),side>=0 and "Right" or "Left",math.abs(side),
      turn>=0 and "Turn L" or "Turn R",math.abs(math.deg(turn)),p.err+j.err)
  else text=string.format("%s  /  Takeoff %.1f yd",direction,d) end
 elseif d<5 and #paths[step]<=2 then
  nav:SetText("At boss area") return
 end
 if d<1.5 and not j then nav:SetText("Near waypoint") return end
 local mode
 if approach then mode="BLOCKS" elseif j then mode=d<15 and "FACE" or "TAKEOFF"
 elseif #paths[step]==2 or gap>15 then mode="BEARING"
 elseif gap>12 then mode="REJOIN" end
 local angle=math.deg(turn)
 local steer=math.abs(angle)<14 and "Straight" or (math.abs(angle)>155 and "Turn around" or (angle>0 and "Left" or "Right")..string.format("  %.0f°",math.abs(angle)))

 if not j and not approach and step~=4 then
  if mode=="BEARING" then text=string.format("%s     /     Bearing only    %.0f yd",steer,d)
  elseif mode=="REJOIN" then text=string.format("%s    /    Rejoin ahead    %.0f yd",steer,d)
  else text=string.format("%s     /     %.1f yd ahead",steer,d) end
 end
 nav:SetText(text)
end
-- Stage 4 is the only place where movement can teach the guide.
-- Retain a short, loop-erased approach. Freeze it at the last grounded fix.
local function ride(p)
 if not precise(p) or not p.mount or distance(p,block)>85 then return end
 local t=wall.ride or {}
 wall.ride=t
 local n=#t
 if n>0 then
  local d=distance(p,t[n])
  if d<1.5 then return end
  if d>10 then t={} wall.ride=t
  else
   for i=n-2,1,-1 do
    if distance(p,t[i])<2 and math.abs((p.z or 0)-(t[i].z or 0))<2 then
     for k=n,i+1,-1 do t[k]=nil end
     break
    end
   end
  end
 end
 if #t>=80 then table.remove(t,1) end
 t[#t+1]=p
end
local function trail(start)
 local points=wall.ride
 if not points or #points<3 or distance(points[#points],start)>10 then return end
 local path={}
 for _,p in ipairs(points) do
  if distance(p,start)<2 then break end
  path[#path+1]=p.x path[#path+1]=p.y
 end
 if #path<4 or distance(points[1],start)<8 then return end
 path[#path+1]=start.x path[#path+1]=start.y
 return path
end
local function abandon()
 wall.crossing=nil wall.attempt=nil wall.departed=nil
 if candidate and not candidate.manual then candidate=nil save:SetText("Save") end
end
local function learnLanding(p,a)
 local start=a.start
 local path=a.path
 -- Preserve manual calibration and the previous good approach for recovery.
 local old=db.jump
 if old and not old.auto then
  if distance(start,old)>4 or math.abs(wrap(start.f-old.f))>.55 then
   wall.landing=p
   stage(5)
   print("ZF: crossing detected. Kept your different manual takeoff.")
   return
  end
  start=old
 end
 if old and db.jumpApproach and distance(start,old)<3 and (not path or #path<#db.jumpApproach*.65 or start.err>old.err+.25) then
  path=db.jumpApproach
  start=old
 end
 if old and not path and distance(start,old)<3 then
  path=db.jumpApproach
  start=old
 end
 if old and old~=start and old.auto and db.jumpApproach and not path then
  wall.landing=p stage(5) return
 end
 db.jumpBackup={jump=old,path=db.jumpApproach,gate=db.jumpGate,landing=db.jumpLanding}
 if path then
  if path~=db.jumpApproach then path[#path-1],path[#path]=start.x,start.y end
  db.jumpApproach=path
  if path==a.path then db.jumpGate=nil end
 elseif start~=old then db.jumpApproach=nil db.jumpGate=nil end
 if start~=old then start.auto=true db.jump=start end
 db.jumpLanding={x=p.x,y=p.y,z=p.z,err=p.err}
 wall.landing=p
 stage(5)
 print(path and "ZF: landing detected. Approach and takeoff saved." or "ZF: landing detected. Takeoff saved.")
end
SLASH_ZFSUNDOJUMP1="/zfsundojump"
SlashCmdList.ZFSUNDOJUMP=function()
 if InCombatLockdown() or not db or not db.jumpBackup then
  print("ZF: no automatic crossing to undo or in combat.") return
 end
 local b=db.jumpBackup
 db.jump,db.jumpApproach,db.jumpGate,db.jumpLanding=b.jump,b.path,b.gate,b.landing
 db.jumpBackup=nil
 if live and step==5 and wall.landing then stage(4)
 elseif live and step==4 then resetWall() end
 print("ZF: previous wall guidance restored.")
end
local function landing(p,falling)
 local a=wall.attempt
 if not a then return end
 local now=GetTime()
 local s=a.start
 local d=distance(s,p)
 if now-a.time>12 or d>22 or (a.prev and (now-a.prev.at>.65 or distance(p,a.prev)>9)) then abandon() return end
 a.prev=p
 if not wall.crossing then
  if now-a.time>2.5 then abandon() end
  return
 end
 if p.mount then abandon() return end
 if falling or not precise(p) or not p.z or not s.z then a.flat=nil return end
 local rise=p.z-s.z
 if rise < -2 or (d<1.5 and now-a.time>2) then abandon() return end
 local progress=(-(p.x-s.x)*math.sin(s.f)-(p.y-s.y)*math.cos(s.f))/2
 local known=db.jumpLanding
 local repeatHit=known and distance(p,known)<2.5 and math.abs(p.z-known.z)<1.25
 -- Require movement away from the launch block and a clean, elevated plateau.
 local minRise=math.max(1.25,1.5*(s.err+p.err))
 if d<3 or progress<1.5 or (rise<minRise and not repeatHit) then a.flat=nil return end
 if not a.flat or math.abs(a.flat.z-p.z)>.65 or distance(p,a.flat)>5 then
  a.flat=p a.samples=1 a.fix=p.at-p.age
  return
 end
 if p.at-p.age>a.fix+.015 then a.samples=a.samples+1 a.fix=p.at-p.age end
 if now-a.flat.at>=.38 and a.samples>=3 then learnLanding(a.flat,a) end
end
local function trackWall(p)
 if step==4 then
  local falling=IsFalling()
  if not live or InCombatLockdown() or (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")) then
   abandon() last=nil air=false wall.ride=nil return
  end
  if not falling then recordApproach(p,false) ride(p) end
  if not wall.confirmed and falling and not air and precise(last) and last.mount and nearBlocks(last) then
   wall.crossing=nil
   wall.attempt={start=last,path=trail(last),time=GetTime(),prev=last}
  end
  if falling and last and last.mount then wall.departed=GetTime() end
  if wall.departed and GetTime()-wall.departed>1.5 then wall.departed=nil end
  if not wall.crossing and not wall.confirmed and falling and not air and precise(last) and nearBlocks(last) and last.mount and (not candidate or not candidate.manual or GetTime()-candidate.at>120) then
   candidate=last
   save:SetText("Save *")
  end
  if not wall.confirmed and wall.attempt and candidate and not p.mount and last and last.mount and (air or falling or wall.departed) and GetTime()-candidate.at<120 and distance(p,candidate)<22 then
   wall.crossing=true
  end
  air=falling
  if not falling then last=p end
  if not wall.confirmed then landing(p,falling) end
 end
end
local function update(_,dt)
 elapsed=elapsed+dt
 slow=slow+dt
 if slow>=1 then
  slow=0
  pcall(rare.layout)
  pcall(rare.check)
  if not InCombatLockdown() then
   tally()
   local kills=DungeonNavCharDB and DungeonNavCharDB.run
   if kills and kills.map==209 and kills.killed then
    while step<9 and step~=4 and kills.killed[steps[step][2]] do stage(step+1) end
   end
  end
  run.last=time()
  run.seconds=(run.baseTime or 0)+math.max(1,time()-run.time)
  local used,_,_,left=capacity()
  clockText:SetText(string.format("|cff98b4c9%d left   |r%02d:%02d",left,math.floor(run.seconds/60),run.seconds%60))
  local val=earned(run)
  rateText:SetText(string.format("|cff98b4c9Cash  %.2fg     %s|r",val/10000,run.seconds>=60 and string.format("%.1fg/h",val*.36/run.seconds) or ""))

  local l=DungeonNavLocator
  if l and not l.IsRunning() and l.Available() and not InCombatLockdown() and not WorldMapFrame:IsShown() then owned=l.Start(209) or owned end
 end
 local fighting=encounter(dt)
 if fighting and step==4 then return end
 if elapsed<(step==4 and .025 or .065) then return end
 elapsed=0
 local p=pos()
 if not p then
  last=nil
  if step==4 then abandon() wall.ride=nil end
  rare.cave(nil)
  if fighting then return end
  clearMap() nav:SetText(DungeonNavLocator and "Locating player..." or "Install Dungeon Maps Navigation")
  return
 end
 if run and p.err<=2 and p.age<.35 then
  local trace=run.trace
  local prev=trace[#trace]
  if #trace<1400 and (not prev or prev[3]~=step or (prev[1]-p.x)^2+(prev[2]-p.y)^2>=100) then
   trace[#trace+1]={math.floor(p.x+.5),math.floor(p.y+.5),step}
  end
 end
 if fighting then return end
 rare.cave(p)
 trackWall(p)
 guide(p)
end
do
 local reset=CreateFrame("Frame")
 reset:RegisterEvent("PLAYER_REGEN_ENABLED")
 reset:SetScript("OnEvent",function() pcall(rare.layout) end)
end
local function stop()
 if panel then resetWall() panel.routeStage=nil panel.cavePull=false rare.id=nil panel:Hide() pcall(rare.layout) end
 frame:SetScript("OnUpdate",nil)
 if owned and DungeonNavLocator and DungeonNavLocator.IsRunning() and select(8,GetInstanceInfo())==209 and not (DungeonNavDB and DungeonNavDB.overlay and DungeonNavDB.overlay.on) then DungeonNavLocator.Stop() end
 if live then
  run.last=time()
  local _,_,_,left=capacity()
  print("ZF  "..summary(run).."    "..left.." entries left")
 end
 live,preview,owned,run,last,candidate,air=nil,nil,nil,nil,nil,nil,false
end
local function inside()
 return select(8,GetInstanceInfo())==209 and not IsInGroup()
end
local function start()
 if not panel then build() end
 if live then panel:Show() return end
 preview=not inside()
 if not preview then
  live=true
  baseline=inventory()
  run=newEntry(db,time(),GetMoney())
  frame:SetScript("OnUpdate",update)
 end
 save:SetText("Save")

 stage(live and run.stage or 1)

 panel:Show()
end
local function sync()
 if not db then return end
 if inside() and not paused then
  if not live then start() end
 elseif live then stop() end
end
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_LEAVING_WORLD")
frame:RegisterEvent("GROUP_ROSTER_UPDATE")
frame:SetScript("OnEvent",function(_,ev)
 if ev=="PLAYER_LEAVING_WORLD" then
  -- Do not read an unloaded character inventory during world transitions.
  if live then run.seconds=(run.baseTime or 0)+math.max(1,time()-run.time) end
  stop()
  paused=nil
 elseif ev=="PLAYER_ENTERING_WORLD" then
  if not UnitClass("player") then return end
  db=data()
  C_Timer.After(1,sync)
 else sync() end
end)
local sheet
local function redraw()
 local d=data()
 local n,wait,resets,left=capacity()
 local since,total,t=0,0,0
 local text={}
 for i,r in ipairs(d.history) do
  if i<=5 then
   total=total+earned(r) t=t+r.seconds since=since+1
   text[#text+1]=string.format("|cff56dfc6#%d|r    %s",r.id,summary(r))
  end
 end
 sheet.cap:SetText(string.format("|cff56dfc6%d left|r    %d/5 used    %d resets    %s",left,n,resets,n>0 and string.format("Next slot in %d:%02d",math.floor(wait/60),wait%60) or "All slots open"))
 sheet.head:SetText(string.format("|cff56dfc6%.2fg|r     %.1fg/h     Recent runs  %d",total/10000,total*.36/math.max(1,t),since))
 sheet.rows:SetText(#text>0 and table.concat(text,"\n\n") or "Enter Zul'Farrak solo to start your first run.")
 sheet.estimate:SetText(string.format("Last loot estimate   %.2fg    •    excluded from cash",d.history[1] and (d.history[1].vendor or 0)/10000 or 0))
end
dashboard=function()
 if not sheet then
  sheet=CreateFrame("Frame","ZFSoloLedger",UIParent)
  sheet:SetSize(492,398) sheet:SetPoint("CENTER") sheet:SetFrameStrata("DIALOG")
  sheet:EnableMouse(true) sheet:Hide()
  fill(sheet,.014,.034,.058,.99)
  table.insert(UISpecialFrames,"ZFSoloLedger")
  local function row(y,font)
   local l=sheet:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
   l:SetPoint("TOPLEFT",22,-y) l:SetWidth(450) l:SetJustifyH("LEFT") return l
  end
  row(20,"GameFontNormalLarge"):SetText("|cff56dfc6ZF|r   |cffffffffRun ledger|r")
  sheet.cap=row(56) sheet.head=row(94,"GameFontNormalLarge") sheet.rows=row(136)
  sheet.estimate=row(296)
  row(327):SetText("|cff9ab4c8Cash includes money changes inside and confirmed ZF sales outside. Hourly rates use time inside. Supply costs, repairs and other sellers are excluded. Entry count is a local estimate.|r")
  local b=CreateFrame("Button",nil,sheet)
  b:SetPoint("TOPRIGHT",-14,-12) b:SetSize(65,28) fill(b,.05,.17,.2,1)
  b:SetNormalFontObject("GameFontHighlight") b:SetText("Close") b:SetScript("OnClick",function() sheet:Hide() end)
  local elapsed=0
  sheet:SetScript("OnUpdate",function(_,dt) elapsed=elapsed+dt if elapsed>1 then elapsed=0 redraw() end end)
 end
 if sheet:IsShown() then sheet:Hide() else redraw() sheet:Show() end
end
local resetWatcher=CreateFrame("Frame")
resetWatcher:RegisterEvent("CHAT_MSG_SYSTEM")
resetWatcher:RegisterEvent("PLAYER_LOGIN")
resetWatcher:SetScript("OnEvent",function(_,e,msg)
 if e=="PLAYER_LOGIN" then
  data()
  C_Timer.After(3,function()
   if not DungeonNavLocator or not DungeonNavData or not DungeonNavData[209] then
    StaticPopupDialogs["ZFSOLO_NAV_MISSING"]={text="Zul'Farrak Solo needs Dungeon Maps Navigation (DungeonNav) for map position and wall calibration. Install or enable it, then reload. Run tracking and controls remain available.",button1=OKAY,timeout=0,whileDead=true,hideOnEscape=true}
    StaticPopup_Show("ZFSOLO_NAV_MISSING")
   end
  end)
  return
 end
 if not msg or not INSTANCE_RESET_SUCCESS or (issecretvalue and issecretvalue(msg)) then return end
 if select(8,GetInstanceInfo())==209 then return end
 if msg==string.format(INSTANCE_RESET_SUCCESS,"Zul'Farrak") then
  confirmReset(data(),time())
  local n,wait,_,left=capacity()
  print("ZF reset confirmed. "..left.." entries left."..(n>=5 and (" Oldest expires in "..math.ceil(wait/60).." min.") or ""))
 end
end)
SLASH_ZFSOLO1="/zfs"
SLASH_ZFSOLO2="/zfswall"
SlashCmdList.ZFSOLO=function(msg)
 if not db then return end
 msg=strtrim(msg or ""):lower()
 if msg=="shop" or msg=="list" then SlashCmdList.ZFSOLOSHOP()
 elseif msg=="menu" or msg=="help" then SlashCmdList.ZFSOLOMENU()
 elseif msg=="icon" then SlashCmdList.ZFSOLOMENU("icon")
 elseif msg=="supplies" then SlashCmdList.ZFSOLOKEY("supplies")
 elseif msg=="full" or msg=="clean" then
  db.fullUI=msg=="full"

  if ZFSoloLayout then ZFSoloLayout() end
 elseif msg=="resetui" then resetLayout()
 elseif msg=="stats" then dashboard()
 elseif msg=="controls" then SlashCmdList.ZFSOLOKEY()
 elseif msg=="off" then paused=true stop()
 elseif msg=="mark" then capture()
 elseif msg=="save" then confirm()
 elseif tonumber(msg) then paused=nil start() stage(math.floor(tonumber(msg)))
 elseif panel and panel:IsShown() then panel:Hide()
 else paused=nil start() end
end
end

do
 local f=CreateFrame("Frame",nil,UIParent,"SecureHandlerBaseTemplate")
 local tiles,opts,menu,active,pot={},nil,nil,false,nil
 local class=select(2,UnitClass("player"))
 local profiles={
 DRUID={"Wrath","Regrowth","Healing Touch","Rejuvenation","Frenzied Regeneration","Barkskin"},
 MAGE={"Frostbolt","Mana Shield","Ice Block","Ice Barrier"},
 PALADIN={"Judgement","Flash of Light","Divine Shield","Holy Light","Lay on Hands"},
 PRIEST={"Smite","Flash Heal","Power Word: Shield","Renew","Greater Heal"},
 SHAMAN={"Lightning Bolt","Lesser Healing Wave","Healing Wave"},
 HUNTER={"Arcane Shot","Mend Pet","Feign Death","Deterrence"},
 WARLOCK={"Shadow Bolt","Drain Life","Death Coil","Demon Armor"},
 WARRIOR={"Heroic Strike","Demoralizing Shout","Shield Wall","Last Stand"},
 ROGUE={"Sinister Strike","Evasion","Vanish","Sprint"}
 }
 local profile=profiles[class]
 local bandages={14530,14529,8545,8544,6451,6450,3531,3530,2581,1251}
 local healing={13446,3928,1710,929,858,118}
 local mana={2455,3385,3827,6149,13443,13444}
 local stones={9421,19012,19013,5510,19010,19011,5509,19008,19009,5511,19006,19007,5512,19004,19005}
 local lists={mana,healing,stones,bandages}
 local titles={"Mana","Health","Stones","Bandages"}
 local function allowed(id)
  return opts.items and opts.items[id]==true
 end
 local supplies={}
 local stock=""
 local function stockOf(list)
  local first,count=nil,0
  for _,id in ipairs(list) do
   local n=C_Item.GetItemCount(id)
   if allowed(id) and n and n>0 then
    local _,_,_,_,lv=C_Item.GetItemInfo(id)
    if lv and lv<=UnitLevel("player") then
     if not first then first=id end
     count=count+n
    end
   end
  end
  return first,count
 end
 local function refreshStock()
  local band,b=stockOf(bandages)
  local heal,h=stockOf(healing)
  supplies={Bandage=band,["Healing potion"]=heal,Healthstone=stockOf(stones)}
  local function count(n)
   return "|cff56dfc6"..n.."|r"
  end
  stock="Bandages  "..count(b,5).."     Healing potions  "..count(h,3)
 end
 local function malletRow()
  if (C_Item.GetItemCount(9240) or 0)>0 then return end
  local function stored(id)
   local ok,v=pcall(C_Item.GetItemCount,id,true)
   return ok and type(v)=="number" and v>0
  end
  local function status(method)
   local fn=C_QuestLog and C_QuestLog[method]
   if not fn then return end
   local ok,v=pcall(fn,2770)
   if ok and not (issecretvalue and issecretvalue(v)) then return v end
  end
  local quest=status("IsQuestFlaggedCompleted") and "Gahz'rilla quest completed." or status("IsOnQuest") and "Gahz'rilla quest active." or "The gong needs a finished mallet."
  local task,where,help="Obtain","0 / 1","Check your bank first. If missing, loot the Sacred Mallet from Qiaga the Keeper at the Altar of Zul in the Hinterlands. Use it at the summit altar of Jintha'Alor."
  if stored(9240) then
   task,where,help="Bring","Bank","Retrieve the finished mallet from your bank before leaving for the gong."
  elseif (C_Item.GetItemCount(9241) or 0)>0 then
   task,where,help="Finish","Sacred","Use your Sacred Mallet at the summit altar of Jintha'Alor in the Hinterlands."
  elseif stored(9241) then
   task,where,help="Finish","Bank","Retrieve the Sacred Mallet from your bank. Use it at the summit altar of Jintha'Alor in the Hinterlands."
  end
  return {id=9240,name="Mallet of Zul'Farrak",task=task,where=where,help=help,quest=quest}
 end
 local function shoppingRows()
  local out={}
  local mallet=malletRow()
  if mallet then out[1]=mallet end
  for k,category in ipairs(lists) do
   for _,id in ipairs(category) do
    local target=opts.minimum and opts.minimum[id] or 0
    if target>0 then
     local n=C_Item.GetItemCount(id) or 0
     if n<target then
      local name=C_Item.GetItemInfo(id) or ("Item "..id)
      table.insert(out,{id=id,name=name,have=n,target=target,need=target-n,stone=k==3})
     end
    end
   end
  end
  return out
 end
 local shopping,showShop,showHub,updateShop,iconButton
 local function shortages()
  local out={}
  for _,r in ipairs(shoppingRows()) do
   out[#out+1]=r.task and (r.task.." "..r.name) or r.name.."  "..r.have.."/"..r.target.."  (+"..r.need..")"
  end
  return out
 end
 local reminder
 local function stockNote()
  if not opts or not opts.minimum then return end
  if updateShop then updateShop() end
  if not reminder then
   reminder=CreateFrame("Button",nil,UIParent)
   reminder:SetSize(350,23)
   reminder:SetFrameStrata("MEDIUM")
   local bg=reminder:CreateTexture(nil,"BACKGROUND")
   bg:SetAllPoints() bg:SetColorTexture(.02,.04,.064,.94)
   reminder.text=reminder:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
   reminder.text:SetPoint("CENTER") reminder.text:SetTextColor(1,.78,.44)
   reminder:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_BOTTOM")
    GameTooltip:SetText("Pack before the next run")
    for _,s in ipairs(shortages()) do GameTooltip:AddLine(s,1,.84,.55) end
    GameTooltip:Show()
   end)
   reminder:SetScript("OnLeave",function() GameTooltip:Hide() end)
   reminder:SetScript("OnClick",function() if not InCombatLockdown() then SlashCmdList.ZFSOLOKEY() end end)
   reminder:Hide()
  end
  local missing=shortages()
  local here=select(8,GetInstanceInfo())==209
  if #missing==0 or IsInGroup() or InCombatLockdown() or not here then reminder:Hide() return end
  if here and (not ZFSoloGuide or not ZFSoloGuide:IsShown()) then reminder:Hide() return end
  local a=here and ZFSoloLog.zfCard
  local x=a and a[1]*UIParent:GetWidth() or -math.min(490,UIParent:GetWidth()*.29)
  local y=a and a[2]*UIParent:GetHeight() or UIParent:GetHeight()/2-235
  reminder:ClearAllPoints()
  reminder:SetPoint("CENTER",UIParent,"CENTER",x,here and y-236 or UIParent:GetHeight()/2-66)
  reminder:SetClampedToScreen(true)
  reminder.text:SetText(missing[1]..(#missing>1 and ("    +"..(#missing-1).." more") or ""))
  reminder:Show()
 end
 local function supply(name)
  return name=="Bandage" or name=="Healing potion" or name=="Healthstone"
 end
 local function validKey(k)
  return type(k)=="string" and (k=="`" or k:match("^[A-Z0-9]$") or k:match("^F[1-9]$") or k:match("^F1[012]$"))
 end
 local function isFree(k)
  return (GetBindingAction(k) or "")=="" and (GetBindingAction(k,true) or "")==""
 end
 local function guarded(text)
  return "/stopmacro [channeling]\n"..text
 end
 local function castAdvice(hp,limit,progress)
  if hp<=limit then return "Rescue now" end
  return progress>=.5 and "Finish cast, then sustain" or "Sustain next"
 end
 local heals={}
 local learned,rankIDs={},{}
 local function refreshBook()
  local book=C_SpellBook
  if not (book and book.GetNumSpellBookSkillLines and Enum and Enum.SpellBookSpellBank) then return end
  local fresh,available,preferred={},{},{}
  for line=1,book.GetNumSpellBookSkillLines() do
   local info=book.GetSpellBookSkillLineInfo(line)
   if info and not info.isOffSpec then
    for i=info.itemIndexOffset+1,info.itemIndexOffset+info.numSpellBookItems do
     local item=book.GetSpellBookItemInfo(i,Enum.SpellBookSpellBank.Player)
     if item and item.spellID and not item.isOffSpec and not item.isPassive and not item.isUnlearned and (not Enum.SpellBookItemType or item.itemType~=Enum.SpellBookItemType.FutureSpell) then
      local name=C_Spell.GetSpellName(item.spellID)
      if name then
       fresh[name]=true
       if available[name] and not preferred[name] then
        local resolved=C_Spell.GetSpellInfo(name)
        preferred[name]=resolved and resolved.spellID
       end
       if available[name]~=preferred[name] or not available[name] then available[name]=item.spellID end
      end
     end
    end
   end
  end
  learned,rankIDs=fresh,available
 end
 local function equipped(slot,kind)
  if not (GetInventoryItemID and C_Item and C_Item.GetItemInfoInstant) then return true end
  local id=GetInventoryItemID("player",slot)
  if not id then return false end
  local _,_,_,loc,_,category,sub=C_Item.GetItemInfoInstant(id)
  if kind=="shield" then return loc=="INVTYPE_SHIELD" end
  return category==2 and sub==15
 end
 local function trained(name)
  if (name=="Shield Slam" or name=="Shield Wall") and not equipped(17,"shield") then return false end
  if name=="Mutilate" and not (equipped(16,"dagger") and equipped(17,"dagger")) then return false end
  if learned[name] then return true end
  if next(learned) then return false end
  if not C_Spell or not C_Spell.GetSpellInfo then return false end
  local info=C_Spell.GetSpellInfo(name)
  if not info then return false end
  if C_SpellBook and C_SpellBook.IsSpellKnown then return C_SpellBook.IsSpellKnown(info.spellID) end
  return IsSpellKnown and IsSpellKnown(info.spellID)
 end
 local targets={
  DRUID={65,30,"Regrowth","Healing Touch"},
  MAGE={70,35,"Ice Barrier","Ice Block"},
  ROGUE={70,40,"Evasion","Healing potion"},
  WARRIOR={65,40,"Last Stand","Healing potion"},
  SHAMAN={65,35,"Lesser Healing Wave","Healing Wave"},
  PALADIN={60,30,"Flash of Light","Divine Shield"},
  HUNTER={70,35,"Deterrence","Healing potion"},
  WARLOCK={75,35,"Drain Life","Healthstone"},
  PRIEST={70,35,"Power Word: Shield","Flash Heal"}
 }
 local pref=targets[class] or {65,35}
 local defaults={hp=pref[1],crit=pref[2],mp=20,heal=1,rescue=2,ward=false,mode=1}

 local function rebuild()
  pcall(refreshBook)
  refreshStock()
  heals={}
  for i=2,#profile do if trained(profile[i]) then table.insert(heals,profile[i]) end end
  for _,k in ipairs({"Bandage","Healing potion","Healthstone"}) do
   if supplies[k] then table.insert(heals,k) end
  end
  if #heals==0 then heals[1]="Unavailable" end
 end
 local function action(name)
  if supply(name) then return supplies[name] and ("/use [@player] item:"..supplies[name]) or "/stopmacro" end
  if name=="Unavailable" then return "/stopmacro" end
  if name=="Mend Pet" then return "/cast [@pet,exists,nodead] Mend Pet" end
  if name=="Drain Life" or name=="Death Coil" then return "/cast [harm,nodead] "..name end
  return "/cast [@player] "..name
 end
 local plans={
 DRUID={
 {"Balance","Moonkin Form","Moonfire|Insect Swarm|Wrath|Starfire|Starfire|Wrath|Starfire|Starfire",65,30,"Regrowth","Healing Touch","ranged","Steady: Wrath, paired Starfires and Wrath before Rejuvenation."},
 {"Restoration","Swiftmend","Moonfire|Wrath|Wrath|Wrath|Wrath",75,40,"Rejuvenation","Regrowth","ranged","Keep mana for healing. Refresh HoTs during movement."},
 {"Feral Cat","Predatory Strikes","Claw|Claw|Claw|Claw|Ferocious Bite",65,35,"Barkskin","Regrowth","melee","Cat Form. Use Shred from behind. Leave form to heal if needed."},
 {"Feral Bear","Frenzied Regeneration","Lacerate|Maul",55,30,"Frenzied Regeneration","Barkskin","melee","Bear Form. Reserve rage for recovery. Swipe only on safe packs."}},
 ROGUE={
 {"Combat","Blade Flurry","Sinister Strike|Slice and Dice|Sinister Strike|Sinister Strike|Sinister Strike|Sinister Strike|Eviscerate",70,40,"Evasion","Healing potion","melee","Use Kick on heals. Bandage only after creating space."},
 {"Assassination","Mutilate","Mutilate|Slice and Dice|Mutilate|Mutilate|Eviscerate",70,40,"Evasion","Healing potion","melee","Check daggers and poisons. Spend early if combo points cap."},
 {"Subtlety","Preparation","Sinister Strike|Sinister Strike|Sinister Strike|Eviscerate",75,45,"Evasion","Healing potion","melee","Open from stealth manually. Use your resets before a second pull."}},
 MAGE={
 {"Frost","Ice Barrier","Frostbolt",70,35,"Ice Barrier","Ice Block","ranged","Use Ice Lance on frozen targets. Create distance before dropping Ice Block."},
 {"Arcane","Arcane Blast","Arcane Blast|Arcane Blast|Arcane Blast|Arcane Missiles",75,40,"Mana Shield","Ice Block","ranged","Watch mana. Use Missile Barrage when available."},
 {"Fire","Combustion","Fireball",75,40,"Mana Shield","Ice Block","ranged","Spend Hot Streak manually. Avoid spreading damage into extra packs."}},
 HUNTER={
 {"Beast Mastery","Bestial Wrath","Serpent Sting|Arcane Shot|Arcane Shot|Arcane Shot",70,35,"Deterrence","Healing potion","bow","Mend Pet separately. Feign Death can end the encounter."},
 {"Marksmanship","Trueshot Aura","Serpent Sting|Aimed Shot|Arcane Shot|Aimed Shot",75,40,"Deterrence","Healing potion","bow","Keep range. Weave shots between Auto Shots. Feign can reset the pull."},
 {"Survival","Strider Kick","Raptor Strike|Strider Kick",65,35,"Deterrence","Healing potion","pet","Melee. Use Mongoose Bite when available. Trap before bandaging."}},
 PRIEST={
 {"Shadow","Shadowform","Shadow Word: Pain|Mind Blast|Mind Flay|Mind Flay|Mind Flay",70,35,"Power Word: Shield","Flash Heal","ranged","Protect channels. Leave Shadowform if necessary to heal."},
 {"Discipline","Power Infusion","Shadow Word: Pain|Smite|Smite|Smite|Smite|Smite",75,40,"Power Word: Shield","Flash Heal","ranged","Shield before pulling. Reserve mana for one emergency heal."},
 {"Holy","Spirit of Redemption","Holy Fire|Smite|Smite|Smite|Smite",75,40,"Renew","Flash Heal","ranged","Open at range and refresh Renew while repositioning."}},
 SHAMAN={
 {"Elemental","Elemental Mastery","Flame Shock|Lightning Bolt|Lightning Bolt|Lightning Bolt|Lightning Bolt",70,40,"Healing Wave","Lesser Healing Wave","ranged","Save Earth Shock for interrupts. Avoid chaining into patrols."},
 {"Enhancement","Stormstrike","Stormstrike|Earth Shock",65,35,"Healing Wave","Lesser Healing Wave","melee","Maintain weapon imbues. Use Maelstrom stacks before they cap."},
 {"Restoration","Mana Tide Totem","Flame Shock|Lightning Bolt|Lightning Bolt|Lightning Bolt",75,45,"Healing Wave","Lesser Healing Wave","ranged","Keep mana for a quick heal. Place totems away from patrols."}},
 PALADIN={
 {"Retribution","Repentance","Holy Strike|Judgement",65,30,"Flash of Light","Divine Shield","melee","Maintain a seal and judge on cooldown. Heal while shielded."},
 {"Protection","Holy Shield","Judgement|Holy Strike",60,30,"Flash of Light","Divine Shield","melee","Maintain Holy Shield. Use Consecration only on isolated packs."},
 {"Holy","Holy Shock","Holy Shock|Judgement|Holy Strike",75,40,"Flash of Light","Divine Shield","melee","Remove Holy Shock from this chain if saving it for recovery."}},
 WARRIOR={
 {"Fury","Bloodthirst","Bloodthirst",65,35,"Last Stand","Healing potion","melee","Spend excess rage on Heroic Strike. Keep a potion approved."},
 {"Arms","Mortal Strike","Mortal Strike",65,35,"Last Stand","Healing potion","melee","Use Overpower after dodges. Save rage for Mortal Strike."},
 {"Protection","Shield Slam","Shield Slam|Sunder Armor",60,30,"Last Stand","Shield Wall","melee","Equip a shield. Prioritize Revenge when available."}},
 WARLOCK={
 {"Affliction","Siphon Life","Corruption|Bane of Agony|Siphon Life|Wrack|Wrack|Wrack",75,35,"Drain Life","Healthstone","ranged","Use drains before tapping. Check Healthstone approval and stock."},
 {"Demonology","Soul Link","Corruption|Bane of Agony|Shadow Bolt|Shadow Bolt|Shadow Bolt|Shadow Bolt",70,35,"Drain Life","Healthstone","ranged","Keep the pet alive and send it first. Tap only when safe."},
 {"Destruction","Conflagrate","Immolate|Incinerate|Incinerate|Incinerate|Conflagrate",75,40,"Death Coil","Healthstone","ranged","Keep Immolate up. Watch for fleeing targets pulling nearby packs."}}
 }
 local group,selected,flow,editor
 local function talentGroup()
  local api=C_SpecializationInfo
  return api and api.GetActiveSpecGroup and api.GetActiveSpecGroup() or 1
 end
 -- Forever talent definition IDs, build 70938. Unknown IDs never count as points.
 local treeByID={}
 for t,ids in ipairs({
  {134219,134220,134221,134222,134223,134224,134225,134226,134227,134228,134229,134230,134231,134232,134233,134234,134384,134385,134386,134387,134388,134389,134390,134391,134392,134393,134394,134395,134396,134397,134398,134422,134423,134424,134425,134426,134427,134428,134429,134430,134431,134432,134434,134435,134436,134437,134438,134815,134816,134818,134819,134820,134822,134824,134825,134828,134829,134830,135234,135239,135240,135241,135242,135243,135244,135245,135246,135247,135248,135250,135251,135252,135253,135269,135272,135328,135329,135330,135331,135332,135333,135334,135335,135336,135337,135338,135339,135340,135341,135342,135343,135345,135364,135365,135366,135367,135368,135369,135370,135371,135372,135373,135374,135375,135376,135378,135379,135380,135440,135441,135442,135443,135444,135445,135447,135448,135449,135450,135451,135452,135453,135454,135455,135456,135472,135473,135475,135476,135478,135479,135480,135481,135482,135483,135485,135486,135487,135488,135489,141974,142590,142598,142599,142604,142623,142624,142625,142628,145958,145961,145962,145964},
  {134201,134202,134203,134204,134205,134206,134207,134208,134209,134210,134211,134212,134213,134214,134215,134216,134217,134218,134399,134400,134401,134402,134403,134404,134405,134406,134407,134408,134409,134410,134411,134412,134413,134414,134415,134416,134417,134462,134463,134464,134465,134466,134467,134469,134470,134471,134472,134473,134474,134476,134477,134478,134827,135150,135151,135152,135153,135155,135157,135158,135159,135161,135162,135163,135164,135238,135249,135254,135256,135257,135258,135260,135262,135263,135265,135266,135267,135268,135270,135271,135289,135311,135312,135313,135314,135315,135316,135317,135318,135319,135320,135321,135322,135323,135324,135325,135326,135327,135381,135382,135383,135384,135385,135386,135387,135388,135389,135390,135391,135392,135393,135394,135396,135397,135421,135422,135423,135424,135425,135426,135427,135428,135429,135430,135431,135432,135433,135434,135435,135436,135437,135438,135439,135457,135458,135459,135461,135462,135463,135464,135465,135466,135468,135469,135470,135484,135508,135509,138268,142601,142603,142622,142626,142627,142630,142631,145370,145859,145863,145965,145966},
  {134185,134186,134187,134188,134189,134190,134191,134192,134193,134194,134195,134196,134197,134198,134199,134200,134370,134371,134372,134373,134374,134375,134376,134377,134378,134379,134380,134381,134382,134383,134418,134419,134446,134448,134449,134450,134451,134452,134453,134454,134455,134456,134457,134458,134459,134460,134461,134826,135222,135223,135224,135226,135227,135228,135229,135230,135231,135232,135233,135235,135236,135237,135273,135275,135276,135277,135278,135279,135280,135281,135282,135283,135284,135285,135286,135287,135290,135291,135292,135293,135294,135295,135296,135297,135298,135299,135300,135301,135302,135304,135305,135306,135307,135308,135309,135310,135347,135348,135349,135350,135351,135353,135354,135355,135356,135358,135359,135360,135361,135362,135363,135405,135406,135407,135408,135409,135410,135411,135412,135413,135414,135415,135416,135417,135418,135419,135420,135490,135492,135493,135494,135495,135496,135497,135498,135499,135500,135501,135502,135503,135505,135506,135507,142597,142600,142602,142605,142606,142607,142618,142619,142634,145864,145960},
 }) do for _,id in ipairs(ids) do treeByID[id]=t end end
 local trees={DRUID={1,3,2},HUNTER={1,2,3},MAGE={2,3,1},PALADIN={3,2,1},
  PRIEST={2,3,1},ROGUE={2,1,3},SHAMAN={1,2,3},WARLOCK={1,2,3},WARRIOR={2,1,3}}
 local function pointPlan()
  local tr=C_Traits
  if not tr then return end
  local config=C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_ClassTalents.GetActiveConfigID()
  if not config and C_SpecializationInfo and C_SpecializationInfo.GetCombatConfigIDForSpecGroup then
   config=C_SpecializationInfo.GetCombatConfigIDForSpecGroup(talentGroup())
  end
  if not config then return end
  local info=tr.GetConfigInfo(config)
  local scores={0,0,0}
  local unknown=0
  for _,tree in ipairs(info.treeIDs) do
   for _,node in ipairs(tr.GetTreeNodes(tree)) do
    local n=tr.GetNodeInfo(config,node)
    local ranks=n and (n.ranksPurchased or n.activeRank or n.currentRank) or 0
    if ranks>0 then
     local id=(n.activeEntry and n.activeEntry.entryID) or (n.entryIDs and n.entryIDs[1])
     local entry=id and tr.GetEntryInfo(config,id)
     local t=entry and treeByID[entry.definitionID]
     if t then scores[t]=scores[t]+ranks else unknown=unknown+ranks end
    end
   end
  end
  for j=1,3 do
   if scores[j]>math.max(scores[j%3+1],scores[(j+1)%3+1])+unknown then return trees[class][j] end
  end
 end
 local detection
 local function infer()
  local ok,detected=pcall(pointPlan)
  if ok and detected then return detected,"talents" end
  local api=C_SpecializationInfo
  if api and api.GetSpecialization and api.GetSpecializationInfo then
   local spec=api.GetSpecialization()
   if spec then
    local _,name=api.GetSpecializationInfo(spec)
    for i,v in ipairs(plans[class]) do if name==v[1] then return i,"spec" end end
   end
  end
  if class=="DRUID" then
   if trained("Moonkin Form") then return 1 end
   if trained("Swiftmend") or trained("Nature's Swiftness") or trained("Tree of Life") then return 2 end
   if trained("Leader of the Pack") or trained("Feral Charge") then return 3 end
   return 2
  end
  for i,v in ipairs(plans[class]) do if trained(v[2]) then return i end end
  return 1
 end
 local function allowedSpells()
  local list,seen={},{}
  for _,v in ipairs(plans[class]) do
   for s in v[3]:gmatch("[^|]+") do if not seen[s] and trained(s) then list[#list+1]=s seen[s]=true end end
  end
  if not seen[profile[1]] and trained(profile[1]) then list[#list+1]=profile[1] end
  return list
 end
 local function prepSteps(i)
  local steps={}
  local function add(s,rule)
   if s and trained(s) then steps[#steps+1]={name=s,rule=rule} end
  end
  if class=="DRUID" then
   add("Rejuvenation","caster")
   if i==1 then add("Moonkin Form","shift")
   elseif i==3 then add("Cat Form","shift")
   elseif i==4 then add(trained("Dire Bear Form") and "Dire Bear Form" or "Bear Form","shift") end
  elseif class=="PRIEST" then
   add("Renew","caster")
   add("Power Word: Shield","self")
   if i==1 then add("Shadowform","shift") end
  elseif class=="PALADIN" and i==2 and GetInventoryItemID and C_Item and C_Item.GetItemInfoInstant then
   local id=GetInventoryItemID("player",17)
   if id and select(4,C_Item.GetItemInfoInstant(id))=="INVTYPE_SHIELD" then add("Holy Shield","self") end
  elseif class=="MAGE" then add("Ice Barrier","self")
  end
  return steps
 end
 local function opener(i)
  local list=prepSteps(i)
  return list[1] and list[1].name
 end
 local function prepLabel(i)
  local out={}
  for _,s in ipairs(prepSteps(i)) do out[#out+1]=s.name end
  return table.concat(out," > ")
 end
 local function dependencies(names)
  local ready={}
  local combo,immolate=false,false
  for _,s in ipairs(names) do
   if s=="Sinister Strike" or s=="Mutilate" or s=="Claw" then combo=true end
   if s=="Immolate" then immolate=true end
   if s=="Eviscerate" or s=="Slice and Dice" or s=="Ferocious Bite" then
    if combo then ready[#ready+1]=s combo=false end
   elseif s=="Conflagrate" then
    if immolate then ready[#ready+1]=s immolate=false end
   else ready[#ready+1]=s end
  end
  return ready
 end
 local function preset(i)
  local v=plans[class][i]
  local a={steps={},hot=opener(i)~=nil,hp=v[4],crit=v[5],first=v[6],last=v[7],mp=25,mode=4,ward=class=="DRUID" and i<=2}
  for s in v[3]:gmatch("[^|]+") do
   if s=="Mutilate" and not trained(s) then s="Sinister Strike" end
   if (s=="Wrack" or s=="Incinerate") and not trained(s) then s="Shadow Bolt" end
   if trained(s) then a.steps[#a.steps+1]=s end
  end
  a.steps=dependencies(a.steps)
  if class=="DRUID" and i==1 and not trained("Starfire") and trained("Wrath") then
   a.steps=trained("Moonfire") and {"Moonfire","Wrath","Wrath","Wrath","Wrath"} or {"Wrath"}
  end
  local compatible=not ((class=="DRUID" and i>=3) or (class=="PRIEST" and i==1) or (class=="HUNTER" and i==3))
  if #a.steps==0 and compatible and trained(profile[1]) then a.steps[1]=profile[1] end
  return a
 end
 local fields={"first","last","hp","crit","mp","ward","mode"}
 local function bindFlow()
  group=talentGroup()
  opts.slots=opts.slots or {}
  opts.builds=opts.builds or {}
  local ok,guess,source=pcall(infer)
  detection=source or "estimate"
  local saved=opts.slots[group]
  selected=source and guess or saved or (ok and guess) or 1
  if class=="DRUID" and selected==3 and saved==4 then selected=4 end
  if not plans[class][selected] then selected=1 end
  flow=opts.builds[selected] or preset(selected)
  if not flow.custom then
   flow.steps=preset(selected).steps
   if flow.hot==nil then flow.hot=opener(selected)~=nil end
  end
  if not opts.flowMigrated then
   if opts.version==25 and class=="DRUID" and selected==1 then
    for _,k in ipairs(fields) do if opts[k]~=nil and k~="mode" then flow[k]=opts[k] end end

    opts.builds[selected]=flow
   end
   opts.flowMigrated=true
  end
  for _,k in ipairs(fields) do opts[k]=flow[k] end
  opts.wardRevision=2
  opts.version=25
 end
 local function remember()
  for _,k in ipairs(fields) do flow[k]=opts[k] end
  opts.builds[selected]=flow
 end
 local function compile(i,a)
  local v=plans[class][i]
  local lines,known,ready={},{},{}
  for _,s in ipairs(allowedSpells()) do known[s]=true end
  for _,s in ipairs(a.steps) do if known[s] then ready[#ready+1]=s end end
  ready=dependencies(ready)
  if #ready==0 then return nil,"Choose a learned attack with its prerequisites." end
  local function add(s) lines[#lines+1]=s end
  local ward=class=="DRUID" and trained("Moonfire") and "Moonfire" or profile[1]
  if a.ward and trained(ward) then
   add("/cast [@mouseover,combat,harm,nodead] "..ward)
   add("/stopmacro [@mouseover,combat,harm,nodead]")
  end
  if v[8]=="melee" or v[8]=="pet" then add("/startattack [harm,nodead]") end
  if v[8]=="bow" or v[8]=="pet" then add("/petattack [harm,nodead]") end
  if v[8]=="bow" and trained("Auto Shot") then add("/cast [harm,nodead] !Auto Shot") end
  if #ready==1 then add("/cast [harm,nodead] "..(ready[1]=="Heroic Strike" and "!" or "")..ready[1])
  else
   add("/castsequence [harm,nodead] reset=6/target/combat "..table.concat(ready,", "))
  end
  local macro=table.concat(lines,"\n")
  if #guarded(macro)>255 then macro=macro:gsub(", ",",") end
  -- Keep the primary sequence independent from the two successful casts on each add.
  -- Never expand a custom single-DoT chain or drop the channel guard for space.
  if class=="DRUID" and i==1 and a.ward and ready[1]=="Moonfire" and ready[2]=="Insect Swarm" then
   local pair="/castsequence [@mouseover,combat,harm,nodead] reset=4 Moonfire,Insect Swarm\n/stopmacro [@mouseover,harm,nodead]\n"..lines[#lines]:gsub(", ",",")
   if #guarded(pair)<=255 then macro=pair end
  end
  if #guarded(macro)>255 then return nil,"Shorten the chain or disable hostile hover." end
  return macro
 end
 -- The combat state swaps only the attack tile. Support tiles have independent macros.
 local function pullMacro(i,a,main)
  if not a.hot or main=="/stopmacro" then return nil end
  local rows={}
  for _,s in ipairs(prepSteps(i)) do
   if s.rule=="shift" then
    rows[#rows+1]="/cast [noform] !"..s.name
   else
    local cond=s.rule=="caster" and "[@player,noform]" or "[@player]"
    rows[#rows+1]="/castsequence "..cond.." reset=combat "..s.name..",null"
   end
  end
  if #rows==0 then return nil end
  local attack=compile(i,{steps=a.steps,ward=false})
  if not attack then return nil end
  -- Combat starts a fresh sequence. Pull with a direct spell so the first
  -- combat press does not immediately overwrite the opening Moonfire.
  if class=="DRUID" and i<=2 and not a.custom and a.steps[1]=="Moonfire"
     and attack:find("Wrath",1,true) and trained("Wrath") then
   attack="/cast [harm,nodead] Wrath"
  end
  -- Delay melee auto-attack until the first actual melee ability.
  attack=attack:gsub("/startattack %[%w+,nodead%]\n","")
  local prefix=table.concat(rows,"\n").."\n"
  local result=prefix..attack:gsub(", ",",")
  if #guarded(result)>255 then
   local first=attack:match("reset=%S+ ([^,]+)") or attack:match("/cast %[[^%]]+%] ([^\n]+)")
   if not first then return nil end
   result=prefix.."/cast [harm,nodead] "..first
  end
  if #guarded(result)<=255 then return result end
 end
 local function returnForm(i)
  for _,s in ipairs(prepSteps(i)) do if s.rule=="shift" then return s.name end end
 end
 local function shiftAction()
  if not flow or flow.reform==false or not RegisterStateDriver then return end
  return returnForm(selected)
 end
 -- Only the secure click handler advances the target pass. It never reads
 -- combat logs, enemy counts, spell costs or health to decide a protected action.
 local targeting={names={priority="Priority",replace="Replace",off="Off"}}
 function targeting.mode()
  return targeting.names[opts.targetMode] and opts.targetMode or "priority"
 end
 function targeting.build(plan)
  if not plan or targeting.mode()=="off" or not RegisterStateDriver then return end
  local prefix="/stopmacro [channeling][nocombat]\n"
  local any=prefix.."/targetenemy [noexists][dead][noharm]\n/cleartarget [dead]"
  if targeting.mode()=="replace" or not ZFSoloGuide then return any end
  local stage=ZFSoloGuide.routeStage
  local cave=stage==1 and ZFSoloGuide.cavePull==true
  if not cave and stage~=3 then return any end
  local ward=cave and "Greater Healing Ward" or "Ward of Zum'rah"
  local pick=prefix
  if cave then
   pick=pick.."/targetexact Servant of Antu'sul\n/targetlasttarget [dead]\n"
  end
  pick=pick.."/targetexact "..ward.."\n/targetlasttarget [dead]"
  if class=="DRUID" and selected<=2 and trained("Moonfire") then
   pick=pick.."\n/castsequence [harm,nodead] reset=target/combat Moonfire,null"
  end
  local seek=prefix.."/cleartarget [dead][help]\n/targetexact "..ward.."\n/cleartarget [dead]\n"
  if cave then seek=seek.."/targetexact [noexists] Servant of Antu'sul\n/cleartarget [dead]\n" end
  seek=seek.."/targetexact [noexists] "..(cave and "Antu'sul" or "Witch Doctor Zum'rah").."\n/targetenemy [dead][noexists]"
  if #seek>255 or #pick>255 then return any end
  return seek,pick,cave and "Ward > Servant" or "Ward of Zum'rah"
 end
 targeting.conditions="[combat,noform,harm,nodead] unshifted; [combat,harm,nodead] fight; [combat] seek; [harm,nodead] pull; ready"
 targeting.click=[[
  if down then self:SetAttribute("zfheld",true)
  elseif self:GetAttribute("zfheld") then
   self:SetAttribute("zfheld",nil)
   return
  end
  local phase=self:GetAttribute("state-zfphase")
  if phase~="fight" and not (phase=="unshifted" and not self:GetAttribute("zfform")) then return end
  local pick=self:GetAttribute("zfpick")
  if pick then
   local scan=self:GetAttribute("zfscan")
   self:SetAttribute("macrotext",scan and pick or self:GetAttribute("zffight"))
   self:SetAttribute("zfscan",not scan)
  end
 ]]
 local combatSwitch=[[
  local field=newstate=="pull" and "zfpull" or newstate=="unshifted" and "zfreturn" or "zffight"
  if newstate=="ready" and self:GetAttribute("zfready") then field="zfready" end
  if newstate=="seek" and self:GetAttribute("zfseek") then field="zfseek" end
  self:SetAttribute("zfscan",false)
  local macro=self:GetAttribute(field)
  if macro then self:SetAttribute("macrotext",macro) end
 ]]
 local function armAttack(b,main,opening,back,plan)
  local fight=guarded(main)
  local form=shiftAction()
  -- A friendly or missing target must never spend a damage step. Let the
  -- player prep safely before acquiring the first enemy.
  local ready
  if plan and opening and class=="DRUID" and selected==1 then
   local prep=opening:match("^(.-)\n/cast %[%s*harm,nodead%] Wrath$")
   if prep then ready=guarded("/stopmacro [combat]\n"..prep) end
  end
  b:SetAttribute("zfready",ready)
  local seek,pick,label=targeting.build(plan)
  if pick and not b.targetWrapped and SecureHandlerWrapScript then
   local ok,result=pcall(SecureHandlerWrapScript,b,"OnClick",b,targeting.click)
   b.targetWrapped=ok and result~=false
  end
  if not b.targetWrapped then pick=nil end
  b:SetAttribute("zfform",form or false)
  b:SetAttribute("zfseek",seek)
  b:SetAttribute("zfpick",pick)
  b:SetAttribute("zfscan",false)
  b:SetAttribute("zfheld",nil)
  b.targetLabel=pick and label or seek and "Replace" or "Manual"
  if ZFSoloGuide then ZFSoloGuide.targetLabel=b.targetLabel end
  b.returnSpell=form
  b:SetAttribute("zfreturn",form and guarded(back or "/cast [combat,noform,harm,nodead] !"..form) or fight)
  b:SetAttribute("zffight",fight)
  b:SetAttribute("zfpull",opening and guarded(opening) or fight)
  b:SetAttribute("macrotext",fight)
  if RegisterStateDriver then
   b:SetAttribute("_onstate-zfphase",combatSwitch)
   if not b.phaseInstalled then
    RegisterStateDriver(b,"zfphase",targeting.conditions)
    b.phaseInstalled=true
   end
   local phase=b:GetAttribute("state-zfphase")
   if phase=="ready" and ready then b:SetAttribute("macrotext",ready)
   elseif phase=="seek" and seek then b:SetAttribute("macrotext",seek)
   elseif phase=="pull" then b:SetAttribute("macrotext",b:GetAttribute("zfpull"))
   elseif phase=="unshifted" then b:SetAttribute("macrotext",b:GetAttribute("zfreturn")) end
  end
 end
 local function recovery(name,rescue)
  local body=action(name)
  local heal=(class=="DRUID" and (name=="Regrowth" or name=="Healing Touch" or name=="Rejuvenation"))
  local holy=(class=="PRIEST" and (name=="Renew" or name=="Flash Heal" or name=="Greater Heal" or name=="Heal"))
  if heal then
   local prefix="/cancelform [form]\n"
   -- Keep recovery deterministic even when defensive cooldowns trigger the GCD.
   return prefix..body
  end
  if holy then return "/cancelaura Shadowform\n"..body end
  return body
 end
 local function settings()
  ZFSoloLog=ZFSoloLog or {}
  ZFSoloLog.fight=ZFSoloLog.fight or {}
  opts=ZFSoloLog.fight
  learned,rankIDs={},{} pcall(refreshBook) bindFlow()

  opts.items=opts.items or {}
  opts.minimum=opts.minimum or {}
  if not opts.packsInitialized then
   if class=="ROGUE" or class=="WARRIOR" then
    opts.minimum[14530]=5 opts.minimum[3928]=3
   elseif class=="WARLOCK" then opts.minimum[9421]=1 end
   opts.packsInitialized=true
  end
  rebuild()
  if not validKey(opts.key) then opts.key="F6" end
  local function resolve(wanted,backup,other)
   for _,s in ipairs({wanted,backup,other,"Healing potion","Bandage","Healthstone"}) do
    for i,n in ipairs(heals) do if s==n then return i end end
   end
   for i,n in ipairs(heals) do if n~="Vanish" and n~="Feign Death" and n~="Mend Pet" and n~="Sprint" and n~="Demon Armor" then return i end end
   if heals[#heals]~="Unavailable" then heals[#heals+1]="Unavailable" end
   return #heals
  end
  local backup=class=="WARRIOR" and "Demoralizing Shout" or (class=="HUNTER" and "Bandage" or pref[4])
  opts.heal=resolve(opts.first,pref[3],backup)
  opts.rescue=resolve(opts.last,pref[4],pref[3])
  for k,v in pairs(defaults) do if opts[k]==nil then opts[k]=v end end
 end
 local function choose()
  if UnitPowerMax("player",0)<=0 then return end
  local best,cost
  for _,id in ipairs(mana) do
   if allowed(id) and C_Item.GetItemCount(id)>0 then
    local name,_,_,_,lv,_,_,_,_,_,price=C_Item.GetItemInfo(id)
    if name and lv and lv<=UnitLevel("player") and price and (not cost or price<cost) then best,cost=id,price end
   end
  end
  return best
 end
 local modes={
  DRUID={"Balance • Eclipse","Wrath • conserve","Wrath only"},
  ROGUE={"Combat • sustained","Short pull • Eviscerate","Builder only"},
  MAGE={"Frost • control","Fire • direct","Frostbolt only"},
  HUNTER={"Pet • Sting and shots","Pet • save mana","Arcane Shot only"},
  PALADIN={"Ret • Holy Strike","Holy Strike only","Judgement only"},
  SHAMAN={"Elemental • Flame Shock","Melee • Flame Shock","Lightning Bolt only"},
  WARLOCK={"Affliction • Wrack","Drain • recovery","Shadow Bolt only"},
  PRIEST={"Shadow • channel","Holy • Smite","Smite only"},
  WARRIOR={"Fury • Bloodthirst","Arms • Mortal Strike","Heroic Strike only"}
 }
 local function attacks()
  if opts.mode==4 then
   local current={steps=flow.steps,ward=opts.ward}
   return compile(selected,current) or (not flow.custom and compile(selected,preset(selected))) or "/stopmacro"
  end
  local lines={}
  local function add(s) lines[#lines+1]=s end
  local function cast(name)
   if trained(name) then add("/cast [harm,nodead] "..name) end
  end
  local function seq(names)
   local ready={}
   for _,n in ipairs(names) do if trained(n) then ready[#ready+1]=n end end
   if #ready>1 then add("/castsequence [harm,nodead] reset=6/target/combat "..table.concat(ready,", "))
   elseif ready[1] then cast(ready[1]) end
  end
  local m=opts.mode or 1
  local spell=class=="DRUID" and trained("Moonfire") and "Moonfire" or profile[1]
  if opts.ward and trained(spell) then
   add("/cast [@mouseover,combat,harm,nodead] "..spell)
   add("/stopmacro [@mouseover,combat,harm,nodead]")
  end
  local first=#lines
  if m==3 and class=="WARRIOR" and trained("Heroic Strike") then add("/cast [harm,nodead] !Heroic Strike")
  elseif m==3 then cast(profile[1])
  elseif class=="DRUID" then
   if selected==2 then seq({"Moonfire","Wrath","Wrath","Wrath","Wrath"})
   elseif m==1 and trained("Starfire") and trained("Wrath") then
    seq({"Moonfire","Insect Swarm","Wrath","Starfire","Starfire","Wrath","Starfire","Starfire"})
   else seq({"Moonfire","Insect Swarm","Wrath","Wrath","Wrath","Wrath"}) end
  elseif class=="ROGUE" then
   local b="Sinister Strike"
   if trained(b) and trained("Eviscerate") then
    if m==1 and trained("Slice and Dice") then
     if opts.ward then seq({b,"Slice and Dice",b,b,"Eviscerate"}) else seq({b,"Slice and Dice",b,b,b,b,b,"Eviscerate"}) end
    else seq({b,b,b,"Eviscerate"}) end
   else cast(b) end
  elseif class=="MAGE" then
   if m==2 and trained("Fireball") then cast("Fireball")
   elseif trained("Frostbolt") then cast("Frostbolt")
   else cast("Fireball") end
  elseif class=="PRIEST" then
   if m==1 and trained("Mind Flay") then seq({"Shadow Word: Pain","Vampiric Embrace","Mind Flay","Mind Flay","Mind Flay","Mind Flay"})
   elseif trained("Smite") then seq({"Shadow Word: Pain","Smite","Smite","Smite","Smite"}) end
  elseif class=="WARLOCK" then
   local filler=m==2 and trained("Drain Life") and "Drain Life" or trained("Wrack") and "Wrack" or "Shadow Bolt"
   if trained(filler) then seq({"Corruption","Bane of Agony","Siphon Life",filler,filler}) end
  elseif class=="HUNTER" then
   add("/petattack [harm,nodead]")
   if trained("Auto Shot") then add("/cast [harm,nodead] !Auto Shot") end
   if m==1 then
    if opts.ward then seq({"Serpent Sting","Arcane Shot"}) else seq({"Serpent Sting","Arcane Shot","Arcane Shot","Arcane Shot"}) end
   end
  elseif class=="SHAMAN" then
   if m==2 then add("/startattack [harm,nodead]") cast("Flame Shock")
   elseif trained("Lightning Bolt") then seq({"Flame Shock","Lightning Bolt","Lightning Bolt","Lightning Bolt","Lightning Bolt"}) end
  elseif class=="WARRIOR" then
   add("/startattack [harm,nodead]")
   if m==2 and trained("Mortal Strike") then cast("Mortal Strike")
   elseif trained("Bloodthirst") then cast("Bloodthirst")
   elseif trained("Mortal Strike") then cast("Mortal Strike")
   elseif trained("Heroic Strike") then add("/cast [harm,nodead] !Heroic Strike") end
  elseif class=="PALADIN" then
   add("/startattack [harm,nodead]")
   if m==1 and trained("Holy Strike") and trained("Judgement") then seq({"Holy Strike","Judgement"})
   elseif trained("Holy Strike") then cast("Holy Strike") else cast("Judgement") end
  end
  if #lines==first then cast(profile[1]) end
  if #lines==first then add("/startattack [harm,nodead]") end
  local macro=table.concat(lines,"\n")
  if #guarded(macro)>255 then macro=macro:gsub(", ",",") end
  return macro
 end
 local packLists={
  DRUID={"Hurricane","Hurricane","","Swipe"},
  MAGE={"Blizzard|Arcane Explosion","Arcane Explosion|Blizzard","Flamestrike|Arcane Explosion"},
  WARRIOR={"Whirlwind|Cleave","Cleave|Whirlwind","Thunder Clap|Cleave"},
  HUNTER={"Multi-Shot|Volley","Multi-Shot|Volley",""},
  WARLOCK={"Rain of Fire","Rain of Fire","Rain of Fire"},
  SHAMAN={"Chain Lightning","Chain Lightning","Chain Lightning"},
  ROGUE={"Blade Flurry","Blade Flurry","Blade Flurry"},
  PRIEST={"Holy Nova","Holy Nova","Holy Nova"},
  PALADIN={"Consecration","Consecration","Consecration"}
 }
 local ground={Hurricane=true,Blizzard=true,Flamestrike=true,Volley=true,["Rain of Fire"]=true}
 local aimed={["Chain Lightning"]=true,["Multi-Shot"]=true,Swipe=true,Cleave=true}
 local function packSpell(index)
  for s in packLists[class][index]:gmatch("[^|]+") do
   if trained(s) and not (class=="PRIEST" and index==1 and s=="Holy Nova") then return s end
  end
 end
 local function packLimit(index)
  return 3
 end
 local function packAction(s)
  if not s then return "/stopmacro" end
  if ground[s] then return "/cast [@player] "..s end
  return "/cast "..(aimed[s] and "[harm,nodead] " or "")..(s=="Cleave" and "!" or "")..s
 end
 local pack,packNow
 local function packCue(n,brood,priority)
  if priority then return false,"Focus priority" end
  if pack and n>=(flow.packAt or packLimit(selected)) then return true,pack end
  if ZFSoloGuide and ZFSoloGuide.cavePull==true and ZFSoloGuide.routeStage==1 then return false,"Watch wards" end
  if n<2 and ZFSoloGuide and ZFSoloGuide.incomplete then return false,"Check pack" end
  if n<2 then return false,"Single" end
  if ZFSoloGuide and ZFSoloGuide.moonRoute==true and ZFSoloGuide.routeStage==1 and ZFSoloGuide.onAntu==true and n>=2 then
   return false,"Boss • stack adds"
  end
  if not pack then return false,"Focus adds" end
  if ZFSoloGuide and ZFSoloGuide.holdSpread and ZFSoloGuide.holdSpread() then return false,"Save mana" end
  return false,class=="DRUID" and selected<=2 and "Spread Moonfire" or "Focus adds"
 end
 local function ownHot()
  local choice=heals[opts.heal]
  local druid=class=="DRUID" and (choice=="Regrowth" or choice=="Rejuvenation")
  if not druid and not (class=="PRIEST" and choice=="Renew") then return end
  if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then return end
  local function plain(v)
   if issecretvalue and issecretvalue(v) then return nil end
   return v
  end
  local now=GetTime()
  local best,untilTime
  for j=1,80 do
   local a=C_UnitAuras.GetAuraDataByIndex("player",j,"HELPFUL|PLAYER")
   if not a then break end
   local name=plain(a.name)
   local source=plain(a.sourceUnit)
   if (not source or source=="player") and (name==choice or (druid and (name=="Regrowth" or name=="Rejuvenation"))) then
    local expires=plain(a.expirationTime)
    if not expires or expires>now then
     if not best or (expires and (not untilTime or expires>untilTime)) then best,untilTime=name,expires end
    end
   end
  end
  if best then return best,untilTime and math.ceil(untilTime-now) end
 end
 local function hotStatus()
  local ok,name,seconds=pcall(ownHot)
  if ok then return name,seconds end
 end
 local function recommend(h,m,hot)
  if h<=opts.crit then return 3 elseif h<=opts.hp and not hot then return 2 elseif m<=opts.mp and pot then return 4 end
  return 1
 end
 local function read(hot)
  local hp=UnitHealthMax("player")
  if hp<=0 or UnitHealth("player")<=0 then return 1 end
  local health=UnitHealth("player")*100/hp
  if health<=opts.crit or (health<=opts.hp and not hot) then return recommend(health,100,hot) end
  local mp=UnitPowerMax("player",0)
  return recommend(health,mp>0 and UnitPower("player",0)*100/mp or 100,hot)
 end
 -- Budgets affect suggestions only. Never change a secure attribute here.
 local budget,refreshAt
 local function plain(v)
  if issecretvalue and issecretvalue(v) then return nil end
  return v
 end
 local function activeSpellID(s)
  local id=rankIDs[s]
  if not id then
   local info=C_Spell.GetSpellInfo(s)
   id=info and plain(info.spellID)
  end
  if id and C_Spell.GetOverrideSpell then
   local ok,replacement=pcall(C_Spell.GetOverrideSpell,id)
   if ok and plain(replacement) and replacement>0 then id=replacement end
  end
  return id
 end
 local function spellCost(s,kind)
  if not s or s=="Unavailable" or supply(s) then return 0 end
  local id=activeSpellID(s)
  if not id or not C_Spell.GetSpellPowerCost then return end
  local rows=plain(C_Spell.GetSpellPowerCost(id))
  if not rows or (issecrettable and issecrettable(rows)) or not rows[1] then return end
  local value,seen,active=0,false,false
  for _,row in ipairs(rows) do
   local power=plain(row.type)
   if power==nil then return end
   if power==kind then
    seen=true
    if issecretvalue and issecretvalue(row.requiredAuraID) then return end
    if row.requiredAuraID and row.requiredAuraID~=0 and plain(row.hasRequiredAura)==nil then return end
    if not row.requiredAuraID or row.requiredAuraID==0 or plain(row.hasRequiredAura) then
     if issecretvalue and issecretvalue(row.costPerSec) then return end
     if (row.costPerSec or 0)>0 then return end
     -- The mana row already reflects client modifiers. Never apply a second discount.
     local n=plain(row.minCost)
     if kind==0 then n=plain(row.cost)
     elseif issecretvalue and issecretvalue(row.minCost) then return
     elseif not n then n=plain(row.cost) end
     if type(n)~="number" or n<0 then return end
     value=math.max(value,n)
     active=true
    end
   end
  end
  if seen and not active then return end
  return value
 end
 -- One native sequence advances on casts, independent of key repeat speed.
 -- No protected action reads health, charges, auras, or cooldowns in combat.
 local cycle
 local function sequencePlan()
  if opts.mode~=4 or flow.custom or opts.sequence=="off" or not RegisterStateDriver then return end
  local function enabled(k)
   if not C_CVar or not C_CVar.GetCVar then return false end
   local ok,v=pcall(C_CVar.GetCVar,k)
   return ok and plain(v)=="1"
  end
  local mode=opts.sequence=="guard" and "guard" or "steady"
  local steps={}
  for _,s in ipairs(flow.steps) do if trained(s) then steps[#steps+1]=s end end
  steps=dependencies(steps)
  if #steps==0 then return end
  local form=shiftAction()
  local heal,why,defense
  local cave=ZFSoloGuide and ZFSoloGuide.routeStage==1 and ZFSoloGuide.cavePull==true and packSpell(selected)
  if class=="DRUID" and selected==1 and trained("Moonkin Form") and not form then cave=nil end
  local combo=class=="ROGUE" or (class=="DRUID" and selected==3)
  local function extend(n,filler)
   if trained(filler) then while #steps<n do steps[#steps+1]=filler end end
  end
  if class=="DRUID" then
   if selected==1 and trained("Wrath") then
    -- Keep the trained Eclipse pair. Two long casts replace three Wraths
    -- so the self-heal remains within reach during continuous casting.
    local stars=0
    for _,spell in ipairs(steps) do if spell=="Starfire" then stars=stars+1 end end
    if stars>=2 then
     local limit=cave and 5 or 6
     if not trained("Insect Swarm") then limit=limit-1 end
     if not trained("Moonfire") then limit=limit-1 end
     while #steps>limit do table.remove(steps) end
    elseif stars==0 then extend(7,"Wrath") end
   elseif selected==2 then extend(6,"Wrath") end
   if selected==4 then
    why="Bear stays armored"
   elseif (selected==3 or (selected==1 and trained("Moonkin Form"))) and not form then
    why="Return form disabled"
   elseif not enabled("autoUnshift") then why="Check Auto Unshift"
   elseif #steps>=4 then heal="Rejuvenation" end
  elseif class=="PRIEST" then
   if selected==1 then why="Keep Shadowform"
   else extend(6,"Smite") heal="Renew" end
  elseif class=="PALADIN" then
   if #steps>=2 then heal="Flash of Light" end
  elseif class=="SHAMAN" then
   if selected~=2 then extend(5,"Lightning Bolt") end
   if #steps>=2 then heal=trained("Lesser Healing Wave") and "Lesser Healing Wave" or "Healing Wave" end
  elseif class=="WARLOCK" then
   heal="Drain Life"
  elseif class=="ROGUE" then
   defense="Evasion"
  elseif class=="MAGE" then
   why=trained("Ice Barrier") and flow.hot and "Barrier on pull" or "No scheduled heal"
  elseif class=="HUNTER" then
   why="Pet attack • no self-heal"
  elseif class=="WARRIOR" then
   why=selected==1 and trained("Bloodthirst") and "Bloodthirst" or "No scheduled heal"
  end
  -- Space out expensive form returns on the entrance pack. Preserve
  -- boss, Guard, talent-limited and custom plans.
  if class=="DRUID" and selected==1 and mode=="steady" and heal and form and
     ZFSoloGuide and ZFSoloGuide.routeStage==1 and not ZFSoloGuide.cavePull and
     #steps==6 and steps[6]=="Wrath" and trained("Wrath") then
   extend(8,"Wrath")
  end
  -- Numbered entrance pulls have a separate rescue key. Reopen on a
  -- fresh target instead of carrying a nearly due form change across kills.
  local trash=opts.numbers and class=="DRUID" and selected==1 and mode=="steady"
   and ZFSoloGuide and ZFSoloGuide.routeStage==1 and not ZFSoloGuide.cavePull
   and form and heal and trained("Moonfire") and trained("Wrath") and trained("Starfire")
  if trash then
   -- The entrance log showed 15s Moonfire and 14s Swarm. Refresh
   -- between the two Eclipse pairs without doubling the form changes.
   steps={}
   for i=1,2 do
    steps[#steps+1]="Moonfire"
    if trained("Insect Swarm") then steps[#steps+1]="Insect Swarm" end
    for _,spell in ipairs({"Wrath","Wrath","Starfire","Starfire"}) do steps[#steps+1]=spell end
   end
  end
  if heal and not trained(heal) then why="Heal not learned" heal=nil end
  if heal and class~="WARLOCK" and not enabled("autoSelfCast") then why="Check Auto Self Cast" heal=nil end
  if heal then
   -- Do not spend a finisher, channel or form shift on a keypress counter.
   if class=="WARLOCK" and steps[#steps]=="Shadow Bolt" then steps[#steps]=heal
   else steps[#steps+1]=heal end
  end
  local v=plans[class][selected]
  local rows={}
  local function add(s) rows[#rows+1]=s end
  if v[8]=="melee" or v[8]=="pet" then add("/startattack [harm,nodead]") end
  if v[8]=="bow" or v[8]=="pet" then add("/petattack [harm,nodead]") end
  if v[8]=="bow" and trained("Auto Shot") then add("/cast [harm,nodead] !Auto Shot") end
  if mode=="guard" and defense and trained(defense) then
   -- Shorten Combat's four-builder finisher by one to fit the defensive opener.
   if selected==1 and #steps==7 and steps[6]=="Sinister Strike" then table.remove(steps,6) end
   add("/castsequence [combat,harm,nodead] reset=combat "..defense..",null")
   why=defense.." on engagement"
  end
  if steps[1]=="Heroic Strike" then return end
  if cave=="Blade Flurry" and mode=="guard" and selected==1 and #steps==6 and steps[5]=="Sinister Strike" then table.remove(steps,5) end
  local list=table.concat(steps,",")
  local reset=trash and "target/combat" or (combo or not heal) and "6/target/combat" or "15/combat"
  add("/castsequence [harm,nodead] reset="..reset.." "..list)
  local macro=table.concat(rows,"\n")
  local canHover=class=="DRUID" and selected<=2 and trained("Moonfire") and not trash
  local named=targeting.mode()=="priority" and RegisterStateDriver and SecureHandlerWrapScript and ZFSoloGuide and
   (ZFSoloGuide.routeStage==3 or (ZFSoloGuide.routeStage==1 and ZFSoloGuide.cavePull==true))
  if canHover and named then
   -- The target pass already tags a new unit. Preserve the independent heal
   -- timer when the boss, ward and servant trade places.
   if steps[1]=="Moonfire" and #steps>2 then
    local once=table.remove(steps,1)
    table.insert(steps,heal and #steps or #steps+1,once)
    list=table.concat(steps,",")
    macro="/castsequence [harm,nodead] reset="..reset.." "..list
   end
  elseif canHover and opts.numbers and opts.spread and selected==1 then
   canHover=false
  elseif canHover and opts.ward then
   macro="/castsequence [@mouseover,combat,harm,nodead] reset=4 Moonfire,null\n"..macro
  end
  if cave then
   local cond=ground[cave] and "@player,combat" or "combat,harm,nodead"
   local first="/castsequence ["..cond.."] reset=combat "..(cave=="Cleave" and "!Cleave" or cave)..",null\n"
   local extra=mode=="guard" and class=="DRUID" and selected==2 and heal and trained("Regrowth") and 9 or 0
   if #guarded(first..macro)+extra>255 then
    -- Omit the redundant melee start when both rogue openers are enabled.
    if class=="ROGUE" then
     first=first:gsub("combat,harm,nodead","combat")
     macro=macro:gsub("/startattack %[%w+,nodead%]\n","")
     macro=macro:gsub("(%[combat),harm,nodead%] reset=combat Evasion","%1] reset=combat Evasion")
    end
   end
   if #guarded(first..macro)+extra<=255 then macro=first..macro else cave=nil end
  end
  if #guarded(macro)>255 then return end
  local info={cave=cave,named=named,canHover=canHover,steps=steps,macro=macro,mode=mode,heal=heal,note=heal or why or "No scheduled heal",list=list}
  if mode=="guard" and class=="DRUID" and heal=="Rejuvenation" and trained("Regrowth") then
   if form then
    info.back="/castsequence [combat,noform,harm,nodead] reset=combat Regrowth,!"..form
    info.note="Rejuvenation + Regrowth"
   elseif selected==2 then
    info.macro=macro..",Regrowth"
    info.list=list..",Regrowth"
    steps[#steps+1]="Regrowth"
    info.note="Rejuvenation + Regrowth"
   end
  end
  if heal and class~="WARLOCK" then
   local function sum()
    local total=0
    for _,s in ipairs(steps) do total=total+spellCost(s,0) end
    if info.back then total=total+spellCost("Regrowth",0) end
    if form then total=total+spellCost(form,0) end
    return total
   end
   local ok,n=pcall(sum)
   if ok and n>0 then info.mana=n end
  end
  return info
 end
 local function costSnapshot()
  local kind=class=="ROGUE" and 3 or class=="WARRIOR" and 1 or 0
  if class=="DRUID" and selected>=3 then kind=selected==3 and 3 or 1 end
  local a={kind=kind,form=shiftAction(),peak=0,minimum=nil,known=true}
  local function cost(s,k)
   local n=spellCost(s,k)
   if not n then a.known=false end
   return n or 0
  end
  a.shift=cost(a.form,0)
  a.reserve=0
  for j,choice in ipairs({heals[opts.heal],heals[opts.rescue]}) do
   a[j+1]=cost(choice,kind)
   local mana=kind==0 and a[j+1] or cost(choice,0)
   a.reserve=math.max(a.reserve,mana)
   a["mana"..j]=mana
  end
  a.rageFloor=(class=="DRUID" and selected==4 and heals[opts.heal]=="Frenzied Regeneration") and a[2] or 0
  a.aoe=cost(packSpell(selected),kind)
  local seen={}
  for _,s in ipairs(flow.steps) do
   if not seen[s] and trained(s) then
    seen[s]=true
    local n=cost(s,kind)
    a.peak=math.max(n,a.peak)
    a.minimum=math.min(n,a.minimum or n)
   end
  end
  a.pre=0
  if flow.hot then
   for _,step in ipairs(prepSteps(selected)) do a.pre=a.pre+cost(step.name,0) end
  end
  return a
 end
 local function costsNow()
  local now=GetTime()
  if not budget or now>=refreshAt then
   budget=costSnapshot()
   refreshAt=now+.6
  end
  return budget
 end
 local function checkPull(hit)
  if not hit.opening or hit:GetAttribute("state-zfphase")~="pull" then return end
  if GetShapeshiftForm and GetShapeshiftForm()>0 then return end
  local a=costsNow()
  if not a.known then return end
  local need=a.pre+a.reserve+(a.kind==0 and a.peak or 0)
  if cycle and cycle.mana then
   need=a.pre+a.reserve+cycle.mana
   if class=="DRUID" and selected<=2 and trained("Wrath") then need=need+(spellCost("Wrath",0) or 0) end
  end
  local mana=plain(UnitPower("player",0))
  if mana and mana<need then return need end
 end
 local function advice(idx,shift)
  if opts.mode~=4 then return idx,"Legacy plan   /   Check resource bar" end
  local a=costsNow()
  local mana=(class~="ROGUE" and class~="WARRIOR") and UnitPower("player",0) or 0
  local current=a.kind==0 and mana or UnitPower("player",a.kind)
  local main=a.kind==3 and "Energy" or a.kind==1 and "Rage" or "Mana"
  if plain(current)==nil or plain(mana)==nil then return idx,"Check resource bar" end
  local line=main.." "..current
  if a.kind==3 then
   local cp=GetComboPoints and GetComboPoints("player","target") or UnitPower("player",4)
   line=line.."   CP "..cp
  end
  local function conserve(msg)
   return (pot and allowed(pot) and C_Item.GetItemCount(pot)>0) and 4 or 0,msg
  end
  if idx==0 then
   if not a.known then return idx,line.."   /   Check spell costs" end
   if a.kind==0 then return idx,line.."   /   Reserve "..(a.reserve+a.shift) end
   return idx,line.."   /   Pool "..((a.minimum or 0)+a.rageFloor)
  end
  if idx==2 or idx==3 then
   local choice=heals[idx==2 and opts.heal or opts.rescue]
   if choice=="Unavailable" then return 0,"No recovery action   /   Check supplies" end
   if supply(choice) and (not supplies[choice] or C_Item.GetItemCount(supplies[choice])==0) then
    return 0,"Empty   /   Use another defense"
   end
   local due=a["mana"..(idx-1)]
   if mana<due then return idx,"Low mana   "..mana.." / "..due.." for recovery" end
   if current<a[idx] then return idx,line.."   /   Need "..a[idx].." for defense" end
   if a.form and due+a.shift>mana then return idx,"Heal first   /   Low mana for return" end
   return idx,line.."   /   "..(idx==3 and "Rescue" or "Sustain")
  end
  if idx==4 then
   if not pot or C_Item.GetItemCount(pot)==0 then return 0,"Mana potion empty" end
   if not shift then return 4,line.."   /   Low mana" end
  end
  if shift and a.form then
   local needed=a.shift+a.reserve
   if mana<needed then return conserve("Hold form   /   Mana "..mana.." of "..needed) end
   if not a.known then return idx,"Check mana   /   Cost unavailable" end
   return 1,"Shift "..a.shift.."   /   Keep "..a.reserve.." mana"
  end
  if not a.known then return idx,line.."   /   Check spell costs" end
  local peak=idx==5 and a.aoe or a.peak
  if a.kind==0 then
   local need=peak+a.reserve+a.shift
   if mana<need then return conserve("Conserve   /   Mana "..mana.." of "..need) end
   return idx,line.."   /   Keep "..(a.reserve+a.shift).." in reserve"
  end
  local floor=(idx==5 and a.aoe or a.minimum or 0)+a.rageFloor
  if current<floor then return 0,line.."   /   Pool to "..floor end
  if class=="DRUID" and mana<a.reserve+a.shift then return idx,line.."   /   Save mana for form" end
  return idx,line.."   /   Peak "..peak
 end
 SLASH_ZFSOLOCOSTS1="/zfscosts"
 SlashCmdList.ZFSOLOCOSTS=function()
  if InCombatLockdown() then print("ZF Solo - check costs outside combat.") return end
  settings()
  budget=nil
  local ok,a=pcall(costSnapshot)
  if not ok then print("ZF Solo - cost data unavailable.") return end
  local names={[0]="mana",[1]="rage",[3]="energy"}
  local plan=sequencePlan()
  if plan and plan.mana then print("Scheduled cycle including return",plan.mana,"mana before regen") end
  print("ZF costs",class,plans[class][selected][1],"group",group,detection)
  if opts.mode~=4 then print("Select a Studio plan for a matching budget.") return end
  local seen={}
  local function show(s)
   if not s or seen[s] or supply(s) or s=="Unavailable" or not trained(s) then return end
   seen[s]=true
   local success,label=pcall(function()
    local parts={}
    for _,kind in ipairs({0,1,3}) do
     local n=spellCost(s,kind)
     if n==nil then return "unavailable or ongoing" end
     if n>0 then parts[#parts+1]=n.." "..names[kind] end
    end
    return "#"..activeSpellID(s).."   "..(#parts>0 and table.concat(parts," + ") or "0 mana/rage/energy reported")
   end)
   print(s,success and label or "unavailable")
  end
  if flow.hot then for _,step in ipairs(prepSteps(selected)) do show(step.name) end end
  show(a.form)
  for _,s in ipairs(flow.steps) do show(s) end
  show(heals[opts.heal]) show(heals[opts.rescue]) show(packSpell(selected))
  if a.known then print("Mana reserve",a.reserve,"Return",a.shift,"Prep",a.pre)
  else print("Partial budget. Some costs are unavailable.") end
 end
 local function castingHint(hot)
  if not active or not ZFSoloGuide or not ZFSoloGuide.castTip then return end
  local tip=ZFSoloGuide.castTip
  local spell,_,_,start,finish=UnitCastingInfo("player")
  local channel=false
  tip:SetText("")
  if issecretvalue and issecretvalue(spell) then tip:SetText(spell) return end
  if not spell then spell,_,_,start,finish=UnitChannelInfo("player") channel=true end
  if spell then tip:SetText(spell) end
  if not spell or not start or not finish or finish<=start then tip:SetText("") return end
  local progress=math.max(0,math.min(1,(GetTime()*1000-start)/(finish-start)))
  local hp=100*UnitHealth("player")/math.max(1,UnitHealthMax("player"))
  local what=channel and "Channel protected" or (hp<=opts.crit and "Rescue now" or (hp<=opts.hp and not hot and castAdvice(hp,opts.crit,progress) or "Casting"))
  tip:SetText(string.format("%s    %d%%    %s",spell,progress*100,what))
 end
 local function buildColor(i,hot)
  if not (C_CurveUtil and C_CurveUtil.CreateColorCurve and Enum.LuaCurveType) then return end
  local curve=C_CurveUtil.CreateColorCurve()
  curve:SetType(Enum.LuaCurveType.Step)
  local dark=CreateColor(.035,.075,.11,1)
  local green=CreateColor(.02,.32,.26,1)
  local red=CreateColor(.76,.09,.08,1)
  local blue=CreateColor(.07,.25,.68,1)
  curve:AddPoint(0,i==3 and red or i==4 and blue or dark)
  if i==2 or i==3 then curve:AddPoint(opts.crit/100+.0001,i==2 and green or dark) end
  if i==1 or i==2 then curve:AddPoint((hot and opts.crit or opts.hp)/100+.0001,i==1 and green or dark) end
  if i==4 then curve:AddPoint(opts.mp/100+.0001,dark) end
  return curve
 end
 local function drawColor(b,i,hot)
  local curve=hot and b.hotCurve or b.curve
  local c
  if i==4 then c=UnitPowerPercent("player",0,true,curve) else c=UnitHealthPercent("player",true,curve) end
  b.bg:SetColorTexture(c:GetRGBA())
 end
 -- Restricted pools may be displayed by a FontString but never compared in Lua.
 local function displayBudget(label,shift,area)
  if opts.mode~=4 then return false end
  local a=costsNow()
  local value=UnitPower("player",a.kind)
  if not (issecretvalue and issecretvalue(value)) then return false end
  local title=a.kind==3 and "Energy" or a.kind==1 and "Rage" or "Mana"
  local suffix="Check spell costs"
  if a.known then
   if a.kind==0 then
    suffix="Reserve "..(a.reserve+a.shift).."   /   "..(shift and "Shift "..a.shift or area and "Pack "..a.aoe or "Peak "..a.peak)
    if cycle and cycle.mana then suffix="Cycle "..cycle.mana.."   /   Reserve "..(a.reserve+a.shift) end
   else
    suffix="Pool "..((area and a.aoe or a.minimum or 0)+a.rageFloor)
    if class=="DRUID" then suffix=suffix.."   /   Keep "..(a.reserve+a.shift).." mana" end
   end
  end
  if a.kind==3 then
   local cp=GetComboPoints and GetComboPoints("player","target") or UnitPower("player",4)
   label:SetFormattedText(title.." %d   CP %d   /   "..suffix,value,cp)
  else
   label:SetFormattedText(title.." %d   /   "..suffix,value)
  end
  return true
 end
 -- Separate, non-interactive text. A health curve can color a warning
 -- even when the value cannot be read by Lua or used for secure actions.
 local function cueCurve(i)
  if not (C_CurveUtil and C_CurveUtil.CreateColorCurve and Enum.LuaCurveType) then return end
  local c=C_CurveUtil.CreateColorCurve()
  c:SetType(Enum.LuaCurveType.Step)
  local clear=CreateColor(1,1,1,0)
  c:AddPoint(0,clear)
  if i==3 then
   c:AddPoint(.000001,CreateColor(1,.23,.15,1))
   c:AddPoint(opts.crit/100+.0001,clear)
  else
   c:AddPoint(opts.crit/100+.0001,CreateColor(.3,1,.7,1))
   c:AddPoint(opts.hp/100+.0001,clear)
  end
  return c
 end
 local function updateCue(b,i,idx,hot)
  local t=b.message
  if not t then return end
  if not InCombatLockdown() or (i==2 and hot) then t:Hide() return end
  if b.messageCurve and UnitHealthPercent then
   local c=UnitHealthPercent("player",true,b.messageCurve)
   t:SetTextColor(c:GetRGBA())
  elseif idx~=i then t:Hide() return
  else t:SetTextColor(1,i==3 and .25 or 1,.35,1) end
  t:Show()
 end
 -- Fixed secure clicks. Only the presentation layer reads health.
 local SOS={buttons={},lines={},curves={},marks={}}
 function SOS:key()
  if self.numbers then return "1" end
  if not opts.useBar then return opts.key end
  if self.slotKey and self.slotKey~="BACKTICK" and self.slotKey~=string.char(96) then return self.slotKey end
  if (GetBindingAction(opts.key) or "")=="" then return opts.key=="`" and "Backtick" or opts.key end
  return "BAR"
 end
 -- Mirror the protected state on the verified slot. Nested clicks can lose the key-down edge.
 function SOS:mount(button,key,slot)
  if key and not key:find("-",1,true) then self.slotKey=key end
  local overlay=self.overlay
  if not overlay then
   overlay=CreateFrame("Button","ZFSoloBarControl",UIParent,"SecureActionButtonTemplate,SecureHandlerStateTemplate")
   self.overlay=overlay
   overlay:SetFrameStrata("HIGH")
   overlay:RegisterForClicks("AnyUp","AnyDown")
   local badge=overlay:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
   badge:SetPoint("BOTTOM",0,4)
   badge:SetShadowOffset(1,-1)
   local bg=overlay:CreateTexture(nil,"BACKGROUND")
   bg:SetPoint("BOTTOMLEFT") bg:SetPoint("BOTTOMRIGHT") bg:SetHeight(17)
   bg:SetColorTexture(.014,.047,.068,.96)
   overlay.badge=badge
   overlay:SetScript("OnEnter",function(btn)
    GameTooltip:SetOwner(btn,"ANCHOR_RIGHT")
    GameTooltip:SetText("ZF Solo")
    GameTooltip:AddLine(self:key().."   /   Rotation",.4,.92,.82)
    if self.shift then GameTooltip:AddLine("Shift   /   Emergency",1,.71,.53) end
    if self.ctrl then GameTooltip:AddLine("Ctrl   /   "..(self.itemName or "Health item"),1,.85,.44) end
    GameTooltip:Show()
   end)
   overlay:SetScript("OnLeave",function() GameTooltip:Hide() end)
  end
  overlay:Hide()
  overlay:ClearAllPoints()
  if overlay.SetParent then overlay:SetParent(button) end
  overlay:SetAllPoints(button)
  overlay.slot=slot
  local source=tiles[1]
  for _,field in ipairs({"zfready","zfseek","zfpick","zfform","zfreturn","zffight","zfpull","macrotext"}) do
   overlay:SetAttribute(field,source:GetAttribute(field))
  end
  overlay:SetAttribute("zfscan",false)
  overlay:SetAttribute("zfheld",nil)
  if not overlay.phaseInstalled and RegisterStateDriver then
   overlay:SetAttribute("_onstate-zfphase",combatSwitch)
   RegisterStateDriver(overlay,"zfphase",targeting.conditions)
   overlay.phaseInstalled=true
  end
  if source.targetWrapped and not overlay.targetWrapped then
   local ok,result=pcall(SecureHandlerWrapScript,overlay,"OnClick",overlay,targeting.click)
   overlay.targetWrapped=ok and result~=false
  end
  overlay:SetAttribute("type","macro")
  for _,prefix in ipairs({"shift-","ctrl-","ctrl-shift-"}) do
   local mod=prefix=="ctrl-" and "CTRL" or "SHIFT"
   local control=self.buttons[mod]
   overlay:SetAttribute(prefix.."type1","macro")
   overlay:SetAttribute(prefix.."macrotext1",control and control:GetAttribute("macrotext") or "/stopmacro")
  end
  overlay:SetScript("PreClick",function()
   if IsShiftKeyDown() then self.SHIFT=GetTime()
   elseif IsControlKeyDown() then self.CTRL=GetTime() end
  end)
  overlay.badge:SetText(self:key())
  overlay:Show()
 end
 function SOS:locate()
  self.slotKey=nil
  if self.overlay then self.overlay:Hide() end
  if not opts.useBar or not GetMacroIndexByName then return end
  local id=GetMacroIndexByName("ZF Solo")
  if not id or id<=0 then return end
  local body=(GetMacroBody(id) or ""):gsub("\r",""):gsub("%s+$","")
  if body~=self:barBody() and body~=self:barBody(true) and body~=self:barBody(false) then return end
  local info=GetActionInfo or (C_ActionBar and C_ActionBar.GetActionInfo)
  if not info then return end
  local function match(button,slot)
   if not button or not button:IsVisible() or not slot then return false end
   local kind,action=info(slot)
   return kind=="macro" and action==id
  end
  for slot=1,180 do
   local button=_G["EABButton"..slot]
   if button and button:IsVisible() then
    local actual=button:GetAttribute("action") or button.action or slot
    if match(button,actual) then return self:mount(button,nil,actual) end
   end
  end
  for _,bar in ipairs({{"ActionButton","ACTIONBUTTON"},{"MultiBarBottomLeftButton","MULTIACTIONBAR1BUTTON"},{"MultiBarBottomRightButton","MULTIACTIONBAR2BUTTON"},{"MultiBarRightButton","MULTIACTIONBAR3BUTTON"},{"MultiBarLeftButton","MULTIACTIONBAR4BUTTON"}}) do
   for i=1,12 do
    local button=_G[bar[1]..i]
    if button and match(button,button.action) then return self:mount(button,GetBindingKey(bar[2]..i),button.action) end
   end
  end
 end
 function SOS:barBody(force)
  local down=C_CVar and C_CVar.GetCVar("ActionButtonUseKeyDown")
  if force~=nil then down=force end
  local edge=(down=="1" or down==true) and " LeftButton 1" or ""
  return "/click [mod:shift] ZFSoloSHIFTKey"..edge.."\n/click [mod:ctrl,nomod:shift] ZFSoloCTRLKey"..edge.."\n/click [nomod] ZFSoloKeyTile1"..edge
 end
 function SOS:bar()
  if InCombatLockdown() then return end
  if GetCursorInfo and GetCursorInfo() then print("ZF Solo - clear the cursor first.") return end
  local name,body="ZF Solo",self:barBody()
  local id=GetMacroIndexByName(name)
  if id and id>0 then
   if GetMacroBody(id)~=body then
    print("ZF Solo - existing macro differs. Rename it before trying again.")
    return
   end
  else
   local ok,new=pcall(CreateMacro,name,132337,body,true)
   if not ok or not new or new<=0 then print("ZF Solo - free a character macro slot.") return end
   id=new
  end
  PickupMacro(id)
  opts.useBar=true
  print("ZF Solo - drop on an empty non-paging slot. BAR means its key. Check Shift and Ctrl bindings.")
 end
 function SOS:plan()
  local limits={
   DRUID={45,41,42,28},ROGUE={17,16,15},HUNTER={18,19,17},
   PRIEST={43,38,40},MAGE={26,27,25},WARRIOR={28,29,32},
   PALADIN={34,32,30},WARLOCK={36,35,37},SHAMAN={43,44,39}
  }
  self.limit=limits[class][selected]
  if self.numbers and class=="DRUID" and selected==1 and ZFSoloGuide and ZFSoloGuide.routeStage==1 and not ZFSoloGuide.cavePull then self.limit=55 end
  local lines,steps,names={},{},{}
  self.steps,self.names=steps,names
  local function add(s,conditional)
   if not trained(s) then return false end
   lines[#lines+1]="/cast "..(conditional or "[combat,@player] ")..s
   steps[#steps+1]=s names[s]=true
   return true
  end
  local function heals(...)
   local list={}
   for _,s in ipairs({...}) do
    if trained(s) then
     list[#list+1]=s steps[#steps+1]=s names[s]=true
    end
   end
   if #list>0 then lines[#lines+1]="/castsequence [@player] reset=7/combat "..table.concat(list,",") end
  end
  -- Never put a limited cooldown ahead of a repeatable heal in /castsequence.
  if class=="DRUID" then
   if selected==4 then
    add("Frenzied Regeneration","[combat,form:1] ")
    add("Barkskin")
   else
    lines[1]="/stopattack\n/cancelform [form]"
    add("Nature's Swiftness")
    if self.numbers and trained("Regrowth") then add("Regrowth","[@player] ")
    elseif trained("Regrowth") then heals("Regrowth","Rejuvenation","Regrowth")
    else heals("Healing Touch","Rejuvenation") end
   end
  elseif class=="SHAMAN" then
   add("Nature's Swiftness")
   if selected==3 then heals("Healing Wave","Lesser Healing Wave")
   else heals("Lesser Healing Wave","Healing Wave") end
  elseif class=="PRIEST" then
   lines[1]="/cancelaura Shadowform"
   add("Power Word: Shield")
   if trained("Flash Heal") then heals("Flash Heal","Renew","Flash Heal")
   else heals("Heal","Renew") end
  elseif class=="PALADIN" then
   if not add("Divine Shield") then add("Divine Protection") end
   heals("Flash of Light","Holy Light")
  elseif class=="ROGUE" then
   lines[1]="/stopattack"
   lines[2]="/stopmacro [stealth]"
   add("Vanish","[combat,nostealth] ")
   add("Evasion","[combat,nostealth] ")
   add("Sprint","[combat,nostealth] ")
  elseif class=="HUNTER" then
   lines[1]="/stopattack"
   lines[2]="/petfollow [combat,@pet,exists]"
   add("Feign Death","[combat] !")
   add("Deterrence")
  elseif class=="MAGE" then
   add("Ice Barrier")
   add("Ice Block","[combat] !")
   if #steps==0 then add("Mana Shield") end
  elseif class=="WARRIOR" then
   add("Last Stand")
   if trained("Defensive Stance") and (trained("Shield Wall") or trained("Disarm")) then
    lines[#lines+1]="/cast [combat,nostance:2] Defensive Stance"
    add("Shield Wall","[combat,stance:2] ")
    add("Disarm","[combat,stance:2,harm,nodead] ")
   end
   add("Enraged Regeneration")
   if #steps==0 then add("Hamstring","[combat,harm,nodead] ") end
  elseif class=="WARLOCK" then
   -- Avoid fear effects in crowded packs. Only use a trained defensive cooldown.
   add("Shadow Ward")
   add("Drain Life","[harm,nodead] ")
  end
  local body=table.concat(lines,"\n")
  if #steps==0 or #guarded(body)>255 then return end
  return steps[1],body
 end
 function SOS:bind(mod,body)
  local chord=self.numbers and mod=="SHIFT" and "2" or mod.."-"..opts.key
  if mod=="SPREAD" then chord="4" end
  local free=chord=="2" or mod=="SPREAD" or isFree(chord)
  if not body or (not free and not opts.useBar) then return false end
  local name="ZFSolo"..mod.."Key"
  local b=self.buttons[mod]
  if not b then
   b=CreateFrame("Button",name,UIParent,"SecureActionButtonTemplate")
   b:RegisterForClicks("AnyDown","AnyUp")
   b:SetAttribute("*type*","macro")
   b:SetAttribute("type","macro")
   b:SetScript("PreClick",function() self[mod]=GetTime() end)
   self.buttons[mod]=b
  end
  b:SetAttribute("*macrotext*",guarded(body))
  b:SetAttribute("macrotext",guarded(body))
  if free then SetOverrideBindingClick(f,chord=="2" or mod=="SPREAD",chord,name,"LeftButton") end
  return true
 end
 -- Read-only card. Never select or change a unit from aura data.
 function SOS:dotRow(unit,label)
  if not UnitExists(unit) or UnitIsDeadOrGhost(unit) or not UnitCanAttack("player",unit) then return end
  if unit=="mouseover" and not UnitAffectingCombat(unit) then return "Hover    /    Check aggro first" end
  local mf,is="--","--"
  if not C_UnitAuras or not C_UnitAuras.GetAuraDataByIndex then return end
  for i=1,40 do
   local a=C_UnitAuras.GetAuraDataByIndex(unit,i,"HARMFUL|PLAYER")
   if not a then break end
   local name=plain(a.name)
   if not name then return end
   if name=="Moonfire" or name=="Insect Swarm" then
    local expiry=plain(a.expirationTime)
    local left=expiry and math.ceil(expiry-GetTime())
    local text=not left and "up" or left<=0 and "--" or left.."s"
    if name=="Moonfire" then mf=text else is=text end
   end
  end
  return label.."    /    Moonfire "..mf..(self.swarm and "    Swarm "..is or "")
 end
 function SOS:expiringThorns()
  if not C_UnitAuras or not C_UnitAuras.GetAuraDataByIndex then return end
  for i=1,80 do
   local a=C_UnitAuras.GetAuraDataByIndex("player",i,"HELPFUL")
   if not a then return end
   if plain(a.name)=="Thorns" then
    local expiry=plain(a.expirationTime)
    local left=expiry and math.ceil(expiry-GetTime())
    if left and left>0 and left<=90 then return left end
    return
   end
  end
 end
 function SOS:dotCard()
  local ok,target=pcall(self.dotRow,self,"target","Target")
  local second
  if ZFSoloGuide.holdSpread and ZFSoloGuide.holdSpread() then
   second="Skip spread    /    Reserve mana for Rescue"
  elseif self.spread then
   local safe,row=pcall(self.dotRow,self,"mouseover","Hover")
   second=safe and row or "4    /    Hover an engaged enemy"
  end
  return (ok and target or "Check target debuffs").."\n"..(second or "1    /    Focus current target")
 end
 function SOS:hide()
  for _,t in pairs(self.lines) do t:Hide() end
  for _,t in pairs(self.marks) do t:Hide() if t.bar then t.bar:Hide() end end
 end
 function SOS:arm()
  self:hide()
  self.nextBuffCheck,self.expiring=nil,nil
  self.saved=false
  self.enabled=cycle~=nil
  self.SHIFT,self.CTRL,self.untilTime,self.used=nil,nil,nil,nil
  self.curves={}
  self.manaChecked,self.manaCurve=nil,nil
  if not self.enabled then self.shift=false self.ctrl=false return end
  local spell,body=self:plan()
  self.spell=spell
  self.escape=nil self.blockedUntil=nil
  self.shift=self:bind("SHIFT",body)
  self.item=supplies.Healthstone or supplies["Healing potion"]
  self.ctrl=self:bind("CTRL",self.item and "/use [@player] item:"..self.item)
  self.count=self.item and C_Item.GetItemCount(self.item)
  self.itemName=self.item and (C_Item.GetItemInfo(self.item) or "Healing item")
  self.high=cycle.heal and self.limit or math.max(self.limit+5,math.min(70,opts.hp))
  self.summary=(self.numbers and "2" or "Shift+"..self:key()).."   "..(self.shift and (table.concat(self.steps," > ").."  "..self.limit.."%") or (spell and "key busy" or "no trained save"))..
   "\nCtrl+"..(self.numbers and opts.key or self:key()).."   "..(self.ctrl and self.itemName or (self.item and "key busy" or "no approved stock"))
  if not self.listener then
   self.listener=CreateFrame("Frame","ZFSoloRescueEvents")
   self.listener:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED","player")
   self.listener:SetScript("OnEvent",function(_,_,unit,cast,id)
    if not active or not self.enabled or not self.SHIFT or GetTime()-self.SHIFT>6 or not plain(id) then return end
    local ok,name=pcall(C_Spell.GetSpellName,id)
    if ok and plain(name) and self.names[name] then
     if self.numbers and self.names.Regrowth and name~="Regrowth" then return end
     self.escape=name=="Vanish" or name=="Feign Death"
     if name=="Ice Block" then self.blockedUntil=GetTime()+10 end
     self.untilTime=GetTime()+5 self.saved=true
    end
   end)
  end
 end
 function SOS:cool(item,spell)
  local start,duration
  if item then
   local fn=C_Item.GetItemCooldown or C_Container.GetItemCooldown or GetItemCooldown
   if not fn then return end
   start,duration=fn(self.item)
  else
   local info=C_Spell.GetSpellCooldown(activeSpellID(spell) or spell)
   if not info then return end
   start,duration=info.startTime,info.duration
  end
  if plain(start) and plain(duration) and duration>2 and start+duration>GetTime() then return true end
 end
 function SOS:line(i,text,lo,hi,r,g,b)
  local t=self.lines[i]
  if not t then
   if not self.banner then
    self.banner=CreateFrame("Frame",nil,UIParent)
    self.banner:SetSize(1,1)
    self.banner:SetFrameStrata("DIALOG")
    self.banner:SetPoint("CENTER",UIParent,"CENTER",0,305)
   end
   t=self.banner:CreateFontString(nil,"OVERLAY","GameFontNormalHuge")
   t:SetPoint("CENTER")
   t:SetShadowOffset(2,-2)
   t:Hide()
   self.lines[i]=t
  end
  local marker=self.marks[i]
  if not marker and tiles[1] then
   marker=tiles[1]:CreateTexture(nil,"OVERLAY")
   marker:SetPoint("BOTTOMLEFT",tiles[1],"BOTTOMLEFT",0,0)
   marker:SetPoint("BOTTOMRIGHT",tiles[1],"BOTTOMRIGHT",0,0)
   marker:SetHeight(4)
   marker:SetColorTexture(1,1,1,1)
   marker:Hide()
   self.marks[i]=marker
  end
  if marker and self.overlay and not marker.bar then
   local glow=self.overlay:CreateTexture(nil,"OVERLAY")
   glow:SetAllPoints()
   glow:SetColorTexture(1,1,1,1)
   glow:SetAlpha(.46)
   glow:SetBlendMode("ADD")
   glow:Hide()
   marker.bar=glow
  end
  if t.last~=text then t:SetText(text) t.last=text end
  local key=i..":"..lo..":"..hi
  if C_CurveUtil and C_CurveUtil.CreateColorCurve and UnitHealthPercent then
   local c=self.curves[key]
   if not c then
    c=C_CurveUtil.CreateColorCurve()
    c:SetType(Enum.LuaCurveType.Step)
    local clear=CreateColor(1,1,1,0)
    c:AddPoint(0,clear)
    c:AddPoint(lo/100+.000001,CreateColor(r,g,b,1))
    if hi<100 then c:AddPoint(hi/100+.000001,clear) end
    self.curves[key]=c
   end
   local color=UnitHealthPercent("player",true,c)
   t:SetTextColor(color:GetRGBA())
   if marker and marker.SetVertexColor then marker:SetVertexColor(color:GetRGBA()) if marker.bar then marker.bar:SetVertexColor(color:GetRGBA()) end end
  else
   local hp=100*plain(UnitHealth("player"))/plain(UnitHealthMax("player"))
   if hp<=lo or hp>hi then return end
   t:SetTextColor(r,g,b,1)
   if marker and marker.SetVertexColor then marker:SetVertexColor(r,g,b,1) if marker.bar then marker.bar:SetVertexColor(r,g,b,1) end end
  end
  t:Show()
  if marker then marker:Show() if marker.bar then marker.bar:Show() end end
 end
 -- Keep this advisory independent of the health alert and secure bindings.
 function SOS:manaWarning()
  if class~="DRUID" or selected>2 or not self.shift or not self.banner then return end
  if not self.manaChecked then
   local max=plain(UnitPowerMax("player",0))
   if not max or max<=0 then return end
   local reg=trained("Regrowth") and spellCost("Regrowth",0)
   local hot=trained("Rejuvenation") and spellCost("Rejuvenation",0)
   local a=costsNow()
   if not reg or not hot or not a.known then return end
   local floor=math.max(reg+hot+a.shift+a.peak,(cycle and cycle.mana or 0)+a.reserve+a.shift)
   self.manaLimit=math.min(.65,math.max(opts.mp/100,floor/max))
   self.manaChecked=true
  end
  local t=self.lines[7]
  if not t then
   t=self.banner:CreateFontString(nil,"OVERLAY","GameFontHighlight")
   t:SetPoint("TOP",tiles[1].strip,"BOTTOM",0,-6)
   t:SetShadowOffset(1,-2)
   t:Hide()
   self.lines[7]=t
  end
  local hint="Low mana   /   Save mana for Rescue"
  if trained("Innervate") and C_Spell.GetSpellCooldown then
   local cd=C_Spell.GetSpellCooldown(activeSpellID("Innervate") or "Innervate")
   local duration=cd and plain(cd.duration)
   if duration and duration<=1.6 then hint="Low mana   /   Use Innervate"
   elseif not duration then hint="Low mana   /   Check Innervate" end
  end
  if self.numbers and tiles[1].showShift then hint="Low mana   /   Recover mana before 1 Form" end
  t:SetText(hint)
  if UnitPowerPercent and C_CurveUtil and C_CurveUtil.CreateColorCurve then
   if not self.manaCurve then
    local c=C_CurveUtil.CreateColorCurve()
    c:SetType(Enum.LuaCurveType.Step)
    c:AddPoint(0,CreateColor(.5,.85,1,1))
    c:AddPoint(self.manaLimit+.000001,CreateColor(1,1,1,0))
    self.manaCurve=c
   end
   t:SetTextColor(UnitPowerPercent("player",0,true,self.manaCurve):GetRGBA())
  else
   local current=plain(UnitPower("player",0))
   if not current or current>self.manaLimit*plain(UnitPowerMax("player",0)) then return end
   t:SetTextColor(.5,.85,1,1)
  end
  t:Show()
 end
 function SOS:lost()
  return not UnitExists("target") or UnitIsDeadOrGhost("target") or not UnitCanAttack("player","target")
 end
 function SOS:refresh()
  self:hide()
  if not self.enabled or (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")) then return end
  if not InCombatLockdown() then
   if self.numbers and class=="DRUID" and selected==1 then
    if not self.nextBuffCheck or GetTime()>=self.nextBuffCheck then
     self.nextBuffCheck=GetTime()+1
     local left=self:expiringThorns()
     if left then
      local t=self.lines[11]
      if not t then
       t=tiles[1]:CreateFontString(nil,"OVERLAY","GameFontHighlight")
       t:SetPoint("TOP",tiles[1].strip,"BOTTOM",0,-6)
       t:SetShadowOffset(1,-2)
       t:SetTextColor(1,.82,.4)
       self.lines[11]=t
      end
      t:SetText("Thorns   /   "..left.."s left   /   Refresh before pull")
     end
     self.expiring=left
    end
    if self.expiring and self.lines[11] then self.lines[11]:Show() end
   end
   return
  end
  pcall(self.manaWarning,self)
  if self.ctrl and self.CTRL and not self.used and GetTime()-self.CTRL<3 and plain(C_Item.GetItemCount(self.item))<self.count then
   self.used=true self.untilTime=GetTime()+2.5 self.saved=false
  end
  local ready=false
  if self.shift then
   for _,spell in ipairs(self.steps) do
    local ok,cd=pcall(self.cool,self,false,spell)
    if not ok or not cd then ready=true break end
   end
  end
  local good,locked=false,false
  if self.ctrl then good,locked=pcall(self.cool,self,true) end
  local item=self.ctrl and not self.used and not (good and locked)
  local limit=self.limit
  local done=self.untilTime and GetTime()<self.untilTime
  if self.numbers and self.names.Regrowth and self.SHIFT and not done and GetTime()-self.SHIFT<4 then
   self:line(10,"2    /    Regrowth requested • Stand still and tap until cast",0,100,1,.76,.34)
   return
  end
  if self.escape and done then
   self:line(4,"Disengage   /   Hold attacks",0,100,.4,1,.93)
   return
  elseif self.blockedUntil and GetTime()<self.blockedUntil then
   self:line(6,"Ice Block   /   Check immunity before resuming",0,100,.4,1,.93)
   return
  end
  if ready then
   self:line(1,(self.numbers and "2" or "SHIFT + "..self:key()).."    /    "..(class=="DRUID" and selected~=4 and "Self heal   •   Stand still" or "Emergency   •   Keep tapping"),0,limit,1,.29,.2)
  elseif not item then
   self:line(5,self.shift and ("Defenses on cooldown   /   "..self:key().." if safe, otherwise retreat") or "Emergency unavailable   /   Retreat if unsafe",0,limit,1,.52,.22)
  end
  local high=item and not (self.saved and done) and self.high or limit
  if item and (not ready or high>limit) then
   local hint=self.shift and not ready and ("   /   Defenses spent • "..self:key().." if safe") or ""
   self:line(2,"CTRL + "..(self.numbers and opts.key or self:key()).."    /    "..self.itemName..hint,ready and limit or 0,high,1,.78,.23)
  end
  if done or (self.shift and not ready and self.SHIFT and GetTime()-self.SHIFT<6) then
   self:line(3,(self.numbers and self.saved and self.names.Regrowth and "Regrowth landed   /   1  Resume rotation" or self:key().."    /    Resume rotation"),high,100,.32,1,.78)
  elseif ZFSoloGuide and type(ZFSoloGuide.wardSeen)=="string" then
   local name=ZFSoloGuide.wardSeen
   local armed=(name=="Greater Healing Ward" and ZFSoloGuide.targetLabel=="Ward > Servant") or (name=="Ward of Zum'rah" and ZFSoloGuide.targetLabel==name)
   local cue=ZFSoloGuide.wardSelected and "Finish ward" or armed and "Find ward" or "Target ward manually"
   self:line(8,(armed or ZFSoloGuide.wardSelected) and (self:key().."    /    "..cue) or cue,high,100,1,.79,.26)
  elseif ZFSoloGuide and ZFSoloGuide.targetLabel and ZFSoloGuide.targetLabel~="Manual" then
   local ok,lost=pcall(self.lost,self)
   if ok and lost then self:line(9,self:key().."    /    Find next enemy",high,100,.32,1,.78) end
  end
 end
 local function tint()
  if not active then return end
  local hot,seconds=hotStatus()
  local sustain=tiles[2]
  if sustain and sustain.txt then
   local text=hot and (seconds and ("HoT "..seconds) or "HoT up") or sustain.baseLabel
   if text and text~=sustain.lastLabel then sustain.txt:SetText(text) sustain.lastLabel=text end
   if sustain.baseHint then sustain.hint=hot and (hot.." active   /   "..sustain.baseHint.." still available") or sustain.baseHint end
  end
  pcall(castingHint,hot)
  local ok,idx=pcall(read,hot)
  if not ok then idx=0 end
  if not InCombatLockdown() then packNow=false end
  local hit=tiles[1]
  local shift=false
  if hit and hit.returnSpell then
   local available,phase=pcall(hit.GetAttribute,hit,"state-zfphase")
   shift=available and not (issecretvalue and issecretvalue(phase)) and phase=="unshifted" or false
  end
  local wait
  if not InCombatLockdown() and hit then
   local safe,need=pcall(checkPull,hit)
   if safe then wait=need end
   if wait and idx==1 then idx=0 end
  end
  if hit and (hit.showShift~=shift or hit.preWait~=wait) then
   hit.preWait=wait
   hit.showShift=shift
   hit.txt:SetText(wait and "Wait" or shift and (opts.numbers and "1 Form" or "Shift") or hit.baseLabel)
   hit.icon:SetTexture(shift and hit.shiftTexture or hit.baseTexture)
   hit.hint=wait and ("Suggested starting mana   /   "..wait) or shift and ((opts.numbers and "1" or opts.key).."   /   "..(cycle and cycle.back and "Regrowth then " or "")..hit.returnSpell) or hit.baseHint
  end
  local cuePack=packNow and not shift
  if idx==1 and cuePack then idx=5 end
  if InCombatLockdown() then
   local valid,decision,line=pcall(advice,idx,shift)
   if ok and valid then idx=decision end
   if ZFSoloGuide and ZFSoloGuide.resourceText then
    local label=ZFSoloGuide.resourceText
    local rendered,shown=pcall(displayBudget,label,shift,cuePack)
    if not rendered or not shown then label:SetText(valid and line or "Resource data unavailable") end
   end
  end
  local warned=SOS and SOS.enabled and pcall(SOS.refresh,SOS)
  if SOS and not warned then SOS:hide() end
  for i,b in ipairs(tiles) do
   if b.message and (warned or not pcall(updateCue,b,i,idx,hot)) then b.message:Hide() end
   if b:IsMouseOver() then b.bg:SetColorTexture(.07,.35,.45,1)
   elseif i==4 and not pot then b.bg:SetColorTexture(.035,.075,.11,.98)
   elseif not ok and hot and i==2 then b.bg:SetColorTexture(.035,.075,.11,.98)
   elseif not ok and i==1 and cuePack then b.bg:SetColorTexture(.035,.075,.11,.98)
   elseif not ok and (i~=5 or cuePack) and b.curve and pcall(drawColor,b,i==5 and 1 or i,hot) then
   elseif i~=idx then b.bg:SetColorTexture(.035,.075,.11,.98)
   elseif i==3 then b.bg:SetColorTexture(.76,.09,.08,1)
   elseif i==4 then b.bg:SetColorTexture(.07,.25,.68,1)
   else b.bg:SetColorTexture(.02,.32,.26,1) end
  end
 end
 local function create(i)
  local b=CreateFrame("Button","ZFSoloKeyTile"..i,UIParent,i==1 and "SecureActionButtonTemplate,SecureHandlerStateTemplate" or "SecureActionButtonTemplate,SecureHandlerEnterLeaveTemplate")
  tiles[i]=b
  b:SetSize(86,38)
  b:RegisterForClicks("AnyUp","AnyDown")
  b:SetAttribute("type","macro")
  if i>1 then
   b:SetAttribute("_onenter",[[if not self:GetAttribute("fixed") then self:SetBindingClick(true,self:GetAttribute("hotkey"),self:GetName(),"LeftButton") end]])
   b:SetAttribute("_onleave",[[self:ClearBindings()]])
  end
  b.bg=b:CreateTexture(nil,"BACKGROUND")
  b.bg:SetAllPoints()
  b.txt=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
  b.txt:SetPoint("LEFT",23,0)
  b.icon=b:CreateTexture(nil,"ARTWORK")
  b.icon:SetSize(16,16) b.icon:SetPoint("LEFT",4,0)
  b.icon:SetTexCoord(.08,.92,.08,.92)
  b:HookScript("OnEnter",function(self)
   GameTooltip:SetOwner(self,"ANCHOR_BOTTOM")
   GameTooltip:SetText(self.hint)
   GameTooltip:Show()
  end)
  b:HookScript("OnLeave",function() GameTooltip:Hide() end)
 end
 local function setup()
  if InCombatLockdown() then return end
  if ZFSoloGuide and not ZFSoloGuide.realign then
   ZFSoloGuide.realign=function() C_Timer.After(.05,setup) end
   ZFSoloGuide:HookScript("OnShow",ZFSoloGuide.realign)
   ZFSoloGuide:HookScript("OnHide",ZFSoloGuide.realign)
  end
  if active then
   if ZFSoloGuide then
    ZFSoloGuide.dotCard=nil
    ZFSoloGuide.holdSpread=nil
    ZFSoloGuide.packCue=nil ZFSoloGuide.moonRoute=false ZFSoloGuide.targetLabel=nil ZFSoloGuide.wardSeen=nil
    if ZFSoloGuide.updateRouteNote then ZFSoloGuide.updateRouteNote() end
   end
   active=false
   if SOS.overlay then SOS.overlay:Hide() end
   tiles[1]:SetAttribute("type",nil)
   SOS:hide()
   ClearOverrideBindings(f)
   for _,b in ipairs(tiles) do ClearOverrideBindings(b) b:Hide() end
  end
  for _,button in pairs(SOS.buttons) do
   button:SetAttribute("*macrotext*","/stopmacro")
   button:SetAttribute("macrotext","/stopmacro")
  end
  SOS.numbers=false
  if not profile then return end
  settings()
  stockNote()
  if select(8,GetInstanceInfo())~=209 or IsInGroup() then return end
  if not ZFSoloGuide or not ZFSoloGuide:IsShown() then return end
  cycle=sequencePlan()
  SOS.numbers=opts.numbers and cycle~=nil
  if not SOS.numbers and not isFree(opts.key) and not opts.useBar then return end
  SOS.slotKey=nil
  pot=choose()
  local a=ZFSoloLog.zfCard
  local x=a and a[1]*UIParent:GetWidth() or -math.min(490,UIParent:GetWidth()*.29)
  local y=a and a[2]*UIParent:GetHeight() or UIParent:GetHeight()/2-235
  pack=packSpell(selected)
  budget=nil
  packNow=false
  ZFSoloGuide.packCue=function(n,brood,urgent)
   local cue
   packNow,cue=packCue(n,brood,urgent)
   if packNow then
    local ok,cooling=pcall(SOS.cool,SOS,false,pack)
    if ok and cooling then packNow=false return "AoE cooldown" end
   end
   return cue
  end
  local label={SOS:key(),"Sustain","Rescue",pot and "Mana" or "Empty","AoE"}
  if SOS.numbers then label[1]="1 Run" label[5]="3 AoE" end
  ZFSoloGuide.moonRoute=cycle~=nil and class=="DRUID" and selected==1
  if ZFSoloGuide.updateRouteNote then ZFSoloGuide.updateRouteNote() end
  local main=cycle and cycle.macro or attacks()
  local lead=cycle and cycle.steps[1] or main:match("reset=6/target/combat ([^,]+)") or main:match("/cast %[[^%]]+%] !?([^\n]+)$") or profile[1]
  local icons={lead,heals[opts.heal],heals[opts.rescue]}
  local opening=opts.mode==4 and pullMacro(selected,flow,main)
  local actions={main,recovery(heals[opts.heal],false),recovery(heals[opts.rescue],true),pot and "/use item:"..pot or "/stopmacro"}
  local total=pack and 5 or 4
  if pack then actions[5]=packAction(pack) icons[5]=pack end
  for i=1,total do
   if not tiles[i] then create(i) end
   local b=tiles[i]
   b:ClearAllPoints()
   local width=350/total
   b:SetSize(width-2,38)
   b:SetPoint("CENTER",UIParent,"CENTER",x+(i-(total+1)/2)*width,y-201)
   b:SetClampedToScreen(true)
   b.txt:SetText((icons[i]=="Unavailable" or (i==1 and main=="/stopmacro")) and "Off" or label[i])
   b.icon:SetTexture(i==4 and (pot and C_Item.GetItemIconByID(pot) or 134850) or (supplies[icons[i]] and C_Item.GetItemIconByID(supplies[icons[i]])) or C_Spell.GetSpellTexture(icons[i]) or 134400)
   b.hint=i==4 and (pot and C_Item.GetItemInfo(pot) or "No mana potion available") or (i==1 and opts.key.."   •   "..(main:match("reset=6/target/combat (.+)") or lead) or icons[i])
   if i==1 and opening and RegisterStateDriver then b.hint="Pull   /   "..prepLabel(selected).."\n"..b.hint end
   if (i==2 or i==3) and (actions[i]:find("/cancelform",1,true) or actions[i]:find("/cancelaura Shadowform",1,true)) then
    local price=spellCost(icons[i],0)
    b.hint=b.hint..(price and "  •  "..price.." mana" or "").."  /  Leaves form even if short"
   end
   if i==5 and SOS.numbers then b.hint="3   /   "..pack..(ground[pack] and "   /   At your feet" or "") elseif i==5 then b.hint=pack..(ground[pack] and "   /   At your feet" or "   /   Pack action")..(cycle and (cycle.cave and "   /   First combat "..opts.key.." or click" or "   /   Click") or "   /   Hover + "..opts.key) end
   if i==2 or i==3 then
    if not b.message then
     b.message=b:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
     b.message:SetPoint("CENTER",UIParent,"CENTER",0,-115)
     b.message:SetShadowOffset(1,-2)
    end
    b.message:Hide()
    local valid,c=pcall(cueCurve,i)
    b.messageCurve=valid and c or nil
    local still=icons[i]=="Regrowth" or icons[i]=="Healing Touch"
    b.message:SetText("Click "..label[i].."  •  "..icons[i]..(still and "  •  Stand still" or ""))
   end
   local success,curve=pcall(buildColor,i==5 and 1 or i)
   b.curve=success and curve or nil
   if i==1 or i==5 then
    local valid,covered=pcall(buildColor,1,true)
    b.hotCurve=valid and covered or nil
   elseif i==2 then
    b.baseHint,b.baseLabel,b.lastLabel=b.hint,b.txt:GetText(),nil
   end
   b:SetAttribute("fixed",cycle~=nil)
   b:SetAttribute("hotkey",opts.key)
   if i==1 then
    if not b.notice then
     local bg=b:CreateTexture(nil,"BACKGROUND")
     bg:SetSize(350,30)
     bg:SetColorTexture(.018,.045,.066,.98)
     b.strip=bg
     local edge=b:CreateTexture(nil,"ARTWORK")
     edge:SetSize(3,30) edge:SetPoint("LEFT",bg,"LEFT")
     edge:SetColorTexture(.27,.83,.72,1)
     b.notice=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
     b.notice:SetShadowOffset(1,-2)
     b.notice:SetTextColor(1,.8,.37,1)
    end
    b.notice:ClearAllPoints()
    b.strip:ClearAllPoints() b.strip:SetPoint("CENTER",UIParent,"CENTER",x,y-238)
    b.notice:SetPoint("CENTER",b.strip,"CENTER")
    b.notice:SetText(opts.key.." alone will not heal at low health")
    if cycle then
     b.notice:SetText(opts.key.."  •  "..cycle.note.."  /  No health trigger")
     b.hint=(opening and ("Pull   /   "..prepLabel(selected).."\n") or "")..SOS:key().."   •   "..cycle.list..(cycle.back and ",Regrowth" or "")..(cycle.heal and shiftAction() and ", "..shiftAction() or "")
    end
    if cycle and cycle.canHover and opts.ward and not cycle.named then
     b.hint=b.hint.."\nIn combat, hover a live enemy for Moonfire. Move clear to resume."
    end
    armAttack(b,main,opening,cycle and cycle.back,cycle)
    if cycle and b.targetLabel=="Ward > Servant" then b.txt:SetText("Ward") end
    if cycle then b.hint=b.hint.."\nTargeting   /   "..b.targetLabel end
    b.baseHint,b.baseLabel,b.baseTexture=b.hint,b.txt:GetText(),b.icon:GetTexture()
    b.shiftTexture=b.returnSpell and C_Spell.GetSpellTexture(b.returnSpell) or nil
    b.showShift=false b.opening=opening b.preWait=nil
   else b:SetAttribute("macrotext",guarded(actions[i])) end
   b:Show()
  end
  SOS:arm()
  SOS.spread=false
  if SOS.numbers and class=="DRUID" and selected==1 and trained("Moonfire") then
   SOS.swarm=trained("Insect Swarm")
   if opts.spread then
    local unit="[@mouseover,combat,harm,nodead] "
    local body=SOS.swarm and "/castsequence "..unit.."reset=4 Moonfire,Insect Swarm" or "/cast "..unit.."Moonfire"
    SOS.spread=SOS:bind("SPREAD",body)
   end
   ZFSoloGuide.dotCard=function() return SOS:dotCard() end
   local a=costsNow()
   local pair=(spellCost("Moonfire",0) or 0)+(SOS.swarm and spellCost("Insect Swarm",0) or 0)
   local floor=a.known and a.reserve+a.shift+pair+math.max(pair,a.peak) or 0
   ZFSoloGuide.holdSpread=function()
    local mana=plain(UnitPower("player",0))
    return mana and mana<=floor
   end
  end
  pcall(SOS.locate,SOS)
  if SOS.enabled then
   tiles[1].baseHint=tiles[1].baseHint.."\n"..SOS.summary.."\nNo health trigger on the normal key"
   tiles[1].notice:SetText("|cff66e2cb"..SOS:key().."|r  "..(cycle.cave or "Rotation").."    |cff547181/|r    "..(SOS.shift and ("|cffffab91"..(SOS.numbers and "2" or "Shift + "..SOS:key()).."|r  Rescue  "..SOS.limit.."%") or "Rescue unavailable"))
  end
  if SOS.numbers then
   tiles[1].notice:SetText("|cff66e2cb1  Rotation|r     "..(SOS.shift and ("|cffffab912  Rescue  "..SOS.limit.."%|r") or "No rescue")..(pack and "     |cff82cdff3  AoE|r" or "")..(SOS.spread and "     |cff91f2b04  DoTs|r" or ""))
  end
  tiles[1]:SetAttribute("type","macro")
  if SOS.numbers then
   SetOverrideBindingClick(f,true,"1","ZFSoloKeyTile1","LeftButton")
   if pack then SetOverrideBindingClick(f,true,"3","ZFSoloKeyTile5","LeftButton") end
  elseif isFree(opts.key) then SetOverrideBindingClick(f,false,opts.key,"ZFSoloKeyTile1","LeftButton") end
  active=true
  tint()
 end
 local t=0
 f:SetScript("OnUpdate",function(_,dt) if active then t=t+dt if t>.15 then t=0 tint() end end end)
 for _,ev in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_REGEN_ENABLED","GROUP_ROSTER_UPDATE","PLAYER_TALENT_UPDATE","PLAYER_REGEN_DISABLED","ZONE_CHANGED_NEW_AREA","BAG_UPDATE_DELAYED","SPELLS_CHANGED","PLAYER_EQUIPMENT_CHANGED"}) do f:RegisterEvent(ev) end
 f:RegisterUnitEvent("UNIT_AURA","player")
 for _,event in ipairs({"TRAIT_CONFIG_UPDATED","ACTIVE_TALENT_GROUP_CHANGED","PLAYER_LEVEL_UP","UPDATE_SHAPESHIFT_FORM"}) do pcall(f.RegisterEvent,f,event) end
 f:RegisterEvent("CVAR_UPDATE")
 f:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
 f:RegisterEvent("UPDATE_BINDINGS")
 f:SetScript("OnEvent",function(_,e,...)
  if (e=="ACTIONBAR_SLOT_CHANGED" or e=="UPDATE_BINDINGS") and (not opts or not opts.useBar or InCombatLockdown()) then return end
  budget=nil
  if e=="CVAR_UPDATE" then
   if InCombatLockdown() then return end
   local key=(... or ""):lower()
   if key~="autoselfcast" and key~="autounshift" then return end
  end
  if e=="UNIT_AURA" or e=="UPDATE_SHAPESHIFT_FORM" then return end
  if e=="PLAYER_REGEN_DISABLED" then if reminder then reminder:Hide() end if shopping then shopping:Hide() end return end
  if (e=="BAG_UPDATE_DELAYED" or e=="SPELLS_CHANGED") and InCombatLockdown() then return end
  if e=="PLAYER_ENTERING_WORLD" then if editor then editor:Hide() end C_Timer.After(1.3,setup) return end
  if f.pending then return end
  f.pending=true
  C_Timer.After(.4,function() f.pending=nil setup() end)
 end)
 SLASH_ZFSOLOSEQ1="/zfsseq"
 SlashCmdList.ZFSOLOSEQ=function(arg)
  if InCombatLockdown() then print("ZF Solo - set the sequence outside combat.") return end
  settings()
  arg=(arg or ""):lower():match("^%s*(.-)%s*$")
  if arg=="steady" or arg=="guard" or arg=="off" then opts.sequence=arg setup() end
  local plan=sequencePlan()
  print("ZF Solo",plans[class][selected][1],plan and plan.mode or "Original controls",active and "active" or "inactive")
  if plan then
   print("Binding",GetBindingAction(opts.key,true) or "none")
   print("Combat",plan.list)
   if active and SOS.enabled then print(SOS.summary) end
   if plan.back then print("After Rejuvenation",plan.back) end
   print(plan.note,plan.mana and (plan.mana.." mana per cycle before regen") or "", "No health trigger.")
  else print("Custom and legacy rotations keep original controls.") end
  print("/zfsseq steady | guard | off")
 end
 local capture
 local function config()
  if not menu then
   menu=CreateFrame("Frame","ZFSoloKeySettings",UIParent)
   menu:SetSize(410,664)
   menu:SetPoint("CENTER")
   menu:SetFrameStrata("DIALOG")
   menu:EnableMouse(true)
   local function plate(o,r,g,b,layer)
    local t=o:CreateTexture(nil,layer or "BACKGROUND")
    t:SetAllPoints() t:SetColorTexture(r,g,b,1)
   end
   plate(menu,.014,.034,.058)
   local function text(y,font)
    local l=menu:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
    l:SetPoint("TOPLEFT",22,y)
    l:SetJustifyH("LEFT")
    l:SetWidth(366)
    return l
   end
   text(-19,"GameFontNormalLarge"):SetText("|cff56dfc6ZF|r   |cffffffffSolo controls|r")
   menu.intro=text(-50)
   local close=CreateFrame("Button",nil,menu)
   close:SetSize(54,26) close:SetPoint("TOPRIGHT",-15,-15)
   close:SetNormalFontObject("GameFontHighlightSmall") close:SetText("Close")
   plate(close,.09,.17,.21)
   close:SetScript("OnClick",function()menu:Hide()end)
   menu.status=text(-405)
   menu.stock=text(-454)
   local pane=CreateFrame("Frame","ZFSoloSupplies",menu)
   menu.supplies=pane
   pane:SetSize(408,533) pane:SetPoint("CENTER") pane:SetFrameLevel(menu:GetFrameLevel()+10)
   pane:EnableMouse(true) plate(pane,.014,.034,.058) pane:Hide()
   local function txt(y,font)
    local l=pane:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
    l:SetPoint("TOPLEFT",18,-y) l:SetJustifyH("LEFT") l:SetWidth(376) return l
   end
   txt(17,"GameFontNormalLarge"):SetText("|cff56dfc6ZF|r   |cffffffffAllowed supplies|r")
   txt(47):SetText("Check to allow use. Set pack targets with + / - (Shift for 5). Off silences reminders. Targets never authorize use.")
   local function control(parent,x,y,w,h,name,fn)
    local b=CreateFrame("Button",nil,parent)
    b:SetSize(w,h) b:SetPoint("TOPLEFT",x,-y)
    b:SetNormalFontObject("GameFontHighlight") b:SetText(name)
    b:SetScript("OnClick",fn)
    plate(b,.048,.16,.20) plate(b,.095,.32,.33,"HIGHLIGHT")
    return b
   end
   local page,rows,tabs=1,{},{}
   local function refresh()
    for i,b in ipairs(tabs) do b:SetText(i==page and "|cff56dfc6"..titles[i].."|r" or titles[i]) end
    for i,b in ipairs(rows) do
     local id=lists[page][i]
     b.id=id b:SetShown(id~=nil) b.less:SetShown(id~=nil) b.more:SetShown(id~=nil)
     if id then
      local n=C_Item.GetItemCount(id) or 0
      local name=C_Item.GetItemInfo(id)
      b.tick:SetText(allowed(id) and "|cff56dfc6[X]|r" or "[  ]")
      b.name:SetText((n>0 and "|cffffffff" or "|cff9ab4c8")..(name or ("Item "..id)).."|r")
      local target=opts.minimum[id] or 0
      b.count:SetText((n<target and "|cffffbc62" or "|cff98b4c9")..n.."|r")
      b.goal:SetText(target>0 and tostring(target) or "Off")
      b.icon:SetTexture(C_Item.GetItemIconByID(id) or 134400)
     end
    end
   end
   for i=1,4 do
    local j=i
    tabs[i]=control(pane,18+94*(i-1),86,90,26,titles[i],function()page=j refresh()end)
   end
   for i=1,15 do
    local b=control(pane,18,119+24*(i-1),275,22,"",function(self)
     if InCombatLockdown() or not self.id then return end
     opts.items[self.id]=not allowed(self.id)
     if opts.items[self.id] and opts.minimum[self.id]==nil then
      opts.minimum[self.id]=page==4 and 5 or (page==3 and 1 or 3)
     end
     settings() pot=choose() setup() refresh()
    end)
    rows[i]=b
    b.tick=b:CreateFontString(nil,"OVERLAY","GameFontHighlight") b.tick:SetPoint("LEFT",9,0)
    b.icon=b:CreateTexture(nil,"ARTWORK") b.icon:SetSize(18,18) b.icon:SetPoint("LEFT",37,0)
    b.name=b:CreateFontString(nil,"OVERLAY","GameFontHighlight") b.name:SetPoint("LEFT",65,0)
    b.count=b:CreateFontString(nil,"OVERLAY","GameFontHighlight") b.count:SetPoint("RIGHT",-10,0)
    b.name:SetWidth(177) b.name:SetJustifyH("LEFT") b.name:SetWordWrap(false)
    b.goal=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    b.goal:SetPoint("LEFT",b,"RIGHT",31,0) b.goal:SetWidth(36)
    local function adjust(delta)
     if InCombatLockdown() or not b.id then return end
     local id=b.id
     opts.minimum[id]=math.max(0,math.min(999,(opts.minimum[id] or 0)+delta*(IsShiftKeyDown() and 5 or 1)))
     stockNote() refresh()
    end
    b.less=control(pane,297,119+24*(i-1),24,22,"-",function()adjust(-1)end)
    b.more=control(pane,366,119+24*(i-1),24,22,"+",function()adjust(1)end)
    b:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_RIGHT") GameTooltip:SetItemByID(self.id) GameTooltip:Show() end)
    b:SetScript("OnLeave",function()GameTooltip:Hide()end)
   end
   pane:SetScript("OnUpdate",function(self,dt)
    self.t=(self.t or 0)+dt
    if self.t>.65 then self.t=0 refresh() end
   end)
   control(pane,18,488,372,31,"Done",function() pane:Hide() config() end)
   menu.bar=control(menu,20,612,370,32,"Pick up action bar macro    /    /zfsbar",function()
    if capture or InCombatLockdown() then return end
    menu:Hide() SOS:bar() setup()
   end)
   menu.target=control(menu,20,573,370,32,"",function()
    if capture or InCombatLockdown() then return end
    opts.targetMode=({priority="replace",replace="off",off="priority"})[targeting.mode()]
    setup() config()
   end)
   menu.target:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
    GameTooltip:SetText("Combat targeting   /   Recommended sequences")
    GameTooltip:AddLine("Priority checks for wards and cave servants between attacks. Replace only picks a new enemy after target loss. Off leaves targeting to you.",.8,.93,1,true)
    GameTooltip:AddLine("Select your first pull. A nearby enemy may be unengaged. Switch off near neutral packs.",1,.77,.38,true)
    GameTooltip:Show()
   end)
   menu.target:SetScript("OnLeave",function() GameTooltip:Hide() end)
   menu.seq=control(menu,210,485,180,32,"",function()
    if InCombatLockdown() or capture then return end
    opts.sequence=opts.sequence=="guard" and "off" or opts.sequence=="off" and "steady" or "guard"
    setup() config()
   end)
   menu.seq:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
    GameTooltip:SetText("Recommended rotations only")
    GameTooltip:AddLine("Steady uses scheduled recovery where available. Guard adds Druid healing or Rogue Evasion. Off restores hover keys.",.8,.9,1,true)
    GameTooltip:AddLine("No health trigger. Does not spend items.",1,.8,.3,true)
    GameTooltip:Show()
   end)
   menu.seq:SetScript("OnLeave",function()GameTooltip:Hide()end)
   control(menu,20,485,180,32,"Consumables",function()
    if not InCombatLockdown() and not capture then pane:Show() refresh() end
   end)
   control(menu,248,528,142,34,"Rotation studio",function() SlashCmdList.ZFSOLOFLOW() end)
   menu.mode=control(menu,20,528,222,34,"",function()
    if InCombatLockdown() or capture then return end
    opts.mode=(opts.mode or 1)%4+1 remember()
    setup() config()
   end)
   menu.mode:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT") GameTooltip:SetText("Click to cycle attack plan")
    local plan=sequencePlan()
    GameTooltip:AddLine(plan and plan.macro or attacks(),.65,.9,.85,true) GameTooltip:Show()
   end)
   menu.mode:SetScript("OnLeave",function()GameTooltip:Hide()end)
   local keyButton=CreateFrame("Button",nil,menu)
   keyButton:SetSize(370,35)
   keyButton:SetPoint("TOP",0,-331)
   keyButton:SetNormalFontObject("GameFontHighlight")
   plate(keyButton,.035,.24,.24)
   menu.keyButton=keyButton
   menu.keyInfo=text(-377,"GameFontHighlightSmall")
   local function release()
    capture=nil
    menu:EnableKeyboard(false)
    menu:SetPropagateKeyboardInput(true)
    keyButton:SetText("Change key     "..opts.key)
   end
   menu:SetScript("OnHide",function() pane:Hide() release() end)
   menu:SetScript("OnKeyDown",function(self,k)
    if not capture then return end
    if k=="ESCAPE" or InCombatLockdown() then release() return end
    if not validKey(k) or (IsShiftKeyDown() or IsControlKeyDown() or IsAltKeyDown()) then
     menu.keyInfo:SetText("Use a letter, number, backtick or function key.")
     return
    end
    if k~=opts.key and not isFree(k) then
     menu.keyInfo:SetText(k.." is already assigned. Choose another key.")
     return
    end
    opts.key=k release() setup() config()
   end)
   menu:EnableKeyboard(false)
   keyButton:SetScript("OnClick",function()
    if InCombatLockdown() then return end
    if capture then release() return end
    capture=true
    menu:EnableKeyboard(true)
    menu:SetPropagateKeyboardInput(false)
    keyButton:SetText("Press a free key     •     Esc cancels")
   end)
   menu:RegisterEvent("PLAYER_REGEN_DISABLED")
   menu:SetScript("OnEvent",function() menu:Hide() end)
   menu.rows={}
   for i,k in ipairs({"hp","heal","crit","rescue","mp","ward"}) do
    local b=CreateFrame("Button",nil,menu)
    b:SetSize(370,35)
    b:SetPoint("TOP",0,-90-(i-1)*40)
    plate(b,.038,.079,.115)
    plate(b,.075,.19,.22,"HIGHLIGHT")
    local l=b:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    l:SetPoint("LEFT",12,0)
    l:SetText(({"Sustain threshold","Sustain spell","Rescue threshold","Rescue spell","Mana threshold","Hostile mouseover"})[i])
    local val=b:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    val:SetPoint("RIGHT",-12,0)
    val:SetTextColor(.35,.95,.81)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    menu.rows[i]=val
    b:SetScript("OnClick",function(_,button)
     if InCombatLockdown() then return end
     local d=button=="RightButton" and -1 or 1
     local current=sequencePlan()
     if k=="ward" and current and current.named and current.canHover then print("ZF Solo - Priority targeting handles wards. Choose Replace for mouseover.") return end
     if k=="ward" and current and not current.canHover and SOS.numbers and class=="DRUID" and selected==1 then print("Use /zfsspread on for separate mouseover DoTs on 4.") return end
     if k=="ward" and current and not current.canHover then print("ZF Solo - /zfsseq off restores hover controls.") return end
     if k=="ward" then opts.ward=not opts.ward
     elseif k=="heal" or k=="rescue" then opts[k]=(opts[k]-1+d)%#heals+1
     else
      local lo=k=="hp" and opts.crit+5 or 5
      local hi=k=="crit" and opts.hp-5 or 95
      opts[k]=math.max(lo,math.min(hi,opts[k]+5*d))
     end
     opts.first=heals[opts.heal] opts.last=heals[opts.rescue]
     remember() setup()
     config()
    end)
   end
   table.insert(UISpecialFrames,"ZFSoloKeySettings")
  end
  local plan=sequencePlan()
  menu.target:SetText("Auto target    /    "..targeting.names[targeting.mode()]..(plan and "" or "   (inactive)"))
  menu.seq:SetText("Sequence    "..(opts.sequence or "steady"))
  if plan then
   menu.intro:SetText(opts.key.." fixed sequence   /   "..plan.note.."\n/zfsseq steady | guard | off   •   Rescue stays manual")
  else menu.intro:SetText("Hover a support tile and tap "..opts.key..". Health warnings never switch attacks to heals.") end
  local low=shortages()
  menu.mode:SetText(opts.mode==4 and plans[class][selected][1] or modes[class][opts.mode or 1])
  menu.stock:SetText(low[1] and ("|cffffbc62"..low[1].."|r") or stock)
  menu.keyButton:SetText("Change key     "..opts.key)
  menu.keyInfo:SetText("Letters, numbers, backtick and F1 to F12. Existing bindings are preserved.")
  local values={opts.hp.."%",heals[opts.heal],opts.crit.."%",heals[opts.rescue],opts.mp.."%",plan and plan.named and plan.canHover and "Auto priority" or plan and not plan.canHover and "Fixed target" or opts.ward and "On" or "Off"}
  for i,v in ipairs(values) do menu.rows[i]:SetText(v) end
  menu.status:SetText("|cff9ab4c8Left or right click a row to adjust out of combat.|r\n\n"..(active and "|cff56dfc6"..opts.key.." active • manual recovery|r" or opts.key.." inactive").."     "..(pot and C_Item.GetItemInfo(pot) or "No mana potion"))
  menu:Show()
 end
 SLASH_ZFSOLOCHECK1="/zfscheck"
 SlashCmdList.ZFSOLOCHECK=function()
  if InCombatLockdown() then return end
  settings()
  print("ZF Solo",class,opts.key,GetBindingAction(opts.key,true) or "inactive")
  print("Plan",plans[class][selected][1],"Group",group,detection,flow.custom and "Custom" or "Recommended")
  local plan=sequencePlan()
  print("Targeting",active and tiles[1].targetLabel or "Inactive")
  print("Attack",plan and plan.macro or attacks())
  print("Sustain HoT",hotStatus() or "None detected")
  local ok,costs=pcall(costSnapshot)
  if ok and costs.known and opts.mode==4 then
   print("Resource budget",costs.kind==0 and "mana" or costs.kind==1 and "rage" or "energy","Peak",costs.peak,"Prep mana",costs.pre,"Return",costs.shift,"Recovery mana",costs.reserve)
  else print("Resource budget","Check in game") end
  print("Combat return",shiftAction() or "Off")
  print("Pre-pull",opts.mode==4 and RegisterStateDriver and pullMacro(selected,flow,attacks()) and prepLabel(selected) or "Off")
  print("Pack",packSpell(selected) or "Focus adds",flow.packAt or packLimit(selected))
  print("Sustain",heals[opts.heal],"Rescue",heals[opts.rescue],"Mana",choose() or "off")
 end
 SLASH_ZFSOLOSPREAD1="/zfsspread"
 SlashCmdList.ZFSOLOSPREAD=function(arg)
  if InCombatLockdown() then print("ZF Solo - change spread outside combat.") return end
  settings()
  if arg=="on" or arg=="off" then opts.spread=arg=="on" setup() end
  print("ZF Solo",SOS.numbers and SOS.spread and "4 active. Hover an engaged enemy for Moonfire. Tap again for trained Swarm. /zfsspread off restores 4." or opts.spread and "Spread armed for numbered Balance. /zfs123 on" or "Spread off. /zfsspread on temporarily replaces 4 in numbered Balance.")
 end
 SLASH_ZFSOLO1231="/zfs123"
 SlashCmdList.ZFSOLO123=function(arg)
  if InCombatLockdown() then print("ZF Solo - change keys outside combat.") return end
  settings()
  opts.numbers=arg~="off"
  setup()
  print("ZF Solo",SOS.numbers and "Solo keys active. /zfs123 off restores your bar." or opts.numbers and "Numbers armed for solo ZF with guide and sequence on." or "Number shortcuts off.")
 end
 SLASH_ZFSOLOBAR1="/zfsbar"
 SlashCmdList.ZFSOLOBAR=function(arg)
  if InCombatLockdown() then print("ZF Solo - set up your bar outside combat.") return end
  settings()
  if arg=="off" then opts.useBar=nil else SOS:bar() end
  setup()
 end
 SLASH_ZFSOLOKEY1="/zfskey"
 SlashCmdList.ZFSOLOKEY=function(arg)
  if InCombatLockdown() then print("ZFSolo - settings available after combat.") return end
  settings()
  pot=choose()
  setup()
  if arg=="supplies" then config() menu.supplies:Show()
  elseif menu and menu:IsShown() then menu:Hide() else config() end
 end
 local function paint(o,r,g,b,a)
  local t=o:CreateTexture(nil,"BACKGROUND")
  t:SetAllPoints() t:SetColorTexture(r,g,b,a or .98)
 end
 local function caption(o,x,y,w,title)
  local t=o:CreateFontString(nil,"OVERLAY",title and "GameFontHighlight" or "GameFontHighlightSmall")
  t:SetPoint("TOPLEFT",x,-y) t:SetJustifyH("LEFT") t:SetWidth(w) t:SetWordWrap(false)
  return t
 end
 local function control(o,x,y,w,h,title,fn)
  local b=CreateFrame("Button",nil,o)
  b:SetSize(w,h) b:SetPoint("TOPLEFT",x,-y)
  paint(b,.045,.114,.155)
  local t=b:CreateTexture(nil,"HIGHLIGHT") t:SetAllPoints() t:SetColorTexture(.15,.82,.74,.18)
  b:SetNormalFontObject("GameFontHighlightSmall") b:SetText(title)
  b:SetScript("OnClick",fn)
  return b
 end
 local page=1
 local function openFlow()
  if InCombatLockdown() or capture then return end
  settings()
  if menu then menu:Hide() end
  if not editor then
   local w=CreateFrame("Frame","ZFSoloRotation",UIParent)
   editor=w
   w:SetSize(682,494) w:SetPoint("CENTER") w:SetFrameStrata("DIALOG") w:EnableMouse(true)
   paint(w,.012,.028,.046,1)
   table.insert(UISpecialFrames,"ZFSoloRotation")
   local function bar(x,y,width,height,r,g,b)
    local t=w:CreateTexture(nil,"BORDER") t:SetPoint("TOPLEFT",x,-y)
    t:SetSize(width,height) t:SetColorTexture(r,g,b,.9)
   end
   bar(0,0,682,3,.16,.81,.69)
   caption(w,22,19,240,true):SetText("|cff56dfc6ZF  /  |rRotation studio")
   local title=caption(w,22,54,390,true)
   local note=caption(w,22,80,644,false)
   local status=caption(w,22,450,470,false)
   local index,a,slot,refresh,loadPlan,drag
   local slots,pool,rows={},{},{}
   local function stop() drag=nil GameTooltip:Hide() end
   w:SetScript("OnHide",stop)
   w:RegisterEvent("PLAYER_REGEN_DISABLED") w:RegisterEvent("PLAYER_TALENT_UPDATE")
   w:SetScript("OnEvent",function() w:Hide() end)
   control(w,590,13,70,26,"Close",function() w:Hide() end)
   control(w,390,13,94,26,"Defaults",function() loadPlan(index,true) end)
   control(w,490,13,94,26,"Revert",function() loadPlan(index) end)
   control(w,411,47,121,25,"<  Previous",function() loadPlan((index-2)%#plans[class]+1) end)
   control(w,538,47,122,25,"Next spec  >",function() loadPlan(index%#plans[class]+1) end)
   caption(w,22,108,640,false):SetText("|cff56dfc601   DAMAGE|r    Drag to reorder   /   Right-click to remove   /   Repeats after the last spell")
   local trash=control(w,550,198,110,24,"Drop to remove",function() end)
   local function drop()
    if not drag then return end
    local d=drag stop()
    local at
    for j,b in ipairs(slots) do if b:IsMouseOver() then at=j break end end
    if at then
     a.custom=true
     if d.pos then table.remove(a.steps,d.pos)
     elseif #a.steps>=8 then status:SetText("All eight slots are full. Remove a step first.") return end
     table.insert(a.steps,math.min(at,#a.steps+1),d.name)
    elseif d.pos and trash:IsMouseOver() then a.custom=true table.remove(a.steps,d.pos) end
    refresh()
   end
   local function chip(x,y,pos)
    local b=CreateFrame("Button",nil,w)
    b:SetPoint("TOPLEFT",x,-y) b:SetSize(56,52) paint(b,.05,.13,.16)
    b.icon=b:CreateTexture(nil,"ARTWORK") b.icon:SetPoint("TOP",0,-4) b.icon:SetSize(29,29)
    b.icon:SetTexCoord(.08,.92,.08,.92)
    b.t=caption(b,3,36,50,false) b.t:SetJustifyH("CENTER")
    b:RegisterForClicks("LeftButtonUp","RightButtonUp") b:RegisterForDrag("LeftButton")
    b:SetScript("OnEnter",function(self)
     if not self.name or drag then return end
     GameTooltip:SetOwner(self,"ANCHOR_TOP") GameTooltip:SetText(self.name) GameTooltip:Show()
    end)
    b:SetScript("OnLeave",function() if not drag then GameTooltip:Hide() end end)
    b:SetScript("OnDragStart",function(self)
     if not self.name then return end
     drag={pos=pos,name=self.name}
     GameTooltip:SetOwner(self,"ANCHOR_CURSOR") GameTooltip:SetText(self.name) GameTooltip:Show()
    end)
    b:SetScript("OnDragStop",drop)
    b:SetScript("OnClick",function(self,key)
     if drag or not self.name then return end
     if pos and key=="RightButton" then a.custom=true table.remove(a.steps,pos)
     elseif not pos and key=="LeftButton" and #a.steps<8 then a.custom=true table.insert(a.steps,self.name) end
     refresh()
    end)
    function b:set(name)
     self.name=name
     local info=name and C_Spell.GetSpellInfo(name)
     self.icon:SetTexture(info and info.iconID or nil)
     self.t:SetText(name and (not trained(name) and "|cffff997eSkipped|r" or (#name>8 and name:sub(1,7).."." or name)) or tostring(pos or ""))
    end
    return b
   end
   for j=1,8 do
    local x=22+(j-1)*83
    slots[j]=chip(x,131,j)
    if j<8 then bar(x+56,156,26,2,.16,.46,.49) caption(w,x+68,150,14,false):SetText(">") end
   end
   caption(w,22,203,505,false):SetText("|cff56dfc602   LEARNED ATTACKS|r    Click to append or drag to insert")
   for j=1,10 do pool[j]=chip(22+(j-1)*64,229) end
   caption(w,22,300,640,false):SetText("|cff56dfc603   FIRST MATCH|r    Click to cycle   /   Right-click to reverse   /   Hover the suggested tile and press your key")
   bar(32,334,2,90,.16,.46,.49)
   for j,k in ipairs({"crit","hp","mp"}) do
    local y=320+(j-1)*32
    bar(32,y+14,21,2,.16,.46,.49)
    local function adjust(_,key)
     local d=key=="RightButton" and -5 or 5
     a[k]=math.max(k=="hp" and a.crit+5 or 5,math.min(k=="crit" and a.hp-5 or 95,a[k]+d))
     refresh()
    end
    local left=control(w,53,y,205,28,"",adjust)
    left:RegisterForClicks("LeftButtonUp","RightButtonUp")
    caption(w,269,y+8,45,false):SetText("then")
    local right=control(w,309,y,351,28,"",function(_,key)
     if j==3 then w:Hide() SlashCmdList.ZFSOLOKEY("supplies") return end
     local field=j==1 and "last" or "first"
     local n=0
     for z,s in ipairs(heals) do if a[field]==s then n=z end end
     a[field]=heals[(n-1+(key=="RightButton" and -1 or 1))%#heals+1]
     refresh()
    end)
    right:RegisterForClicks("LeftButtonUp","RightButtonUp")
    rows[j]={left,right}
   end
   local hover=control(w,53,416,205,24,"",function() a.ward=not a.ward refresh() end)
   local packButton=control(w,309,416,351,24,"",function(_,key)
    a.packAt=math.min(10,math.max(2,(a.packAt or packLimit(index))+(key=="RightButton" and -1 or 1)))
    refresh()
   end)
   packButton:RegisterForClicks("LeftButtonUp","RightButtonUp")
   local reform=control(w,184,13,103,26,"",function()
    a.reform=a.reform==false refresh()
   end)
   reform:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_TOP")
    GameTooltip:SetText("Return to "..(returnForm(index) or "form"))
    GameTooltip:AddLine("In combat, the main key shifts when unshifted with a living enemy selected. Stay on the healing tile until ready. Health controls the cue only.",1,.85,.54,true)
    GameTooltip:Show()
   end)
   reform:SetScript("OnLeave",function() GameTooltip:Hide() end)
   local hotButton=control(w,291,13,95,26,"",function()
    a.hot=not a.hot refresh()
   end)
   hotButton:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_TOP")
    GameTooltip:SetText("Before combat")
    GameTooltip:AddLine(prepLabel(index),.64,.94,.87,true)
    GameTooltip:AddLine("Start unshifted. Each press attempts one step. Existing forms are kept.",1,.85,.54,true)
    GameTooltip:Show()
   end)
   hotButton:SetScript("OnLeave",function() GameTooltip:Hide() end)
   local apply=control(w,505,447,155,32,"Apply to this group",function()
    if InCombatLockdown() or slot~=talentGroup() or not compile(index,a) then return end
    local ok,detected,source=pcall(infer)
    if ok and source and detected~=index and not (class=="DRUID" and detected==3 and index==4) then
     status:SetText("Preview only. Switch to that specialization before saving.") return
    end
    opts.slots[slot]=index opts.builds[index]=a
    w:Hide() setup() config()
   end)
   refresh=function()
    title:SetText(plans[class][index][1].."    /    Talent group "..slot..(selected==index and (a.custom and "    /    Custom" or "    /    Recommended") or "    /    Preview"))
    note:SetText(a.hot and opener(index) and ("Pre-pull    /    "..prepLabel(index)) or plans[class][index][9])
    for j,b in ipairs(slots) do b:set(a.steps[j]) end
    local list=allowedSpells()
    for j,b in ipairs(pool) do b:set(list[j]) b:SetShown(list[j]~=nil) end
    local function display(s)
     if supply(s) then return s..(supplies[s] and "" or "  /  unavailable") end
     return trained(s) and s or "Choose a trained action"
    end
    rows[1][1]:SetText("|cffff997eIf health <= "..a.crit.."%|r") rows[1][2]:SetText("Rescue   /   "..display(a.last))
    rows[2][1]:SetText("Else if health <= "..a.hp.."%") rows[2][2]:SetText("Sustain   /   "..display(a.first))
    rows[3][1]:SetText("Else if mana <= "..a.mp.."%") rows[3][2]:SetText("Approved potion   /   Open supplies")
    reform:SetShown(returnForm(index)~=nil)
    reform:SetText(a.reform==false and "Return   Off" or "Return   On")
    local hot=opener(index)
    hotButton:SetShown(hot~=nil)
    if hot then hotButton:SetText("Pre-pull    /    "..(a.hot and "On" or "Off")) end
    local spell=packSpell(index)
    packButton:SetText(spell and ("Pack   /   "..(a.packAt or packLimit(index)).."+ seen    >    "..spell..(ground[spell] and " at feet" or "")) or "Pack   /   Focus adds individually")
    packButton:SetEnabled(spell~=nil)
    local macro,msg=compile(index,a)
    hover:SetText("Hostile hover    "..(a.ward and (macro and macro:find("reset=4 Moonfire,Insect Swarm",1,true) and "2 DoTs" or "On") or "Off"))
    apply:SetEnabled(macro~=nil)
    status:SetText(msg or (#guarded(macro).." / 255 bytes    •    "..opts.key.."    •    Save before changing specs or opening supplies"))
   end
   loadPlan=function(i,reset)
    index=i slot=talentGroup()
    local source=not reset and opts.builds[i] or preset(i)
    a={steps={},mode=4,custom=source.custom or false,packAt=source.packAt,hot=source.hot,reform=source.reform}
    for _,k in ipairs(fields) do if k~="mode" then a[k]=source[k] end end
    for _,s in ipairs(source.steps) do a.steps[#a.steps+1]=s end
    if #a.steps==0 then a.steps=preset(i).steps end
    refresh()
   end
   w.open=function() loadPlan(selected) w:Show() end
  end
  editor.open()
 end
 SLASH_ZFSOLOFLOW1="/zfsflow"
 SlashCmdList.ZFSOLOFLOW=openFlow
 local function drawShop()
  if not shopping then return end
  local records=shoppingRows()
  local size=5
  page=math.max(1,math.min(page,math.ceil(#records/size)))
  local shown=math.min(size,#records-(page-1)*size)
  shopping:SetHeight(104+math.max(1,shown)*27)
  shopping.subtitle:SetText(#records>0 and "|cff91afc3ITEM                                    BAG / GOAL       NEED|r" or "|cff91afc3PACK CHECK|r")
  shopping.empty:SetShown(#records==0)
  local any=false
  for _,v in pairs(opts.minimum) do if v>0 then any=true break end end
  shopping.empty:SetText(any and "|cff56dfc6Ready   •   All targets met|r" or "Choose your starting quantities below.")
  for i,b in ipairs(shopping.rows) do
   local r=records[(page-1)*size+i]
   b:SetShown(r~=nil)
   if r then
    b.id=r.id b.icon:SetTexture(C_Item.GetItemIconByID(r.id) or 134400)
    b.name:SetText(r.name)
    b.help,b.quest=r.help,r.quest
    b.have:SetText(r.where or (r.have.." / "..r.target))
    b.need:SetText(r.task or ((r.stone and "Make " or "Get ")..r.need))
   end
  end
  local y=66+math.max(1,shown)*27
  for i,b in ipairs(shopping.footer) do
   b:ClearAllPoints() b:SetPoint("TOPLEFT",({12,168,264})[i],-y)
   if i==2 then b:SetShown(#records>size) b:SetText("Next   "..page.."/"..math.ceil(#records/size)) end
  end
 end
 local function makeShop()
  shopping=CreateFrame("Frame","ZFSoloShopping",UIParent)
  local s=shopping
  s:Hide() s:SetWidth(320) s:SetClampedToScreen(true)
  s:EnableMouse(true) s:SetMovable(true) s:RegisterForDrag("LeftButton")
  local point=data().shopPoint
  if point then s:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",point[1]*UIParent:GetWidth(),point[2]*UIParent:GetHeight())
  else s:SetPoint("TOPLEFT",UIParent,"TOPLEFT",26,-124) end
  s:SetScript("OnDragStart",function(self) self:StartMoving() end)
  s:SetScript("OnDragStop",function(self)
   self:StopMovingOrSizing()
   data().shopPoint={self:GetLeft()/UIParent:GetWidth(),self:GetTop()/UIParent:GetHeight()}
  end)
  paint(s,.014,.034,.058)
  caption(s,14,13,239,true):SetText("|cff56dfc6ZF|r    Shopping list")
  s.subtitle=caption(s,14,40,300,false)
  s.empty=caption(s,15,64,293,true)
  control(s,259,8,49,22,"Hide",function() data().shopHidden=true s:Hide() end)
  s.rows={}
  for i=1,5 do
   local b=CreateFrame("Frame",nil,s)
   b:EnableMouse(true) b:SetSize(296,25) b:SetPoint("TOPLEFT",12,-(56+(i-1)*27))
   s.rows[i]=b paint(b,.036,.074,.103)
   b.icon=b:CreateTexture(nil,"ARTWORK") b.icon:SetPoint("LEFT",4,0) b.icon:SetSize(18,18)
   b.name=caption(b,27,7,148,false)
   b.have=caption(b,176,7,54,false) b.have:SetJustifyH("CENTER")
   b.need=caption(b,228,7,61,false) b.need:SetJustifyH("RIGHT") b.need:SetTextColor(1,.79,.44)
   b:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
    if self.help then
     GameTooltip:SetText("Mallet of Zul'Farrak")
     GameTooltip:AddLine(self.help,1,.9,.65,true)
     GameTooltip:AddLine(self.quest,.63,.85,.98,true)
    else GameTooltip:SetItemByID(self.id) end
    GameTooltip:Show()
   end)
   b:SetScript("OnLeave",function()GameTooltip:Hide()end)
  end
  s.footer={control(s,12,0,141,25,"Set pack targets",function()SlashCmdList.ZFSOLOKEY("supplies")end),
   control(s,168,0,88,25,"Next",function() page=page*5>=#shoppingRows() and 1 or page+1 drawShop() end),
   control(s,264,0,44,25,"Menu",function()showHub()end)}
  s:SetScript("OnUpdate",function(self,dt) self.delay=(self.delay or 0)+dt if self.delay>=2 then self.delay=0 drawShop() end end)
 end
 updateShop=function()
  local d=data()
  if InCombatLockdown() or IsInInstance() or d.shopHidden then
   if shopping then shopping:Hide() end
   return
  end
  if not shopping and #shoppingRows()==0 then return end
  if not shopping then makeShop() end
  drawShop() shopping:Show()
 end
 showShop=function()
  if InCombatLockdown() then return end
  settings()
  if shopping and shopping:IsShown() then data().shopHidden=true shopping:Hide() return end
  if not shopping then makeShop() end
  data().shopHidden=false
  drawShop() shopping:Show()
 end
 local hub
 local function placeIcon()
  local theta=math.rad(data().angle or 154)
  local dx,dy=math.cos(theta),math.sin(theta)
  local rect=GetMinimapShape and GetMinimapShape()=="SQUARE"
  local scale=rect and 1/math.max(math.abs(dx),math.abs(dy)) or 1
  iconButton:ClearAllPoints()
  iconButton:SetPoint("CENTER",Minimap,"CENTER",dx*scale*(Minimap:GetWidth()/2+10),dy*scale*(Minimap:GetHeight()/2+10))
 end
 local function minimap()
  if not Minimap then return end
  if not iconButton then
   local b=CreateFrame("Button","ZFSoloMinimapButton",UIParent)
   iconButton=b b:SetSize(32,32) b:SetFrameStrata("MEDIUM") b:SetFrameLevel(Minimap:GetFrameLevel()+12)
   b:RegisterForClicks("LeftButtonUp","RightButtonUp","MiddleButtonUp") b:RegisterForDrag("LeftButton")
   local t=b:CreateTexture(nil,"BACKGROUND") t:SetAllPoints() t:SetTexture("Interface\\Buttons\\WHITE8X8") t:SetVertexColor(.015,.055,.08,1)
   local mask=b:CreateMaskTexture() mask:SetAllPoints() mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask") t:AddMaskTexture(mask)
   local edge=b:CreateTexture(nil,"ARTWORK") edge:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder") edge:SetSize(53,53) edge:SetPoint("TOPLEFT",-1,1)
   local l=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall") l:SetPoint("CENTER",0,0) l:SetText("|cff64f9dbZF|r")
   b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
   b:SetScript("OnClick",function(_,button)
    if InCombatLockdown() then return end
    if button=="RightButton" then showHub()
    elseif button=="MiddleButton" then SlashCmdList.ZFSOLO("stats")
    elseif select(8,GetInstanceInfo())==209 then SlashCmdList.ZFSOLO("")
    else showShop() end
   end)
   b:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_LEFT") GameTooltip:SetText("Zul'Farrak Solo")
    GameTooltip:AddLine("Left   •   Shopping list or ZF guide",.45,1,.86)
    GameTooltip:AddLine("Right   •   Menu and commands",1,1,1)
    GameTooltip:AddLine("Middle   •   Run ledger",1,1,1)
    GameTooltip:AddLine("Drag to reposition",.62,.76,.85) GameTooltip:Show()
   end)
   b:SetScript("OnLeave",function()GameTooltip:Hide()end)
   b:SetScript("OnDragStart",function(self)
    GameTooltip:Hide()
    self:SetScript("OnUpdate",function()
     local mx,my=Minimap:GetCenter() local x,y=GetCursorPosition() local scale=Minimap:GetEffectiveScale()
     data().angle=math.deg(math.atan2(y/scale-my,x/scale-mx))
     placeIcon()
    end)
   end)
   b:SetScript("OnDragStop",function(self)self:SetScript("OnUpdate",nil)end)
   Minimap:HookScript("OnHide",function()b:Hide()end)
   Minimap:HookScript("OnShow",function()b:SetShown(not data().hideIcon) placeIcon()end)
  end
  iconButton:SetShown(not data().hideIcon and Minimap:IsVisible())
  placeIcon()
 end
 showHub=function()
  if InCombatLockdown() then return end
  if hub then hub:SetShown(not hub:IsShown()) return end
  local h=CreateFrame("Frame","ZFSoloHub",UIParent)
  hub=h h:SetSize(312,347) h:SetPoint("CENTER") h:SetFrameStrata("DIALOG") h:EnableMouse(true)
  table.insert(UISpecialFrames,"ZFSoloHub")
  paint(h,.014,.034,.058)
  caption(h,15,15,238,true):SetText("|cff56dfc6ZF|r    Solo farm")
  control(h,248,10,50,22,"Close",function()h:Hide()end)
  for i,r in ipairs({
   {"Shopping list","/zfs shop","shop"},{"Pack targets","/zfs supplies","supplies"},
   {"Class and key","/zfskey","controls"},{"Run ledger","/zfs stats","stats"},
   {"Route guide","/zfs",""},{"Wall jump","/zfs 4","4"},
   {"Review loot in chat","/zfsvendor list","loot"},{"Toggle minimap icon","/zfs icon","icon"}
  }) do
   local cmd=r[3]
   local b=control(h,14,43+(i-1)*34,284,31,"",function()
    h:Hide()
    if cmd=="loot" then SlashCmdList.ZFSOLOV("list") else SlashCmdList.ZFSOLO(cmd) end
   end)
   caption(b,9,9,148,true):SetText(r[1])
   local text=caption(b,153,10,121,false) text:SetJustifyH("RIGHT") text:SetText("|cff56dfc6"..r[2].."|r")
  end
  caption(h,16,323,282,false):SetText("Open this menu anytime with /zfs menu")
 end
 SLASH_ZFSOLOSHOP1="/zfshop"
 SlashCmdList.ZFSOLOSHOP=showShop
 SLASH_ZFSOLOMENU1="/zfsmenu"
 SlashCmdList.ZFSOLOMENU=function(arg)
  if arg=="icon" then data().hideIcon=not data().hideIcon minimap() else showHub() end
 end
 local boot=CreateFrame("Frame")
 boot:RegisterEvent("PLAYER_ENTERING_WORLD")
 boot:RegisterEvent("UI_SCALE_CHANGED")
 boot:SetScript("OnEvent",function() C_Timer.After(2,minimap) end)

end
do
 local w=CreateFrame("Frame")
 local hidden,watched={},{}
 local pending,leaving,due=false,false,false
 local names={"ForeverAIOInstTimer","ForeverDungeonRoutesMini","ForeverAIODungeonMiniMap"}
 local function compact()
  return not leaving and ZFSoloGuide and ZFSoloGuide:IsShown() and ZFSoloLog and ZFSoloLog.fullUI==false and select(8,GetInstanceInfo())==209 and not IsInGroup()
 end
 local function restore()
  if InCombatLockdown() then due=true return end
  for f,name in pairs(hidden) do
   hidden[f]=nil
   if _G[name]==f and not f:IsShown() then pcall(f.Show,f) end
  end
 end
 local function quiet(f,name)
  if InCombatLockdown() then due=true return end
  if compact() and f:IsShown() then
   hidden[f]=name
   f:Hide()
  end
 end
 local function manage(name)
  local f=_G[name]
  if not f or not f.IsShown or not f.HookScript then return end
  if not watched[f] then
   watched[f]=true
   f:HookScript("OnShow",function(self)
    if compact() then C_Timer.After(0,function() quiet(self,name) end) end
   end)
  end
  quiet(f,name)
 end
 local function layout()
  if not compact() then restore() return end
  for _,name in ipairs(names) do pcall(manage,name) end
 end
 local function maintain()
  if InCombatLockdown() then due=true return end
  due=false
  layout()
 end
 ZFSoloLayout=maintain
 local function later()
  if pending then return end
  pending=true
  C_Timer.After(.45,function() pending=false maintain() end)
 end
 for _,ev in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD","ADDON_LOADED","GROUP_ROSTER_UPDATE","PLAYER_REGEN_ENABLED","ZONE_CHANGED_NEW_AREA"}) do w:RegisterEvent(ev) end
 w:SetScript("OnEvent",function(_,ev,name)
  if ev=="PLAYER_LEAVING_WORLD" then leaving=true restore() return end
  if ev=="ADDON_LOADED" then
   if not IsLoggedIn() or name~="ForeverAIO" then return end
  elseif ev=="PLAYER_ENTERING_WORLD" or ev=="PLAYER_LOGIN" then
   leaving=false
   C_Timer.After(2.5,maintain)
   C_Timer.After(7,maintain)
  elseif ev=="PLAYER_REGEN_ENABLED" and not due and not next(hidden) then return end
  later()
 end)
end
