-- English WoW Forever client. Optional integrations read local history only.
local function data()
 SoloGoldAtlasLog=SoloGoldAtlasLog or {}
 local db=SoloGoldAtlasLog
 db.history=db.history or {}
 db.resets=db.resets or {}
 db.entries=db.entries or {}
 return db
end
local function window(t,now)
 for i=#t,1,-1 do if now-t[i]>=3600 then table.remove(t,i) end end
 return #t,math.max(0,3600-(now-(t[1] or now-3600)))
end
-- A slot starts on a successful ZF reset. Entries and corpse runs never spend slots.
local function capacity()
 local db=data()
 local now=time()
 local n,wait=window(db.resets,now)
 if n>5 then wait=math.max(0,db.resets[n-4]+3600-now) end
 return n,wait,n,math.max(0,5-n)
end
local function slotTime(i,now)
 local times=data().resets
 local t=times[math.max(0,#times-5)+i]
 local left=t and math.max(0,t+3600-now) or 0
 if left==0 then return "Ready",.24,.87,.55 end
 local text=string.format("%02d:%02d",math.floor(left/60),left%60)
 if left<=300 then return text,1,.79,.18 end
 return text,1,.32,.32
end
local function newEntry(db,at,gold)
 local r=db.history[1]
 if not r or not db.openRun or r.id~=db.openRun then
  db.serial=(db.serial or 0)+1
  r={id=db.serial,started=at,raw=0,sold=0,vendor=0,seconds=0,trace={}}
  db.openRun=r.id
  window(db.entries,at) table.insert(db.entries,at)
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
 local r=db.history[1]
 if r and r.id==db.openRun then r.resetAt=now end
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
    db.items[g]={id=id,n=i.stackCount,at=time(),run=data().openRun,protectedByBags=(EUI_CategoryManager or EUI_Bags) and true or nil}
    r.n=r.n-i.stackCount
    added[g]=nil
    if r.n==0 then requests[id]=nil end
    changed=true
   end
   local m=db.items[g]
   if m and (m.id~=id or m.n~=i.stackCount) then db.items[g]=nil changed=true end
  end)
  ready=true
  if changed and not InCombatLockdown() and EUI_Bags and EUI_Bags.IsShown and EUI_Bags:IsShown() and EUI_Bags.RefreshInventory then EUI_Bags:RefreshInventory() end
 end
 local patterns={}
 for _,fmt in ipairs({LOOT_ITEM_SELF_MULTIPLE,LOOT_ITEM_SELF}) do
  local p=fmt:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])","%%%1")
  patterns[#patterns+1]="^"..p:gsub("%%%%s","(.+)"):gsub("%%%%d","(%%d+)").."$"
 end
 local function receipt(msg)
  if not ready or not tracking or (IsInGroup and IsInGroup()) or select(8,GetInstanceInfo())~=209 or (issecretvalue and issecretvalue(msg)) then return end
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
  if r.protectedByBags and not (cm and bags) then return "hold" end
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
  if C_EquipmentSet and C_EquipmentSet.GetEquipmentSetIDs then
   for _,set in ipairs(C_EquipmentSet.GetEquipmentSetIDs()) do
    local ids=C_EquipmentSet.GetItemIDs(set)
    if not ids then return "hold" end
    for _,item in pairs(ids) do if item==id then return "hold" end end
   end
  end
  local a=cm and cm:GetAssignment(id)
  if a and a~=cm.JUNK_KEY then return "hold" end
  local bound=i.isBound
  if bound==nil and bind==1 and C_Item.IsBound then
   bound=C_Item.IsBound(ItemLocation:CreateFromBagAndSlot(b,s))
  end
  if quality==0 or ((c==2 or c==4) and (quality<2 or (bind==1 and bound==true))) or
    (quality==1 and (c==0 or c==6 or (c==15 and sc==0)) and bind==0) then
   return "vendor",price*i.stackCount,quality==0 or ((c==2 or c==4) and bind==1 and bound==true)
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
 local function sell(token,approved,automatic)
  if not valid(token) then return end
  busy=token
  merchant:SetText("Selling ZF loot...")
  local seen,total,count={},0,0
  local function finish()
   if busy==token then busy=nil refresh() end
   if count>0 then print("Solo Gold Atlas: "..count.." stacks sold for "..zfMoney(total)) end
  end
  local function step()
   if not valid(token) or (EUI_Bags and EUI_Bags._junkSelling) or (automatic and db.reviewOnly) then finish() return end
   local sent=false
   scan(function(g,i,b,s)
    if not approved[g] or seen[g] or not db.items[g] then return end
    local ok,kind,price,auto=pcall(assess,g,i,b,s)
    if not ok or (automatic and not auto) or kind~="vendor" or approved[g]~=price then return end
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
  desk.slots:SetText((free<=3 and "|cffffae57" or "|cff61e5cb")..free.." free|r    /    "..left.." ZF resets left"..(left==0 and ("   •   ~"..math.ceil(wait/60).." min") or ""))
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
  desk=CreateFrame("Frame","SoloGoldAtlasSpace",UIParent)
  desk:SetSize(532,422) desk:SetPoint("CENTER")
  desk:SetFrameStrata("DIALOG") desk:SetClampedToScreen(true)
  desk:SetMovable(true) desk:EnableMouse(true) desk:RegisterForDrag("LeftButton")
  desk:SetScript("OnDragStart",desk.StartMoving) desk:SetScript("OnDragStop",desk.StopMovingOrSizing)
  table.insert(UISpecialFrames,"SoloGoldAtlasSpace")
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

 SlashCmdList.SGASPACE=ZFV.toggleDesk
 local function makeReview()
  review=CreateFrame("Frame","SoloGoldAtlasReview",UIParent)
  review:SetSize(498,446)
  review:SetPoint("CENTER")
  review:SetFrameStrata("DIALOG")
  review:EnableMouse(true)
  review:Hide()
  table.insert(UISpecialFrames,"SoloGoldAtlasReview")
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
   merchant=CreateFrame("Button","SoloGoldAtlasMerchant",UIParent)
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
    seq=seq+1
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
 -- One pass per merchant visit. Rebuild after other junk sellers settle.
 local function autoSale(token,tries)
  if not valid(token) or busy or db.reviewOnly or (review and review:IsShown()) then return end
  if EUI_Bags and EUI_Bags._junkSelling then
   if tries<20 then C_Timer.After(.25,function() autoSale(token,tries+1) end) end
   return
  end
  local batch={}
  scan(function(g,i,b,s)
   if not db.items[g] then return end
   local ok,k,v,auto=pcall(assess,g,i,b,s)
   if ok and k=="vendor" and auto then batch[g]=v end
  end)
  if next(batch) then sell(token,batch,true) end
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
   SoloGoldAtlasLog.zfVendor=SoloGoldAtlasLog.zfVendor or {items={},sales={}}
   db=SoloGoldAtlasLog.zfVendor
   if not db.pause and not db.reviewOnly and not db.autoNotice then
    print("Solo Gold Atlas  •  Auto-sale enabled for tracked solo ZF greys and eligible bound gear. Use /goldatlas vendor review to require confirmation.")
    db.autoNotice=true
   end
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
    local token=seq
    if not db.pause and not db.reviewOnly and not IsShiftKeyDown() then
     C_Timer.After(1.8,function() if token==seq then refresh() autoSale(token,0) end end)
    end
    refresh()
   elseif e=="BAG_UPDATE_DELAYED" and open then refresh()
   elseif e=="CHAT_MSG_LOOT" then receipt(msg)
   elseif e=="PLAYER_EQUIPMENT_CHANGED" then rememberEquipment()
   elseif tracking then later() end
  end
 end)

 SlashCmdList.SGAV=function(arg)
  if not db then return end
  if arg=="preview" then showReview({{g=1,link="Sample armor",n=1,price=12345},{g=2,link="Sample trinket",n=2,price=3750}}) return end
  if arg=="off" or arg=="review" or arg=="auto" or arg=="on" then
   db.pause=arg=="off"
   db.reviewOnly=arg=="review"
   seq=seq+1 busy=nil
   if review then review:Hide() end
  end
  if open then refresh() end
  local n,h,v=0,0,0
  scan(function(g,i,b,s)
   if db.items[g] then
    local ok,k,price=pcall(assess,g,i,b,s)
    if ok and k=="vendor" then n=n+1 v=v+price else h=h+1 end
    if arg=="list" then print((i.hyperlink or i.itemID).." x"..i.stackCount.."  "..(ok and k or "hold")) end
   end
  end)
  print("Solo Gold Atlas vendor "..(db.pause and "paused" or db.reviewOnly and "review at vendor" or "auto gear + greys").." | "..n.." stacks, "..zfMoney(v).." | "..h.." held | "..(tracking and ready and "ZF tracking" or "outside ZF"))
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
 {"Antu'sul",8127,"Clear the ravine first. Fight on cleared ground.\nWard first, then servant, then boss. Heal early."},
 {"Theka",7272,"Avoid fresh scarabs. Stop Fevered Plague.\nTransform blocks physical and shadow damage."},
 {"Zum'rah",7271,"Stay clear of graves. Break the summoning ward.\nStop Healing Wave, then Shadow Bolt Volley."},
 {"Wall jump",0,"Mount on the block. Jump into the seam.\nDismount midair. Steady on the wall."},
 {"Ruuzlu",7797,"Clear the terrace patrol first. Pull at full health.\nKill Ruuzlu first. Stay above Execute range."},
 {"Chief Ukorz",7267,"Keep distance from Wide Slash. Defend on\nEnrage. Loot both, then drop toward the pool."},
 {"Velratha",7795,"Isolate the patrol before ringing the gong.\nStop heals and volleys. Break the ward."},
 {"Gahz'rilla",7273,"Bring the mallet. Pull under the arch for Slam.\nTop off before Freeze Solid. Stop Icicle."},
 {"Exit",0,"Ride south to the entrance. Check rare spawns.\nLeave the instance before resetting."}
}
local clockText,options,rateText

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
 if not l or not l.IsRunning or not l.Shown or not l.Get or not DungeonNavData or not DungeonNavData[209] or not l.IsRunning() then return end
 local x,y,z,face,age,_,err=l.Shown()
 if not x or not y or not age or age>1.5 or not err or err>6 then return end
 local a,b,c,_,rawAge,_,spread=l.Get()
 local f=(GetPlayerFacing and GetPlayerFacing()) or face
 if not f then return end
 local t=DungeonNavData[209].w2p
 if not t then return end
 if a and b and rawAge and spread and rawAge<.4 and spread<3 then x,y,z,age,err=a,b,c,rawAge,spread end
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
-- Optional sightings never advance a boss or take control of targeting.
local rare={names={[10080]="Sandarr Dunereaver",[10081]="Dustwraith",[10082]="Zerillis"}}
-- Rows follow the three Forever talent trees. Extra role rows are separate.
-- Each row supplies a servant tactic and a survival plan even without spell data.
local builds={
 DRUID={
  {102,"Balance","Keep range and weave casts","Heal before resuming casts"},
  {103,"Feral","Pool energy for the servant","Leave cat to heal in a safe gap"},
  {105,"Restoration","Refresh HoTs before attacking","Keep HoTs rolling while moving"},
  {104,"Feral Tank","Keep adds in front in bear","Stay in bear under melee pressure"}},
 HUNTER={
  {253,"Beast Mastery","Send your pet onto the servant","Let your pet tank while you retreat"},
  {254,"Marksmanship","Keep shot range on the servant","Break off long shots and kite"},
  {255,"Survival","Trap adds on cleared ground","Kite through your trap lane"}},
 MAGE={
  {62,"Arcane","Save mana for the next summon","Keep mana for a defensive"},
  {63,"Fire","Use short casts during switches","Move between instant casts"},
  {64,"Frost","Slow the servant and kite","Root adds and open distance"}},
 PALADIN={
  {65,"Holy","Use damage between heals","Heal before the next melee hit"},
  {66,"Protection","Face adds and keep blocking","Keep your shield facing the pack"},
  {70,"Retribution","Focus melee bursts on the add","Make room for a self heal"}},
 PRIEST={
  {256,"Discipline","Shield before switching to damage","Shield before a direct heal"},
  {257,"Holy","Weave damage between heals","Start a direct heal early"},
  {258,"Shadow","Drain the servant at range","Leave shadow if healing requires it"}},
 ROGUE={
  {259,"Assassination","Spend points before switching","Avoid trading hits with the pack"},
  {260,"Combat","Cleave only on cleared ground","Face attackers while dodging"},
  {261,"Subtlety","Control one add and burst another","Keep an escape route clear"}},
 SHAMAN={
  {262,"Elemental","Use short casts on the servant","Keep mana for a quick heal"},
  {263,"Enhancement","Save a shock for enemy heals","Break melee to heal early"},
  {264,"Restoration","Weave shocks between heals","Heal before damage casts"}},
 WARLOCK={
  {265,"Affliction","Drain the servant after DoTs","Stop trading health for mana"},
  {266,"Demonology","Send your demon onto the add","Let your demon hold pressure"},
  {267,"Destruction","Burst the servant before long casts","Stop casting and make space"}},
 WARRIOR={
  {71,"Arms","Pool rage for the servant","Swap to defense before low HP"},
  {72,"Fury","Focus rage on one servant","Stop chasing and face the pack"},
  {73,"Protection","Face the pack and shield the burst","Keep attackers in front to block"}},
}
-- Quick ward hit, sustain, emergency, interrupt. Never infer a spell from spec.
local tools={
 DRUID={"Moonfire","Regrowth|Rejuvenation|Healing Touch","Barkskin|Frenzied Regeneration","Solar Beam|Bash"},
 HUNTER={"Arcane Shot",nil,"Deterrence|Feign Death","Silencing Shot"},
 MAGE={"Fire Blast","Ice Barrier|Mana Shield","Ice Block|Blink","Counterspell"},
 PALADIN={"Judgement","Flash of Light|Holy Light","Divine Shield|Lay on Hands","Hammer of Justice"},
 PRIEST={nil,"Power Word: Shield|Flash Heal|Renew","Desperate Prayer|Power Word: Shield","Silence"},
 ROGUE={"Sinister Strike","Evasion","Vanish|Evasion","Kick"},
 SHAMAN={"Frost Shock","Lesser Healing Wave|Healing Wave","Nature's Swiftness|Lesser Healing Wave","Earth Shock"},
 WARLOCK={"Shadowburn","Drain Life","Death Coil|Drain Life","Spell Lock"},
 WARRIOR={"Heroic Strike","Shield Block|Demoralizing Shout","Shield Wall|Last Stand","Pummel|Shield Bash"},
}
-- Spec tools take precedence when actually learned. No availability or cooldown claims.
local preferred={
 [104]={heal="Frenzied Regeneration",rescue="Barkskin"},
 [105]={heal="Swiftmend|Regrowth"},
 [64]={heal="Ice Barrier",rescue="Ice Block"},
 [65]={heal="Holy Shock|Flash of Light"},
 [66]={rescue="Divine Protection"},
 [256]={heal="Power Word: Shield"},
 [257]={heal="Flash Heal|Renew"},
 [258]={heal="Power Word: Shield|Renew"},
 [264]={heal="Lesser Healing Wave",rescue="Nature's Swiftness"},
 [73]={rescue="Last Stand|Shield Wall",interrupt="Shield Bash"},
}
local function learned(names)
 if not names then return end
 for name in names:gmatch("[^|]+") do
  local ok,id=pcall(function()
   if C_Spell and C_Spell.GetSpellInfo then
    local info=C_Spell.GetSpellInfo(name)
    if info and info.spellID then return info.spellID end
   end
   if GetSpellInfo then return select(7,GetSpellInfo(name)) end
  end)
  if ok and id then
   for _,fn in pairs({IsPlayerSpell,C_SpellBook and C_SpellBook.IsSpellKnown,IsSpellKnown}) do
    local success,known=pcall(fn,id)
    if success and not (issecretvalue and issecretvalue(known)) and known then return name end
   end
  end
 end
end
local function treeChoice()
 local config=C_ClassTalents.GetActiveConfigID()
 local tree=C_Traits.GetConfigInfo(config).treeIDs[1]
 local groups=C_Traits.GetGroupDisplayInfoByTreeID(tree)
 if #groups~=3 then return end
 local ids,index={},{}
 for i,g in ipairs(groups) do ids[i]=g.groupID index[g.groupID]=i end
 local points,best,tied=0,nil,false
 for _,g in ipairs(C_Traits.GetGroupCurrencyInfo(config,ids)) do
  local spent=g.currencyInfos[1].spent or 0
  if spent>points then best,points,tied=index[g.traitNodeGroupID],spent,false
  elseif spent==points then tied=true end
 end
 if not tied then return best end
end
local function detectBuild(forceBear)
 local class=select(2,UnitClass("player"))
 local rows=builds[class]
 local row,source
 if rows then
  local ok,id,role=pcall(function()
   local api=C_SpecializationInfo or _G
   local idx=api.GetSpecialization()
   if idx then
    local spec,_,_,_,r=api.GetSpecializationInfo(idx)
    return spec,r
   end
  end)
  if ok then
   for _,v in ipairs(rows) do if v[1]==id then row=v source="specialization" end end
  end
  local read,index=pcall(treeChoice)
  if read and index and rows[index] then
   if not (rows[4] and row==rows[4] and index==2) then row=rows[index] source="talents" end
  end
  local form=rows[4] and GetShapeshiftFormID and GetShapeshiftFormID()
  if rows[4] and ((row==rows[2] and role=="TANK") or forceBear or (forceBear==nil and (form==5 or form==8))) then
   row=rows[4] source="bear"
  end
  if db and db.profile and rows[db.profile] then row=rows[db.profile] source="manual" end
 end
 local kit=tools[class] or {}
 local special=row and preferred[row[1]] or {}
 local profile={class=class,name=row and row[2] or "General",source=source or "class",
  tactic=row and row[3] or "Focus one servant at a time",plan=row and row[4] or "Recover before the next hit",
  ward=learned(kit[1]),heal=learned(special.heal) or learned(kit[2]),rescue=learned(special.rescue) or learned(kit[3]),interrupt=learned(special.interrupt) or learned(kit[4])}
 if row and row[1]==104 then
  -- Leaving bear to cast a ranged spell can undo the defensive benefit.
  profile.ward="Melee"
  profile.heal=learned("Frenzied Regeneration")
  profile.rescue=learned("Frenzied Regeneration")
  profile.interrupt=learned("Bash")
  profile.plan="Stay in bear and defend"
 elseif row and row[1]==103 then
  profile.ward="Melee"
  profile.interrupt=nil
 end
 if row and row[1]==102 and learned("Wrath") and learned("Starfire") then
  profile.tactic="Wrath  >  Starfire  >  Starfire"
 end
 return profile
end
local buildInfo={tactic="Focus one servant at a time",plan="Recover before the next hit",name="General"}
local function thresholds()
 return (db and db.healAt or 55),(db and db.rescueAt or 35)
end
local cachedNormal,cachedBear
local function refreshBuild()
 if InCombatLockdown() then return end
 local ok,p=pcall(detectBuild)
 if ok then
  buildInfo=p
  cachedNormal=p
  cachedBear=nil
  if p.class=="DRUID" and not db.profile then
   local normalOk,normal=pcall(detectBuild,false)
   if normalOk then cachedNormal=normal end
   local success,bear=pcall(detectBuild,true)
   if success then cachedBear=bear end
  end
 end
end
local function routeNote()
 if not step or not note then return end
 if type(panel.wallText)=="string" and (step==4 or step==5) then note:SetText(panel.wallText) return end
 if rare.id and step~=4 and step~=5 then
  note:SetText("|cffffcc66Optional rare   /   "..rare.names[rare.id].."|r\n"..rare.source.."   /   Isolate or follow the route.")
  return
 end
 if step==1 and buildInfo.name~="General" then
  note:SetText(buildInfo.tactic.."\nWard > Servant > Boss    •    Recover at "..thresholds().."%")
  return
 end
 note:SetText(steps[step][3])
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

 panel.routeStage=step
 routeNote()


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
 panel=CreateFrame("Frame","SoloGoldAtlasGuide",UIParent)
 panel.updateRouteNote=routeNote
 panel:SetSize(350,354)
 local function syncExtra() if SoloGoldAtlasLayout then SoloGoldAtlasLayout() end end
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
 title=label(15,25,191,"GameFontNormalLarge")
 title:SetTextColor(.94,1,1)
 clockText=label(209,25,126,"GameFontHighlight")
 clockText:SetJustifyH("RIGHT")
 clockText:SetText("ZUL'FARRAK")
 panel.dots={}
 for i=1,5 do
  local dot={}
  for k=1,3 do
   local t=panel:CreateTexture(nil,"OVERLAY")
   t:SetPoint("CENTER",panel,"TOPLEFT",213+(i-1)*14,-32)
   t:SetSize(k==2 and 8 or (k==1 and 4 or 10),k==2 and 8 or (k==1 and 10 or 4))
   dot[k]=t
  end
  panel.dots[i]=dot
 end


 panel.space=button("Field ledger",14,295,119,gateOrRetry)
 panel.space:SetHeight(19)
 rateText=label(140,300,190,"GameFontHighlightSmall")
 rateText:SetJustifyH("RIGHT")

 note=label(15,263,320,"GameFontHighlight")
 note:SetSpacing(2)
 note:SetTextColor(.82,.88,.94)
 nav=label(15,227,320,"GameFontHighlight")
 nav:SetTextColor(.32,1,.83)
 local stats=CreateFrame("Button",nil,panel)
 stats:SetSize(135,25) stats:SetPoint("TOPRIGHT",-12,-20)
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
 options=button("Menu",133,316,114,function() SlashCmdList.SGAMENU() end)
 local zoom
 zoom=button(db.zfWide and "Near" or "Far",251,316,41,function()
  db.zfWide=not db.zfWide
  zoom:SetText(db.zfWide and "Near" or "Far")
  if preview then demo() end
 end)
 button("Hide",296,316,41,function() panel:Hide() end)
end

local function wrap(a) return (a+math.pi)%(2*math.pi)-math.pi end
-- One local warning, independent of the route window. No input handling.
local alerts={next=0,events={}}
local function readable(v)
 if not (issecretvalue and issecretvalue(v)) then return v end
end
local function showAlert(action,reason,color)
 if not alerts.box then
  local box=CreateFrame("Frame",nil,UIParent)
  alerts.box=box
  box:SetSize(390,64) box:SetPoint("CENTER",UIParent,"CENTER",0,math.min(300,UIParent:GetHeight()*.26))
  box:SetFrameStrata("HIGH") box:EnableMouse(false)
  fill(box,.023,.038,.057,.94)
  local bar=box:CreateTexture(nil,"ARTWORK")
  bar:SetPoint("TOPLEFT") bar:SetPoint("BOTTOMLEFT") bar:SetWidth(4)
  alerts.bar=bar
  alerts.title=box:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
  alerts.title:SetPoint("TOP",0,-10)
  alerts.text=box:CreateFontString(nil,"OVERLAY","GameFontHighlight")
  alerts.text:SetPoint("BOTTOM",0,10)
  alerts.spell=box:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
  alerts.spell:SetPoint("TOP",box,"BOTTOM",0,-3)
 end
 local red=color=="red"
 alerts.bar:SetColorTexture(1,red and .32 or .76,.23,1)
 alerts.title:SetTextColor(1,red and .48 or .83,.37)
 alerts.title:SetText(action) alerts.text:SetText(reason)
 alerts.box:Show()
end
local function clearAlert()
 if alerts.layer then alerts.layer:Hide() end
 alerts.last=nil
 if alerts.box then alerts.box:Hide() end
 if next(alerts.events) then alerts.events={} end alerts.next=0 alerts.preview=nil
end
local hazards={
 ["Greater Healing Ward"]={110,"Destroy the healing ward","It heals the entire pack"},
 ["Healing Ward"]={110,"Destroy the healing ward","It heals the entire pack"},
 ["Ward of Zum'rah"]={100,"Destroy the summoning ward","Stop the skeletons"},
 ["Lava Spout Totem"]={90,"Move out of the fire","Step away from the Lava Spout Totem","red"},
 ["Earthgrab Totem"]={80,"Break Earthgrab","Clear the root before moving"},
 ["Servant of Antu'sul"]={75,"Kill the servant","Finish it before Petrify"},
 ["Sul'lithuz Broodling"]={65,"Clear the broodlings","Group them on cleared ground"}
}
local casts={
 ["Healing Ward"]="Stop the ward cast",["Flash Heal"]="Interrupt Flash Heal",
 ["Healing Wave"]="Interrupt Healing Wave",["Healing Wave of Antu'sul"]="Stop the heal",
 ["Shadow Bolt Volley"]="Interrupt the volley",["Fevered Plague"]="Stop Fevered Plague",
 ["Icicle"]="Interrupt Icicle",["Petrify"]="Stop Petrify",["Freeze Solid"]="Get ready for Freeze Solid",
 ["Wide Slash"]="Move out of melee range",["Enrage"]="Kite the chief",["Slam"]="Get under the arch"
}
local function castCue(name,locked)
 local title=casts[name]
 if not title then return end
 if locked then return {82,"Brace for "..name,"Cannot interrupt  •  Use a defensive","red"} end
 return {name=="Healing Ward" and 108 or 95,title,buildInfo.interrupt and (buildInfo.interrupt.." if ready") or name.."  •  Watch the cast bar"}
end
local function enabled()
 return live and db and db.alerts~=false and InCombatLockdown() and not IsInGroup() and select(8,GetInstanceInfo())==209
end
-- Map 209 encounter IDs. The chief event does not confirm a separate Ruuzlu kill.
local encounterStage={[595]=1,[596]=2,[597]=3,[600]=6,[593]=7,[594]=8}
local function onCast(_,event,unit,guid,id,difficultySize,success)
 if event=="CHAT_MSG_MONSTER_YELL" then
  if alerts.opening and enabled() and GetTime()-alerts.opening>8 then
   alerts.events.servants={{98,"Check for a servant","Switch if present  •  Kill healing wards first","red"},GetTime()+5}
   alerts.next=0
  end
  return
 end
 if event=="ENCOUNTER_START" or event=="ENCOUNTER_END" then
  if not live or select(8,GetInstanceInfo())~=209 then return end
  alerts.nextInstant=nil alerts.opening=nil alerts.checkpoint=nil alerts.events.servants=nil
  if event=="ENCOUNTER_START" then
   if readable(unit)==595 then
    alerts.opening=GetTime()
    if run then run.lastPull={cues={}} end
   end
  else
   if readable(success)==1 and step~=4 and step<9 and (readable(guid)==steps[step][1] or encounterStage[readable(unit)]==step) then
    alerts.completed=step
   end
   clearAlert()
  end
  return
 end
 if not enabled() or not readable(unit) or
  (unit~="target" and unit~="softenemy" and not unit:match("^nameplate%d+$") and not unit:match("^boss%d+$")) then return end
 alerts.next=0
 local now=GetTime()
 local previous=alerts.events[unit]
 alerts.events[unit]=nil
 if event~="UNIT_SPELLCAST_START" and event~="UNIT_SPELLCAST_SUCCEEDED" and event~="UNIT_SPELLCAST_CHANNEL_START" then return end
 if UnitIsFriend and readable(UnitIsFriend("player",unit)) then return end
 local spell=readable(id)
 local name=({[4971]="Healing Ward",[8376]="Earthgrab Totem",[15982]="Healing Wave",[11895]="Healing Wave of Antu'sul",[11894]="Servant of Antu'sul",[8264]="Lava Spout Totem",[11899]="Healing Ward",[17843]="Flash Heal"})[spell]
 local display
 if not name and C_Spell and C_Spell.GetSpellName then
  local ok,text=pcall(C_Spell.GetSpellName,id)
  if ok then display=text name=readable(text) end
 end
 if event=="UNIT_SPELLCAST_SUCCEEDED" then
  if spell==11894 then
   alerts.events.servants={{101,"Switch to the servant","Kill healing wards first  •  Watch for Petrify","red"},now+5}
  elseif hazards[name] then
   alerts.events[name]={hazards[name],now+3}
  elseif alerts.opening and not spell and not name and issecretvalue and issecretvalue(display)
    and not previous and now>=(alerts.nextInstant or 0) then
   -- Pass the client label straight to a FontString. Never infer a hidden spell ID.
   alerts.nextInstant=now+1.25
   alerts.events.instant={{61,"Enemy ability","Check the nameplates",nil,display},now+1.65}
  end
  return
 end
 local cue=castCue(name,false)
 if not name and not spell then
  -- Restricted names may be rendered directly, never compared or saved.
  local hint="Check the enemy cast bar"
  cue={60,hint,"Enemy casting",nil,display}
 end
 if cue then alerts.events[unit]={cue,now+2.2} end
end
local watcher=CreateFrame("Frame")
for _,ev in ipairs({"CHAT_MSG_MONSTER_YELL","ENCOUNTER_START","ENCOUNTER_END","UNIT_SPELLCAST_START","UNIT_SPELLCAST_SUCCEEDED","UNIT_SPELLCAST_INTERRUPTED","UNIT_SPELLCAST_FAILED","UNIT_SPELLCAST_STOP","UNIT_SPELLCAST_CHANNEL_START","UNIT_SPELLCAST_CHANNEL_STOP"}) do
 watcher:RegisterEvent(ev)
end
watcher:SetScript("OnEvent",function(...) pcall(onCast,...) end)
local function scout()
 alerts.doctors=0
 if not live or not db or db.alerts==false then return end
 for i=1,40 do
  local u="nameplate"..i
  if readable(UnitExists(u)) and readable(UnitName(u))=="Sandfury Witch Doctor" and not readable(UnitIsDeadOrGhost(u)) then
   alerts.doctors=alerts.doctors+1
  end
 end
end
-- WoW can render restricted health as opacity even when Lua cannot compare it.
-- Only the renderer receives these values. No protected health is stored.
function alerts.healthLayer()
 if not (C_CurveUtil and C_CurveUtil.CreateCurve and UnitHealthPercent and Enum and Enum.LuaCurveType) then return "unsupported" end
 local function band(y,title,r,g,b,points)
  local curve=C_CurveUtil.CreateCurve()
  curve:SetType(Enum.LuaCurveType.Step)
  for i=1,#points,2 do curve:AddPoint(points[i],points[i+1]) end
  local f=CreateFrame("Frame",nil,alerts.layer)
  f:SetPoint("CENTER",0,y) f:SetSize(360,33) f:EnableMouse(false)
  fill(f,.025,.035,.053,.96)
  local t=f:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
  t:SetPoint("CENTER") t:SetTextColor(r,g,b) t:SetText(title)
  f:SetAlpha(0)
  return {frame=f,curve=curve,text=t}
 end
 local high,low=thresholds()
 local key=high*100+low
 if alerts.layer and alerts.key~=key then alerts.layer:Hide() alerts.layer=nil end
 if not alerts.layer then
  alerts.key=key
  local layer=CreateFrame("Frame",nil,UIParent)
  layer:SetSize(360,75) layer:SetFrameStrata("HIGH") layer:EnableMouse(false)
  layer:SetPoint("CENTER",UIParent,"CENTER",0,math.min(300,UIParent:GetHeight()*.26)+71)
  alerts.layer=layer
  alerts.heal=band(0,"Recover now",1,.78,.24,{0,0,low/100+.00001,1,high/100+.00001,0})
  alerts.rescue=band(0,"Emergency",1,.37,.3,{0,0,.00001,1,low/100+.00001,0})
  alerts.add=band(36,"Check for a servant  •  Switch if up",1,.77,.28,{0,0,.68,1,.75001,0})
  alerts.final=band(36,"25%  •  Watch for a second servant",1,.47,.28,{0,0,.00001,1,.25001,0})
 end
 alerts.heal.text:SetText("Recover  •  "..(buildInfo.heal or "Defend now"))
 alerts.rescue.text:SetText("Emergency  •  "..(buildInfo.rescue or "Defend now"))
 alerts.layer:Show()
 local function paint(band,unit)
  band.frame:SetAlpha(UnitHealthPercent(unit,false,band.curve))
 end
 local restricted=(not readable(UnitHealth("player")) or not readable(UnitHealthMax("player")))
 if restricted then
  paint(alerts.heal,"player") paint(alerts.rescue,"player")
 else
  alerts.heal.frame:SetAlpha(0) alerts.rescue.frame:SetAlpha(0)
 end
 if alerts.opening and readable(UnitExists("boss1")) then
  pcall(paint,alerts.add,"boss1") pcall(paint,alerts.final,"boss1")
 else alerts.add.frame:SetAlpha(0) alerts.final.frame:SetAlpha(0) end
 return restricted and "curve submitted" or "direct"
end
function alerts.sustain(offer)
 local high,low=thresholds()
 if readable(UnitIsDeadOrGhost("player")) then return end
 local hp,mx=readable(UnitHealth("player")),readable(UnitHealthMax("player"))
 if not hp or not mx or mx<=0 or hp<=0 then return end
 if hp<=mx*low/100 then
  offer({140,"Emergency",buildInfo.rescue and (buildInfo.rescue.." if ready  •  Recover now") or "Defend now  •  Heal or disengage","red"})
 elseif hp<=mx*high/100 then
  offer({120,"Recover now",buildInfo.heal and (buildInfo.heal.." if ready  •  Check health") or buildInfo.plan,"red"})
 end
end
local function encounter()
 local now=GetTime()
 if not enabled() then
  alerts.pull=nil
  if not alerts.preview and (alerts.next>0 or next(alerts.events) or (alerts.layer and alerts.layer:IsShown())) then clearAlert() end
  return
 end
 if alerts.preview then clearAlert() end
 if not alerts.pull then
  alerts.pull=true
  if (alerts.doctors or 0)>0 then
   alerts.events.pull={{55,"Focus the Witch Doctors","Break healing wards  •  Move away from fire"},now+4}
  end
 end
 if now<alerts.next then return end
 alerts.next=now+.15
 local best,label
 local function offer(v)
  if v and (v[1]==60 or v[1]==61) then
   if alerts.opening and issecretvalue and issecretvalue(v[5]) then label=v end
   local f=_G.DBMWarning1Updater
   if f and f.IsShown and readable(f:IsShown()) then return end
  end
  if v and (not best or v[1]>best[1]) then best=v end
 end
 local ok,mode=pcall(alerts.healthLayer)
 if not ok and alerts.layer then alerts.layer:Hide() end
 pcall(alerts.sustain,offer)
 if alerts.opening then
  if run and run.lastPull then run.lastPull.health=ok and mode or "error" end
  local age=now-alerts.opening
  if age<6 then offer({64,"Group the broodlings","Stop area damage when the broodlings die"})
  elseif age<21 or (age>=38 and (age-38)%29<14) then
   offer({100,"Check for healing wards",buildInfo.ward and (buildInfo.ward.." on ward  •  Then servant") or "Destroy any ward first  •  Then finish the servant","red"})
  elseif age>=32 and (age-32)%29<6 then
   offer({100,"Check health before the ward","At "..thresholds().."%  •  "..(buildInfo.heal or buildInfo.plan)})
  end
 end
 local function scan(u)
  if not readable(UnitExists(u)) or readable(UnitIsDeadOrGhost(u)) or readable(UnitCanAttack("player",u))==false then return end
  local name=readable(UnitName(u))
  if alerts.opening and name=="Antu'sul" then
   local hp,mx=readable(UnitHealth(u)),readable(UnitHealthMax(u))
   if hp and mx and mx>0 and hp>0 then
    local pct=100*hp/mx
    local n=pct<=15 and 3 or pct<=25 and 2 or pct<=75 and 1 or 0
    if n>(alerts.checkpoint or 0) then
     alerts.checkpoint=n
     local cue=n==1 and {79,"Check for servants","Kill active servants before attacking the boss","red"}
      or {100,"Check for servants","Another can follow the 25% summon by ~6s","red"}
     alerts.events.servants={cue,now+6}
    end
   end
  end
  local h=hazards[name]
  if alerts.opening and h and readable(UnitIsDeadOrGhost(u))==false then
   if name=="Servant of Antu'sul" and (u=="target" or readable(UnitAffectingCombat(u))) then
    offer({99,u=="target" and "Finish the servant" or "Switch to the servant",buildInfo.tactic,"red"})
   elseif h[1]==110 then
    offer({112,u=="target" and "Destroy the ward" or "Switch to the healing ward",(buildInfo.ward or "Quick hit").." now  •  Then check for servants","red"})
   end
  end
  if h and (h[1]>=80 or readable(UnitAffectingCombat(u))) then offer(h) end
  if u~="target" and readable(UnitAffectingCombat(u))==false then return end
  local cast,_,_,_,_,_,_,locked=UnitCastingInfo(u)
  if readable(cast) then offer(castCue(cast,readable(locked))) end
 end
 pcall(scan,"target")
 if alerts.opening then pcall(scan,"boss1") end
 for i=1,40 do pcall(scan,"nameplate"..i) end
 for k,v in pairs(alerts.events) do
  if now<v[2] then offer(v[1]) else alerts.events[k]=nil end
 end
 if best then
  showAlert(best[2],best[3],best[4])
  if issecretvalue and issecretvalue(best[5]) then pcall(alerts.text.SetText,alerts.text,best[5]) end
  alerts.spell:SetText("")
  if label and best~=label then pcall(alerts.spell.SetText,alerts.spell,label[5]) end
  if run and alerts.last~=best[2] then
   if alerts.opening and run.lastPull and #run.lastPull.cues<100 then
    table.insert(run.lastPull.cues,{sec=math.floor(now-alerts.opening),title=best[2]})
   end
   run.cues=run.cues or {}
   run.cues[best[2]]=(run.cues[best[2]] or 0)+1
  end
  alerts.last=best[2]
 elseif alerts.box then alerts.last=nil alerts.box:Hide() end
end
local function previewAlert()
 if InCombatLockdown() then return end
 clearAlert()
 local token={}
 alerts.preview=token
 showAlert("Destroy the healing ward","Preview  •  It heals the entire pack")
 C_Timer.After(3,function() if token==alerts.preview then clearAlert() end end)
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
  if alerts.opening and db.alerts~=false then
   nav:SetText("75% + 25% servants   /   25% may repeat in ~6s")
  else nav:SetText("In combat    /    Guidance resumes after combat") end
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

SlashCmdList.SGAUNDOJUMP=function()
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
local quiet={held={}}
function quiet.hold(mod)
 if mod and mod.Disable and mod.Enable and mod.IsEnabled and mod:IsEnabled() then
  quiet.held[mod]=true
  mod:Disable()
 end
end
function quiet.bosses()
 local bw=_G.BigWigs
 if bw and bw.GetBossModulesForInstanceID and bw:IsEnabled() then
  for _,mod in ipairs(bw:GetBossModulesForInstanceID(209) or {}) do
   if mod.IsEnabled and mod:IsEnabled() and mod.Disable then
    quiet.held[mod]=bw
    mod:Disable()
   end
  end
 end
end
function quiet.journal(active)
 local ns=_G.NaowhForever
 local j=ns and ns.Journal
 local rp=j and j.RunPanel
 local runs=j and j.Runs
 if not (rp and rp.IsShown and ns.ToggleRunPanel and runs and runs.Open and runs.Inside and runs.On) then return end
 local r=runs.Open()
 if not r or not runs.On() or not runs.Inside() then return end
 if active and rp.IsShown() then
  ns.ToggleRunPanel()
  if not rp.IsShown() then quiet.closed=r.start end
 elseif not active and quiet.closed and quiet.closed==r.start and not rp.IsShown() then
  ns.ToggleRunPanel()
 end
end
function quiet.apply(active)
 if active then
  pcall(quiet.hold,_G.DBM)
  pcall(quiet.bosses)
  pcall(quiet.journal,true)
 else
  for mod,owner in pairs(quiet.held) do
   pcall(function()
    if owner==true or (owner:IsEnabled() and select(8,GetInstanceInfo())==209) then
     if not mod:IsEnabled() then mod:Enable() end
    end
   end)
   quiet.held[mod]=nil
  end
  pcall(quiet.journal,false)
  quiet.closed=nil
 end
end
local function update(_,dt)
 elapsed=elapsed+dt
 slow=slow+dt
 if slow>=1 then
  slow=0
  quiet.apply(live and not IsInGroup() and select(8,GetInstanceInfo())==209 and db.quiet~=false)
  pcall(rare.layout)
  pcall(rare.check)
  if not InCombatLockdown() then
   tally()
   if frame.dirty or not frame.checked or GetTime()-frame.checked>=5 then
    refreshBuild() frame.dirty=nil frame.checked=GetTime()
    routeNote()
   end
   pcall(scout)
   if alerts.completed then
    if step==alerts.completed then stage(step+1) end
    alerts.completed=nil
   end
   local kills=DungeonNavCharDB and DungeonNavCharDB.run
   if kills and kills.map==209 and kills.killed then
    while step<9 and step~=4 and kills.killed[steps[step][2]] do stage(step+1) end
   end
  end
  run.last=time()
  run.seconds=(run.baseTime or 0)+math.max(1,time()-run.time)
  capacity()
  local now=time()
  for i,dot in ipairs(panel.dots) do
   local _,r,g,b=slotTime(i,now)
   for _,t in ipairs(dot) do t:SetColorTexture(r,g,b,1) end
  end
  clockText:SetText(string.format("%02d:%02d",math.floor(run.seconds/60),run.seconds%60))
  local val=earned(run)
  rateText:SetText(string.format("|cff98b4c9Cash  %.2fg     %s|r",val/10000,run.seconds>=60 and string.format("%.1fg/h",val*.36/run.seconds) or ""))

  local l=DungeonNavLocator
  if l and l.IsRunning and l.Available and l.Start and not l.IsRunning() and l.Available() and not InCombatLockdown() and not WorldMapFrame:IsShown() then owned=l.Start(209) or owned end
 end
 encounter()
 if InCombatLockdown() and step==4 then return end
 if elapsed<(step==4 and .025 or .065) then return end
 elapsed=0
 local p=pos()
 if not p then
  last=nil
  if step==4 then abandon() wall.ride=nil end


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


 trackWall(p)
 guide(p)
end
do
 local reset=CreateFrame("Frame")
 reset:RegisterEvent("PLAYER_REGEN_ENABLED")
 reset:SetScript("OnEvent",function() pcall(rare.layout) end)
end
local function stop()
 quiet.apply(false)
 alerts.opening=nil alerts.completed=nil alerts.pull=nil
 clearAlert()
 if panel then resetWall() panel.routeStage=nil rare.id=nil panel:Hide() pcall(rare.layout) end
 frame:SetScript("OnUpdate",nil)
 if owned and DungeonNavLocator and DungeonNavLocator.Stop and DungeonNavLocator.IsRunning and DungeonNavLocator.IsRunning() and select(8,GetInstanceInfo())==209 and not (DungeonNavDB and DungeonNavDB.overlay and DungeonNavDB.overlay.on) then DungeonNavLocator.Stop() end
 if live then
  run.last=time()
  local _,_,_,left=capacity()
  print("ZF  "..summary(run).."    "..left.." ZF resets left")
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
  refreshBuild()
  quiet.apply(db.quiet~=false)
  run=newEntry(db,time(),GetMoney())
  baseline=db.packRun==run.id and db.packStart or inventory()
  db.packRun,db.packStart=run.id,baseline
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
local profileEvents={PLAYER_SPECIALIZATION_CHANGED=true,TRAIT_CONFIG_UPDATED=true,ACTIVE_TALENT_GROUP_CHANGED=true,SPELLS_CHANGED=true,UPDATE_SHAPESHIFT_FORM=true,PLAYER_REGEN_ENABLED=true}
for ev in pairs(profileEvents) do pcall(frame.RegisterEvent,frame,ev) end
frame:RegisterEvent("PLAYER_MONEY")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_LEAVING_WORLD")
frame:RegisterEvent("GROUP_ROSTER_UPDATE")
frame:SetScript("OnEvent",function(_,ev)
 if profileEvents[ev] then
  frame.dirty=true
  if ev=="UPDATE_SHAPESHIFT_FORM" and cachedBear and GetShapeshiftFormID and InCombatLockdown() then
   local ok,form=pcall(GetShapeshiftFormID)
   if ok and not (issecretvalue and issecretvalue(form)) then
    buildInfo=(form==5 or form==8) and cachedBear or cachedNormal
    if panel and step==1 then routeNote() end
   end
  end
  if db and not InCombatLockdown() then refreshBuild() if panel then routeNote() end end
  return
 end
 if ev=="PLAYER_MONEY" then
  if live and run and inside() then
   local cash=GetMoney()
   if cash and cash>0 then
    delta=(run.baseCash or 0)+cash-run.start
    run.raw=delta
   end
  end
 elseif ev=="PLAYER_LEAVING_WORLD" then
  -- Do not read an unloaded character inventory during world transitions.
  if live then run.seconds=(run.baseTime or 0)+math.max(1,time()-run.time) end
  stop()
  paused=nil
 elseif ev=="PLAYER_ENTERING_WORLD" then
  if not UnitClass("player") then return end
  db=data()
  refreshBuild()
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
 sheet.cap:SetText(string.format("ZF resets   %d/5 available    •    Local estimate",left))
 local now=time()
 for i=1,5 do
  local v,r,g,b=slotTime(i,now)
  sheet.slots[i]:SetText(i.."   "..v)
  sheet.slots[i]:SetTextColor(r,g,b)
 end
 sheet.head:SetText(string.format("|cff56dfc6%.2fg|r     %.1fg/h     Recent runs  %d",total/10000,total*.36/math.max(1,t),since))
 sheet.rows:SetText(#text>0 and table.concat(text,"\n\n") or "Enter Zul'Farrak solo to start your first run.")
 sheet.estimate:SetText(string.format("Last loot estimate   %.2fg    •    excluded from cash",d.history[1] and (d.history[1].vendor or 0)/10000 or 0))
end
dashboard=function()
 if not sheet then
  sheet=CreateFrame("Frame","SoloGoldAtlasLedger",UIParent)
  sheet:SetSize(492,425) sheet:SetPoint("CENTER") sheet:SetFrameStrata("DIALOG")
  sheet:EnableMouse(true) sheet:Hide()
  fill(sheet,.014,.034,.058,.99)
  table.insert(UISpecialFrames,"SoloGoldAtlasLedger")
  local function row(y,font)
   local l=sheet:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
   l:SetPoint("TOPLEFT",22,-y) l:SetWidth(450) l:SetJustifyH("LEFT") return l
  end
  row(20,"GameFontNormalLarge"):SetText("|cff56dfc6ZF|r   |cffffffffRun ledger|r")
  sheet.cap=row(56) sheet.head=row(121,"GameFontNormalLarge") sheet.rows=row(163)
  sheet.slots={}
  for i=1,5 do
   local t=sheet:CreateFontString(nil,"OVERLAY","GameFontHighlight")
   t:SetPoint("TOPLEFT",22+(i-1)*90,-84)
   sheet.slots[i]=t
  end
  sheet.estimate=row(323)
  row(354):SetText("|cff9ab4c8Cash includes money changes inside and confirmed ZF sales outside. Hourly rates use time inside. Supply costs, repairs and other sellers are excluded. Yellow means five minutes or less until refresh.|r")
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
    StaticPopupDialogs["SGA_NAV_MISSING"]={text="Solo Gold Atlas needs Dungeon Maps Navigation (DungeonNav) for map position and wall calibration. Install or enable it, then reload. Run tracking and warnings remain available.",button1=OKAY,timeout=0,whileDead=true,hideOnEscape=true}
    StaticPopup_Show("SGA_NAV_MISSING")
   end
  end)
  return
 end
 if not msg or not INSTANCE_RESET_SUCCESS or (issecretvalue and issecretvalue(msg)) then return end
 if select(8,GetInstanceInfo())==209 then return end
 if msg==string.format(INSTANCE_RESET_SUCCESS,"Zul'Farrak") then
  confirmReset(data(),time())
  local n,wait,_,left=capacity()
  print("ZF reset confirmed. "..left.." ZF resets left."..(n>=5 and (" Oldest expires in "..math.ceil(wait/60).." min.") or ""))
 end
end)
SLASH_SGA1="/goldatlas"

SlashCmdList.SGA=function(msg)
 if not db then return end
 msg=strtrim(msg or ""):lower()
 if msg=="spec" or msg:match("^spec ") or msg:match("^health ") then
  if InCombatLockdown() then print("Change guidance outside combat.") return end
  local rows=builds[select(2,UnitClass("player"))] or {}
  local idx=tonumber(msg:match("^spec (%d+)$"))
  if msg=="spec auto" then db.profile=nil elseif idx and rows[idx] then db.profile=idx end
  local h,r=msg:match("^health (%d+) (%d+)$")
  h,r=tonumber(h),tonumber(r)
  if msg:match("^health ") then
   if not h or h>99 or r<1 or r>=h then print("Use /goldatlas health 55 35 with the higher threshold first.") return end
   db.healAt,db.rescueAt=h,r
  end
  refreshBuild()
  if panel then routeNote() end
  local choices={}
  for i,v in ipairs(rows) do choices[i]=i.." "..v[2] end
  h,r=thresholds()
  print("Atlas  •  "..buildInfo.name.." ("..buildInfo.source..")  •  "..h.."% / "..r.."%")
  print(buildInfo.tactic.."  •  "..buildInfo.plan)
  print("/goldatlas spec auto  •  "..table.concat(choices,"  /  "))
 elseif msg=="shop" or msg=="list" then SlashCmdList.SGASHOP()
 elseif msg=="menu" or msg=="help" then SlashCmdList.SGAMENU()
 elseif msg=="icon" then SlashCmdList.SGAMENU("icon")
 elseif msg=="supplies" then SlashCmdList.SGATARGETS()
 elseif msg=="full" or msg=="clean" then
  db.fullUI=msg=="full"

  if SoloGoldAtlasLayout then SoloGoldAtlasLayout() end
 elseif msg=="resetui" then resetLayout()
 elseif msg=="stats" then dashboard()
 elseif msg=="loot" then SlashCmdList.SGAV("list")
 elseif msg=="bags" then SlashCmdList.SGASPACE()
 elseif msg=="undojump" then SlashCmdList.SGAUNDOJUMP()
 elseif msg=="vendor" or msg:match("^vendor ") then SlashCmdList.SGAV(msg:sub(8))
 elseif msg=="quiet" or msg=="quiet on" or msg=="quiet off" then
  db.quiet=msg=="quiet on" or (msg=="quiet" and db.quiet==false)
  if live then quiet.apply(db.quiet and inside()) end
  print("Solo Gold Atlas  •  Quiet ZF "..(db.quiet and "on" or "off"))
 elseif msg=="test" then previewAlert()
 elseif msg=="alerts" or msg=="alerts off" or msg=="alerts on" then
  db.alerts=msg=="alerts on" or (msg=="alerts" and db.alerts==false)
  clearAlert()
  print("Solo Gold Atlas  •  Warnings "..(db.alerts and "on" or "off"))
 elseif msg~="" and msg~="guide" and not tonumber(msg) and msg~="off" and msg~="mark" and msg~="save" then SlashCmdList.SGAMENU()
 elseif msg=="off" then paused=true stop()
 elseif msg=="mark" then capture()
 elseif msg=="save" then confirm()
 elseif tonumber(msg) then paused=nil start() stage(math.floor(tonumber(msg)))
 elseif panel and panel:IsShown() then panel:Hide()
 else paused=nil start() end
end
end

do
 local bandages={14530,14529,8545,8544,6451,6450,3531,3530,2581,1251}
 local healing={13446,3928,1710,929,858,118}
 local mana={2455,3385,3827,6149,13443,13444}
 local stones={9421,19012,19013,5510,19010,19011,5509,19008,19009,5511,19006,19007,5512,19004,19005}
 local lists={mana,healing,stones,bandages}
 local titles={"Mana","Health","Stones","Bandages"}
 local shopping,showShop,showHub,updateShop,iconButton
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
 local opts={}
 local function settings()
  local d=data()
  if not d.minimum then
   d.minimum=d.fight and d.fight.minimum or {}
   if not d.fight then
    local class=select(2,UnitClass("player"))
    if class=="ROGUE" or class=="WARRIOR" then d.minimum[14530]=5 d.minimum[3928]=3
    elseif class=="WARLOCK" then d.minimum[9421]=1 end
   end
  end
  d.fight=nil
  opts.minimum=d.minimum
 end
 local targets
 local function openTargets()
  if InCombatLockdown() then return end
  settings()
  if targets then targets.refresh() targets:Show() return end
  local w=CreateFrame("Frame","SoloGoldAtlasTargets",UIParent)
  targets=w w:SetSize(390,394) w:SetPoint("CENTER") w:SetFrameStrata("DIALOG")
  w:EnableMouse(true) table.insert(UISpecialFrames,"SoloGoldAtlasTargets")
  paint(w,.014,.034,.058)
  caption(w,16,16,270,true):SetText("|cffffce74Solo Gold Atlas|r    Pack targets")
  control(w,320,10,54,24,"Close",function() w:Hide() end)
  local tab,first,rows=1,1,{}
  function w.refresh()
   for i,row in ipairs(rows) do
    local id=lists[tab][first+i-1]
    row.id=id row:SetShown(id~=nil)
    if id then
     row.icon:SetTexture(C_Item.GetItemIconByID(id) or 134400)
     row.name:SetText(C_Item.GetItemInfo(id) or ("Item "..id))
     row.qty:SetText((C_Item.GetItemCount(id) or 0).." / "..(opts.minimum[id] or 0))
    end
   end
   w.label:SetText(titles[tab].."    •    Bag / goal")
   w.more:SetShown(#lists[tab]>8)
   w.more:SetText(first==1 and "Next" or "Back")
  end
  for i,title in ipairs(titles) do
   control(w,16+(i-1)*90,46,87,25,title,function() tab=i first=1 w.refresh() end)
  end
  w.label=caption(w,16,84,270,false)
  w.more=control(w,312,77,62,22,"Next",function() first=first==1 and 9 or 1 w.refresh() end)
  for i=1,8 do
   local row=CreateFrame("Frame",nil,w)
   rows[i]=row row:SetSize(358,29) row:SetPoint("TOPLEFT",16,-103-(i-1)*32)
   paint(row,.035,.074,.102)
   row.icon=row:CreateTexture(nil,"ARTWORK") row.icon:SetSize(21,21) row.icon:SetPoint("LEFT",4,0)
   row.name=caption(row,32,8,172,false) row.qty=caption(row,208,8,77,false)
   local function adjust(delta)
    if not row.id then return end
    opts.minimum[row.id]=math.max(0,math.min(999,(opts.minimum[row.id] or 0)+delta*(IsShiftKeyDown() and 5 or 1)))
    w.refresh() updateShop()
   end
   control(row,292,2,29,25,"-",function() adjust(-1) end)
   control(row,326,2,29,25,"+",function() adjust(1) end)
  end
  caption(w,16,368,358,false):SetText("Shift changes five at a time. Zero hides an item.")
  w.refresh()
 end
 SlashCmdList.SGATARGETS=openTargets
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
  shopping=CreateFrame("Frame","SoloGoldAtlasShopping",UIParent)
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
  caption(s,14,13,239,true):SetText("|cff56dfc6Atlas|r    Shopping list")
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
  s.footer={control(s,12,0,141,25,"Set pack targets",function()SlashCmdList.SGATARGETS()end),
   control(s,168,0,88,25,"Next",function() page=page*5>=#shoppingRows() and 1 or page+1 drawShop() end),
   control(s,264,0,44,25,"Menu",function()showHub()end)}
  s:SetScript("OnUpdate",function(self,dt) self.delay=(self.delay or 0)+dt if self.delay>=2 then self.delay=0 drawShop() end end)
 end
 updateShop=function()
  settings()
  local d=data()
  if InCombatLockdown() or IsInInstance() or d.shopHidden then
   if shopping then shopping:Hide() end
   return
  end
  if #shoppingRows()==0 and not (shopping and shopping:IsShown()) then return end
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
   local b=CreateFrame("Button","SoloGoldAtlasMinimapButton",UIParent)
   iconButton=b b:SetSize(32,32) b:SetFrameStrata("MEDIUM") b:SetFrameLevel(Minimap:GetFrameLevel()+12)
   b:RegisterForClicks("LeftButtonUp","RightButtonUp","MiddleButtonUp") b:RegisterForDrag("LeftButton")
   local t=b:CreateTexture(nil,"BACKGROUND") t:SetAllPoints() t:SetTexture("Interface\\Buttons\\WHITE8X8") t:SetVertexColor(.015,.055,.08,1)
   local mask=b:CreateMaskTexture() mask:SetAllPoints() mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask") t:AddMaskTexture(mask)
   local edge=b:CreateTexture(nil,"ARTWORK") edge:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder") edge:SetSize(53,53) edge:SetPoint("TOPLEFT",-1,1)
  local l=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall") l:SetPoint("CENTER",0,0) l:SetText("|cffffce74SGA|r")
   b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
   b:SetScript("OnClick",function(_,button)
    if InCombatLockdown() then return end
    if button=="RightButton" then showHub()
    elseif button=="MiddleButton" then SlashCmdList.SGA("stats")
    elseif select(8,GetInstanceInfo())==209 then SlashCmdList.SGA("")
    else showShop() end
   end)
   b:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_LEFT") GameTooltip:SetText("Solo Gold Atlas")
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
  if hub then hub.refresh() hub:SetShown(not hub:IsShown()) return end
  local h=CreateFrame("Frame","SoloGoldAtlasHub",UIParent)
  hub=h h:SetSize(312,381) h:SetPoint("CENTER") h:SetFrameStrata("DIALOG") h:EnableMouse(true)
  table.insert(UISpecialFrames,"SoloGoldAtlasHub")
  paint(h,.014,.034,.058)
  caption(h,15,15,238,true):SetText("|cffffce74Solo Gold Atlas|r    Zul'Farrak")
  control(h,248,10,50,22,"Close",function()h:Hide()end)
  for i,r in ipairs({
   {"Shopping list","/goldatlas shop","shop"},{"Pack targets","/goldatlas supplies","supplies"},
   {"Encounter warnings",data().alerts==false and "Off  •  Enable" or "On  •  Disable","alerts"},{"Run ledger","/goldatlas stats","stats"},
   {"Route guide","/goldatlas",""},{"Wall jump","/goldatlas 4","4"},
   {"Field ledger","/goldatlas bags","bags"},{"Test warning","/goldatlas test","test"},
   {"Class and spec","/goldatlas spec","spec"},
  }) do
   local cmd=r[3]
   local b=control(h,14,43+(i-1)*34,284,31,"",function()
    h:Hide()
    SlashCmdList.SGA(cmd)
   end)
   caption(b,9,9,148,true):SetText(r[1])
   local text=caption(b,148,10,128,false) text:SetJustifyH("RIGHT")
   local function updateLabel() text:SetText("|cff56dfc6"..(cmd=="alerts" and (data().alerts==false and "Off  •  Enable" or "On  •  Disable") or r[2]).."|r") end
   if cmd=="alerts" then h.refresh=updateLabel end
   updateLabel()
  end
  caption(h,16,357,282,false):SetText("Open this menu anytime with /goldatlas menu")
 end

 SlashCmdList.SGASHOP=showShop

 SlashCmdList.SGAMENU=function(arg)
  if arg=="icon" then data().hideIcon=not data().hideIcon minimap() else showHub() end
 end
 local boot=CreateFrame("Frame")
 boot:RegisterEvent("PLAYER_ENTERING_WORLD")
 boot:RegisterEvent("UI_SCALE_CHANGED")
 for _,event in ipairs({"PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","BAG_UPDATE_DELAYED"}) do boot:RegisterEvent(event) end
 boot:SetScript("OnEvent",function(_,event)
  if event=="PLAYER_REGEN_DISABLED" then
   for _,w in pairs({shopping,hub,targets}) do if w then w:Hide() end end
   return
  end
  settings()
  if event=="PLAYER_ENTERING_WORLD" or event=="UI_SCALE_CHANGED" then C_Timer.After(2,minimap) end
  if targets and targets:IsShown() then targets.refresh() end
  updateShop()
 end)

end
do
 local w=CreateFrame("Frame")
 local hidden,watched={},{}
 local pending,leaving,due=false,false,false
 local names={"ForeverAIOInstTimer","ForeverDungeonRoutesMini","ForeverAIODungeonMiniMap"}
 local function compact()
  return not leaving and SoloGoldAtlasGuide and SoloGoldAtlasGuide:IsShown() and SoloGoldAtlasLog and SoloGoldAtlasLog.fullUI==false and select(8,GetInstanceInfo())==209 and not IsInGroup()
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
 SoloGoldAtlasLayout=maintain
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
