-- English WoW Forever client. External addons supply optional auction prices only.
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
local function newEntry(db,at,gold,reloading)
 local r=db.history[1]
 -- Separate accounting after a long absence without inventing a reset.
 if r and r.id==db.openRun and r.last and at-r.last>=7200 then
  r.closedForInactivity=true
  db.openRun=nil
 end
 if not r or not db.openRun or r.id~=db.openRun then
  db.serial=(db.serial or 0)+1
  r={id=db.serial,started=at,deaths=0,raw=0,sold=0,vendor=0,seconds=0,trace={}}
  db.openRun=r.id
  window(db.entries,at) table.insert(db.entries,at)
  table.insert(db.history,1,r)
  db.history[51]=nil
  if db.history[4] then db.history[4].trace=nil end
 end
 -- Repair an old zero-income prefix only if the first stage began on
 -- the latest entry. Preserve the discarded duration for audit.
 if not r.sessionVersion and r.time and r.started and r.baseTime and r.baseTime>0
    and r.time-r.started-r.baseTime>=7200 and r.baseCash==0 and (r.sold or 0)==0
    and not r.settled and not r.expenses and not (r.splits and r.splits[1]) and not r.skipped
    and r.splitAt and r.seconds>=r.splitAt and ((r.stage==1 and r.splitAt==r.baseTime)
     or (r.stage and r.stage>=2 and r.splitAt>r.baseTime and r.finds)) then
  -- Loot from the current entry may already be in the ledger at reload.
  local recent=true
  for _,item in pairs(r.finds or {}) do
   if not item.first or item.first<r.time then recent=false break end
  end
  if recent then
   r.priorSeconds,r.priorStart=r.baseTime,r.started
   r.started,r.seconds,r.splitAt,r.partial=r.time,r.seconds-r.baseTime,r.splitAt-r.baseTime,nil
  end
 end
 -- A UI reload interrupts updates while the player remains in the instance.
 -- A normal entry never inherits the gap outside the dungeon.
 if reloading and r.sessionVersion==1 and r.last and r.time and r.baseTime and at>=r.last then
  r.seconds=math.max(r.seconds,r.baseTime+at-r.time)
 end
 r.sessionVersion=1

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
 return true
end
local function recordSale(id,v,source)
 if not id then return end
 for _,r in ipairs(data().history) do
  if r.id==id then
   r.sold=(r.sold or 0)+v
   -- Rare sales are a breakdown of the confirmed run sale, never extra cash.
   local record=source and r.rares and r.rares[source]
   if record then record.sold=(record.sold or 0)+v end
   return
  end
 end
end
local function earned(r)
 return (r.raw or 0)+(r.sold or 0)+(r.settled or 0)-(r.expenses or 0)
end
local function elapsedTime(r)
 return math.max(1,(r.seconds or 0)-(r.excludedSeconds or 0))+(r.overhead or 0)
end
local function zfMoney(c)
 if c<0 then return "-"..zfMoney(-c) end
 return string.format("%dg %02ds %02dc", math.floor(c/10000),math.floor(c/100)%100,c%100)
end
local Theme={names={"Journal","Frost","Grove","Ember"},bindings={},labels={}}
do
 local palettes={
  Journal={"1c110b","301f12","815c31","70401b","ffcf77","ecd6af","ffab25","a98e70"},
  Frost={"091521","102b42","367fa8","144e72","92eaff","c4e3ff","49dcff","779aba"},
  Grove={"071c16","153327","527e49","245234","bef68d","d6edc7","83ea48","7fa880"},
  Ember={"200d18","391522","ac5246","802934","ffb992","f4d2d7","ff724e","b67681"}
 }
 for _,p in pairs(palettes) do
  p.accent,p.muted="|cff"..p[5],"|cff"..p[6]
  for i=1,8 do
   local n=tonumber(p[i],16)
   p[i]={math.floor(n/65536)/255,math.floor(n/256)%256/255,n%256/255}
  end
  p[9]={.035,.022,.02}
 end
 Theme.styles={"Modern","Expedition","Royal","Classic"}
 Theme.modules={"Journal","Guide","Loot","Ledger","Alerts"}
 Theme.parts={}
 function Theme.style(module)
  local d=SoloGoldAtlasLog or {}
  local k=type(d.styles)=="table" and d.styles[module]
  return Theme.styles[k] and k or 2
 end
 function Theme.art(o,kind,forced)
  local module="Journal"
  local obj=o
  for i=1,8 do
   if not obj or obj==UIParent then break end
   if Theme.parts[obj] then module=Theme.parts[obj] break end
   obj=obj.GetParent and obj:GetParent()
  end
  local function piece(anchor,x,y,w,h,angle,other,dx,dy)
   local t=o:CreateTexture(nil,"ARTWORK",nil,1)
   t:SetPoint(anchor,x,y)
   if other then t:SetPoint(other,dx,dy) end
   if w then t:SetWidth(w) end
   if h then t:SetHeight(h) end
   if angle then t:SetRotation(angle) end
   return t
  end
  local button=kind=="button"
  local slim=button or kind=="row"
  local top=piece("TOPLEFT",2,-1,nil,1,nil,"TOPRIGHT",-2,-1)
  local bottom=piece("BOTTOMLEFT",2,1,nil,1,nil,"BOTTOMRIGHT",-2,1)
  local shade=piece("TOPLEFT",2,-2,nil,3,nil,"TOPRIGHT",-2,-2)
  local left=piece("TOPLEFT",0,-2,2,nil,nil,"BOTTOMLEFT",0,2)
  local right=piece("TOPRIGHT",0,-2,2,nil,nil,"BOTTOMRIGHT",0,2)
  local corners={}
  if not slim then
   for i,anchor in ipairs({"TOPLEFT","TOPRIGHT","BOTTOMLEFT","BOTTOMRIGHT"}) do
    local x=i%2==1 and 1 or -1
    local y=i<=2 and -1 or 1
    corners[i]={piece(anchor,2*x,2*y,13,2),piece(anchor,2*x,2*y,2,13),piece(anchor,3*x,3*y,5,5,.7854)}
   end
  end
  local surface=o:CreateTexture(nil,"BACKGROUND",nil,-1)
  surface:SetPoint("TOPLEFT",2,-2) surface:SetPoint("BOTTOMRIGHT",-2,2)
  local grain={
   [2]="Interface\\DialogFrame\\UI-DialogBox-Background",
   [3]="Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar",
   [4]="Interface\\Tooltips\\UI-Tooltip-Background"
  }
  local studs={}
  for _,side in ipairs({"LEFT","RIGHT"}) do
   local x=side=="LEFT" and 1 or -1
   local rim=piece(side,2*x,0,5,5)
   local pin=piece(side,3*x,0,3,3)
   studs[#studs+1]={rim,pin}
  end
  local function fill(t,c,a)
   t:SetColorTexture(c[1],c[2],c[3],a)
  end
  Theme.bind(function(p)
   local k=forced or Theme.style(module)
   local metal=k==4 and {.65,.64,.59} or k==3 and {1,.76,.32} or p[5]
   local low=k==4 and {.24,.22,.19} or p[3]
   local modern=k==1
   surface:SetShown(not modern)
   if not modern then
    surface:SetTexture(grain[k])
    surface:SetVertexColor(metal[1],metal[2],metal[3],k==3 and .20 or k==4 and .32 or .37)
   end
   for _,pair in ipairs(studs) do
    local on=k==3 or k==4 and not slim
    fill(pair[1],metal,on and 1 or 0)
    fill(pair[2],k==3 and p[4] or p[9],on and 1 or 0)
    pair[1]:SetRotation(k==3 and .7854 or 0)
   end
   fill(top,modern and p[7] or metal,modern and .35 or .88)
   fill(bottom,k==3 and metal or p[9],.91)
   fill(shade,k==4 and p[9] or metal,modern and 0 or k==3 and .17 or .09)
   shade:SetHeight(k==3 and (slim and 6 or 9) or k==4 and 4 or 2)
   fill(left,modern and p[7] or low,modern and .87 or .8)
   fill(right,k==4 and metal or low,modern and 0 or .7)
   left:SetWidth(modern and 3 or k==4 and 2 or 1)
   right:SetWidth(k==4 and 2 or 1)
   for _,v in ipairs(corners) do
    fill(v[1],metal,modern and 0 or .88) fill(v[2],metal,modern and 0 or .88)
    v[1]:SetWidth(k==3 and 23 or k==2 and 12 or 7)
    v[2]:SetHeight(k==3 and 10 or k==2 and 12 or 7)
    fill(v[3],k==4 and p[9] or k==2 and p[7] or metal,modern and 0 or 1)
    v[3]:SetRotation(k==4 and 0 or .7854)
   end
  end)
 end
 Theme.colors=palettes.Journal
 function Theme.bind(fn)
  Theme.bindings[#Theme.bindings+1]=fn
  fn(Theme.colors)
 end
 function Theme.tint(t,i,a,method)
  Theme.bind(function(p)
   local c=p[i]
   if method=="text" then t:SetTextColor(c[1],c[2],c[3])
   elseif method=="vertex" then t:SetVertexColor(c[1],c[2],c[3],a or 1)
   else t:SetColorTexture(c[1],c[2],c[3],a or 1) end
  end)
 end
 function Theme.text(t,s)
  Theme.labels[t]=s
  t:SetText((s:gsub("|cffffce74",Theme.colors.accent):gsub("|cffe6c792",Theme.colors.muted):gsub("|cffffcf64",Theme.colors.accent):gsub("|cfff4cd86",Theme.colors.accent):gsub("|cffffd58e",Theme.colors.accent)))
 end
 function Theme.apply(name)
  Theme.colors=palettes[name] or palettes.Journal
  Theme.name=palettes[name] and name or "Journal"
  for _,fn in ipairs(Theme.bindings) do fn(Theme.colors) end
  for t,s in pairs(Theme.labels) do Theme.text(t,s) end
  if Theme.route then Theme.route() end
 end
 function Theme.swatch(b,name)
  local t=b:CreateTexture(nil,"ARTWORK")
  t:SetPoint("TOPLEFT",6,-3) t:SetPoint("TOPRIGHT",-6,-3) t:SetHeight(3)
  t:SetColorTexture(unpack(palettes[name][7]))
 end
end
 local function inset(o,layer,x,y,role,a)
  local t=o:CreateTexture(nil,layer)
  t:SetPoint("TOPLEFT",x,-y) t:SetPoint("BOTTOMRIGHT",-x,y)
  Theme.tint(t,role,a)
  if layer=="BACKGROUND" then t:SetDrawLayer(layer,-7+math.min(6,x+y)) end
  return t
 end
 local function paint(o,role)
  inset(o,"BACKGROUND",0,0,9)
  inset(o,"BACKGROUND",1,1,3)
  inset(o,"BACKGROUND",2,2,role or 1)
  Theme.art(o,role and "row" or "frame")
 end
 local function brass(b,w,accent)
  inset(b,"BACKGROUND",1,0,3)
  inset(b,"BACKGROUND",0,2,3)
  inset(b,"BACKGROUND",2,1,2)
  inset(b,"BACKGROUND",1,3,2)
  b.selected=inset(b,"BORDER",2,2,4)
  if not accent then b.selected:Hide() end
  Theme.art(b,"button")
  inset(b,"HIGHLIGHT",2,2,5,.19)
  Theme.bind(function(p)
   local font=b.GetFontString and b:GetFontString()
   if font then font:SetTextColor(unpack(p[5])) end
  end)
 end
function Theme.symbol(parent,kind,x,y,help,action)
 local b=CreateFrame("Button",nil,parent)
 b:SetSize(26,26)
 b:SetPoint(kind=="view" and "TOPLEFT" or "TOPRIGHT",x,-y)
 b.symbol=kind
 local function line(x1,y1,x2,y2,width)
  local l=b:CreateLine(nil,"OVERLAY")
  l:SetStartPoint("CENTER",b,x1,y1)
  l:SetEndPoint("CENTER",b,x2,y2)
  l:SetThickness(width or 2)
  Theme.tint(l,5)
 end
 if kind=="gear" then
  for i=0,15 do
   local a=i*math.pi/8
   local u,v=math.cos(a),math.sin(a)
   line(5*u,5*v,5*math.cos(a+math.pi/8),5*math.sin(a+math.pi/8),3)
   if i%2==0 then line(5*u,5*v,8*u,8*v,3) end
  end
 elseif kind=="view" then
  local bg=b:CreateTexture(nil,"BACKGROUND")
  bg:SetAllPoints() bg:SetColorTexture(.04,.028,.015,.85)
  line(-8,5,2,5) line(-8,-5,2,-5) line(-8,5,-8,-5) line(2,5,2,-5)
  line(2,1,8,5) line(8,5,8,-5) line(8,-5,2,-1)
 elseif kind=="minimize" then line(-6,-3,6,-3)
 else line(-5,-5,5,5) line(-5,5,5,-5) end
 local bright=b:CreateTexture(nil,"HIGHLIGHT")
 bright:SetAllPoints() Theme.tint(bright,5,.2)
 b:SetScript("OnEnter",function()
  GameTooltip:SetOwner(b,"ANCHOR_RIGHT")
  GameTooltip:SetText(type(help)=="function" and help() or help)
  GameTooltip:Show()
 end)
 b:SetScript("OnLeave",function() GameTooltip:Hide() end)
 b:SetScript("OnClick",function() if GameTooltip then GameTooltip:Hide() end action() end)
 return b
end
function Theme.fold(parent,title,callback)
 local mini=CreateFrame("Button",nil,UIParent)
 mini:SetSize(146,29)
 mini:SetPoint("TOPLEFT",parent,"TOPLEFT")
 mini:SetClampedToScreen(true)
 local bg=mini:CreateTexture(nil,"BACKGROUND")
 bg:SetAllPoints() bg:SetColorTexture(.045,.033,.026,.96)
 mini:SetNormalFontObject("GameFontNormal")
 mini:SetText(title.."     +")
 mini:SetScript("OnClick",function()
  mini:Hide()
  callback(false)
  parent:Show()
 end)
 mini:Hide()
 parent:HookScript("OnShow",function() mini:Hide() end)
 parent.restore=mini
 return function()
  parent:Hide()
  callback(true)
  mini:Show()
 end
end
local ZFV={}
-- The Journal can browse research without activating a farm or its vendor rules.
-- The game visits every UISpecialFrames entry on Escape. Give it one Goldie
-- entry and point that entry at the top visible window as layers change.
do
 local stack,idle={},nil
 function ZFV.dismissible(frame,eligible)
  if not UISpecialFrames then return end
  if not idle then
   idle=CreateFrame("Frame",nil,UIParent)
   idle:Hide()
   table.insert(UISpecialFrames,"SoloGoldAtlasDismiss")
  end
  local function change(show)
   for i=#stack,1,-1 do if stack[i]==frame then table.remove(stack,i) end end
   if show and (not eligible or eligible()) then stack[#stack+1]=frame end
   SoloGoldAtlasDismiss=stack[#stack] or idle
  end
  frame:HookScript("OnShow",function() change(true) end)
  frame:HookScript("OnHide",function() change(false) end)
  local function refresh() change(frame:IsShown()) end
  refresh()
  return refresh
 end
end
do
 ZFV.methods={}
 ZFV.profiles={}
 local function key(place,method) return place.."/"..method end
 for _,pair in ipairs({
  {"Zul'Farrak","Boss loop"},
  {"Dire Maul East","Lasher packs"},
  {"Dire Maul North","Tribute with inner-door bypass"},
  {"Dire Maul North","Mol'dar key and reduced tribute"},
  {"Dire Maul East","Lasher packs with Herbalism"},
  {"Maraudon","Princess loop"},
  {"Lower Blackrock Spire","Two bosses"},
  {"Blackrock Depths","Boss circuit"},
  {"Dire Maul East","Caster route"},
  {"Zul'Farrak","Graveyard"},
  {"Sunken Temple","Area pulls"},
  {"Alcaz Prison","Short clear"},
  {"Blackmaw Hold","Pouch farm"},
  {"The Drowned City","Pickpocket"},
  {"Stratholme","Street packs"},
  {"Scarlet Monastery","Armory"},
  {"Scarlet Monastery","Cathedral"},
  {"Ruins of Lordaeron","Blueprint"},
  {"Wailing Caverns","Low-level clear"},
  {"Gnomeregan","Pummeler"},
  {"Krol'dok Stronghold","Mage pulls"},
  {"Scholomance","Locked chests"},
  {"Shaper's Terrace","Crystal exchange"},
  {"Shadowfang Keep","Cloth"},
  {"Blackfathom Deeps","Pearls"},
  {"Razorfen Kraul","Cloth"},
  {"Uldaman","Cloth and stone"},
  {"Ragefire Chasm","Entry packs"},
  {"The Deadmines","Pirate packs"},
  {"The Stockade","Cell blocks"},
  {"Scarlet Monastery","Graveyard"},
  {"Scarlet Monastery","Library"},
  {"Razorfen Downs","Undead packs"},
  {"Dire Maul West","Entrance packs"},
  {"The Hall of Thanes","Solo research"},
  {"Excavation Site: Wetlands","Solo research"},
  {"City of Dalaran","Blueprint search"},
  {"Upper Blackrock Spire","Solo research"},
  {"Lower Blackrock Spire","Wyrmthalak only"},
  {"Lower Blackrock Spire","Three-boss proposal"},
  {"Razorfen Kraul","Early bosses"},
  {"Blackrock Depths","Pickpocket and Relic Coffers"},
  {"Maraudon","Three bosses and herbs"},
  {"Gnomeregan","Rogue boss subset"},
  {"Wailing Caverns","Rogue gear route"},
  {"Krol'dok Stronghold","Paladin pack route"},
  {"Alcaz Prison","Paladin area pulls"},
  {"Dire Maul North","Mage ledge pull"},
  {"Shaper's Terrace","Mage pack route"},
  {"Stratholme","The Unforgiven"},
  {"Stratholme","Baron Rivendare"},
 }) do
  local id=key(pair[1],pair[2])
  ZFV.methods[id]={id=id,place=pair[1],method=pair[2],version=1}
 end
 ZFV.directory={
    {"Zul'Farrak","Boss loop","Guide","Follow the nine stages and skip the pyramid event.","Stealth bypasses packs. Otherwise clear blockers.","Use Farm Journal for the guide and class reports."},
    {"Dire Maul East","Lasher packs","Reported","Gather Whip Lashers in the garden. Avoid elite packs.","Frost Mage or Protection Paladin. Optional herbs.","Nature immunity rules out a Hurricane-based farm."},
    {"Dire Maul North","Tribute","Reported","Bypass guards, spare Cho'Rush and kill King Gordok.","Hunter • Collect tribute from Mizzle. Budget for doors.","Hunter guides 55–90 g/h. One claims 90–100."},
    {"Maraudon","Princess loop","Reported","Use the Scepter shortcut. Loot Princess Theradras.","Affliction Warlock or Protection Warrior reports.","Compare the longer herb and boss circuit."},
    {"Lower Blackrock Spire","Two bosses","Reported","Skip the spider for Zigris and Wyrmthalak.","Compare complete loops before choosing the fastest path.","Wyrmthalak trinket binds on pickup. No AH sale."},
    {"Blackrock Depths","Boss circuit","Reported","Skip low-value packs and sell bound boss gear.","Feral Druid • Bear route. Check door access first.","Extra elemental kills may slow the loop."},
    {"Dire Maul East","Caster route","Reported","Target bosses and satyrs for gear and Felcloth.","Shadow Priest • Separate from the garden farm.","Price shards, essences and books separately."},
    {"Zul'Farrak","Graveyard","Reported","Open graves in batches and kite the zombies.","Frost Mage • Area damage and slows.","A trash loop earns differently from a boss loop."},
    {"Sunken Temple","Area pulls","Reported","Gather trash in manageable waves for area damage.","Mage • Solo run published. Spec unconfirmed.","Check repair and drinking time between pulls."},
    {"Alcaz Prison","Short clear","Reported","Start with two bosses. Extend only with strong gear.","Warrior • Longer clears depend on equipment.","Rare loot can dominate a short sample."},
    {"Blackmaw Hold","Pouch farm","Reported","Clear outside packs for reputation pouches.","Warrior • Skip slow interior bosses.","Auction demand matters. Rare drops vary widely."},
    {"The Drowned City","Pickpocket","Reported","Stealth between humanoids and pick pockets.","Rogue • Skip bosses and avoid unnecessary pulls.","Check coin and box returns after resets."},
    {"Stratholme","Street packs","Reported","Start in King's Square. Clear small undead groups.","Paladin • Watch patrols and avoid overpulling.","Count cloth separately from guaranteed coin."},
    {"Scarlet Monastery","Armory","Reported","Clear soldiers up to Herod and loot the boss.","Protection Paladin • Cloth and vendor gear.","Pair with Cathedral. Budget two instance entries."},
    {"Scarlet Monastery","Cathedral","Reported","Clear the courtyard and church before the bosses.","Protection Paladin • Silk and gear sales.","Compare each wing separately before combining."},
    {"Ruins of Lordaeron","Blueprint","Reported","Repeat short runs to Rath'mael for the blueprint.","A leveling run was reported. Spec unconfirmed.","Do not count unsold blueprints as cash."},
    {"Wailing Caverns","Low-level clear","Limited","Solo leveling reported. Time a loot-only circuit.","Keep experience gains separate from income.","No comparable hourly earnings confirmed."},
    {"Gnomeregan","Pummeler","Limited","Target the Manual Crowd Pummeler for personal use.","Beta solo report only. Recheck current drops.","Equipment utility does not establish gold income."},
    {"Krol'dok Stronghold","Mage pulls","Changed","Older Mage routes were affected by changes.","Verify current enemy behavior before relying on it.","Old estimates excluded."},
    {"Scholomance","Locked chests","Changed","Rogue chest farming changed. Check current access.","A cloth route would need separate testing.","Previous rates excluded."},
    {"Shaper's Terrace","Crystal exchange","Changed","Check crystal conversion costs against sale prices.","Mage lasher pulls changed with Poison Bolt.","Solo access to the exchange needs confirmation."},
    {"Shadowfang Keep","Cloth","Candidate","Clear courtyard and tower for wool and linen."},
    {"Blackfathom Deeps","Pearls","Candidate","Try naga and cultists for clam drops and cloth."},
    {"Razorfen Kraul","Cloth","Candidate","Test quillboar packs for wool and silk."},
    {"Uldaman","Cloth and stone","Candidate","Check trogg and dwarf packs for cloth and stone."},
    {"Ragefire Chasm","Entry packs","Candidate","Compare early trash coin with time to return."},
    {"The Deadmines","Pirate packs","Candidate","Test ship packs for cloth and vendor drops."},
    {"The Stockade","Cell blocks","Reported","Bear footage shows Defias Convicts and Insurgents.","Compare short pulls against a full circuit."},
    {"Scarlet Monastery","Graveyard","Candidate","Check graveyard trash and rares separately."},
    {"Scarlet Monastery","Library","Candidate","Test humanoid packs on the way to Arcanist Doan."},
    {"Razorfen Downs","Undead packs","Candidate","Test a short undead circuit before extending."},
    {"Dire Maul West","Entrance packs","Candidate","Check first packs and accessible loot before bosses."},
    {"The Hall of Thanes","Solo research","Unknown","No reliable repeatable solo method found yet."},
    {"Excavation Site: Wetlands","Solo research","Unknown","No reliable repeatable solo method found yet."},
    {"City of Dalaran","Blueprint search","Reported","Hunter footage shows sentinels and Fallen Mages.","Check blueprint drops separately from coins.","No verified hourly return."},
    {"Upper Blackrock Spire","Solo research","Unknown","No reliable repeatable solo method found yet."},
   }
 ZFV.options={
    ["Dire Maul East/Lasher packs"]={
     {"Lasher packs","Clear garden packs and avoid elites. No gathering required.","Check damage types against Nature immunity.","Count coin and vendor drops separately from herbs."},
     {"Lashers + herbs","Add herb nodes between garden pulls.","Requires Herbalism for gathering. Check node skill first.","Compare extra gathering time and herb proceeds separately."}},
    ["Dire Maul North/Tribute"]={
     {"Spare the guard","Skip Mol'dar. Loot the courtyard chest near Fengus.","Inner door: Pick Lock, Large Seaforium Charge","or Truesilver Skeleton Key. Spare guards for tribute."},
     {"Take the key","Loot Mol'dar's Inner Door Key in the first courtyard.","Still collect the separate courtyard key near Fengus.","Pulling Mol'dar can cost a rare item from tribute."}},
   }

 -- Map display aliases to stable evidence keys, independent of row order.
 local aliases={
  ["Dire Maul East/Lasher packs"]={"Lasher packs","Lasher packs with Herbalism"},
  ["Dire Maul North/Tribute"]={"Tribute with inner-door bypass","Mol'dar key and reduced tribute"}
 }
 function ZFV.method(row,index)
  if not row then return end
  local id=key(row[1],row[2])
  if aliases[id] then
   local name=aliases[id][index or 1]
   if name then return ZFV.methods[key(row[1],name)] end
   return
  end
  return ZFV.methods[id]
 end
 ZFV.objectives={
  [key("Dire Maul North","Tribute with inner-door bypass")]={"courtyard key","guard spared","inner door bypass","King Gordok","tribute chest"},
  [key("Dire Maul North","Mol'dar key and reduced tribute")]={"Mol'dar key","courtyard key","inner door opened","King Gordok","tribute chest"},
  [key("Dire Maul East","Lasher packs")]={"garden","lasher packs","pack loot"},
  [key("Dire Maul East","Lasher packs with Herbalism")]={"garden","lasher packs","herb gathering","pack loot"},
  [key("Maraudon","Princess loop")]={"approach","Princess","boss loot"},
  [key("Lower Blackrock Spire","Two bosses")]={"first target","second target","boss loot"},
  [key("Lower Blackrock Spire","Three-boss proposal")]={"Mother Smolderweb","Quartermaster Zigris","Overlord Wyrmthalak","boss loot"},
  [key("Lower Blackrock Spire","Wyrmthalak only")]={"boss skips","Wyrmthalak","boss loot"},
  [key("Zul'Farrak","Boss loop")]={"cave","graveyard","carved slab","terrace","pool","final loot"},
  [key("Blackrock Depths","Boss circuit")]={"first boss","optional pack skips","last boss","boss loot"},
  [key("Dire Maul East","Caster route")]={"satyr corridor","boss selection","satyr loot","final boss loot"},
  [key("Zul'Farrak","Graveyard")]={"graveyard approach","grave activation","zombie pull","corpse loot"},
  [key("Sunken Temple","Area pulls")]={"pack gathering","Wyrmkin pull","pack loot"},
  [key("Alcaz Prison","Short clear")]={"first boss","second boss","boss loot"},
  [key("Blackmaw Hold","Pouch farm")]={"outer packs","pouch drop","last pull"},
  [key("The Drowned City","Pickpocket")]={"stealth approach","first pocket","last pocket","coin or lockbox"},
  [key("Stratholme","Street packs")]={"street entry","undead packs","cloth or vendor loot"},
  [key("Scarlet Monastery","Armory")]={"armory corridor","soldier packs","Herod","boss loot"},
  [key("Scarlet Monastery","Cathedral")]={"courtyard","church packs","boss encounter","boss loot"},
  [key("Ruins of Lordaeron","Blueprint")]={"approach","Rath'mael","loot inspection"},
  [key("Wailing Caverns","Low-level clear")]={"opening packs","last pull","sellable loot"},
  [key("Gnomeregan","Pummeler")]={"boss access","target kill","sellable loot"},
  [key("Krol'dok Stronghold","Mage pulls")]={"first gather","current pack behavior","last pack loot"},
  [key("Scholomance","Locked chests")]={"access","lock opening","chest loot"},
  [key("Shaper's Terrace","Crystal exchange")]={"crystal source","crystal collection","exchange result"},
  [key("Shadowfang Keep","Cloth")]={"courtyard","tower pulls","cloth loot"},
  [key("Blackfathom Deeps","Pearls")]={"naga packs","clam loot","clam opening"},
  [key("Razorfen Kraul","Cloth")]={"quillboar pulls","last pack","cloth loot"},
  [key("Uldaman","Cloth and stone")]={"trogg or dwarf packs","last pull","material loot"},
  [key("Ragefire Chasm","Entry packs")]={"opening pull","turnaround point","loot"},
  [key("The Deadmines","Pirate packs")]={"ship approach","pirate pulls","loot"},
  [key("The Stockade","Cell blocks")]={"cell block entry","Defias packs","last pack loot"},
  [key("Scarlet Monastery","Graveyard")]={"first pull","graveyard packs","last loot"},
  [key("Scarlet Monastery","Library")]={"library packs","Doan","boss loot"},
  [key("Razorfen Downs","Undead packs")]={"undead pull","last pack","loot"},
  [key("Dire Maul West","Entrance packs")]={"entry pull","last pack","loot"},
  [key("City of Dalaran","Blueprint search")]={"sentinels","Fallen Mage packs","loot inspection"},
  [key("Razorfen Kraul","Early bosses")]={"first boss","last included boss","boss loot"},
  [key("Blackrock Depths","Pickpocket and Relic Coffers")]={"stealth crossing","pocket receipts","coffer key use","coffer loot"},
  [key("Maraudon","Three bosses and herbs")]={"first boss","second boss","third boss","herb gathering","final loot"},
  [key("Gnomeregan","Rogue boss subset")]={"stealth skips","selected bosses","boss loot"},
  [key("Wailing Caverns","Rogue gear route")]={"stealth skips","target kill","sellable loot"},
  [key("Krol'dok Stronghold","Paladin pack route")]={"pack approach","area pull","pack loot"},
  [key("Alcaz Prison","Paladin area pulls")]={"pack approach","area pull","pack loot"},
  [key("Dire Maul North","Mage ledge pull")]={"ledge approach","pack gathering","ledge position","pack loot"},
  [key("Shaper's Terrace","Mage pack route")]={"pack approach","solo pull","pack loot"},
  [key("Stratholme","The Unforgiven")]={"street approach","The Unforgiven","boss loot"},
  [key("Stratholme","Baron Rivendare")]={"gate access","Baron Rivendare","boss loot"},
 }
 -- Build every candidate from its own objectives. Nothing here grants publication.
 do
  local covered={}
  for _,row in ipairs(ZFV.directory) do
   local options=ZFV.options[key(row[1],row[2])]
   for i=1,options and #options or 1 do covered[ZFV.method(row,i).id]=true end
  end
  local extra={}
  for id,points in pairs(ZFV.objectives) do
   local method=assert(ZFV.methods[id])
   method.objectives=points
   if not covered[id] then extra[#extra+1]=id end
  end
  table.sort(extra)
  for _,id in ipairs(extra) do
   local method=ZFV.methods[id]
   local points=method.objectives
   ZFV.directory[#ZFV.directory+1]={method.place,method.method,"Candidate",
    "First objective: "..points[1],"Finish: "..points[#points]}
  end
 end
 -- Ordered landmark drafts stay separate from registered map profiles.
 -- The same event sequence can be replayed for a video or a recorded run.
 do
  local function draft(place,name,steps)
   local method=assert(ZFV.methods[key(place,name)])
   method.stages=steps
  end
  for _,bypass in ipairs({true,false}) do
   draft("Dire Maul North",bypass and "Tribute with inner-door bypass" or "Mol'dar key and reduced tribute",{
    {"entry","North entrance","Use the Crescent Key for entry. Bring a Gordok Ogre Suit for Kromcrush. The inner lock needs a separate plan."},
    bypass and {"skip","Outer court","Leave Mol'dar alone. Check your lockpicking, Truesilver Skeleton Key or Large Seaforium Charge before passing him."}
           or {"key","Outer court","In the first courtyard, defeat Mol'dar. Loot the Gordok Inner Door Key. Pulling him costs one chest rare. Avoid Kreeg."},
    {"courtyard","Fengus patrol","Go west. When Fengus leaves the middle, loot his chest for the Gordok Courtyard Key. Open the northwest gate."},
    {"trap","Knot's trap","Watch for the Eye in the hall. Wait for Slip'kik to pass Knot. Repair the trap with Frost Oil and a Thorium Widget or cross when clear."},
    {"ramp","Warlock camp","Climb past the warlock camp. Watch for Reavers at the top. Find the wooden door with a torch on its right."},
    bypass and {"unlock","Inner door","Pick the lock or use the skeleton key or seaforium charge. Save the suit for Kromcrush."}
           or {"open","Inner door","Open the wooden door with Mol'dar's Inner Door Key."},
    {"captain","Captain Kromcrush","Put on the Gordok Ogre Suit. Talk to the captain and wait for him to move away."},
    {"king","Arena pillar","Enter the arena by the pillar. Defeat King Gordok while keeping Cho'Rush alive."},
    {"tribute","Mizzle","Loot the King. Speak to Mizzle and collect the tribute chest. Check its contents before heading back."},
    {"outside","Return","Leave the arena through the inner door. Descend the ramp, pass Knot and retrace the courtyard gate to the entrance. Reset outside."}
   })
  end
  -- Tribute evidence is scoped to one access method and one attempt.
  -- An open door alone cannot identify which tool the player used.
  do
   local north="Dire Maul North"
   local bypass=key(north,"Tribute with inner-door bypass")
   local reduced=key(north,"Mol'dar key and reduced tribute")
   local tools={
    pick={text="Use Pick Lock on the wooden door. Confirm that the lock opens."},
    charge={item=4398,text="Use one Large Seaforium Charge at the wooden door. Wait for it to open."},
    smith={item=15871,text="Use one Truesilver Skeleton Key at the wooden door. Check that it opens."},
    guard={item=18268,text="Use the Gordok Inner Door Key from Mol'dar on the wooden door."}
   }
   function ZFV.tributePlan(mode,usable,events)
    local tool=tools[mode]
    if not tool then return end
    local guard=mode=="guard"
    local id=guard and reduced or bypass
    local steps=ZFV.methods[id].stages
    local plan={id=id,mode=mode,item=tool.item,step=1}
    -- Evidence tokens represent actual outcomes, not button presses.
    local required={
     {"entry"},guard and {"kill:14326","loot:18268"} or {"skip:14326"},
     {"loot:18266","gate-open"},{"past-slipkik"},{"ramp"},
     {"used:"..mode,"inner-open"},{"past-captain"},{"king-down","observer-alive"},
     {"king-loot","mizzle","tribute-loot"},{"outside","reset-confirmed"}
    }
    local part=1
    for _,event in ipairs(events or {}) do
     local group=required[plan.step]
     -- A repeated zone-in does not restore chest eligibility. Only a
     -- confirmed reset clears a spoiled attempt or a spent door tool.
     if not group and event=="entry" then
      plan.step,part=2,1
     elseif plan.step==10 and event=="entry" then
      -- Back inside before reset. The earlier exit cannot finish this loop.
      part=1
     elseif group and event=="reset-confirmed" and (plan.blocked or group[part]~="reset-confirmed") then
      plan.step,part,plan.blocked=1,1,nil
     elseif group and plan.step>1 and plan.step<10 and not plan.blocked and
      (event=="observer-dead" or event=="aggro:kreeg" or event=="aggro:fengus" or
       event=="aggro:slipkik" or event=="aggro:kromcrush" or
       (not guard and (event=="kill:14326" or event=="aggro:14326"))) then
      plan.blocked="Tribute changed. Record the actual chest separately from the planned route."
     elseif plan.step==6 and type(event)=="string" and event~="used:"..mode and tools[event:match("^used:(%a+)$")] then
      plan.blocked=plan.blocked or "A different door method was used. Check the opening before crediting this route."
     elseif group and not plan.blocked and event==group[part] then
      part=part+1
      if part>#group then part=1 plan.step=plan.step+1 end
     end
    end
    if plan.blocked then return plan end
    if not guard and (plan.step<6 or (plan.step==6 and part==1)) and
       (type(usable)~="table" or usable[tool.item or "pick"]~=true) then
     plan.blocked="Confirm the selected lock skill or usable tool before skipping Mol'dar."
     return plan
    end
    local stage=steps[plan.step]
    if not stage then plan.complete=true return plan end
    plan.next=required[plan.step][part]
    plan.title=stage[2]
    plan.text=plan.step==6 and tool.text or stage[3]
    if plan.next=="inner-open" then plan.text="Wait for the wooden doors to open before continuing. Check the lock before spending another tool." end
    if plan.next=="loot:18268" then plan.text="Check Mol'dar's loot for the Gordok Inner Door Key before continuing." end
    if plan.next=="gate-open" then plan.text="Use the courtyard key at the northwest gate. Keep the inner door key or tool for the ramp." end
    if plan.next=="observer-alive" then plan.text="Check that Cho'Rush survived the King's defeat." end
    if plan.next=="mizzle" then plan.text="Speak to Mizzle to claim the tribute." end
    if plan.next=="tribute-loot" then plan.text="Open the tribute chest and collect the loot before leaving the arena." end
    if plan.next=="reset-confirmed" then plan.text="Reset from outside. Wait for the reset confirmation before entering again." end
    return plan
   end
   -- Rate comparison uses each draft's equipment and chest model.
   -- Cost is paid per opening, in copper. No local price means no quote.
   function ZFV.tributeComparison(mode,cost,seconds,guardSeconds)
    if not tools[mode] or mode=="guard" then return end
    if mode=="pick" then cost=0 end
    if type(cost)~="number" or not (cost>=0 and cost<math.huge) then return end
    local a,b=ZFV.forecasts[bypass],ZFV.forecasts[reduced]
    if seconds==nil then seconds=a.seconds end
    if guardSeconds==nil then guardSeconds=b.seconds end
    if type(seconds)~="number" or type(guardSeconds)~="number" or
       not (seconds>0 and seconds<math.huge and guardSeconds>0 and guardSeconds<math.huge) then return end
    local cycle=math.max(720,seconds)
    local fallback=ZFV.forecast(reduced)*math.max(720,b.seconds)/math.max(720,guardSeconds)
    local net=a.gross-b.cost
    return (net-cost)*.36/cycle,fallback,net-fallback*cycle/.36
   end
  end
  for _,herbs in ipairs({true,false}) do
   draft("Dire Maul East",herbs and "Lasher packs with Herbalism" or "Lasher packs",{
    {"entry","East entrance","Follow the paved corridor to the leafy ledge on the left. Wait for the tree patrol to pass below."},
    {"garden","Garden floor","Drop onto the grass by the bent tree. Look between the white rocks on the left and the square pillar on the right."},
    {"pack","Whip Lashers","Bring a small group onto the paving. Avoid Nature damage. Loot before passing the fallen column."},
    {"circuit","Garden circuit",herbs and "Check for herbs by the tree and the lamp on the ramp. Stay along the wall. Skip guarded nodes and watch for a hidden satyr." or "Follow the wall past the lamp on the ramp. Watch for a hidden satyr. Stay clear of the tree patrol."},
    {"loot","Last pack","Wait for the tree to pass. Pull back beside the pillar and check the last pack for loot. Stop before the water crossing."},
   })
  end
  local function spire(only)
   local steps={
    {"entry","Lower Spire","Take the right descent into the lower wing. Check below for patrols before dropping toward the spider chamber."},
    {"spider","Spider passage","Pass left of Mother Smolderweb when clear. Follow the right wall up the ramp toward the stacked crates."}
   }
   if only then
    steps[#steps+1]={"skip","Quartermaster camp","Avoid the crates and Zigris. Confirm loot eligibility before the Overlord pull if bringing a buyer."}
   else
    steps[#steps+1]={"zigris","Quartermaster Zigris","Wait behind the crates for Zigris to leave the rear camp. Draw him away from the group."}
    steps[#steps+1]={"potions","Quartermaster loot","Loot Zigris by the crates. Check for potions and gear before leaving for the wooden ramp."}
   end
   steps[#steps+1]={"pillar","Overlord Wyrmthalak","If bringing a buyer, check loot eligibility before pulling. Fight by the metal pillar with your back to the wall to avoid knockback."}
   steps[#steps+1]={"loot","Overlord loot","Heart of Wyrmthalak binds on pickup. Check the recipient first. Vendor ordinary drops and count buyer gold only after payment."}
   draft("Lower Blackrock Spire",only and "Wyrmthalak only" or "Two bosses",steps)
  end
  spire(true)
  spire(false)
  -- Keep the filmed three-boss sequence out of the priced two-boss comparison.
  local pair=ZFV.methods[key("Lower Blackrock Spire","Two bosses")].stages
  ZFV.methods[key("Lower Blackrock Spire","Three-boss proposal")].reviewSteps={
   pair[1],
   {"mother","Mother Smolderweb","Stay near the chamber wall. Watch for spiderlings and move out of the green cloud."},
   {"mother-loot","Spider chamber loot","Clear the spiderlings before looting. Check Mother Smolderweb first, then the smaller corpses. Leave when the cloud clears."},
   {"ramp","Stone passage","Follow the stone passage past the scarabs toward the stacked crates."},
   pair[3],pair[4],
   {"city","Hordemar City","Leave the crates and find the wooden ramp into Hordemar City. Check the bottom for patrols before descending."},
   pair[5],pair[6]
  }
  -- Offline evidence only. A target frame, path stage or price is never a receipt.
  -- Each loot token means a pickup attributed to that NPC in the current attempt.
  local spireChecks={
   [key("Lower Blackrock Spire","Wyrmthalak only")]={"skip:10596","skip:9736","kill:9568","loot:9568"},
   [key("Lower Blackrock Spire","Two bosses")]={"skip:10596","kill:9736","loot:9736","kill:9568","loot:9568"},
   [key("Lower Blackrock Spire","Three-boss proposal")]={"kill:10596","loot:10596","kill:9736","loot:9736","kill:9568","loot:9568"}
  }
  -- Align each kill, skip and pickup with the landmark shown at that instant.
  -- A loot log alone can establish the boss subset but cannot prove the path.
  local spireSites={
   ["skip:10596"]="spider",["skip:9736"]="skip",["kill:10596"]="mother",["loot:10596"]="mother-loot",
   ["kill:9736"]="zigris",["loot:9736"]="potions",["kill:9568"]="pillar",["loot:9568"]="loot"
  }
  function ZFV.spireProof(method,events)
   local order=spireChecks[method]
   if not order then return end
   local route=ZFV.methods[method]
   local steps=route.stages or route.reviewSteps
   local i,conflict,grouped,inGroup,landmark=0,false,false,false,1
   local aligned=true
   for _,event in ipairs(events or {}) do
    if event=="entry" or event=="reset" or event=="reset-confirmed" then
     i,conflict,grouped=event=="entry" and 1 or 0,false,inGroup
     landmark=event=="entry" and 2 or 1
     aligned=true
    elseif event=="group" or event=="buyer-joined" then
     inGroup,grouped=true,true
    elseif event=="group-left" then
     inGroup=false
    elseif i>0 then
     if steps[landmark] and steps[landmark][1]==event then landmark=landmark+1 end
     if event==order[i] then
      if steps[landmark-1][1]~=spireSites[event] then aligned=false end
      i=i+1
     elseif type(event)=="string" and (event:match("^kill:") or event:match("^skip:") or event:match("^loot:")) then
      conflict=true
     end
    end
   end
   local matched=i>#order and not conflict
   return {complete=matched and not grouped,groupComplete=matched and grouped,conflict=conflict,
           nextLandmark=steps[landmark] and steps[landmark][1],routeComplete=matched and not grouped and aligned and landmark>#steps,
           next=i==0 and "entry" or order[i],buyerIncome=0}
  end
  -- Partial visual sequence only. Repeated pool visits are different objectives.
  ZFV.methods[key("Dire Maul East","Caster route")].reviewSteps={
   {"entry","East entrance","Check the courtyard patrols before crossing."},
   {"lamp","Mossy wall","Locate the lamp and confirm the approach to the pool."},
   {"hydrospawn","Hydrospawn","Use the column at the edge of the pool as a landmark."},
   {"water-loot","Hydrospawn loot","Separate the pickup from any price assigned to Essence of Water."},
   {"zevrim","Zevrim Thornhoof","Identify the upper chamber before returning to the pool."},
   {"zevrim-loot","Zevrim loot","Check the body before starting the satyr pulls."},
   {"trickster","Wildspawn Trickster","Check the pool edge for nearby packs."},
   {"satyr-loot","Satyr loot","Count actual pickups separately from boss drops."},
   {"pimgib","Pimgib","Look for the skull piles in the upper passage."},
   {"lethtendris","Lethtendris","Follow the fight from the stone walkway back to the column."},
   {"final","Final loot","Verify the pickup before leaving the pool."}
  }
  draft("Maraudon","Princess loop",{
   {"entry","Earth Song Falls","Use the Scepter of Celebras portal. From the landing, follow the wall to the first bridge. Wait for the rock patrol to pass."},
   {"bridge","First bridge","Cross and turn left. Stay along the wall past the dinosaurs, then turn right up the rising bridge to the grassy arena."},
   {"princess","Princess Theradras","Keep the path back to the bridge clear. Fight on the broad grass away from the drop. Fear can send you into the water."},
   {"loot","Princess loot","Loot Princess before leaving the arena. If you fall, return to check the body. This loop ends here. Skip the lake bosses."}
  })
  draft("Maraudon","Three bosses and herbs",{
   {"entry","Earth Song Falls","Use the Scepter portal between the braziers. At the falls, check the banks for Blindweed as you follow the water toward the ledge."},
   {"overlook","Lake overlook","Pass the elementals. Look down from the ledge beside the falls for Rotgrip and check for nearby hydras."},
   {"tag","Rotgrip at the falls","The filmed Warlock pulls from above and keeps moving. Watch for extra hydras. Do not combine fights if the pull is unsafe."},
   {"gizlock","Tinkerer Gizlock","Fight on the slope away from the dinosaurs. Keep clear of the edge during knockback."},
   {"gizlock-loot","Gizlock loot","Collect the drops before climbing. Check behind you for Rotgrip and any hydras that followed."},
   {"ridge","Upper path","Check for Ghost Mushroom near Landslide. Skip a missing node and continue uphill toward the grassy arena."},
   {"arena","Princess arena","The filmed pull brings Rotgrip here. Keep the approach clear and stay away from the drop during fear."},
   {"rotgrip","Rotgrip","Finish Rotgrip on dry ground. If the body is farther back, locate it before dropping to the water."},
   {"princess","Princess Theradras","Finish the fight on the grass. Stay clear of the falls and leave space to recover from knockback."},
   {"loot","Check both bodies","Loot Princess and Rotgrip before leaving the upper level. Check the bodies separately."},
   {"bank","Last herb sweep","Watch for stone giants on the bridge by the falls. The film uses water walking to reach the low passage. Check the final banks for herbs."}
  })
 end
 -- Review a single attempt. Site visits, kills, loot and gathering are distinct.
 function ZFV.circuit(method,events)
  local princess=key("Maraudon","Princess loop")
  local herbs=key("Maraudon","Three bosses and herbs")
  local east=key("Dire Maul East","Lasher packs")
  local garden=key("Dire Maul East","Lasher packs with Herbalism")
  local order,needsHerb
  if method==princess then order={"entry","bridge","princess","loot"}
  elseif method==herbs then
   order={"entry","overlook","tag","gizlock","gizlock-loot","ridge","arena","rotgrip","princess","rotgrip-loot","loot","bank"}
   needsHerb=true
  elseif method==east or method==garden then
   order={"entry","garden","pack","pack-loot","circuit","last-pack","loot"}
   needsHerb=method==garden
  else return end
  local n,herb,packs=1,false,0
  local waiting=false
  local mara=method==princess or method==herbs
  local grouped,inGroup,conflict=false,false,false
  -- Pack checks prove outcomes. The filmed route separately needs the
  -- landing, a checked pull by the lamp and the pillar before the last pull.
  -- The short portal and the long shoreline have different landmark sequences.
  local landmarks=mara and {["scepter-portal"]={2,"rising-bridge"},
    ["rising-bridge"]={3,"grassy-arena"},["grassy-arena"]={3},
    ["earth-song-falls"]={2,"elementals"},elementals={2,"upper-path"},
    ["upper-path"]={7,"low-passage"},["low-passage"]={12}}
  local incidental={camera=true,bag=true,journal=true,["price-edit"]=true}
  local firstSite=mara and (needsHerb and "earth-song-falls" or "scepter-portal") or "bent-tree"
  local site,checked,aligned=firstSite,0,true
  for _,event in ipairs(events or {}) do
   local empty=not mara and event=="pack-empty"
   if empty then event=n==7 and "loot" or "pack-loot" end
   if event=="reset" or event=="reset-confirmed" or event=="entry" then
    n,herb,packs,waiting=event=="entry" and 2 or 1,false,0,false
    grouped,conflict=inGroup,false
    site,checked,aligned=firstSite,0,true
    if mara and needsHerb then order[10],order[11]="rotgrip-loot","loot" end
   elseif event=="group" or event=="buyer-joined" then
    inGroup,grouped=true,true
   elseif event=="group-left" then inGroup=false
   elseif mara and n>1 and landmarks[event] then
    if event==site and n==landmarks[event][1] then site=landmarks[event][2]
    else aligned=false end
   elseif not mara and n>1 and (event=="bent-tree" or event=="lamp" or event=="pillar") then
    if event~=site then aligned=false
    elseif event=="bent-tree" and n==3 then site="lamp"
    elseif event=="lamp" and n==6 then site="lamp-check"
    elseif event=="pillar" and n==6 and not waiting then site=nil
    else aligned=false end
   elseif n>1 and event=="herb-loot" then
    if mara and (not needsHerb or site==firstSite or n>#order) then aligned=false end
    if needsHerb and (mara or n>=3) and n<=#order then herb=true
    elseif not mara and not needsHerb then conflict=true end
   elseif not mara and n>1 and (event=="hydrospawn" or event=="zevrim" or event=="lethtendris" or
          event=="pimgib" or event=="water-loot" or event=="satyr-loot" or event=="boss-loot") then
    conflict=true
   elseif mara and needsHerb and n==10 and event=="loot" then
    -- Both bodies are at the arena. Either can be looted first.
    order[10],order[11]="loot","rotgrip-loot"
    n=n+1
   elseif event==order[n] and not waiting then
    if not mara and (event=="pack-loot" or event=="loot") then
     checked=checked+1
     if not empty then packs=packs+1 end
    end
    n=n+1
   elseif mara and n>1 and (event=="princess" or event=="loot" or event=="rotgrip" or
          event=="rotgrip-loot" or event=="gizlock" or event=="final") then
    conflict=true
   elseif not mara and n>1 then
    if n==6 and event=="pack" and not waiting then
     if not site then aligned=false end
     waiting=true
    elseif n==6 and event=="pack-loot" and waiting then
     checked=checked+1
     if not empty then packs=packs+1 end
     if site=="lamp-check" then site="pillar" end
     waiting=false
    elseif event=="pack" or event=="pack-loot" or event=="last-pack" or event=="loot" then conflict=true
    elseif not incidental[event] then aligned=false end
   elseif n>1 and not incidental[event] then
    aligned=false
   end
  end
  local nextStep=waiting and "pack-loot" or order[n]
  if not nextStep and needsHerb and not herb then nextStep="herb-loot" end
  local complete=not nextStep and not grouped and not conflict
  return {next=nextStep,complete=complete,checkedPacks=checked,
          nextLandmark=site,routeComplete=complete and aligned and not site,
          grouped=grouped,conflict=conflict,packs=packs,gathered=herb}
 end
 function ZFV.replay(id,events)
  local method=ZFV.methods[id]
  local steps=method and (method.stages or method.reviewSteps)
  if not steps then return end
  local i=1
  for _,event in ipairs(events) do
   if event=="reset" then i=1
   elseif steps[i] and steps[i][1]==event then i=i+1 end
  end
  return steps[i],i-1
 end
 -- Registration alone is for testing. Only reviewed farms may appear in the Journal.
 -- The existing beta guide remains available during its release audit.
 ZFV.listings={
  ["Zul'Farrak/Boss loop"]="beta",
 }
 function ZFV.guides()
  local entries={}
  for _,row in ipairs(ZFV.directory) do
   local options=ZFV.options[key(row[1],row[2])]
   for i=1,options and #options or 1 do
    local method=ZFV.method(row,i)
    local state=method and ZFV.listings[method.id]
    if method and method.objectives and method.profile and (state=="approved" or
        (state=="beta" and method.id=="Zul'Farrak/Boss loop")) then
     local details=options and options[i]
     local entry={row[1],row[2],"Guide",row[4],row[5],row[6],farm=method}
     if details then
      entry[2],entry[4],entry[5],entry[6]=unpack(details)
     end
     entries[#entries+1]=entry
    end
   end
  end
  return entries
 end
 -- Read-only previews never register a profile, price or live route.
 function ZFV.browserEntries(version)
  local beta=type(version)=="string" and version:find("-beta",1,true)
  local entries,listed={},{}
  for _,r in ipairs(ZFV.guides()) do
   local id=r.farm.id
   -- Other methods must provide their own detail handler before becoming playable.
   local ready=id=="Zul'Farrak/Boss loop" or type(r.farm.profile.openJournal)=="function"
   if ready and (beta or ZFV.listings[id]=="approved") and not listed[id] then
    entries[#entries+1]=r listed[id]=true
   end
  end
  if not beta then return entries end
  table.insert(entries,math.min(2,#entries+1),{"Felwood","Toxic Horrors",world=true,farm={id="Felwood/Toxic Horrors"}})
  local function preview(place,method,label,access)
   local id=key(place,method)
   local farm=ZFV.methods[id]
   local steps=farm and (farm.stages or farm.reviewSteps)
   if not listed[id] and not ZFV.listings[id] and steps and #steps>0 then
    entries[#entries+1]={place,label,"Preview",access,farm=farm,preview=steps}
   end
  end
  preview("Dire Maul East","Lasher packs","Lasher packs","Avoid Nature damage. Herbalism is optional.")
  preview("Dire Maul North","Tribute with inner-door bypass","Tribute","Bring a usable door tool or lock skill. Spare the guards.")
  preview("Lower Blackrock Spire","Three-boss proposal","Three bosses","Spider, Zigris, Wyrmthalak. The trinket binds on pickup.")
  preview("Maraudon","Princess loop","Princess","The portal shortcut requires the Scepter of Celebras.")
  preview("Maraudon","Three bosses and herbs","Bosses + herbs","Herbalism. Filmed on a Warlock with water walking. The rate covers bosses only.")
  preview("Dire Maul North","Mol'dar key and reduced tribute","Key Tribute","Loot the key from Mol'dar. Killing him reduces the Tribute reward.")
  preview("Dire Maul East","Lasher packs with Herbalism","Lashers + herbs","Herbalism. Check the garden for herbs between packs. Lashers resist Nature damage.")
  preview("Dire Maul East","Caster route","Bosses + satyrs","Follow the pool and upper chambers for Hydrospawn, Zevrim and the satyrs. Loot and timing still need verification.")
  return entries
 end
 function ZFV.profile(map,id)
  local choices=ZFV.profiles[map]
  if not choices then return end
  -- Wings may share an instance ID. Never infer a method when ambiguous.
  if id then return choices[id] end
  local first,profile=next(choices)
  if first and not next(choices,first) then return profile end
 end
 function ZFV.register(map,id,paths,steps,sales)
  local method=assert(ZFV.methods[id])
  assert(not method.profile and #paths==#steps and #steps>0)
  local profile={map=map,method=method,paths=paths,encounters=steps,sales=sales}
  method.profile=profile
  ZFV.profiles[map]=ZFV.profiles[map] or {}
  ZFV.profiles[map][id]=profile
 end
end
-- Copper, basis points and seconds. See docs/Earnings.md for evidence and exclusions.
do
 local zf="Zul'Farrak/Boss loop"
 local north="Dire Maul North/"
 -- Counts are observed loot records. Stack size uses the midpoint pending receipts.
 local function drops(npc,total,rows,kills)
  local boss={npc,kills=kills}
  for _,v in ipairs(rows) do
   boss[#boss+1]={v[1],10000*v[2]/total,v[3],v[4]}
  end
  return boss
 end
 local lashers=drops(13022,8168,{{18224,840,1728,2},{18222,558,3070,1.5},{18223,347,6142}},70)
 local overlord=drops(9568,11403,{
  {13161,1869,65200},{22321,1736,20800},{13163,1693,68500},{13162,1540,18300},
  {16679,1524,22400},{13164,661,10539},{13143,307,27800}})
 local quartermaster=drops(9736,12202,{
  {13252,1195,12500},{13253,1248,9948},{16713,1202,11300},{16696,1080,9023},
  {16703,1132,8512},{13444,1781,1500,3},{13446,1896,1000,3}})
 ZFV.forecasts={
  ["Dire Maul East/Lasher packs"]={seconds=720,loot={lashers}},
  ["Dire Maul East/Lasher packs with Herbalism"]={seconds=720,loot={lashers}},
  ["Lower Blackrock Spire/Two bosses"]={seconds=720,loot={quartermaster,overlord}},
  ["Lower Blackrock Spire/Wyrmthalak only"]={seconds=720,loot={overlord}},
  [zf]={seconds=720,loot={
   -- boss NPC, then item, chance per kill, vendor copper
   {8127,{9641,2675,11217},{9640,2477,9870},{9639,2874,28042},{9379,1013,28042}},
   {7272,{274639,2949,13193},{274638,2936,9901},{274641,3158,8862}},
   {7271,{18082,3050,30616},{18083,2841,4898},{274642,2706,9607}},
   {7797,{274654,3249,26962},{274655,2815,17537},{9479,3179,9854}},
   {7267,{9477,2713,35053},{9478,2889,28042},{9476,2496,14694},{11086,1083,28042}},
   {7795,{274651,2956,17834},{274652,2889,16362},{274653,3001,7697}},
   {7273,{9467,3114,24493},{9469,2929,14696},{274657,3002,11782}}
  }},
  [north.."Tribute with inner-door bypass"]={seconds=900,gross=190000,cost=25000},
  [north.."Mol'dar key and reduced tribute"]={seconds=1020,gross=160000,cost=22500,
   loot={{14326,{18451,278*10000/3163,10400},
    {18458,273*10000/3163,12400},
    {18459,247*10000/3163,14500},
    {18464,267*10000/3163,16500},
    {18462,258*10000/3163,41400},
    {18463,262*10000/3163,41400},
    {18450,264*10000/3163,16500},
    {18460,228*10000/3163,31000},
    {18496,207*10000/3163,14900},
    {18493,176*10000/3163,26000}}}},
  ["Maraudon/Princess loop"]={seconds=720,gross=35000},
  ["Maraudon/Three bosses and herbs"]={seconds=720,gross=35000+21000+25500},
 }
 function ZFV.forecast(id)
  local f=ZFV.forecasts[id]
  if not f then return end
  local copper=f.gross or 0
  for _,boss in ipairs(f.loot or {}) do
   for j=2,#boss do
    local drop=boss[j]
    copper=copper+(boss.kills or 1)*(drop[4] or 1)*drop[2]*drop[3]/10000
   end
  end
  return (copper-(f.cost or 0))*.36/math.max(720,f.seconds)
 end
 -- Reviewed release snapshots only. No live uploads or local history here.
 ZFV.reports={
 }
 function ZFV.benchmark(id,now,private)
  local method=ZFV.methods[id]
  local r=not private and ZFV.reports[id]
  local version=method and method.version or id=="Felwood/Toxic Horrors" and 1
  if version and r and r.version==version and r.loops>=30 and r.batches>=5
   and r.seconds>0 and now and now>=r.asof and now-r.asof<=90*86400 then
   return r.net*.36/r.seconds,"Community",r.loops
  end
  return ZFV.forecast(id),"Estimate",0
 end
end
-- Optional numeric reporting. Only an entry made after opt-in can carry a receipt.
do
 local classes={WARRIOR=1,PALADIN=2,HUNTER=3,ROGUE=4,PRIEST=5,SHAMAN=7,MAGE=8,WARLOCK=9,DRUID=11}
 local function identity()
  local _,token=UnitClass("player")
  local spec=GetPrimaryTalentTree and GetPrimaryTalentTree()
  if not spec or spec==0 then
   local best=0
   for i=1,3 do
    local a,b,c,d,e=GetTalentTabInfo(i)
    local points=type(a)=="number" and e or c
    if type(points)~="number" then return end
    if points>best then spec,best=i,points elseif points==best then spec=nil end
   end
  end
  if spec==1 or spec==2 or spec==3 then return classes[token],spec end
 end
 function ZFV.trackShare(db,r,fresh)
  if fresh then
   r.method,r.routeVersion="Zul'Farrak/Boss loop",ZFV.methods["Zul'Farrak/Boss loop"].version
  end
  if not db.shareRuns then r.share=nil return end
  if not fresh and not r.share then return end
  local ok,c,s=pcall(identity)
  if not ok or not c or not s or IsInGroup() then r.share=nil return end
  if fresh then
   r.share={class=c,spec=s,key=math.random(1000000,9999999)*10000000+math.random(1000000,9999999)}
  elseif r.share.class~=c or r.share.spec~=s then r.share=nil end
 end
 function ZFV.clearShare(db)
  for _,r in ipairs(db.history) do r.share=nil end
 end
 -- Polling misses brief group joins and talent swaps between ticks or while
 -- the guide is closed. Only invalidate the open receipt inside its dungeon.
 if CreateFrame then
  local watch=CreateFrame("Frame")
  local singles={[595]=8127,[596]=7272,[597]=7271,[600]=7267,[593]=7795,[594]=7273}
  local function witness(r,event,id,success)
   local npc
   if event=="ENCOUNTER_END" then
    if success==1 then npc=singles[id] end
   else
    -- The two terrace deaths can occur in either order before a guide tick.
    -- Witness both independently. Chief success alone never credits Ruuzlu.
    if type(id)~="string" or not (id=="target" or id:match("^nameplate%d+$") or id:match("^boss%d+$")) then return end
    if not UnitExists(id) or not UnitIsDeadOrGhost(id) then return end
    local guid=UnitGUID(id)
    npc=tonumber(guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-"))
    if npc~=7797 and npc~=7267 then return end
   end
   if npc then
    r.share.objectives=r.share.objectives or {}
    r.share.objectives[npc]=true
   end
  end
  for _,ev in ipairs({"ACTIVE_TALENT_GROUP_CHANGED","PLAYER_TALENT_UPDATE","GROUP_ROSTER_UPDATE","PLAYER_ENTERING_WORLD","ENCOUNTER_END","UNIT_HEALTH"}) do
   pcall(watch.RegisterEvent,watch,ev)
  end
  watch:SetScript("OnEvent",function(_,event,oldGroup,newGroup,_,_,success)
   local db=SoloGoldAtlasLog
   local r=db and db.history and db.history[1]
   if not r or not r.share or r.id~=db.openRun or r.resetAt or select(8,GetInstanceInfo())~=209 then return end
   if event=="ENCOUNTER_END" or event=="UNIT_HEALTH" then
    if IsInGroup() then r.share=nil else pcall(witness,r,event,oldGroup,success) end
   elseif event=="ACTIVE_TALENT_GROUP_CHANGED" and oldGroup and newGroup and oldGroup~=newGroup then
    r.share=nil
   elseif event~="PLAYER_ENTERING_WORLD" or IsInGroup() then
    -- At world entry solo talent data may still be loading. start() checks it again.
    ZFV.trackShare(db,r,false)
   end
  end)
 end
 local function encode(r)
  local a=r.share
  if type(a)~="table" or r.method~="Zul'Farrak/Boss loop" or not ZFV.finished(r) then return end
  -- An old saved run must never be relabeled as evidence for a revised route.
  if r.routeVersion~=ZFV.methods[r.method].version or type(a.key)~="number"
    or a.key<1e13 or a.key>=1e14 or a.key%1~=0
    or (a.spec~=1 and a.spec~=2 and a.spec~=3) then return end
  local valid=false
  for _,classID in pairs(classes) do if classID==a.class then valid=true break end end
  if not valid then return end
  for _,npc in ipairs({8127,7272,7271,7797,7267,7795,7273}) do
   if not ((r.killed and r.killed[npc]==true) or (type(a.objectives)=="table" and a.objectives[npc]==true)) then return end
  end
  local function integer(v,max)
   return type(v)=="number" and v>=0 and v<=max and v%1==0
  end
  for _,name in ipairs({"raw","sold","settled","expenses"}) do
   if not integer(r[name] or 0,1e10) then return end
  end
  local seconds=elapsedTime(r)
  if not integer(seconds,86400) or seconds<1 or math.abs(earned(r))>1e10 then return end
  local quantities,ids={},{}
  if r.finds and type(r.finds)~="table" then return end
  for _,drop in pairs(r.finds or {}) do
   if type(drop)~="table" then return end
   local id=drop.id
   if not integer(id,99999999) or id==0 or not integer(drop.n,999999) or drop.n==0 then return end
   if not quantities[id] then ids[#ids+1]=id end
   quantities[id]=(quantities[id] or 0)+drop.n
   if quantities[id]>999999 then return end
  end
  table.sort(ids)
  local fields={2,209,r.routeVersion,a.class,a.spec,seconds,earned(r),string.format("%.0f",a.key),
   r.raw or 0,r.sold or 0,r.settled or 0,r.expenses or 0,#ids}
  for _,id in ipairs(ids) do
   fields[#fields+1]=id fields[#fields+1]=quantities[id]
  end
  return table.concat(fields,",")
 end
 function ZFV.shareText(db)
  local rows,seen,conflict,dates={},{},{},{}
  if db.shareRuns then
   for _,r in ipairs(db.history) do
    local line=encode(r)
    if line then
     local key=r.share.key
     if not seen[key] then
      seen[key]=line rows[#rows+1]=line dates[line]=r.resetAt
     elseif seen[key]~=line then conflict[seen[key]]=true end
    end
   end
   -- Never pick a winner between conflicting copies of a receipt.
   for i=#rows,1,-1 do if conflict[rows[i]] then table.remove(rows,i) end end
  end
  local first,last
  for _,line in ipairs(rows) do
   local t=dates[line]
   if type(t)=="number" and t>0 then first=math.min(first or t,t) last=math.max(last or t,t) end
  end
  local text=table.concat(rows,";")
  -- Keep the complete batch local when it cannot fit the single form field.
  if #rows>50 or #text>50000 then return "",#rows,first,last,true end
  return text,#rows,first,last,false
 end
end
-- Only the positioning preview accepts mouse input. Live warnings are click-through.
do
 local f=CreateFrame("Frame","SoloGoldAtlasWarning",UIParent)
  Theme.parts[f]="Alerts"
 f:SetFrameStrata("TOOLTIP") f:SetMovable(true) f:SetClampedToScreen(true)
 f:RegisterForDrag("LeftButton") f:EnableMouse(false) f:Hide()
 local label=f:CreateFontString(nil,"OVERLAY","GameFontNormalHuge")
 f.label=label
 local rule=f:CreateTexture(nil,"ARTWORK")
 rule:SetPoint("TOP",label,"BOTTOM",0,-7)
 Theme.bind(function(p)
  local k=Theme.style("Alerts")
  rule:SetSize(({80,134,184,110})[k],k==4 and 3 or 2)
  rule:SetColorTexture(unpack(p[k==1 and 7 or 5]))
  label:SetShadowOffset(k==1 and 1 or 2,k==3 and -3 or -2)
 end)
 label:SetPoint("CENTER") Theme.tint(label,5,nil,"text")
 label:SetShadowColor(0,0,0,1) label:SetShadowOffset(2,-2)
 local veil=CreateFrame("Frame",nil,UIParent)
 veil:SetAllPoints(UIParent) veil:SetFrameStrata("HIGH") veil:EnableMouse(false) veil:Hide()
 local wash=veil:CreateTexture(nil,"BACKGROUND")
 wash:SetAllPoints() wash:SetColorTexture(.95,.04,.015,.13)
 local last=-100
 local function place()
  local d=data()
  local w,h=UIParent:GetWidth(),UIParent:GetHeight()
  local scale=d.smallNotice and 1 or 1.28
  f:SetSize(math.min(840,w-20),96)
  label:SetScale(scale) label:SetWidth((math.min(840,w-20)-12)/scale)
  f:ClearAllPoints()
  f:SetPoint("CENTER",UIParent,"BOTTOMLEFT",(d.noticeX or .5)*w,(d.noticeY or .73)*h)
 end
 local function save()
  if not f.dragging then return end
  f:StopMovingOrSizing() f.dragging=nil
  local x,y=f:GetCenter()
  if x and y then
   local d=data()
   d.noticeX=x/UIParent:GetWidth() d.noticeY=y/UIParent:GetHeight()
  end
 end
 f:SetScript("OnDragStart",function()
  if f.test and not InCombatLockdown() then f.dragging=true f:StartMoving() end
 end)
 f:SetScript("OnDragStop",save)
 function ZFV.clearNotice()
  save() f.castEnd=nil f.test=nil f.untilTime=nil f:EnableMouse(false) f:Hide() veil:Hide()
 end
 function ZFV.noticeBusy()
  return f.test or (f.untilTime or 0)>GetTime()
 end
 function ZFV.warn(text,deadline,test)
  local d=data()
  if test and InCombatLockdown() then return end
  local now=GetTime()
  if not test and f.castEnd and f.castEnd>now and not deadline then return end
  -- A low-priority ping must not consume the first interrupt sound.
  -- Refreshes during the same cast still use the normal throttle.
  local urgent=deadline and deadline>now and (not f.castEnd or f.castEnd<=now)
  save()
  f.test=test f.castEnd=deadline
  f.untilTime=deadline or now+(test and 15 or 3)
  place() f:SetAlpha(1) f:EnableMouse(test==true)
  label:SetText(text)
  f:SetShown(test or not d.hideNotice)
  if urgent or now-last>=2 then
   last=now
   if not d.muteNotice and PlaySound then pcall(PlaySound,SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959,"Master") end
   if d.noticePulse then veil.start=now veil:SetAlpha(0) veil:Show() end
  end
 end
 veil:SetScript("OnUpdate",function()
  local t=(GetTime()-veil.start)/.85
  if t>=1 then veil:Hide() else veil:SetAlpha(math.sin(math.pi*t)) end
 end)
 f:SetScript("OnUpdate",function()
  local left=(f.untilTime or 0)-GetTime()
  if left<=0 and not f.dragging then ZFV.clearNotice()
  elseif not f.test then f:SetAlpha(math.min(1,left*4)) end
 end)
 function ZFV.stopTest() if f.test then ZFV.clearNotice() end end
 function ZFV.endCast()
  if f.castEnd then f.castEnd=nil ZFV.clearNotice() end
 end
 f:RegisterEvent("PLAYER_REGEN_DISABLED") f:RegisterEvent("PLAYER_LEAVING_WORLD")
 f:SetScript("OnEvent",function(_,ev)
  if ev=="PLAYER_REGEN_DISABLED" then ZFV.stopTest() else ZFV.clearNotice() end
 end)
end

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
 local sizes={}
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
   if r and r.origin~=data().openRun then requests[id]=nil r=nil end
   local old=sizes[g]
   sizes[g]=i.stackCount
   if old and i.stackCount>old and not db.items[g] and r and now-r.at<4 and i.stackCount-old<=r.n then
    -- A receipt merged into existing inventory. Never sell this whole stack.
    db.items[g]={id=id,n=i.stackCount,mixed=old,at=time(),run=data().openRun,map=209}
    r.n=r.n-(i.stackCount-old)
    if r.n==0 then requests[id]=nil end
   end
   if r and now-r.at<4 and added[g] and math.abs(added[g]-r.at)<4 and not db.items[g] and i.stackCount<=r.n then
    db.items[g]={id=id,map=209,n=i.stackCount,at=time(),run=data().openRun,
     rare=r.n==i.stackCount and r.rare or nil}
    r.n=r.n-i.stackCount
    added[g]=nil
    if r.n==0 then requests[id]=nil end
    changed=true
   end
   local m=db.items[g]
   if m and m.id==id and type(i.hyperlink)=="string" then m.link=i.hyperlink end
   if m and (m.id~=id or m.n~=i.stackCount) then
    local gain=i.stackCount-m.n
    local origin=data().openRun
    if m.id==id and m.run and origin and gain>0 and r and now-r.at<4 and gain<=r.n then
     if m.run~=origin or m.parts then
      m.parts=m.parts or {[m.run]=m.n-(m.mixed or 0)}
      m.parts[origin]=(m.parts[origin] or 0)+gain
     end
     if m.parts or m.rare~=r.rare then m.rare=nil end
     m.n=i.stackCount m.at=time()
     r.n=r.n-gain
     if r.n==0 then requests[id]=nil end
    else
     db.items[g]=nil
    end
    changed=true
   end
  end)
  ready=true

 end
 local patterns={}
 for _,fmt in ipairs({LOOT_ITEM_SELF_MULTIPLE,LOOT_ITEM_SELF}) do
  local p=fmt:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])","%%%1")
  patterns[#patterns+1]="^"..p:gsub("%%%%s","(.+)"):gsub("%%%%d","(%%d+)").."$"
 end
 function ZFV.personalDrop(msg)
  if not msg or (issecretvalue and issecretvalue(msg)) then return end
  for _,pat in ipairs(patterns) do
   local link,n=msg:match(pat)
   local id=link and tonumber((link:match("|Hitem:(%d+)")))
   if id then return id,tonumber(n) or 1 end
  end
 end
 local function rememberDrop(id,link,n)
  local d=data()
  local run=d.history[1]
  if not run or run.id~=d.openRun then return end
  if ZFV.repeatRare and ZFV.repeatRare(run,id,n) then return false end
  run.finds=run.finds or {}
  local key=id.."|"..(link:match("|h%[(.-)%]|h") or "")
  local x=run.finds[key] or {id=id,link=link,n=0}
  run.finds[key]=x
  x.n=x.n+n x.at=time() x.first=x.first or x.at
  -- The receipt above is authoritative. Source tagging never changes its quantity.
  if ZFV.rareReceipt then
   local ok,source=pcall(ZFV.rareReceipt,run,id,n)
   if ok then return source end
  end
 end
 local function receipt(msg)
  if not ready or not tracking or (IsInGroup and IsInGroup()) or select(8,GetInstanceInfo())~=209 or (issecretvalue and issecretvalue(msg)) then return end
  for _,pat in ipairs(patterns) do
   local link,n=msg:match(pat)
   local id=link and tonumber((link:match("|Hitem:(%d+)")))
   if id then
    local source=rememberDrop(id,link,tonumber(n) or 1)
    if source==false then return end
    local r=requests[id]
    local now=GetTime()
    local pending=r and r.origin==data().openRun and now-r.at<4 and r.n or 0
    requests[id]={n=(tonumber(n) or 1)+pending,at=now,origin=data().openRun,rare=pending==0 and source or nil}
    C_Timer.After(.18,fresh)
    return
   end
  end
 end
 -- Keep both bounds. Reducing the reference feeds to one minimum can
 -- authorize a sale even though a different market beats the vendor.
 local function market(id,link)
  local low,high,stale
  -- A numeric feed may omit scan age. Observing the same value again
  -- cannot refresh its age. Keep only the last observation per feed and variant.
  local now=time()
  local d=data().zfVendor or {}
  d.quotes=d.quotes or {}
  local variant=id.."|"..(type(link)=="string" and link:match("|h%[(.-)%]|h") or "")
  local quotes=d.quotes[variant]
  local function add(source,fn,...)
   if not fn then return end
   local ok,v,scan=pcall(fn,...)
   if not ok or (issecretvalue and issecretvalue(v)) or type(v)~="number" or v<=0 or v~=v or v==math.huge then return end
   if v>100000000000 then stale=true return end
   if not quotes then quotes={} d.quotes[variant]=quotes end
   local last=quotes[source]
   -- Only AuctionPrice exposes the scan epoch. Baseline returns a sample count.
   -- AddonPrice's source tag is discarded by AuctionPrice on provider fallback.
   if source=="naowh" and issecretvalue and issecretvalue(scan) then stale=true return end
   if source=="naowh" and scan~=nil then
    local server=GetServerTime and GetServerTime() or now
    if type(scan)~="number" or scan~=scan or
       scan<=0 or scan>server or server-scan>86400 then
     stale=true
     return
    end
    quotes[source]={value=v,since=now-(server-scan)}
   elseif not last or last.value~=v then
    quotes[source]={value=v,since=now}
   elseif not last.since or now<last.since or now-last.since>=7*86400 then
    stale=true
    return
   end
   low=math.min(low or v,v)
   high=math.max(high or v,v)
  end
  local api=_G.TSM_API
  if api and api.GetCustomPriceValue then
   local item="i:"..id
   if api.ToItemString then
    local ok,key=pcall(api.ToItemString,link)
    if ok and type(key)=="string" then item=key end
   end
   add("buyout",api.GetCustomPriceValue,"dbminbuyout",item)
   add("market",api.GetCustomPriceValue,"dbmarket",item)
  end
  local auc=_G.AucAdvanced and _G.AucAdvanced.API
  if auc then add("auctioneer",auc.GetMarketValue,link) end
  local ns=_G.NaowhForever
  if ns then
   add("naowh",ns.AuctionPrice,id)
   local d=ns.Market and ns.Market.Decisions
   if d then add("baseline",d.Baseline,id) end
  end
  return low,high,stale
 end
 function ZFV.waterPrice()
  local low,_,stale=market(7080,"item:7080")
  if low and not stale then return low*.95/10000,true end
  return 2.85,false
 end
 function ZFV.finishFelwood(seconds,units,receipt)
  local d=data()
  if receipt and seconds>0 then
   receipt.seconds,receipt.units=seconds,units
   d.waterHistory=d.waterHistory or {}
   table.insert(d.waterHistory,1,receipt)
   while #d.waterHistory>20 do table.remove(d.waterHistory) end
  end
  if seconds<600 or units<0 or (receipt and receipt.partial) then return end
  local s=d.waterSample or {seconds=0,units=0}
  if s.seconds>0 and s.cash==nil then s.incompleteCash=true end
  s.seconds=s.seconds+seconds s.units=s.units+units
  if receipt then
   s.cash=(s.cash or 0)+receipt.cash
   s.otherCopper=(s.otherCopper or 0)+receipt.cash+receipt.vendor
  end
  d.waterSample=s
 end
 -- A mail payout identifies the item, but cannot identify its farm.
 -- Stage collected receipts until the player confirms the Felwood allocation.
 function ZFV.waterSettle(s,q,gold)
  if not s or not q:match("^%d+$") or not (gold:match("^%d+$") or gold:match("^%d+%.%d%d?%d?%d?$")) then return false end
  local units,amount=tonumber(q),tonumber(gold)
  if units>s.units or amount>10000000 or (units==0)~=(amount==0) then return false end
  local remaining=math.min(s.units-units,(s.reported or 0)-math.max(0,units-(s.sold or 0)))
  if units==0 or remaining<=0 then s.reported=nil s.listPrice=nil
  else s.reported=remaining end
  s.sold=units s.net=math.floor(amount*10000+.5)
  s.mailCount=nil s.mailNet=nil
  return true
 end
 function ZFV.reportWater(s,q,price)
  if not s or not q or not price or not q:match("^%d+$") or
     not (price:match("^%d+$") or price:match("^%d+%.%d%d?%d?%d?$")) then return false end
  local n,g=tonumber(q),tonumber(price)
  if n<1 or n>s.units-(s.sold or 0) or g<=0 or g>10000000 then return false end
  s.reported=n s.listPrice=math.floor(g*10000+.5)
  return true
 end
 function ZFV.waterValue(s,price)
  local pending=math.min(s.reported or 0,s.units-(s.sold or 0))
  local expected=math.floor(pending*(s.listPrice or 0)*95/100)
  return (s.units-(s.sold or 0)-pending)*price+((s.net or 0)+(s.otherCopper or 0)+expected)/10000
 end
 do
  local pending
  local function readMail(index)
   local kind,name,_,_,_,deposit,_,_,_,_,quantity=GetInboxInvoiceInfo(index)
   local money=select(5,GetInboxHeaderInfo(index))
   if issecretvalue and (issecretvalue(kind) or issecretvalue(name) or issecretvalue(money) or issecretvalue(deposit) or issecretvalue(quantity)) then return end
   if kind~="seller" or not name or name~=(C_Item.GetItemInfo(7080) or "Essence of Water") then return end
   if not quantity or quantity<1 or not deposit or deposit<0 or not money or money<=deposit then return end
   return {count=quantity,net=money-deposit,expected=GetMoney()+money,at=time()}
  end
  function ZFV.waterMail(index)
   pending=nil
   local s=data().waterSample
   if not s or s.units<=(s.sold or 0) then return end
   local ok,v=pcall(readMail,index)
   if ok then pending=v end
  end
  function ZFV.waterPaid(event)
   local p=pending
   if not p then return end
   pending=nil
   if event~="PLAYER_MONEY" or time()-p.at>10 or GetMoney()~=p.expected then return end
   local s=data().waterSample
   if not s then return end
   s.mailCount=(s.mailCount or 0)+p.count
   s.mailNet=(s.mailNet or 0)+p.net
   print("Goldie  /  Confirm Essence of Water proceeds in Earnings.")
   if SoloGoldAtlasHub and SoloGoldAtlasHub:IsShown() then SoloGoldAtlasHub.refresh() end
  end
  if hooksecurefunc and TakeInboxMoney and GetInboxInvoiceInfo and GetInboxHeaderInfo then
   hooksecurefunc("TakeInboxMoney",ZFV.waterMail)
   local listener=CreateFrame("Frame")
   listener:RegisterEvent("PLAYER_MONEY")
   listener:RegisterEvent("MAIL_CLOSED")
   listener:RegisterEvent("MAIL_FAILED")
   listener:SetScript("OnEvent",function(_,event) ZFV.waterPaid(event) end)
  end
 end
 local function compare(id,link,price,quickCount,details)
  local low,high,stale=market(id,link)
  if details then details.quick=quickCount end
  if stale then return "check",0,"Refresh market prices" end
  if not low then return "check",0 end
  local net,upper=math.floor(low*95/100),math.floor(high*95/100)
  if details then details.net,details.upper=net,upper end
  if net<=price and upper>price then return "hold",0 end
  if net>price then
   if quickCount and (net-price)*quickCount<10000 and (upper-price)*quickCount>=10000 then
    return "hold",0
   end
   return "AH",net
  end
  return "vendor",0
 end
 -- Dungeon-specific AH defaults. Family rules also cover random suffixes
 -- and world drops that cannot be exhaustively identified by boss tables.
 local auctionRules={
  [209]={
   ids={
    [4306]=true,[4338]=true,[14047]=true, -- cloth
    [8151]=true,[8153]=true,[8169]=true,[8170]=true,[4304]=true,
    [3928]=true,[6149]=true,[13443]=true,[13446]=true,
    [1447]=true,[2040]=true,[5616]=true,[6440]=true,
    [9480]=true,[9481]=true,[9482]=true,[9483]=true,[9511]=true,[9512]=true,
   },
   families={[1]=true,[3]=true,[5]=true,[7]=true,[9]=true,[11]=true},
  },
 }
 local function onList(rules,id,c,bind,quality)
  return rules.ids[id] or rules.families[c] or bind==2 or quality>=2
 end
 -- Compare item payload including enchants, suffix, bonus IDs and context.
 -- Viewer level and specialization may change between loot and recovery.
 local function signature(link)
  if type(link)~="string" then return end
  local payload=link:match("|H(item:[^|]+)|h")
  if not payload then return end
  local fields={}
  for part in (payload..":"):gmatch("([^:]*):") do fields[#fields+1]=part end
  if #fields>=11 then fields[10]="" fields[11]="" end
  return table.concat(fields,":")
 end
 local cloth={[4306]=240,[4338]=260,[14047]=300}
 local function needCloth(id)
  if not GetProfessions or not GetProfessionInfo then return true end
  local found=false
  for _,index in pairs({GetProfessions()}) do
   local _,_,rank,_,_,_,line=GetProfessionInfo(index)
   if type(line)~="number" or line<=0 then return true end
   found=true
   if line==197 or (line==129 and (type(rank)~="number" or rank<cloth[id])) then return true end
  end
  return not found
 end
 local function reserve(id)
  if db and db.keep and db.keep[id] then return true end
  if not cloth[id] then return false end
  local ok,needed=pcall(needCloth,id)
  return not ok or needed
 end
 function ZFV.catalogValue(id)
  local name,link,q,_,_,_,_,_,_,_,price,c,_,bind=C_Item.GetItemInfo(id)
  if not name or not price or not q or not c or bind==nil then return name,"Checking","—" end
  local d=data().zfVendor or {}
  if d.keep and d.keep[id] then return name,"Keep all copies",price>0 and zfMoney(price) or "—" end
  if reserve(id) then return name,"Reserve",zfMoney(price) end
  if c==12 or c==13 or c==17 or c==18 or bind==4 or id==9240 or id==9241 or id==8444 or id==8548 or id==9523 then return name,"Keep","—" end
  if q>=4 or price<=0 then return name,"Review","—" end
  if bind==1 then return name,"Vendor",zfMoney(price) end
  local quick=not d.allMargins and q<3
  local result,net,stale=compare(id,link,price,quick and 1)
  if result=="AH" and (not quick or net-price>=10000) then return name,"AH net",zfMoney(net) end
  if result=="hold" then return name,"Conflict","Vend. "..zfMoney(price) end
  if result=="check" and (stale or (not (quick and cloth[id]) and onList(auctionRules[209],id,c,bind,q))) then
   return name,"Check AH","Vend. "..zfMoney(price)
  end
  return name,"Vendor",zfMoney(price)
 end
 local function assess(g,i,b,s,details,returned)
  local r=returned or (db and db.items[g])
  if not r or not i or r.id~=i.itemID or r.n~=i.stackCount then return end
  local id,link=i.itemID,i.hyperlink
  if r.recovered and (i.isBound~=true or signature(link)~=r.recovered) then return "hold" end
  if db.keep and db.keep[id] then return "hold",nil,false,nil,"Keep all copies" end
  if reserve(id) then return "hold",nil,false,nil,"Cloth reserved for professions or missing skill data" end
  if id==9240 or id==9241 or id==8444 or id==8548 or id==9523 then return "hold" end
  if not link or i.isLocked or not C_Container.GetContainerItemQuestInfo then return "hold" end
  if r.protectedByBags then return "hold" end
  if b==0 then
   if C_Container.GetBackpackSellJunkDisabled() then return "hold" end
  elseif C_Container.GetBagSlotFlag(b,Enum.BagSlotFlags.ExcludeJunkSell) then return "hold" end
  local q=C_Container.GetContainerItemQuestInfo and C_Container.GetContainerItemQuestInfo(b,s)
  if q and (q.isQuestItem or q.questID or q.isActive) then return "hold" end
  local ref=C_Container.GetContainerItemPurchaseInfo(b,s,false)
  if ref and (ref.refundSeconds or 0)>0 then return "hold" end
  local name,_,quality,_,_,_,_,_,_,_,price,c,_,bind=C_Item.GetItemInfo(link)
  if not name or not price or not quality or not c then return "hold" end
  if c==12 or c==13 or c==17 or c==18 or bind==4 then return "hold" end
  if C_EquipmentSet and C_EquipmentSet.GetEquipmentSetIDs then
   for _,set in ipairs(C_EquipmentSet.GetEquipmentSetIDs()) do
    local ids=C_EquipmentSet.GetItemIDs(set)
    if not ids then return "hold" end
    for slot,item in pairs(ids) do
     if item==id then
      -- A fully worn set can only refer to the other copy. An inactive
      -- set may point at this bag slot, so fail closed on any ambiguity.
      if not C_EquipmentSet.GetEquipmentSetInfo or not GetInventoryItemID
       or select(4,C_EquipmentSet.GetEquipmentSetInfo(set))~=true
       or GetInventoryItemID("player",slot)~=id then return "hold" end
      local loc=ItemLocation:CreateFromEquipmentSlot(slot)
      local worn=loc and C_Item.DoesItemExist(loc) and C_Item.GetItemGUID(loc)
      if not worn or worn==g then return "hold" end
     end
    end
   end
  end
  local bound=i.isBound
  if bound==nil and bind==1 and C_Item.IsBound then
   bound=C_Item.IsBound(ItemLocation:CreateFromBagAndSlot(b,s))
  end
  local rules=auctionRules[r.map or 209]
  if not rules then return "hold" end
  local count=i.stackCount-(r.mixed or 0)
  if count<1 then return "hold" end
  local vendor=price*count
  if bind==1 then
   if not i.hasNoValue and price>0 and not r.mixed and bound==true and quality<4 then return "vendor",vendor,not r.manualReview end
   return "hold"
  end
  if bound or bind==nil then return "hold" end
  -- ZF quick sales use a per-stack margin, after the auction cut.
  local farm=ZFV.profile(r.map or 209)
  local quick=farm and farm.sales=="vendor" and not db.allMargins and price>0 and not i.hasNoValue and quality<3
  local decision,net,reason=compare(id,link,price,quick and count,details)
  if reason then return "check",0,false,count,reason end
  if quick then
   if (decision=="AH" and (net-price)*count<10000) or (decision=="check" and cloth[id] and not r.ah) then
    if r.mixed or r.ah then return "hold",nil,false,count,"Mixed stack or previous auction candidate" end
    return "vendor",vendor,not r.manualReview,count,decision=="check" and "Spare cloth without a quote" or "Below 1g extra per stack"
   end
  end
  if decision=="AH" then
   r.ah=true
   return "AH",net*count,false,count,"Above vendor after 5% fee"
  elseif decision=="hold" then return "hold",nil,false,count,"Conflicting prices"
  elseif decision=="check" and (r.ah or onList(rules,id,c,bind,quality)) then
   return "check",0,false,count,"No usable quote"
  end
  if quality>=4 or r.mixed or i.hasNoValue or price<=0 then return "hold" end
  return "vendor",vendor,not r.manualReview,count,decision=="check" and "No quote for ordinary loot" or "No auction gain"
 end
 -- Only display code requests the breakdown. Merchant decisions and totals
 -- continue to use the same item checks without formatting tooltip text.
 local function describe(g,i,b,s)
  local detail={}
  local k,v,auto,n,why=assess(g,i,b,s,detail)
  if not k then return "hold",0,0,"Unverified quantity or item" end
  n=n or (i.stackCount-(db.items[g].mixed or 0))
  if n<1 then return "hold",0,0,"Unverified quantity" end
  local _,_,_,_,_,_,_,_,_,_,price,_,_,bind=C_Item.GetItemInfo(i.hyperlink or i.itemID)
  local action=k=="AH" and "Sell at AH" or k=="vendor" and (auto and "Vendor" or "Review at vendor")
    or k=="check" and "Check AH" or "Hold"
  local sale=action.."  x"..n.."  •  Vendor "..(price and zfMoney(price*n) or "unknown")
  if detail.net then
   sale=sale.."\nAH net after 5% fee  "..zfMoney(detail.net*n)
   if detail.upper~=detail.net then sale=sale.." to "..zfMoney(detail.upper*n) end
   if price then
    local gain=(detail.net-price)*n
    sale=sale.."\n"..(gain<0 and "Below vendor by " or "Gain over vendor  ")..zfMoney(math.abs(gain))
   end
   sale=sale..(detail.quick and "  •  1g minimum" or "  •  Any profit")
  elseif bind==1 or i.isBound then sale=sale.."\nBound  •  No auction"
  elseif k~="hold" then sale=sale.."\nAH net unavailable" end
  if why and k~="AH" then sale=sale.."\n"..why end
  if db.items[g].mixed then sale=sale.."\nOnly the farmed quantity is shown." end
  return k,v,n,sale
 end
 local function dropKey(id,link)
  return id.."|"..(type(link)=="string" and link:match("|h%[(.-)%]|h") or "")
 end
 function ZFV.history()
  local rows,byKey,windows={},{},{}
  if not db or InCombatLockdown() then return rows end
  local function add(x,source)
   local key=dropKey(x.id,x.link)
   local row=byKey[key]
   if not row then
    row={id=x.id,name=x.link:match("|h%[(.-)%]|h") or ("Item "..x.id),link=x.link,found=0,carried=0,at=0}
    byKey[key]=row rows[#rows+1]=row
   end
   row.found=row.found+x.n
   if not row.source or x.at>=row.at then row.at=x.at row.source=source end
  end
  for _,r in ipairs(data().history) do
   for k,x in pairs(r.finds or {}) do
    add(x,"Goldie run #"..r.id)
    windows[k]=windows[k] or {}
    table.insert(windows[k],x)
   end
  end
  for _,x in pairs(db.archive or {}) do
   local duplicate=false
   for _,v in ipairs(windows[dropKey(x.id,x.link)] or {}) do
    if x.at>=(v.first or v.at)-3 and x.at<=v.at+3 then duplicate=true break end
   end
   if not duplicate then add(x,"Archived drop") end
  end
  for _,x in pairs(db.items) do
   if type(x.link)=="string" and not byKey[dropKey(x.id,x.link)] then add(x,"Goldie") end
  end
  scan(function(g,i,b,s)
   local row=byKey[dropKey(i.itemID,i.hyperlink)]
   if row then
    row.carried=row.carried+i.stackCount
    if db.items[g] then
     local ok,_,_,_,text=pcall(describe,g,i,b,s)
     if ok then row.details=(row.details or "").."\nBag "..b.." / "..s.."  •  "..text end
    end
   end
  end)
  if GetInventoryItemLink then
   for slot=1,19 do
    local link=GetInventoryItemLink("player",slot)
    local id=link and tonumber((link:match("|Hitem:(%d+)")))
    local row=id and byKey[dropKey(id,link)]
    if row then row.worn=true end
   end
  end
  for _,r in ipairs(rows) do
   r.where="x"..r.found r.task=r.worn and (r.carried>0 and ("Worn +"..r.carried) or "Worn") or tostring(r.carried)
   r.sale=r.source..(r.worn and "  •  Equipped" or "").."  •  Found "..r.found.."  •  Matching in bags "..r.carried..(r.details or "\nNo tracked stack in bags.")
  end
  table.sort(rows,function(a,b) if a.at==b.at then return a.id<b.id end return a.at>b.at end)
  return rows
 end
 function ZFV.auctions()
  local rows={}
  if not db or InCombatLockdown() then return rows end
  scan(function(g,i,b,s)
   if not db.items[g] then return end
   local ok,k,v,count,reason=pcall(describe,g,i,b,s)
   if ok and (k=="AH" or k=="check") then
    local name=C_Item.GetItemInfo(i.hyperlink) or ("Item "..i.itemID)
    rows[#rows+1]={id=i.itemID,name=name,where="x"..count,task=v>0 and string.format("%.2fg",v/10000) or "Check",sale=reason,link=i.hyperlink,value=v,slot=b*1000+s}
   end
  end)
  local past={}
  for _,x in pairs(db.archive or {}) do past[dropKey(x.id,x.link)]=true end
  if next(past) then
   scan(function(g,i,b,s)
    if db.items[g] or not i.hyperlink or not past[dropKey(i.itemID,i.hyperlink)] or reserve(i.itemID) then return end
    local bound=i.isBound
    if bound==nil and C_Item.IsBound then bound=C_Item.IsBound(ItemLocation:CreateFromBagAndSlot(b,s)) end
    if bound~=false then return end
    local name,_,q,_,_,_,_,_,_,_,price,c,_,bind=C_Item.GetItemInfo(i.hyperlink)
    if name and q and c and bind and bind~=1 and bind~=4 and c~=12 and onList(auctionRules[209],i.itemID,c,bind,q) then
     local quick=not db.allMargins and q<3
     local ok,k,net=pcall(compare,i.itemID,i.hyperlink,price,quick and 1)
     if ok and quick and k=="AH" and net-price<10000 then return end
     if ok and (k=="AH" or k=="check") then
      rows[#rows+1]={id=i.itemID,name=name,link=i.hyperlink,value=net,slot=b*1000+s,where="x1",task=k=="AH" and "Verify" or "Check",
       sale="Verify x1  •  Vendor "..zfMoney(price).."\n"..(k=="AH" and "AH net after 5% fee  "..zfMoney(net) or "Price unavailable").."\nHistorical match only. Verify before posting."}
     end
    end
   end)
  end
  table.sort(rows,function(a,b) if a.value~=b.value then return a.value>b.value end return a.slot<b.slot end)
  return rows
 end
 -- Auction staging. Only the visible Post button may submit a listing.
 do
  local api=C_AuctionHouse
  local frame,shown,pending,selected,confirm,returns
  local skipped,created={},{}
  local function book()
   local d=data()
   d.farmAuctions=d.farmAuctions or {ready={},posted={}}
   return d.farmAuctions
  end
  function ZFV.trackWater(n)
   if n<=0 or not api then return end
   local a=book()
   scan(function(g,i)
    if i.itemID==7080 and i.stackCount<=n and not a.ready[g] then
     a.ready[g]={id=7080,n=i.stackCount,at=time(),link=i.hyperlink}
     n=n-i.stackCount
    end
   end)
  end
  local function candidate(g,i,b,s)
   if skipped[g] or not db or not i.hyperlink or i.isLocked or i.isBound~=false or reserve(i.itemID) then return end
   local r=db.items[g] or book().ready[g]
   if not r or (r.returned and time()-r.returned>7*86400) or r.manualReview or r.protectedByBags or r.mixed or r.id~=i.itemID or r.n~=i.stackCount or
    not r.link or not signature(r.link) or signature(r.link)~=signature(i.hyperlink) then return end
   if db.items[g] and assess(g,i,b,s)~="AH" then return end
   local loc=ItemLocation:CreateFromBagAndSlot(b,s)
   local kind=api.GetItemCommodityStatus(loc)
   local kinds=Enum.ItemCommodityStatus
   if kind~=kinds.Commodity and kind~=kinds.Item then return end
   local commodity=kind==kinds.Commodity
   if not commodity and r.n~=1 then return end
   if commodity and C_Item.GetItemCount(i.itemID,false)~=r.n then return end
   if not db.items[g] and i.itemID~=7080 then
    -- Recheck every safeguard on a returned item without adding it to the vendor queue.
    local ok,k=pcall(assess,g,i,b,s,nil,r)
    if not ok or k~="AH" then return end
   end
   local name,_,_,_,_,_,_,_,_,_,vendor=C_Item.GetItemInfo(i.hyperlink)
   local low,high,stale=market(i.itemID,i.hyperlink)
   if not name or not vendor or stale or not low or not high or low<100 or high>low*1.20 then return end
   local unit=math.floor(low/100)*100
   if unit*.95<=vendor then return end
   return {guid=g,id=i.itemID,n=r.n,link=i.hyperlink,name=name,loc=loc,commodity=commodity,unit=unit,returned=r.returned}
  end
  local function nextRow()
   if not shown or not db or InCombatLockdown() then return end
   local best
   scan(function(g,i,b,s)
    local ok,row=pcall(candidate,g,i,b,s)
    if ok and row and (not best or row.unit*row.n>best.unit*best.n) then best=row end
   end)
   return best
  end
  local function refresh()
   if not frame or not shown or pending then return end
   confirm=nil
   selected=nextRow()
   if not selected then frame:Hide() return end
   frame.heading:SetText(selected.returned and "Goldie   /   Verify possible return" or "Goldie   /   Farm auctions")
   frame.label:SetText(selected.name.."  x"..selected.n)
   frame.price:SetText(zfMoney(selected.unit).." each   /   12 hours")
   frame.post:SetText("Post  "..zfMoney(selected.unit*selected.n))
   frame:Show()
  end
  ZFV.refreshAuction=refresh
  local function submit()
   if pending or not selected or not shown or InCombatLockdown() then return end
   local row=nextRow()
   if not row or row.guid~=selected.guid or row.link~=selected.link or row.n~=selected.n or
    row.unit~=selected.unit or row.commodity~=selected.commodity then refresh() return end
   if row.returned and not selected.accepted then
    selected.accepted=true frame.post:SetText("Approve return and post")
    frame.price:SetText(zfMoney(row.unit).." each / Verify farm origin")
    return
   end
   local fn
   if confirm and not (row.commodity and api.ConfirmPostCommodity or not row.commodity and api.ConfirmPostItem) then return end
   if row.commodity then fn=confirm and api.ConfirmPostCommodity or api.PostCommodity
   else fn=confirm and api.ConfirmPostItem or api.PostItem end
   pending=row row.at=time()
   if C_Timer and C_Timer.After then
    C_Timer.After(12,function()
     if pending==row then pending=nil skipped[row.guid]=true refresh() end
    end)
   end
   frame.post:SetText("Posting...")
   local ok,again
   if row.commodity then ok,again=pcall(fn,row.loc,1,row.n,row.unit)
   else ok,again=pcall(fn,row.loc,1,1,row.unit,row.unit) end
   if not ok then pending=nil refresh() frame.price:SetText("Post failed. Check auction access.") return end
   if again and pending then
    pending=nil confirm=true frame.post:SetText("Confirm price")
   end
  end
  local function panel()
   if frame then return end
   frame=CreateFrame("Frame",nil,UIParent)
   frame:SetSize(342,141) frame:SetPoint("BOTTOM",UIParent,"BOTTOM",0,145)
   frame:SetFrameStrata("DIALOG") frame:SetClampedToScreen(true) frame:SetMovable(true)
   frame:EnableMouse(true) frame:RegisterForDrag("LeftButton")
   frame:SetScript("OnDragStart",function(self) self:StartMoving() end)
   frame:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
   paint(frame)
   Theme.symbol(frame,"close",-8,8,"Dismiss until next auction visit",function() shown=false frame:Hide() end)
   local function text(y)
    local t=frame:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    t:SetPoint("TOPLEFT",12,-y) t:SetWidth(290) t:SetJustifyH("LEFT") t:SetWordWrap(false)
    return t
   end
   frame.heading=text(12)
   frame.label=text(38) frame.price=text(61)
   local function button(x,w,title,fn)
    local b=CreateFrame("Button",nil,frame)
    b:SetSize(w,32) b:SetPoint("TOPLEFT",x,-95) brass(b,w)
    b:SetNormalFontObject("GameFontHighlight") b:SetText(title) b:SetScript("OnClick",fn)
    return b
   end
   frame.post=button(12,214,"Post",submit)
   button(236,94,"Skip",function() if not pending and selected then skipped[selected.guid]=true refresh() end end)
  end
  local function verifyListings()
   if not data().farmAuctions or not api.GetNumOwnedAuctions or not api.GetOwnedAuctionInfo then return end
   for i=1,api.GetNumOwnedAuctions() do
    local v=api.GetOwnedAuctionInfo(i)
    local r=v and created[v.auctionID]
    if r and v.itemKey and v.itemKey.itemID==r.id and v.quantity==r.n and
       (not v.itemLink or signature(v.itemLink)==signature(r.link)) and
       (v.buyoutAmount==r.unit*r.n or v.unitPrice==r.unit) then
     local found=false
     scan(function(g) if g==r.guid then found=true end end)
     if not found and time()-r.at<90 then
      book().posted[v.auctionID]={id=r.id,n=r.n,link=r.link,unit=r.unit,at=r.at,verified=true}
      book().ready[r.guid]=nil
      created[v.auctionID]=nil
     end
    end
   end
  end
  local lastSummary
  local function inbox()
   local a=data().farmAuctions
   if not a and not data().waterSample then return end
   local names={}
   if data().waterSample then names[C_Item.GetItemInfo(7080) or "Essence of Water"]=true end
   for _,row in pairs(a and a.posted or {}) do
    local name=C_Item.GetItemInfo(row.link)
    if name then names[name]=true end
   end
   local paid,expired,cancelled=0,0,0
   for j=1,GetInboxNumItems() do
    local kind,name,_,_,_,_,_,_,_,_,n=GetInboxInvoiceInfo(j)
    local _,_,_,subject,money,cod,_,items,_,_,_,reply=GetInboxHeaderInfo(j)
    if not reply and cod==0 then
     if kind=="seller" and names[name] and money and money>0 then paid=paid+(n or 0)
     elseif items and items>0 and money==0 then
      local item,_,_,count=GetInboxItem(j,1)
      if item and names[item] and count then
       if AUCTION_EXPIRED_MAIL_SUBJECT and subject==string.format(AUCTION_EXPIRED_MAIL_SUBJECT,item) then expired=expired+count
       elseif AUCTION_REMOVED_MAIL_SUBJECT and subject==string.format(AUCTION_REMOVED_MAIL_SUBJECT,item) then cancelled=cancelled+count end
      end
     end
    end
   end
   local msg=string.format("Goldie  /  Matching auction mail: %d sold, %d expired, %d cancelled.",paid,expired,cancelled)
   if paid+expired+cancelled>0 and lastSummary~=msg then print(msg) end
   lastSummary=msg
  end
  local function event(_,ev,id)
   if ev=="MAIL_INBOX_UPDATE" then pcall(inbox)
   elseif ev=="OWNED_AUCTIONS_UPDATED" then pcall(verifyListings)
   elseif ev=="AUCTION_HOUSE_SHOW" then
    for k,r in pairs(created) do if time()-r.at>=90 then created[k]=nil end end
    for k,r in pairs(book().posted) do if time()-r.at>32*86400 then book().posted[k]=nil end end
    for k,r in pairs(book().ready) do if time()-(r.returned or r.at)>7*86400 then book().ready[k]=nil end end
    skipped={} shown=true panel() refresh()
   elseif ev=="AUCTION_HOUSE_CLOSED" then
    shown=false selected=nil pending=nil confirm=nil
    if frame then frame:Hide() end
   elseif ev=="AUCTION_HOUSE_AUCTION_CREATED" and pending then
    local r=pending
    pending=nil skipped[r.guid]=true
    if type(id)=="number" and id>0 and time()-r.at<=12 then
     created[id]=r
     pcall(verifyListings)
    end
    refresh()
   elseif ev=="AUCTION_HOUSE_POST_ERROR" or ev=="AUCTION_MULTISELL_FAILURE" then
    pending=nil refresh()
   elseif ev=="BAG_UPDATE_DELAYED" then
    if next(created) then pcall(verifyListings) end
    if returns then
     local row=returns
     if time()-row.at>10 then returns=nil
     else
      local match,many
      scan(function(g,i)
       if not row.before[g] and i.itemID==row.id and i.stackCount==row.n and signature(i.hyperlink)==row.sig then
        if match then many=true end
        match=g
       end
      end)
      if match then
       if not many then
        row.post.returned=time()
        book().ready[match]=row.post
        book().posted[row.key]=nil
       end
       returns=nil
      end
     end
    end
    if not confirm then refresh() end
   elseif ev=="MAIL_FAILED" or ev=="MAIL_CLOSED" then returns=nil lastSummary=nil end
  end
  local function take(index,slot)
   returns=nil
   if not data().farmAuctions or not AUCTION_EXPIRED_MAIL_SUBJECT then return end
   local _,_,_,subject,money,cod,_,_,_,_,_,reply=GetInboxHeaderInfo(index)
   local name,id,_,n=GetInboxItem(index,slot or 1)
   local sig=signature(GetInboxItemLink(index,slot or 1))
   if not name or not sig or money~=0 or cod~=0 or reply or subject~=string.format(AUCTION_EXPIRED_MAIL_SUBJECT,name) then return end
   for key,r in pairs(book().posted) do
    if r.verified and r.id==id and n==r.n and signature(r.link)==sig and time()-r.at<32*86400 then
     if returns then returns=nil return end
     returns={key=key,post=r,at=time(),id=id,n=n,sig=sig,before={}}
    end
   end
   if returns then scan(function(g) returns.before[g]=true end) end
  end
  if api and api.GetItemCommodityStatus and api.PostItem and api.PostCommodity then
   local listener=CreateFrame("Frame")
   for _,ev in ipairs({"MAIL_INBOX_UPDATE","OWNED_AUCTIONS_UPDATED","AUCTION_HOUSE_SHOW","AUCTION_HOUSE_CLOSED","AUCTION_HOUSE_AUCTION_CREATED","AUCTION_HOUSE_POST_ERROR",
    "AUCTION_MULTISELL_FAILURE","BAG_UPDATE_DELAYED","MAIL_FAILED","MAIL_CLOSED"}) do listener:RegisterEvent(ev) end
   listener:SetScript("OnEvent",event)
   if hooksecurefunc and TakeInboxItem then hooksecurefunc("TakeInboxItem",function(...) pcall(take,...) end) end
  end
 end
 local function portion(r,origin)
  if r.parts then return (r.parts[origin] or 0)/(r.n-(r.mixed or 0)) end
  return r.run==origin and 1 or 0
 end
 function ZFV.stock(origin)
  local vendor,auction,unknown=0,0,0
  if not db or not origin or InCombatLockdown() then return 0,0,0 end
  scan(function(g,i,b,s)
   local r=db.items[g]
   if not r or portion(r,origin)<=0 then return end
   local ok,k,v=pcall(assess,g,i,b,s)
   if ok and v then v=math.floor(v*portion(r,origin)+.5) end
   if ok and k=="vendor" then vendor=vendor+v
   elseif ok and (k=="AH" or k=="check") then auction=auction+v if v==0 then unknown=unknown+1 end end
  end)
  return vendor,auction,unknown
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
   if count>0 then print("GoldieDaCoPilot: "..count.." stacks sold for "..zfMoney(total)) end
  end
  local function step()
   if not valid(token) or (automatic and db.reviewOnly) then finish() return end
   local sent=false
   scan(function(g,i,b,s)
    if not approved[g] or seen[g] or not db.items[g] then return end
    local ok,kind,price,auto=pcall(assess,g,i,b,s)
    if not ok or (automatic and not auto) or kind~="vendor" or approved[g]~=price then return end
    local again=C_Container.GetContainerItemInfo(b,s)
    if not again or again.isLocked or again.hyperlink~=i.hyperlink or again.itemID~=i.itemID or again.stackCount~=i.stackCount or not valid(token) or guid(b,s)~=g then return end
    seen[g]=true
    sent=true
    local receipt=db.items[g]
    local before=GetMoney()
    C_Container.UseContainerItem(b,s)
    local tries=0
    local function settle()
     tries=tries+1
     -- Bag sorting can move the same GUID while another seller changes
     -- the wallet. Never attribute that payment to our pending receipt.
     if token~=seq or db.items[g]~=receipt then finish() return end
     if guid(b,s)~=g and GetMoney()-before==price then
      local moved=false
      scan(function(other) if other==g then moved=true return true end end)
      if moved then finish() return end
      db.items[g]=nil
      if receipt.parts then
       for origin,n in pairs(receipt.parts) do recordSale(origin,price/receipt.n*n) end
      else recordSale(receipt.run,price,receipt.rare) end
      total=total+price count=count+1
      table.insert(db.sales,1,{run=receipt.run,parts=receipt.parts,rare=receipt.rare,id=i.itemID,link=i.hyperlink,n=i.stackCount,copper=price,at=time()})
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
    list[#list+1]={g=g,link=i.hyperlink,n=i.stackCount,price=v,quality=i.quality}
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
    if not bag[b] or not m or not run or portion(m,run)<=0 or not C_Container.GetContainerItemQuestInfo then return end
    local ok,k,v=pcall(assess,g,i,b,s)
    if ok and k=="vendor" then
     value=value+math.floor(v*portion(m,run)+.5)
     -- A partial receipt cannot free a slot by itself. Exclude mixed
     -- stacks, equipment and uncertain records from space comparisons.
     local _,_,quality,_,_,_,_,_,equip,_,_,class=C_Item.GetItemInfo(i.hyperlink)
     if not m.manualReview and not m.mixed and portion(m,run)==1 and i.stackCount>0
        and i.quality==0 and quality==0 and class~=2 and class~=4 and (not equip or equip=="") then
      rows[#rows+1]={b=b,s=s,link=i.hyperlink,n=i.stackCount,v=v,icon=i.iconFileID}
     end
    end
   end)
  end
  table.sort(rows,function(a,b)
   if a.v~=b.v then return a.v<b.v end
   return a.b*1000+a.s<b.b*1000+b.s
  end)
  local cost=0
  for n,row in ipairs(rows) do
   cost=cost+row.v
   row.slots,row.loss,row.retained=n,cost,value-cost
  end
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
   if v then gold=gold+earned(v) sec=sec+elapsedTime(v) end
  end
  desk.slots:SetText((free<=3 and "|cffffae57" or "|cff72df89")..free.." free|r    /    ZF resets ~"..left.."/5"..(left==0 and ("   •   ~"..math.ceil(wait/60).." min") or ""))
  desk.raw:SetText(zfMoney(r and r.raw or 0))
  desk.sold:SetText(zfMoney(r and r.sold or 0))
  desk.rate:SetText(sec>=60 and string.format("%.2f g/h",gold*.36/sec) or "Timing…")
  Theme.text(desk.pending,"This run   /   Eligible vendor stock    |cfff4cd86"..zfMoney(value).."|r    •    excluded from cash")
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
    row.keep:SetText(zfMoney(v.retained))
    row:Show()
   else row:Hide() end
  end
  desk.empty:SetShown(#rows==0)
  desk.loss:SetText(#rows==0 and "No suggestions   •   Keep protected and uncertain items" or
   ("Free "..math.min(5,#rows)..(#rows==1 and " slot" or " slots").." manually   /   Give up "..zfMoney(sum).." in vendor sales"))
 end
 function ZFV.openDesk()
  if InCombatLockdown() then return end
  if desk then
   desk:Show() ZFV.refreshDesk() ZFV.detail(desk)
   return
  end
  desk=CreateFrame("Frame","SoloGoldAtlasSpace",UIParent)
  Theme.parts[desk]="Loot"
  desk:SetSize(532,422) desk:SetPoint("CENTER")
  desk:SetFrameStrata("DIALOG") desk:SetClampedToScreen(true)
  desk:SetMovable(true) desk:EnableMouse(true) desk:RegisterForDrag("LeftButton")
  desk:SetScript("OnDragStart",desk.StartMoving) desk:SetScript("OnDragStop",desk.StopMovingOrSizing)
  ZFV.dismissible(desk)
  local function txt(parent,x,y,w,label,font,right)
   local t=parent:CreateFontString(nil,"OVERLAY",font or "GameFontHighlightSmall")
   t:SetPoint("TOPLEFT",x,-y) t:SetWidth(w) t:SetJustifyH(right and "RIGHT" or "LEFT")
   t:SetWordWrap(false) if label then Theme.text(t,label) else t:SetText("") end return t
  end
  paint(desk)
  txt(desk,20,19,205,"|cffffce74ZF   /   Bag space|r","GameFontNormalLarge")
  desk.slots=txt(desk,210,22,275,nil,nil,true)
  Theme.symbol(desk,"close",-10,13,"Close bag space",function()desk:Hide()end)
  for i,key in ipairs({"raw","sold","rate"}) do
   local x=20+165*(i-1)
   txt(desk,x,61,155,"|cffe6c792"..({"LATEST   /   CASH","CONFIRMED SALES","LAST 5   /   ACTIVE"})[i].."|r")
   desk[key]=txt(desk,x,80,159,nil,"GameFontNormalLarge")
  end
  desk.pending=txt(desk,20,115,494)
  txt(desk,20,153,209,"|cffffce74CHEAPEST STACKS FIRST|r")
  txt(desk,232,153,64,"BAG / SLOT",nil,true)
  txt(desk,300,153,96,"COST",nil,true)
  txt(desk,399,153,107,"LEFT IN BAGS",nil,true)
  desk.rows={}
  for i=1,5 do
   local row=CreateFrame("Frame",nil,desk)
   row:SetSize(496,35) row:SetPoint("TOPLEFT",18,-174-(i-1)*37)
   paint(row,2)
   row.icon=row:CreateTexture(nil,"ARTWORK") row.icon:SetSize(25,25) row.icon:SetPoint("LEFT",6,0)
   row.item=txt(row,40,10,136,nil,"GameFontHighlight")
   row.count=txt(row,178,11,33)
   row.loc=txt(row,213,11,64,nil,nil,true)
   row.price=txt(row,281,11,96,nil,nil,true)
   row.keep=txt(row,380,11,107,nil,nil,true)
   desk.rows[i]=row
  end
  desk.empty=txt(desk,20,240,485,"No eligible grey stacks tracked this run.","GameFontHighlight")
  desk.loss=txt(desk,20,371,495,nil,"GameFontHighlight")
  txt(desk,20,396,495,"Review only. Each row frees one more slot. Bag 0 is your backpack.")
  desk:RegisterEvent("PLAYER_REGEN_DISABLED")
  desk:RegisterEvent("BAG_UPDATE_DELAYED")
  desk:SetScript("OnEvent",ZFV.refreshDesk)
  desk:SetScript("OnUpdate",function(self,dt)
   self.elapsed=(self.elapsed or 0)+dt
   if self.elapsed>=2 then self.elapsed=0 ZFV.refreshDesk() end
  end)
  ZFV.refreshDesk() ZFV.detail(desk)
 end

 SlashCmdList.SGASPACE=ZFV.openDesk
 local function makeReview()
  review=CreateFrame("Frame","SoloGoldAtlasReview",UIParent)
  Theme.parts[review]="Loot"
  review:SetSize(498,446)
  review:SetPoint("CENTER")
  review:SetFrameStrata("DIALOG")
  review:EnableMouse(true)
  review:Hide()
  ZFV.dismissible(review)
  paint(review)
  Theme.symbol(review,"close",-10,13,"Cancel review",function() review:Hide() end)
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
   brass(b,w,accent)
   return b
  end
  Theme.text(txt(review,20,19,440,"GameFontNormalLarge"),"|cffffce74ZF|r   |cffffffffReview vendor sale|r")
  local explanation=txt(review,20,50,458,"GameFontHighlightSmall")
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
    if self.record and tostring(self.record.link):find("|Hitem:",1,true) then GameTooltip:SetOwner(self,"ANCHOR_RIGHT") GameTooltip:SetHyperlink(self.record.link) end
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
   explanation:SetText(previewOnly and (#list==0 and "No eligible drops. No items will be sold." or "Preview only. Changes here do not affect sales or exclusions.") or "Uncheck anything you want to keep. Only checked stacks sell.")
   local max=math.max(1,math.ceil(#list/8))
   page=math.min(max,math.max(1,page))
   for i,b in ipairs(rows) do
    local r=list[(page-1)*8+i]
    b.record=r b:SetShown(r~=nil)
    if r then
     b.checked=selected[r.g]==r.price
     Theme.text(b.box,b.checked and "|cffffce74[X]|r" or "[  ]")
     local label=tostring(r.link)
     local shade=({[0]="c6c6c6",[2]="84ef78",[3]="80caff",[4]="da99ff"})[r.quality]
     if shade then label="|cff"..shade..(label:match("|h(.-)|h") or label).."|r" end
     b.name:SetText(r.n.." x  "..label)
     b.price:SetText(zfMoney(r.price))
    end
   end
   pages:SetText(page.." / "..max)
   prev:SetEnabled(page>1) more:SetEnabled(page<max)
   local n,v=totals(list,selected)
   Theme.text(total,n.." checked     |cffffd58e"..zfMoney(v).."|r")
   confirm:SetEnabled(not previewOnly and n>0 and valid(seq) and not busy)
   confirm:SetText(previewOnly and "Preview only" or "Sell checked stacks")
  end
 end
 local function showReview(demo)
  if not review then makeReview() end
  if review:IsShown() and not demo and not previewOnly then draw() return end
  previewOnly=demo
  selected={} page=1
  for _,r in ipairs(demo or inventoryList()) do selected[r.g]=r.price end
  draw() review:Show()
  if ZFV.detail then ZFV.detail(review) end
 end
 function ZFV.previewStock()
  if open or busy or InCombatLockdown() or not db then return end
  if review and review:IsShown() and previewOnly then
   previewOnly=inventoryList() draw() ZFV.detail(review) return
  end
  showReview(inventoryList())
 end
 refresh=function()
  if not open or busy then return end
  if not merchant and not next(db.items) then return end
  if not merchant then
   merchant=CreateFrame("Button","SoloGoldAtlasMerchant",UIParent)
  Theme.parts[merchant]="Loot"
   merchant:SetPoint("TOPLEFT",MerchantFrame,"BOTTOMLEFT",16,-4)
   merchant:SetClampedToScreen(true)
   merchant:SetFrameStrata("DIALOG")
   merchant:SetSize(306,34)
   merchant:SetNormalFontObject("GameFontHighlight")
   brass(merchant,306,true)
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
 function ZFV.cancelReview()
  seq=seq+1 busy=nil
  if review then review:Hide() end
 end
 local function autoSale(token,tries)
  if not valid(token) or busy or db.reviewOnly or (review and review:IsShown()) then return end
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
 for _,e in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD","CHAT_MSG_LOOT","BAG_UPDATE_DELAYED","PLAYER_EQUIPMENT_CHANGED","GROUP_ROSTER_UPDATE","MERCHANT_SHOW","MERCHANT_CLOSED"}) do f:RegisterEvent(e) end
 f:SetScript("OnEvent",function(_,e,msg)
  if e=="PLAYER_ENTERING_WORLD" then
   data()
   SoloGoldAtlasLog.zfVendor=SoloGoldAtlasLog.zfVendor or {items={},sales={}}
   db=SoloGoldAtlasLog.zfVendor
   db.items=db.items or {}
   db.sales=db.sales or {}
   -- The old flag recorded bag addon presence, never a deliberate Keep.
   -- Restrict uncertain copies to review without changing future drops.
   for _,x in pairs(db.items) do
    if x.protectedByBags or x.recovered or x.reviewed then
     x.manualReview=true
     if x.reviewed and db.keep and db.keep[x.id] then x.legacyConflict=true end
     x.protectedByBags=nil x.reviewed=nil
    end
   end
   scan(function(g,i)
    local x=db.items[g]
    if x and x.id==i.itemID and x.n==i.stackCount and type(i.hyperlink)=="string" then x.link=i.hyperlink end
   end)
   if not db.pause and not db.reviewOnly and not db.marketNotice then
    print("GoldieDaCoPilot  •  Auto-sale enabled for eligible ZF drops after price checks. Use /gdcfarm vendor review to require confirmation.")
    db.marketNotice=true
   end
   tracking=select(8,GetInstanceInfo())==209 and not (IsInGroup and IsInGroup())
   known,added,requests,ready,sizes={},{},{},false,{}
   if tracking then fresh() elseif ItemLocation and C_Item and C_Item.GetItemGUID then rememberEquipment() end
   for g,r in pairs(db.items) do if time()-(r.at or 0)>604800 then db.items[g]=nil end end
  elseif e=="PLAYER_LEAVING_WORLD" or e=="MERCHANT_CLOSED" then
   open=false seq=seq+1 busy=nil
   if merchant then merchant:Hide() end
   if review then review:Hide() end
   if e=="PLAYER_LEAVING_WORLD" then tracking=false end
  elseif db then
   if e=="MERCHANT_SHOW" then
    if review then review:Hide() end
    seq=seq+1
    open=true busy=nil
    local token=seq
    if not db.pause and not db.reviewOnly and not IsShiftKeyDown() then
     C_Timer.After(1.8,function() if token==seq then refresh() autoSale(token,0) end end)
    end
    refresh()
   elseif e=="BAG_UPDATE_DELAYED" and open then refresh()
   elseif e=="GROUP_ROSTER_UPDATE" then
    local solo=select(8,GetInstanceInfo())==209 and not IsInGroup()
    if tracking~=solo then
     tracking=solo known,added,requests,ready,sizes={},{},{},false,{}
     if tracking then fresh() end
    end
   elseif e=="CHAT_MSG_LOOT" and tracking then receipt(msg)
   elseif e=="PLAYER_EQUIPMENT_CHANGED" then rememberEquipment()
   elseif tracking then later() end
  end
 end)

 SlashCmdList.SGAV=function(arg)
  if not db then return end
  -- Only reconcile IDs confirmed against a pre-migration backup.
  -- Never infer which beta Keep entries were explicit from the new table.
  if arg:match("^reconcile [%d ]+$") then
   local changed=0
   for token in arg:gmatch("%d+") do
    local id=tonumber(token)
    for _,x in pairs(db.items) do
     if x.id==id and x.legacyConflict then
      if db.keep and db.keep[id] then db.keep[id]=nil changed=changed+1 end
      x.legacyConflict=nil
     end
    end
   end
   print("Goldie  •  Restored normal rules for "..changed.." item types. Old stacks require review.")
   return
  end
  local mode,id=arg:match("^(%a+)%s+(%d+)$")
  if (mode=="keep" or mode=="allow") and tonumber(id)>0 then
   db.keep=db.keep or {}
   db.keep[tonumber(id)]=mode=="keep" or nil
   for _,x in pairs(db.items) do
    if x.id==tonumber(id) then x.legacyConflict=nil end
   end
   if review and review:IsShown() then
    if previewOnly then previewOnly=inventoryList() end
    draw()
   end
   print("Goldie  •  Item "..id..(mode=="keep" and " protected (all copies)" or " follows normal safeguards"))
   return
  elseif arg=="kept" then
   for key in pairs(db.keep or {}) do print("Protected  •  "..key) end
   if not next(db.keep or {}) then print("No manual exclusions") end
   return
  end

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
    local ok,k,price,_,details=pcall(arg=="list" and describe or assess,g,i,b,s)
    if ok and k=="vendor" then n=n+1 v=v+price else h=h+1 end
    if arg=="list" then
     print((i.hyperlink or i.itemID).."  "..(ok and details or "Hold  •  Check item data"))
    end
   end
  end)
  print("GoldieDaCoPilot vendor "..(db.pause and "paused" or db.reviewOnly and "review at vendor" or "auto after AH checks").." | "..n.." stacks, "..zfMoney(v).." | "..h.." held | "..(tracking and ready and "ZF tracking" or "outside ZF"))
  if arg=="sales" then for i,r in ipairs(db.sales) do if i<=10 then print(date("%m/%d %H:%M",r.at).."  "..(r.link or r.id).." x"..r.n.." "..zfMoney(r.copper)) end end end
 end
end

local live,run
do
-- Map-space landmarks and a simplified entrance run. Single points are bearings.
local entrance={1516,2908,1532,2842,1540,2768,1547,2695,1554,2621,1580,2555,1585,2479,1561,2407,1536,2338,1532,2266,1494,2215,1458,2150,1436,2081,1427,2013,1465,1967,1536,1973,1608,1968,1581,1906,1539,1849,1493,1794,1530,1734,1586,1723,1657,1729,1711,1708,1786,1708,1850,1706}
-- Feral return minimap aligned to pool and ravine. See docs/Route-audit.md.
-- Only the final fourteen points are the recorded approach in reverse.
local exit={774,1943,807,1979,853,2023,905,2059,973,2104,1035,2131,
 1096,2157,1150,2150,1215,2136,1250,2118,1283,2066,1322,2024,1372,2014}
for i=27,1,-2 do exit[#exit+1]=entrance[i] exit[#exit+1]=entrance[i+1] end
local paths={entrance,{1850,1706,1711,1708,1586,1723,1530,1734,1493,1794,1462,1767},
 {1462,1767,1412,1755,1385,1700,1332,1661,1275,1634,1215,1589,1165,1576,1166,1507},
 {1166,1507,1169,1540,1150,1574,1136,1590,1125,1607,1110,1621,1101,1625,
  1091,1626,1081,1625,1062,1617,1034,1603,1007,1589,997,1584,957,1577,947,1580,
  930,1592,914,1605,894,1611,886,1618,888,1628,894,1637,898,1646,901,1656,908,1664,912,1662},
 -- Start above the jump. The arch is traversed both ways, the drop only toward water.
 {924,1671,948,1670,971,1692,995,1726,1030,1776,1069,1802,1101,1829,1127,1847,1162,1871},
 {1158,1871},
 {1158,1871,1127,1847,1101,1829,1069,1802,1030,1776,995,1726,970,1796,949,1866,921,1917,850,1947},
 {850,1947,853,1934,814,1943,774,1943},exit}
local steps={
 {"Antu'sul",8127,"Follow the ravine north, then turn east.\nWatch patrols. Stealth past if possible.\nOtherwise wait for a gap or clear blockers.\nStop outside the cave before pulling."},
 {"Theka",7272,"Loot the cave and return to the fork.\nHead northwest toward the scarabs.\nIsolate Theka from the nearby patrol.\nCheck for surviving scarabs before moving."},
 {"Zum'rah",7271,"Follow the path into the graveyard.\nLeave graves closed on this boss route.\nClear space around the witch doctor.\nFinish surviving zombies before looting."},
 {"Wall jump",0,"Ride past scarabs to the barred gate.\nPass the right pot. Climb the carved slab.\nJump from the high block into the seam.\nDismount, then hop onto the wall."},
 {"Ruuzlu",7797,"Follow the wall to the two braziers.\nPass through the arch. Skip the pyramid.\nClear both Shadowhunters in the passage.\nThen approach Ruuzlu and the chief."},
 {"Chief Ukorz",7267,"Stay on the terrace with Chief Ukorz.\nWatch for more adds as he gets low.\nClear survivors before stopping to loot.\nCheck both bosses for drops."},
 {"Velratha",7795,"Ride back through the same arch.\nDrop beside the brazier toward the pool.\nWatch for Velratha along the water.\nClear her patrol before using the gong."},
 {"Gahz'rilla",7273,"Clear Blood Drinkers near the gong.\nUse the Mallet of Zul'Farrak to summon.\nKeep a wall behind you for knockbacks.\nLoot, then head back toward the ravine."},
 {"Exit",0,"Ride southeast past the huts.\nBend northeast, then south under arches.\nExit before resetting. Check green slots.\nSell in Gadgetzan when full, then return."}
}
-- Navigation stages include the wall jump and exit. Only encounters own a pin number.
ZFV.register(209,"Zul'Farrak/Boss loop",paths,steps,"vendor")
ZFV.activeGuide=ZFV.profile(209,"Zul'Farrak/Boss loop")
ZFV.stopStages={}
ZFV.stopNumbers={}
for i,s in ipairs(steps) do
 if s[2]~=0 then
  table.insert(ZFV.stopStages,i)
  ZFV.stopNumbers[i]=#ZFV.stopStages
 end
end
local clockText,options,rateText

local dashboard
local frame=CreateFrame("Frame")
local panel,title,note,nav,mark,save,nextBtn,plot,dot
local db,step,preview,baseline,delta,paused
local last,candidate,air,elapsed,slow=nil,nil,false,0,0
local function label(x,y,w,font)
 local t=panel:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
 t:SetPoint("TOPLEFT",x,-y)
 t:SetWidth(w)
 t:SetJustifyH("LEFT")
 return t
end
-- Native north/west coordinates in yards. Never substitute a stale reading.
-- Goldie bearing intersection. Only use straight portions of the viewport
-- boundary. Side transitions are nonlinear and are deliberately discarded.
local locator={}
do
 -- Blizzard TaxiNodes, Forever 1.60.1.71091. North, west, elevation in yards.
 local landmarks={
  {37,139.2,1325.8,193.5},
  {22,-1197.2,29.7,176.9},
  {66,931.3,-1430.1,64.7},
  {10,478.9,1536.6,131.3},
  {28,2827.3,-289.2,107.2},
  {27,8643.6,841.0,23.3},
  {13,-0.1,-859.9,58.8},
  {38,-1767.6,3263.9,4.9},
  {29,966.6,1040.3,104.3},
  {26,6341.4,557.7,16.3},
  {48,5068.4,-337.2,367.4},
  {58,3374.7,997.0,5.2},
  {33,2681.1,1461.7,232.9},
  {11,1568.6,268,-43.1},{61,2302.4,-2524.6,104.4},{23,1677.6,-4315.7,61.2},
  {6,-4821.8,-1155.4,502.2},{2,-8832.8,478.6,109.6},{31,-4491.9,-775.9,-39.5},
  {74,-6552.6,-1168.3,309.3},{18,-14444.3,509.6,26.2},{32,-3825.4,-4516.6,10.4},
  {72,-6811.4,836.7,49.8},{12,-10515.5,-1261.7,41.3},{7,-3792.3,-783.3,9.1},
  {64,2722,-3880.6,100.9},{62,7793.6,-2403.5,489.3},{77,-2380.7,-1882.7,95.9},
 }
 local sin,cos,abs,sqrt=math.sin,math.cos,math.abs,math.sqrt
 local function adjust(matrix)
  for i=1,5 do
   local best=i
   for j=i+1,5 do if abs(matrix[j][i])>abs(matrix[best][i]) then best=j end end
   matrix[i],matrix[best]=matrix[best],matrix[i]
   local row=matrix[i]
   local pivot=row[i]
   if abs(pivot)<1e-8 then return end
   for k=i,6 do row[k]=row[k]/pivot end
   for j=1,5 do
    if j~=i then
     local other=matrix[j]
     local weight=other[i]
     for k=i,6 do other[k]=other[k]-weight*row[k] end
    end
   end
  end
  return true
 end
 -- A top bearing constrains right/up. A rear bearing constrains
 -- right/depth. Their intersection recovers position independently
 -- of dungeon dimensions. Angular corrections are scaled to milliradians.
 function locator.solve(rows,zoom,seed,plane)
  local behind,ax,ay=0,0,0
  local n,w,z=0,0,0
  if seed then n,w,z=seed.n,seed.w,seed.z end
  for _,row in ipairs(rows) do
   if row.back then
    behind=behind+1
    local a=math.atan2(row[3]-w,row[2]-n)-row.angle-math.pi
    ax,ay=ax+cos(a),ay+sin(a)
   end
  end
  if behind<2 or (#rows==behind and not plane) or #rows<7 then return end
  local yaw,pitch=math.atan2(ay,ax),seed and seed.pitch or .55
  for pass=1,9 do
   local s,c,u,v=sin(yaw),cos(yaw),sin(pitch),cos(pitch)
   local m={}
   for i=1,5 do m[i]={0,0,0,0,0,0} end
   local worst=0
   for _,row in ipairs(rows) do
    local dn,dw,dz=row[2]-n,row[3]-w,row[4]-z
    local along,right=c*dn+s*dw,s*dn-c*dw
    local a,b=u,v
    if row.back then a,b=-v,u end
    local vertical=a*along+b*dz-(row.back and zoom or 0)
    local x,y=row.x,row.y
    local diff=x*vertical-y*right
    if pass>=4 then
     local span=sqrt(vertical^2+right^2)
     if span<1 or right*x+vertical*y<=0 then return end
     worst=math.max(worst,abs(diff)/span)
     local weight=1000/math.max(200,span)
     x,y,diff=x*weight,y*weight,diff*weight
    end
    local j={a*c*x-s*y,a*s*x+c*y,b*x,(along*y+a*right*x)/1000,(a*dz-b*along)*x/1000,diff}
    for i=1,5 do
     local r=m[i]
     for k=1,6 do r[k]=r[k]+j[i]*j[k] end
    end
   end
   -- Rear-only views lose one degree of freedom. Fix height only for
   -- the flat portal apron, using its recorded elevation.
   if plane then m[3][3]=m[3][3]+1 end
   if not adjust(m) then return end
   local dn,dw,dz=m[1][6],m[2][6],m[3][6]
   if pass>=5 and dn^2+dw^2+dz^2<.01 and worst<.003 and abs(pitch)<1.58 and abs(z)<3000 and abs(n)<20000 and abs(w)<20000 then
    return {n=n,w=w,z=z,yaw=yaw,pitch=pitch,residual=worst}
   end
   n,w,z=n+dn,w+dw,z+dz
   yaw,pitch=yaw+m[4][6]/1000,pitch+m[5][6]/1000
  end
 end
 -- Rear bearings alone cannot separate altitude from forward displacement.
 -- Retry mixed views from the map center at a shallow angle. A seed is
 -- only a starting point and must pass the same residual and bounds tests.
 function locator.acquire(rows,zoom,seed,map)
  local p=locator.solve(rows,zoom,seed)
  if not p and map==209 and #rows>=7 then
   p=locator.solve(rows,zoom,{n=1560,w=960,z=0,pitch=.25})
  end
  if not p and map==209 and #rows>=7 then
   for _,row in ipairs(rows) do if not row.back then return end end
   local apron=locator.solve(rows,zoom,{n=1216,w=842,z=16,pitch=.15},true)
   -- Bound the height prior to the first ravine segment, including
   -- lateral movement. Never snap the measured position onto that segment.
   if not apron or math.abs(apron.pitch)>=.38 or apron.residual>.0004 then return end
   local dn,dw=apron.n-1216,apron.w-842
   -- The next entrance segment continues north past the first bend.
   -- Its lateral bound includes the observed shoulder at the stone blocks.
   local t=math.max(0,math.min(1,(dn*30-dw*8)/(30^2+8^2)))
   local d2=math.max(0,math.min(33,dn-30))
   if (dn-t*30)^2+(dw+t*8)^2<144 or
      (dn-30-d2)^2+(dw+8+d2*4/33)^2<18^2 then
    apron.apron=true
    p=apron
   end
  end
  if p and map==209 and (p.n<1116 or p.n>2117 or p.w<500 or p.w>1400) then return end
  return p
 end
 function locator.bearing(node,x,y,hw,hh,inset,fov)
  local edge=hh-inset
  if abs(abs(y)-edge)>.1 or abs(x)>=hw-inset-1 then return end
  local row={node[1],node[2],node[3],node[4]}
  if y<0 then
   row.back=true
   row.angle=x/(hw-inset)*math.rad(25+.3*fov*hw/hh)
   if abs(row.angle)>math.rad(84) then return end
   row.x,row.y=sin(row.angle),cos(row.angle)
  else
   local length=sqrt(x*x+y*y)
   row.x,row.y=x/length,y/length
  end
  return row
 end
 -- Resolve horizontal camera rotation from one fresh screen bearing
 -- while the multi-point position solver catches up with a turn.
 function locator.heading(row,p,zoom)
  if not row or not p or not p.pitch then return end
  local n,w=row[2]-p.n,row[3]-p.w
  local distance=sqrt(n*n+w*w)
  if distance<250 then return end
  local a,b=sin(p.pitch),cos(p.pitch)
  if row.back then a,b=-b,a end
  local offset=(b*(row[4]-p.z)-(row.back and zoom or 0))/distance
  local norm=sqrt(row.y^2+(row.x*a)^2)
  if norm<.1 then return end
  local ratio=row.x*offset/norm
  if abs(ratio)>.98 then return end
  local phi=math.atan2(row.x*a,row.y)
  local arc=math.asin(ratio)
  local result
  for _,theta in ipairs({phi+arc,phi+math.pi-arc}) do
   if sin(theta)*row.x+(a*cos(theta)+offset)*row.y>.08 then
    if result then return end
    result=math.atan2(w,n)+theta
   end
  end
  return result
 end
 -- Additional distant flight markers, rounded from the game TaxiNodes table.
 local extra={
  {559,5283.2,-3306.7,1658.9},{3242,4393.5,-2836.4,1108.1},
  {65,6205.9,-1949.6,571.3},{52,6799.2,-4742.4,701.5},
  {41,-4373.8,3338.7,12.3},{42,-4419.9,199.3,25.1},
  {14,-711.5,-515.5,26.1},{43,283.7,-2002.8,194.7},
  {8,-5421.9,-2930,347.3},{4,-10628.9,1036.7,34.1},
  {79,-6113.8,-1142.7,-187.6},{25,-441.8,-2596.1,96.1},
  {44,3661.5,-4390.4,113.1},{84,2998.7,-3050.1,117.2},
  {20,-12414.2,146.3,3.3},{67,2271.1,-5340.8,87.1},
 }
 locator.nodes=landmarks
 -- Keep the first acquisition burst independent of camera guesses. When
 -- a direction is available, sample alternating rear and front bearings.
 -- Side-clipped markers give poor constraints. Never extend a scan.
 function locator.plan(p,turn,steering,skip)
  local yaw=turn and turn.yaw or p.yaw
  local c,s=cos(yaw),sin(yaw)
  local bins,used,out={{},{},{},{}},{},{}
  for i=1,skip do out[i]=landmarks[i] used[out[i][1]]=true end
  for _,set in ipairs({landmarks,extra}) do
   for _,a in ipairs(set) do
    local x,y=a[2]-p.n,a[3]-p.w
    local d=sqrt(x*x+y*y)
    if d>700 and not used[a[1]] then
     local forward=(c*x+s*y)/d
     local side=(s*x-c*y)/d
     local b=(forward>0 and 3 or 1)+(side>0 and 1 or 0)
     local up=sin(p.pitch)*forward+cos(p.pitch)*(a[4]-p.z)/d
     local score=forward>0 and (up-abs(side)*.43) or (1-abs(abs(side)-.45))
     bins[b][#bins[b]+1]={score+(steering and 1500 or 900)/d,a}
    end
   end
  end
  for _,bin in ipairs(bins) do table.sort(bin,function(a,b)return a[1]<b[1] end) end
  -- Interleave quadrants and revisit rear sectors before shallow
  -- camera angles can starve the heading update of usable rays.
  local order=steering and {1,3,2,4,2,1} or {1,3,2,4}
  while #out<#landmarks do
   local before=#out
   for _,b in ipairs(order) do
    local bin=bins[b]
    if #bin>0 and #out<#landmarks then out[#out+1]=table.remove(bin)[2] end
   end
   if #out==before then return landmarks end
  end
  return out
 end
 -- Reserve coordinates from the 1.60.1.71619 TaxiNodes and AreaPOI
 -- tables. Fifth field distinguishes area IDs from flight IDs.
 local reserve={
  {1,-8888.980,-0.540,94.390},{5,-9429.100,-2231.400,68.650},{9,-14271.770,299.870,31.090},
  {15,2253.400,-5344.900,83.380},{16,-1240.530,-2515.110,22.160},{17,-916.290,-3496.890,70.450},
  {19,-14473.050,464.150,36.430},{21,-6633.990,-2180.050,244.140},{24,-6666.000,-2222.300,278.600},
  {30,-5407.710,-2414.300,90.320},{34,-1965.170,-5824.290,-1.060},{35,1320.070,-4649.200,21.570},
  {36,-8644.620,433.280,59.460},{39,-7223.970,-3734.590,8.390},{40,-7048.890,-3780.360,10.190},
  {45,-11112.250,-3435.740,79.090},{46,-986.430,-547.860,-3.860},{47,-12418.770,235.430,1.120},
  {49,7458.450,-2487.210,462.330},{50,0.000,0.000,0.000},{51,0.000,0.000,0.000},
  {53,6813.060,-4611.120,710.670},{54,-4203.870,3284.000,-12.860},{55,-3147.390,-2842.180,34.610},
  {56,-10456.970,-3279.250,21.350},{57,8701.510,991.370,14.210},{63,7787.720,-2404.100,489.560},
  {68,2327.410,-5286.890,81.780},{69,7470.390,-2123.380,492.340},{70,-7504.030,-2187.540,165.530},
  {71,-8364.610,-2738.350,185.460},{73,-6761.830,772.030,88.910},{75,-6554.930,-1100.050,309.570},
  {76,-635.260,-4720.500,5.380},{78,3133.310,-3399.930,139.530},{80,-894.590,-3773.010,11.480},
  {85,3109.310,-4285.130,109.450},{86,2499.230,-4742.850,93.500},{87,1857.560,-3658.470,143.730},
  {3203,-7923.740,-4782.960,21.582},{3205,-4375.700,864.778,32.679},{3274,-8157.200,-5724.670,3.090},
  {3275,-8180.050,-5616.260,4.065},{3276,-9104.100,-4830.470,23.190},{1,-6134.280,383.763,399.254,true},
  {2,2249.850,278.414,34.114,true},{3,-10564.700,-1170.650,28.051,true},{4,1879.832,1588.203,90.172,true},
  {5,-4191.023,-2373.140,205.151,true},{6,-2610.258,-2350.558,81.591,true},{7,-9480.089,63.522,56.176,true},
  {8,-5021.000,-834.059,495.319,true},{9,-5585.951,-482.127,397.017,true},{10,-9227.690,-2201.470,63.933,true},
  {11,-3672.700,-828.455,9.899,true},{12,-11017.066,1510.168,43.166,true},{13,-8896.159,-179.328,80.291,true},
  {14,-10752.526,310.433,40.163,true},{15,-10503.700,1027.760,55.583,true},{16,-9153.770,364.057,90.483,true},
  {17,508.073,1619.020,125.272,true},{18,1849.690,235.699,61.656,true},{19,-5349.270,-2959.910,323.627,true},
  {22,-803.031,-531.727,15.965,true},{23,-27.035,-900.562,55.960,true},{24,-1251.050,-2526.810,20.712,true},
  {25,-991.570,-3528.340,56.548,true},{26,-6676.420,-2186.680,245.829,true},{27,-6392.650,-3158.000,299.765,true},
  {28,-2323.920,-394.981,-9.128,true},{29,-1205.410,29.421,126.347,true},{30,-2906.490,-253.607,52.941,true},
  {31,312.659,-4745.520,9.547,true},{32,-604.098,-4202.920,38.728,true},{33,1381.770,-4371.160,26.023,true},
  {34,-819.492,-4918.240,19.340,true},{35,-455.900,-2652.150,95.587,true},{36,10462.700,805.993,1312.660,true},
  {37,9787.990,949.897,1306.730,true},{38,9951.750,2254.500,1335.420,true},{39,-951.364,-3680.070,8.040,true},
  {40,-14383.300,487.139,-29.562,true},{41,-12378.400,185.734,3.055,true},{42,2720.430,-382.391,107.090,true},
  {44,2658.780,1449.710,226.135,true},{45,-4510.030,-779.474,-41.535,true},{46,-5454.070,-2445.500,90.113,true},
  {227,-9389.260,458.427,38.285,true},{247,861.216,-558.217,146.610,true},{327,-1014.220,-3827.390,145.410,true},
  {701,936.308,910.974,104.439,true},{707,3549.150,-5359.120,204.102,true},{708,3556.640,-6232.790,44.009,true},
  {709,969.176,-1825.520,99.607,true},{710,1262.190,-2579.410,126.370,true},{767,-4917.350,-1375.500,-52.373,true},
  {788,-10443.700,-3277.490,20.178,true},{789,-7139.150,-3752.110,8.540,true},{790,-4394.980,215.611,25.413,true},
  {791,-3680.170,-4388.510,10.555,true},{792,234.850,-2127.760,118.095,true},{794,6723.460,-4662.500,722.806,true},
  {795,-1657.850,3097.920,30.500,true},{796,-4434.990,3276.740,11.778,true},{798,6439.330,411.951,10.863,true},
  {799,202.521,1308.240,190.236,true},{907,10479.600,812.281,1322.750,true},{908,10756.200,921.301,1338.560,true},
  {909,10050.600,1031.200,1329.950,true},{911,9864.170,1557.410,1329.300,true},{912,10316.400,1200.620,1458.090,true},
  {913,636.963,-4534.040,8.821,true},{929,726.297,-4242.410,17.292,true},{947,-5488.040,-658.670,394.304,true},
  {948,-5858.700,-2004.100,401.649,true},{949,-8676.570,-119.634,91.424,true},{950,-9948.390,69.157,33.300,true},
  {951,-9901.140,378.190,35.280,true},{954,-9067.350,-333.965,73.452,true},{955,-9281.330,-3318.810,122.249,true},
  {956,-8674.120,-2290.050,157.009,true},{1007,-13751.400,-18.316,49.277,true},{1008,-8970.760,-2002.700,140.756,true},
  {1010,-1194.050,-2119.160,61.881,true},{1011,-11112.200,-2335.630,117.131,true},{1012,-10803.200,-3739.010,27.559,true},
  {1013,-10429.900,-3828.520,37.991,true},{1014,-1778.210,-1513.160,64.921,true},{1015,316.946,-2119.300,122.042,true},
  {1016,2046.110,1829.450,107.823,true},{1017,3035.330,-2773.900,102.873,true},{1018,2483.980,-5183.790,76.114,true},
  {1027,-6092.010,-3179.350,257.188,true},{1028,-7320.590,-2265.090,244.548,true},{1029,-9615.710,667.327,38.652,true},
  {1030,-9184.500,-605.891,62.819,true},{1031,-14179.600,718.000,28.288,true},{1032,-4817.790,-2666.700,351.197,true},
  {1033,-4055.000,-3448.540,283.115,true},{1047,-1501.490,-1036.190,151.716,true},{1048,4619.420,25.613,70.495,true},
  {1049,5056.040,220.755,22.907,true},{1050,6870.570,-662.396,86.643,true},{1067,-1668.510,-4329.200,3.267,true},
  {1068,-837.968,-2037.000,80.468,true},{1087,-3723.630,-2535.180,69.565,true},{1088,-2829.790,-2722.810,36.788,true},
  {1089,-2884.790,-3429.990,39.357,true},{1090,-2685.320,-3087.580,41.451,true},{1091,-3925.500,-2862.150,46.479,true},
  {1092,-4300.980,-4062.710,-10.595,true},{1093,-4346.020,-3321.150,34.255,true},{1094,-4698.060,-3720.580,50.464,true},
  {1095,-4987.730,-3832.990,44.850,true},{1096,-4335.040,-2639.530,39.632,true},{1097,-3476.590,-4109.080,17.104,true},
  {1098,-2949.470,-3893.500,35.030,true},{1104,-6143.210,-1078.890,-198.366,true},{1105,-6370.150,-1836.520,-258.029,true},
  {1106,-7693.450,-4878.960,0.658,true},{1107,-9635.410,-2787.200,7.858,true},{1108,-5086.210,-1919.440,88.181,true},
  {1109,-5466.710,-1636.270,29.025,true},{1110,-6239.420,-3973.120,-58.750,true},{1111,-6490.610,-3449.150,-58.783,true},
  {1112,-5065.610,-2367.610,-53.673,true},{1113,-5213.850,-2794.530,-7.092,true},{1114,-5848.050,-3412.380,-51.056,true},
  {1115,-5799.940,-3899.530,-96.743,true},{1116,-6569.910,-3894.970,-58.750,true},{1127,-11076.000,-1139.980,42.877,true},
  {1128,-10349.700,-1538.800,92.642,true},{1147,-2281.950,2499.600,73.754,true},{1148,-1422.620,2918.450,136.147,true},
  {1149,-1224.060,1736.670,90.022,true},{1150,-1407.870,1493.130,60.887,true},{1151,-2251.190,1513.550,63.588,true},
  {1168,-3842.710,1738.940,149.974,true},{1169,-4852.910,3616.630,16.419,true},{1171,-6206.250,1766.950,17.464,true},
  {1172,-6740.040,1636.320,15.284,true},{1173,-7929.110,1833.280,4.865,true},{1174,-4915.810,199.275,52.296,true},
  {1175,-4052.720,81.552,77.175,true},{1176,-7652.520,-3030.610,134.256,true},{1177,-7479.770,-2186.400,166.150,true},
  {1187,-5492.370,3622.790,3.704,true},{1211,3705.100,-6043.450,2.508,true},{1212,6900.630,-2298.180,588.521,true},
  {1213,6426.760,-4304.990,666.743,true},{1214,5718.830,-4507.310,761.083,true},{1215,2707.720,-3869.250,104.207,true},
  {1216,2195.670,-6438.330,2.131,true},{1217,7123.020,-4631.570,639.680,true},{1218,6817.780,-2097.680,624.837,true},
  {1219,6481.870,-1571.000,438.965,true},{1220,5111.980,-353.403,357.231,true},{1227,515.845,624.050,68.159,true},
  {1228,1543.570,70.134,-10.382,true},{1229,981.949,-358.900,15.232,true},{1230,1531.940,-576.570,68.961,true},
  {1231,2416.890,1792.390,394.939,true},{1232,3493.890,-119.601,0.715,true},{1233,3827.370,-161.305,-0.607,true},
  {1234,3362.220,1010.160,3.598,true},{1235,2231.210,-2222.910,94.410,true},{1237,2936.560,-2822.670,212.731,true},
  {1238,2880.330,-3287.540,157.819,true},{1239,1702.450,-3150.990,93.523,true},{1240,1776.640,-2065.150,104.194,true},
  {1241,1776.230,-2678.360,111.666,true},{1242,2130.270,-1190.250,99.863,true},{1243,2291.290,-1444.960,87.880,true},
  {1244,1612.520,-1465.100,157.023,true},{1245,1930.260,-732.677,114.534,true},{1246,7856.180,-2215.450,471.304,true},
  {1247,7961.750,-2491.770,487.883,true},{1248,7564.510,-2951.720,466.682,true},{1268,1575.910,-2463.940,98.550,true},
  {1287,-10443.300,-2141.100,90.779,true},{1288,-10572.000,-1841.050,109.049,true},{1289,-10740.800,-1973.680,134.632,true},
  {1307,921.054,-1421.460,66.552,true},{1469,-2352.660,-1921.670,95.783,true},{1471,2286.410,-2564.670,105.479,true},
  {1472,-7066.790,731.852,67.270,true},{1473,-7234.610,874.224,0.286,true},{1475,-4835.200,863.048,137.048,true},
  {1507,-573.459,-4590.510,10.413,true},{1508,-6513.680,-1142.760,309.818,true},{1512,1035.130,-2113.340,122.945,true},
  {1513,1462.480,-1858.930,123.550,true},{1551,2249.610,-2389.630,59.801,true},{1567,-6404.330,-292.647,1.045,true},
  {1588,-11874.600,1250.730,11.272,true},{1683,-10854.800,-4093.430,21.743,true},{1684,-3132.980,-2880.710,34.718,true},
  {1685,-6886.150,718.398,42.798,true},{1687,-6996.150,1195.010,11.495,true},{1688,-6517.490,97.555,126.125,true},
  {1689,-6310.140,136.591,15.460,true},{1690,-7586.170,226.396,12.366,true},{1694,-8021.760,1105.840,3.549,true},
  {1696,6519.570,-4117.100,661.536,true},{1697,3366.790,-6226.810,-15.319,true},{1698,-11456.900,-2981.410,6.548,true},
  {1699,-7741.190,-2722.210,178.010,true},{1700,-8277.120,-3484.090,17.729,true},{1701,2414.500,-3919.260,212.741,true},
  {1702,1233.050,1214.280,52.586,true},{1703,908.754,1255.630,45.969,true},{1724,-6548.720,1150.510,-1.237,true},
  {1725,-7786.010,978.815,-2.903,true},{1726,-7463.300,1411.700,3.707,true},{1727,-7377.080,447.046,4.535,true},
  {1749,2562.300,-4796.960,138.254,true},{1750,2562.070,-4797.240,138.207,true},{1751,2562.150,-4797.250,138.156,true},
  {1752,2561.740,-4797.140,138.466,true},{1753,2561.910,-4797.320,138.256,true},{1754,2561.960,-4796.840,138.533,true},
  {1755,2562.030,-4797.020,138.377,true},{1756,2967.530,-3034.370,150.091,true},{1757,2967.530,-3034.290,150.073,true},
  {1759,2967.110,-3034.130,0.000,true},{1760,2972.890,-3034.520,120.298,true},{1761,2966.690,-3033.860,148.839,true},
  {1762,2966.720,-3034.010,148.870,true},{1763,3170.260,-4376.450,139.633,true},{1764,3169.990,-4376.530,139.633,true},
  {1765,3169.650,-4376.620,139.633,true},{1766,3169.880,-4376.380,139.633,true},{1767,3169.820,-4376.170,139.633,true},
  {1768,3169.140,-4376.620,139.633,true},{1769,3168.740,-4376.370,139.634,true},{1770,1853.480,-3723.240,192.506,true},
  {1771,1853.350,-3723.330,192.430,true},{1772,1853.410,-3723.260,192.473,true},{1773,1853.130,-3723.440,192.305,true},
  {1774,1853.540,-3723.490,192.463,true},{1775,1853.470,-3723.380,192.465,true},{1776,1853.510,-3723.470,192.458,true},
  {1777,2967.450,-3034.870,149.886,true},{7640,3599.770,57.820,36.048,true},{7641,2566.510,-1229.870,160.654,true},
  {7642,1843.630,-2536.540,104.344,true},{7643,1942.900,-1774.010,84.230,true},{7644,3243.190,492.924,18.418,true},
  {7645,2061.480,-559.187,116.375,true},{7646,2566.320,-1443.770,158.242,true},{7647,2250.050,-2325.500,118.309,true},
  {7648,3243.190,492.924,18.418,true},{7649,2566.320,-1443.770,158.242,true},{7650,2250.050,-2325.500,118.309,true},
  {7651,3599.770,57.820,36.048,true},{7652,2566.510,-1229.870,160.654,true},{7653,1843.630,-2536.540,104.344,true},
  {7713,-13227.900,229.294,33.391,true},{7714,-11825.800,99.131,16.822,true},{7715,-11962.100,-925.434,39.967,true},
  {7716,-12720.200,-489.447,28.970,true},{7717,-13677.700,-256.220,8.077,true},{8451,341.179,255.832,91.578,true},
  {8452,324.413,316.428,90.003,true},{8453,354.921,293.631,88.676,true},{8454,364.824,278.291,88.407,true},
  {8455,245.818,385.564,93.938,true},{8456,336.993,238.686,90.745,true},{8457,262.117,232.589,97.555,true},
  {8458,195.393,251.680,100.804,true},{8825,-8573.470,990.095,96.308,true},
 }
 -- Preserve the first nine heading samples and the total scan budget.
 -- Fill gaps with pins projected onto the upper edge of the screen.
 function locator.extend(plan,p,turn,areaKind)
  if not p or not p.pitch or not p.yaw then return plan end
  local yaw=turn and turn.yaw or p.yaw
  local c,s,u,v=cos(yaw),sin(yaw),sin(p.pitch),cos(p.pitch)
  local choices={}
  for _,a in ipairs(reserve) do
   if not a[5] or areaKind then
    local n,w,z=a[2]-p.n,a[3]-p.w,a[4]-p.z
    local f,r=c*n+s*w,s*n-c*w
    local h=u*f+v*z
    if f*v-u*z>0 and h>0 and abs(r)<2.35*h and n*n+w*w>250^2 then
     local score=abs(abs(r/h)-.75)+.00003*sqrt(n*n+w*w)
     choices[#choices+1]={score,a}
    end
   end
  end
  if #choices==0 then return plan end
  table.sort(choices,function(a,b)return a[1]<b[1] end)
  local out={}
  for i,a in ipairs(plan) do out[i]=a end
  for i=1,math.min(6,#choices) do out[9+i*2]=choices[i][2] end
  return out
 end
 function locator.probe(rows)
  local x,y=0,0
  for _,r in ipairs(rows) do
   if r.back then
    local angle=math.atan2(r[3]-960,r[2]-1560)-r.angle-math.pi
    x,y=x+cos(angle),y+sin(angle)
   end
  end
  if x*x+y*y>2 then return {n=1560,w=960,z=16,pitch=.25,yaw=math.atan2(y,x)} end
 end
end
do
 local S,N=C_SuperTrack,C_Navigation
 local priorQuest,plan,ownKind
 local areaKind=Enum and Enum.SuperTrackingMapPinType and Enum.SuperTrackingMapPinType.AreaPOI
 local own,rows,index,started,delay,hold,zone,zoom,previous,moved
 local function plain(v) return not issecretvalue or not issecretvalue(v) end
 local function release()
  if own then
   local k,id=S.GetSuperTrackedMapPin()
   if plain(k) and plain(id) and k==ownKind and id==own then
    S.ClearSuperTrackedMapPin()
    local current=S.GetSuperTrackedQuestID()
    local top=S.GetHighestPrioritySuperTrackingType()
    if priorQuest and priorQuest>0 and plain(current) and plain(top) and (not current or current==0)
       and (not top or top==Enum.SuperTrackingType.Quest) then S.SetSuperTrackedQuestID(priorQuest) end
   end
   priorQuest=nil
   own=nil
  end
 end
 function locator.stop()
  pcall(release)
  locator.turn,locator.moving,locator.slowSample=nil,nil,nil
  locator.pending=nil
  rows,previous,locator.fix,zone,locator.visual=nil,nil,nil,nil,nil
 end
 local function sample(node)
  if not N.HasValidScreenPosition() then return end
  local f=N.GetFrame()
  if not f or f:IsAnchoringRestricted() then return end
  local x,y=f:GetCenter()
  local size=f:GetWidth()
  if not plain(x) or not plain(y) or not plain(size) or not x or not y then return end
  local scale=WorldFrame:GetEffectiveScale()/f:GetEffectiveScale()
  local cx,cy=WorldFrame:GetCenter()
  local hw,hh=WorldFrame:GetWidth()*scale/2,WorldFrame:GetHeight()*scale/2
  local fov=tonumber(GetCVar("cameraFov"))
  if not fov or hw<=0 or hh<=0 then return end
  local dx,dy=x-cx*scale,y-cy*scale
  local margin=hh-math.abs(dy)
  if margin<1 or margin>math.max(size,32) then return end
  return locator.bearing(node,dx,dy,hw,hh,margin,fov)
 end
 -- A camera sweep can mix incompatible bearings in one scan. Confirm
 -- abrupt changes only when the player has stayed still since the last fix.
 function locator.confirm(fix,map,now,walking,rays)
  local previousFix,candidate=locator.fix,locator.pending
  locator.pending=nil
  if not previousFix or previousFix.map~=map or walking then return true end
  -- Repeating the same front ray cannot independently corroborate a
  -- stationary teleport. Rear rays alone cannot resolve depth.
  if rays and (fix.n-previousFix.n)^2+(fix.w-previousFix.w)^2>30^2 then
   local fronts=0
   for _,r in ipairs(rays) do if not r.back then fronts=fronts+1 end end
   if fronts<2 then return false,true end
  end
  if now-previousFix.at>2 then return true end
  if (fix.n-previousFix.n)^2+(fix.w-previousFix.w)^2<=9 then return true end
  if candidate and now-candidate.at<1 and candidate.map==map and
     (fix.n-candidate.n)^2+(fix.w-candidate.w)^2<=4 then return true end
  locator.pending={n=fix.n,w=fix.w,map=map,at=now}
  return false
 end
 local function tick(map)
  local now=GetTime()
  if not N or not S or InCombatLockdown() or not map then locator.stop() return end
  if zone~=map then locator.stop() zone=map end
  if not rows and delay and now<delay then return end
  local k,id=S.GetSuperTrackedMapPin()
  local top=S.GetHighestPrioritySuperTrackingType()
  if not plain(k) or not plain(id) or not plain(top) or
     (own and (k~=ownKind or id~=own)) or (not own and (k or id or (top and top~=Enum.SuperTrackingType.Quest))) then
   locator.stop() locator.reason="Tracking busy" delay=now+1 return
  end
  if not rows then
   priorQuest=S.GetSuperTrackedQuestID()
   if not plain(priorQuest) then priorQuest=nil return end
   locator.reason=locator.lastReason or "Locating"
   local p=locator.fix
   plan=p and not locator.slowSample and map==209 and locator.plan(p,locator.turn,IsMouselooking and IsMouselooking(),0) or locator.nodes
   started,zoom,rows,index,moved=now,GetCameraZoom(),{},0,false
  elseif now-started>1.65 or math.abs(GetCameraZoom()-zoom)>.05 then
   -- Only the pending rays depend on the old zoom. Keep the last
   -- display anchor and let the normal freshness checks expire it.
   release()
   rows=nil
   if GetUnitSpeed("player")>0 then locator.moving=true end
   return
  end
  local walking=GetUnitSpeed("player")>0
  if walking then locator.moving=true end
  moved=moved or walking
  if own then
   hold=hold+1
   if hold<(locator.slowSample and 3 or 2) then return end
   local ray=sample(plan[index])
   rows[#rows+1]=ray
   local base=locator.fix
   if base and base.map==map and (not locator.moving or now-base.at<.85) then
    local yaw=locator.heading(ray,base,zoom)
    if yaw then
     local last=locator.turn or base
     local delta=(yaw-last.yaw+math.pi)%(2*math.pi)-math.pi
     if math.abs(delta)<.08+math.max(0,now-last.at)*8 then
      local dt=now-last.at
      local rate=0
      if locator.turn and dt>.005 and dt<.15 and math.abs(delta)>.008 then
       rate=math.max(-7,math.min(7,delta/dt))
       if rate*(last.rate or 0)>0 then rate=.55*rate+.45*last.rate end
      end
      locator.turn={yaw=last.yaw+delta,at=now,rate=rate}
     end
    end
   end
   if index==9 or index==13 or index==#locator.nodes or (index>13 and index%4==1) then
    local used=rows
    local fix=locator.acquire(rows,zoom,previous,map)
    if not fix and not locator.slowSample and index==9 and plan==locator.nodes and map==209 then
     local probe=locator.probe(rows)
     if probe then plan=locator.plan(probe,nil,false,9) end
    end
    if not fix and index==9 and map==209 and not locator.slowSample then
     local base=locator.fix
     if base and now-base.at<.85 then
      plan=locator.extend(plan,base,locator.turn,areaKind)
     else
      plan=locator.extend(plan,locator.probe(rows),nil,areaKind)
     end
    end
    -- A turn can invalidate early bearings. Retry with recent rays only.
    if not fix and #rows>10 then
     local recent={}
     for i=#rows-8,#rows do recent[#recent+1]=rows[i] end
     fix=locator.acquire(recent,zoom,previous,map)
     if fix then used=recent started=now-(now-started)*9/index end
    end
    if fix then
     local accept,needMore=locator.confirm(fix,map,now,moved or locator.moving,used)
     if needMore then fix=nil
     elseif not accept then
      release()
      rows=nil delay=now
      return
     end
    end
    if fix or index==#locator.nodes then
     release()
     if fix then
      fix.at,fix.map=moved and (started+now)/2 or now,map
      locator.moving,locator.turn,locator.slowSample=moved,nil,nil
      previous,locator.fix,locator.lastReason=fix,fix,nil
     else previous=nil locator.slowSample=not locator.slowSample locator.lastReason="Waiting for bearings ("..#rows..")" end
     delay=now+(moved and 0 or .025)
     rows=nil
     return
    end
   end
  end
  index=index+1
  own,hold=plan[index][1],0
  ownKind=plan[index][5] and areaKind or 2
  S.SetSuperTrackedMapPin(ownKind,own)
 end
 function locator.poll(map)
  if not pcall(tick,map) then locator.stop() locator.reason="Position unavailable" delay=GetTime()+3 end
 end
 function locator.read(map,displayOnly)
  local p=locator.fix
  if p and (not p.apron or displayOnly) and p.map==map and GetTime()-p.at<.85 then return p end
 end
 -- Ease the display only. Never record a synthetic position.
 function locator.display(map)
  local p=locator.read(map,true)
  local v,now=locator.visual,GetTime()
  local turn=locator.turn
  if turn and now-turn.at>.22 then turn=nil end
  if not p and turn and not locator.moving and locator.fix and locator.fix.map==map then
   p=locator.fix
  end
  if not p then locator.visual=nil return end
  local heading=turn and turn.yaw or (locator.turn and v and v.yaw) or p.yaw
  -- Compensate for sample latency only while the mouse is steering.
  if turn and IsMouselooking and IsMouselooking() then
   heading=heading+(turn.rate or 0)*math.min(.045,now-turn.at)
  end
  if not v or v.map~=map or now-v.time>.35 or (p.w-v.w)^2+(p.n-v.n)^2>144 then
   v={map=map,time=now,w=p.w,n=p.n,yaw=heading}
   locator.visual=v
  else
   local gain=1-math.exp(-math.max(0,now-v.time)/.065)
   if locator.moving or (p.w-v.w)^2+(p.n-v.n)^2>.35^2 then
    v.w,v.n=v.w+gain*(p.w-v.w),v.n+gain*(p.n-v.n)
   end
   local angle=(heading-v.yaw+math.pi)%(2*math.pi)-math.pi
   if math.abs(angle)>.002 then v.yaw=v.yaw+(1-math.exp(-math.max(0,now-v.time)/.038))*angle end
   v.time=now
  end
  return v
 end
end
local function nativePosition()
 local n,w,z,map=UnitPosition("player")
 local facing=GetPlayerFacing()
 for _,v in pairs({n,w,z,map,facing}) do
  if (issecretvalue and issecretvalue(v)) or type(v)~="number" or v~=v then return end
 end
 if map~=209 or not n or not w or not z or not facing then return end
 local x,y=3200-2*w,16000/3-2*n
 if x<400 or x>2200 or y<1100 or y>3100 then return end
 return {x=x,y=y,z=z,f=facing,age=0,err=0,at=GetTime(),mount=IsMounted()}
end
local function pos()
 if not UnitPosition or not GetPlayerFacing then return end
 local ok,p=pcall(nativePosition)
 if ok then return p end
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
 -- While rejoining, aim at the same closest point as the dotted connector.
 -- Looking ahead along a bend here can direct the player across the wall.
 if gap>12 then return ax,ay,gap,k,ax,ay end
 local reach=math.min(30,20+gap*.8)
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
-- Independent open-world guide. No instance or merchant registration.
do
 local stops={{49.6,23,"North bank"},{48.34,24.34,"West bank"},{49.09,26.56,"Southwest shallows"},
  {50,27.1,"South bank"},{50.77,27.03,"Southeast bank"},{51.06,23.42,"East bank"}}
 local map=1448
 local card,index,arrived,at,base,manual
 local entrance={38.7,19.5,"Portal"}
 local function pos()
  if not C_Map or not C_Map.GetBestMapForUnit then return end
  local zone=C_Map.GetBestMapForUnit("player")
  if not zone or not C_Map.GetPlayerMapPosition then return nil,nil,zone end
  local p=C_Map.GetPlayerMapPosition(zone,"player")
  if not p or not p.GetXY then return nil,nil,zone end
  local x,y=p:GetXY()
  if x and y and x>0 and y>0 then return 100*x,100*y,zone end
  return nil,nil,zone
 end
 local function compass(x,y,t)
  local dx,dy=t[1]-x,t[2]-y
  -- Zone maps are 3:2. Divide the physical bearing into eight sectors.
  local ax,ay=math.abs(dx),math.abs(dy)*2/3
  local ns,ew="",""
  if ax>.22 or math.abs(dy)>.28 then
   if ay>=ax*.41421356 then ns=dy>0 and "S" or "N" end
   if ax>=ay*.41421356 then ew=dx>0 and "E" or "W" end
  end
  return string.format("You  %.1f, %.1f     /     %s",x,y,ns..ew=="" and "At destination" or "Head "..ns..ew)
 end
 local function flightPoint()
  if UnitFactionGroup and UnitFactionGroup("player")=="Horde" then return {32.2,66.3,"Horde flight master"} end
  return {47.9,67.1,"Alliance flight master"}
 end
 local function travel(zone,zf,x,y)
  local horde=UnitFactionGroup and UnitFactionGroup("player")=="Horde"
  local flight=zf and "Gadgetzan" or horde and "Bloodvenom Post" or "Talonbranch Glade"
  local goal=zf and "Tanaris" or "northern Felwood"
  local label="Travel to "..goal
  if IsInInstance and IsInInstance() then
   return "Leave the instance first","Exit through the portal. Travel to "..goal..". Your route updates outside."
  end
  if UnitOnTaxi and UnitOnTaxi("player") then
   return "Flight in progress","On landing, follow the next leg toward "..goal.."."
  end
  if zf and zone==1446 then
   return x and compass(x,y,entrance) or "Northwest Tanaris",
    "Follow the north edge of the desert west of Gadgetzan. Ride up the sandstone canyon and enter the swirling portal solo."
  end
  if not zf and zone==1448 then
   return "Irontree Woods","Follow the road to the green pools in northern Felwood. Look for level 53-54 Toxic Horrors."
  end
  if not zf and zone==1450 then
   local p=flightPoint()
   local near=x and (x-p[1])^2+((y-p[2])*2/3)^2<1
   return near and "Fly to "..flight or x and compass(x,y,p) or "South of Lake Elune'ara",
    (near and "Speak to the flight master." or "Go to the flight point south of the lake. Skip the Nighthaven flights.").." Choose "..flight.." if known. Otherwise use Timbermaw Hold only if safe.",p
  end
  if not zf and zone==1452 then
   return "Cross Timbermaw Hold","Fly to "..flight.." if unlocked. Otherwise take the southwest road to the tunnel and follow signs for Felwood. Watch for hostile furbolgs."
  end
  if not zf and zone==1440 and x and x>45 and x<67 and y<45 then
   return "North through Ashenvale","Ride north through the pass at 55, 31. Keep following the road to northern Felwood."
  end
  if zf and zone==1441 and x and x>68 then
   return "South from the Shimmering Flats","Take the southern pass to Gadgetzan. Turn west at the desert edge toward the canyon."
  end
  if not zf and ((IsSpellKnown and IsSpellKnown(18960)) or (IsPlayerSpell and IsPlayerSpell(18960))) then
   return "Teleport to Moonglade","Use Teleport: Moonglade. Fly to "..flight.." if unlocked, or ride southwest through Timbermaw Hold to Felwood."
  end
  local continent=zone
  if C_Map and C_Map.GetMapInfo then
   for _=1,5 do
    if not continent or continent==1415 or continent==1414 then break end
    local info=C_Map.GetMapInfo(continent)
    continent=info and info.parentMapID
    if continent==0 then break end
   end
  end
  if continent==1415 or (zone and zone>=1416 and zone<=1437) or zone==1453 or zone==1455 or zone==1458 then
   if zone==1434 or zone==1435 or zone==1431 then
    return "Booty Bay to Ratchet","Board the ship in Booty Bay. From Ratchet take a connecting flight to "..flight.." if unlocked."
   end
   if horde then return "Zeppelin to Orgrimmar","Travel to the zeppelin outside Undercity. Take the Orgrimmar line and fly to "..flight.." if unlocked." end
   return "Menethil Harbor to Kalimdor","Take the ship to "..(zf and "Theramore" or "Auberdine")..", then fly to "..flight.." if unlocked."
  end
  return label,"Take a flight to "..flight.." if unlocked. "..(zf and "Otherwise ride south from Thousand Needles through the pass to Tanaris." or "Otherwise enter Felwood from northern Ashenvale and follow the road north.")
 end
 local function count()
  local get=C_Item and C_Item.GetItemCount or GetItemCount
  return get and get(7080,false) or 0
 end
 local ownedPin
 local function followPin(t)
  if not ownedPin or ownedPin==t or not (C_Map and C_Map.GetUserWaypoint) then return end
  local old=ownedPin
  ownedPin=nil
  local p=C_Map.GetUserWaypoint()
  if not p or p.uiMapID~=1448 or not p.position then return end
  local px,py=p.position:GetXY()
  if math.abs(px*100-old[1])>.001 or math.abs(py*100-old[2])>.001 then return end
  if C_SuperTrack and C_SuperTrack.IsSuperTrackingUserWaypoint and not C_SuperTrack.IsSuperTrackingUserWaypoint() then return end
  if pcall(function() C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(1448,t[1]/100,t[2]/100)) end) then ownedPin=t end
 end
 local session,quote,quotedAt
 local function activeSeconds()
  local now=time()
  local away=UnitIsAFK and UnitIsAFK("player")
  if away then
   session.idleSince=session.idleSince or now
  elseif session.idleSince then
   session.idle=(session.idle or 0)+math.max(0,now-session.idleSince)
   session.idleSince=nil
  end
  return math.max(0,(session.idleSince or now)-at-(session.idle or 0))
 end
 local function earnings(seconds,units)
  if not quotedAt or time()-quotedAt>=60 then
   local price,live=ZFV.waterPrice()
   quote={price=price,live=live} quotedAt=time()
  end
  local cash=GetMoney()-session.wallet
  local vendor=0
  local missing=false
  for id,n in pairs(session.items) do
   local gain=(C_Item.GetItemCount(id,false) or 0)-(session.opening[id] or 0)
   if gain>0 then
    local price=select(11,C_Item.GetItemInfo(id))
    if price then vendor=vendor+math.min(n,gain)*price
    else missing=true end
   end
  end
  local loot=math.max(0,units)*quote.price+vendor/10000
  local rate=seconds>=60 and string.format("%.1f GPH",(cash/10000+loot)*3600/seconds) or "GPH after 1 min"
  card.earn:SetText(string.format("Wallet %+.2fg    Loot %.2fg%s",cash/10000,loot,missing and " +" or ""))
  card.help:SetText(rate.."   /   "..(quote.live and "AH" or "Model").." Essence + vendor"..(missing and " (partial)" or ""))
  return cash,vendor,missing
 end
 local function finish()
  if not at or not session or not db or db.plannedFarm~="felwood" then return end
  local seconds,units=activeSeconds(),count()-base
  local cash,vendor,partial=earnings(seconds,units)
  if base==0 and units>0 and session.essence==units then ZFV.trackWater(units) end
  ZFV.finishFelwood(seconds,units,{ended=time(),elapsed=time()-at,cash=cash,vendor=vendor,partial=partial,
   items=session.items,price=quote.price,auction=quote.live})
  at,base,session,arrived,index=nil,nil,nil,nil,nil
 end
 local function horror(u)
  local id=UnitGUID and UnitGUID(u)
  return id and id:match("^Creature%-%d+%-%d+%-%d+%-%d+%-7132%-") and not UnitIsDeadOrGhost(u)
 end
 local function refresh()
  local x,y,zone=pos()
  card.earn:SetText("")
  local zf=db.plannedFarm=="zf"
  local label,detail,via=travel(zone,zf,x,y)
  card.via=via
  card.back:SetShown(not zf and not via) card.nextSpot:SetShown(not zf and not via)
  if zf then
   card.destination:SetText("Tanaris   /   38.7, 19.5")
   card.direction:SetText(label)
   card.detail:SetText(detail)
   card.total:SetText("Bring the Mallet of Zul'Farrak")
   return
  end
  if zone~=1448 or (UnitOnTaxi and UnitOnTaxi("player")) or (IsInInstance and IsInInstance()) then x,y=nil,nil end
  local dead=UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")
  if dead then x,y=nil,nil end
  if x and not arrived then
   local best=math.huge
   for i,p in ipairs(stops) do
    local d=(x-p[1])^2+((y-p[2])*2/3)^2
    if d<best then index,best=i,d end
   end
   -- The western bend extends past both of the nearest waypoint circles.
   local westernBend=x>=47 and x<=48.6 and y>=24 and y<=26.5
   if best<.64 or westernBend then
    arrived=true at=time() base=count()
    session={wallet=GetMoney(),items={},opening=ZFV.inventory()}
   end
  end
  local t=via or stops[index]
  if x and arrived then
   local ahead=index%#stops+1
   local p=stops[ahead]
   if manual and (x-manual[1])^2+((y-manual[2])*2/3)^2>.36 then manual=nil end
   if not manual then
    if (x-t[1])^2+((y-t[2])*2/3)^2<.15 or (x-p[1])^2+((y-p[2])*2/3)^2<.25 then
     index=ahead
    end
    t=stops[index]
   end
  end
  if x then
   label=compass(x,y,t)
   detail=arrived and "Follow the green shoreline. Pull one Toxic Horror at a time. Skip contested spawns and circle back on the opposite bank." or "Follow the road to Irontree Woods. Avoid the drop near 54, 19. Look for level 53-54 Toxic Horrors by the green pools."
  end
  if x and arrived then
   followPin(t)
   if horror("target") or horror("mouseover") then
    detail="|cff80e8a0Toxic Horror spotted|r   /   Check the tag before pulling. Follow the green shoreline to the next bank."
   end
  end
  if dead then
   label="Return to your body"
   detail="Follow the corpse marker. Shoreline guidance resumes when you revive."
  end
  card.destination:SetText(string.format("%s   /   %.1f, %.1f",t[3],t[1],t[2]))
  card.direction:SetText(label)
  card.detail:SetText(detail)
  local seconds=at and activeSeconds() or 0
  if arrived then
   earnings(seconds,count()-base)
   if session.idleSince then card.help:SetText("AFK   /   Farm timer paused") end
  end
  card.total:SetText(arrived and string.format("Essence of Water   %+d in bags     %d:%02d",count()-base,math.floor(seconds/60),seconds%60) or "Irontree Woods   /   No profession required")
 end
 local function pin()
  refresh()
  local pinMap=card.via and 1450 or map
  if not (C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates) or
    (C_Map.CanSetUserWaypointOnMap and not C_Map.CanSetUserWaypointOnMap(pinMap)) then
   print("Goldie  /  Use the coordinates on the guide.") return
  end
  local t=card.via or (map==1446 and entrance or stops[index])
  local ok=pcall(function()
   C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(pinMap,t[1]/100,t[2]/100))
   if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then C_SuperTrack.SetSuperTrackedUserWaypoint(true) end
  end)
  ownedPin=ok and pinMap==1448 and t or nil
  if not ok then print("Goldie  /  Use the coordinates on the guide.") end
 end
 function ZFV.felwood() ZFV.plan("felwood") end
 function ZFV.plan(id,restore)
  if not db or (id~="zf" and id~="felwood") then return end
  local zf=id=="zf"
  if db.plannedFarm~=id then
   ownedPin=nil manual=nil
   finish()
   at=nil arrived=nil base=nil index=nil
  end
  db.plannedFarm=id
  db.felwoodActive=not zf or nil
  map=zf and 1446 or 1448
  if preview and panel then panel:Hide() panel.restore:Hide() preview=nil end
  if zf and select(8,GetInstanceInfo())==209 and not IsInGroup() then
   if card then card:Hide() card.restore:Hide() end
   if not restore then SlashCmdList.SGA("guide") end
   return
  end
  if not card then
   card=CreateFrame("Frame","GoldieFelwood",UIParent)
   Theme.parts[card]="Guide"
   card:SetSize(346,289) card:SetFrameStrata("DIALOG")
   moveable(card,"felwoodPoint",math.min(490,UIParent:GetWidth()*.30),-4)
   paint(card)
   local function text(y,font,value)
    local l=card:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
    l:SetPoint("TOPLEFT",16,-y) l:SetWidth(314) l:SetJustifyH("LEFT")
    if value then l:SetText(value) end
    return l
   end
   card.head=text(15,"GameFontNormalLarge")
   card.destination=text(51,"GameFontNormalLarge")
   card.direction=text(77)
   card.detail=text(105)
   card.total=text(158,"GameFontNormal")
   card.earn=text(181,"GameFontNormal")
   card.help=text(206,"GameFontHighlightSmall")
   card:RegisterEvent("CHAT_MSG_LOOT")
   card:RegisterEvent("PLAYER_LOGOUT")
   card:RegisterEvent("MAIL_SHOW")
   card:RegisterEvent("AUCTION_HOUSE_SHOW")
   card:RegisterEvent("PLAYER_FLAGS_CHANGED")
   card:SetScript("OnEvent",function(_,event,msg)
    if event=="PLAYER_LOGOUT" then finish() return end
    if event=="MAIL_SHOW" or event=="AUCTION_HOUSE_SHOW" then
     if arrived then
      finish()
      index=1 manual=nil
      if event=="AUCTION_HOUSE_SHOW" and ZFV.refreshAuction then ZFV.refreshAuction() end
      card.help:SetText("Session saved. Check Earnings for sale totals.")
     end
     return
    end
    if not arrived or not db or db.plannedFarm~="felwood" then return end
    if event=="PLAYER_FLAGS_CHANGED" then if msg=="player" then activeSeconds() end return end
    local x,y,zone=pos()
    if zone~=1448 or not x or x<47 or x>52 or y<21 or y>29 or (IsInInstance and IsInInstance()) then return end
    local id,n=ZFV.personalDrop(msg)
    if id==7080 then session.essence=(session.essence or 0)+n end
    if id and id~=7080 then session.items[id]=(session.items[id] or 0)+n end
   end)
   local function button(x,w,name,fn)
    local b=CreateFrame("Button",nil,card)
    b:SetPoint("TOPLEFT",x,-242) b:SetSize(w,31)
    brass(b,w) b:SetNormalFontObject("GameFontHighlight") b:SetText(name) b:SetScript("OnClick",fn) return b
   end
   button(16,118,"Set waypoint",pin)
   local function step(delta)
    local x,y=pos()
    manual=x and y and {x,y} or nil
    index=(index-1+delta)%#stops+1 refresh()
   end
   card.back=button(144,84,"Back",function() step(-1) end)
   card.nextSpot=button(237,93,"Next spot",function() step(1) end)
   Theme.symbol(card,"minimize",-36,9,"Minimize",Theme.fold(card,"Farm travel",function() end))
   Theme.symbol(card,"close",-8,9,"End planned farm",function()
    finish()
    manual=nil ownedPin=nil db.plannedFarm=nil db.felwoodActive=nil card:Hide() at=nil arrived=nil base=nil index=nil
   end)
   local elapsed=0
   card:SetScript("OnUpdate",function(_,dt)
    elapsed=elapsed+dt
    if elapsed>=.4 then elapsed=0 refresh() end
   end)
  end
  card.head:SetText(zf and "Zul'Farrak   /   Travel" or "Felwood   /   Toxic Horrors")
  card.help:SetText(zf and "The dungeon guide starts automatically when you enter solo." or "Auction Essence of Water. Check local prices. No auto-sales on this route.")
  card.back:SetShown(not zf) card.nextSpot:SetShown(not zf)
  index=index or 1
  if restore and card.restore:IsShown() then return end
  card.restore:Hide() card:Show() refresh()
 end
end
local sheet
local function ledgerOffset()
 return math.max(0,math.min(128,UIParent:GetHeight()/2-320))
end
local function resetLayout()
 db.zfCard=nil db.zfArrow=nil db.ledgerPoint=nil
 if sheet then anchor(sheet,"ledgerPoint",0,ledgerOffset()) end
 if panel then
  anchor(panel,"zfCard",-math.min(550,UIParent:GetWidth()*.29),UIParent:GetHeight()/2-235)
 end
end
local ink,used={},0
local W,H=322,139
local function buildMap()
 panel.mapLabels={}
 plot=CreateFrame("Frame",nil,panel)
 plot:SetSize(W,H)
 plot:SetPoint("TOPLEFT",14,-53)
 plot:SetClipsChildren(true)
 paint(plot)
 hud=CreateFrame("Frame",nil,plot)
 hud:SetAllPoints()
 dot=hud:CreateTexture(nil,"OVERLAY")
 dot:SetTexture("Interface\\Minimap\\MinimapArrow")
 dot:SetSize(40,40)
 dot:SetPoint("CENTER")
 plot.goal=hud:CreateTexture(nil,"ARTWORK")
 plot.goal:SetSize(11,11)
 Theme.tint(plot.goal,5)
 local north=plot:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
 north:SetPoint("TOPRIGHT",-9,-8)
 Theme.tint(north,5,nil,"text")
 plot.compass=north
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
 l:SetVertexColor(1,1,1,1)
 l:SetColorTexture(r,g,b,a)
 l:SetThickness(w)
 l:SetStartPoint("TOPLEFT",plot,x,-y)
 l:SetEndPoint("TOPLEFT",plot,u,-v)
 l:Show()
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
-- Both overview sizes use the live guide coordinates. Gaps are bearings only.
function ZFV.overview(scale,ox,oy)
 local routes,stops,links={},{},{}
 for i,p in ipairs(paths) do
  local points={}
  for j=1,#p,2 do
   points[j]=ox+(p[j]-1300)*scale
   points[j+1]=oy+(p[j+1]-1500)*scale
  end
  routes[i]=points
  stops[i]={points[#points-1],points[#points],steps[i][1]}
  local prev=stops[i-1]
  if prev and (prev[1]~=points[1] or prev[2]~=points[2]) then
   links[i]={prev[1],prev[2],points[1],points[2]}
  end
 end
 return routes,stops,links
end
-- Native client references only. Each 533 1/3 yard square spans twice that
-- in route units. Tile 29,27 begins at the origin of this projection.
function ZFV.ground(frame,w,h,scale,ox,oy)
 local prior=type(frame.ground)=="table" and frame.ground
 if prior and #prior>0 and frame.groundScale==scale and frame.groundX==ox and frame.groundY==oy then return prior end
 frame.groundScale,frame.groundX,frame.groundY=scale,ox,oy
 for _,tile in ipairs(prior or {}) do tile:Hide() end
 local tiles={}
 local size=3200/3*scale
 local function bind()
  for col=0,2 do
   for row=0,6 do
    local x,y=ox-1300*scale+col*size,oy-1500*scale+row*size
    local a,b,c,d=math.max(x,0),math.max(y,0),math.min(x+size,w),math.min(y+size,h)
    if c>a and d>b then
     if type(frame.tilePool)~="table" then frame.tilePool={} end
     local t=frame.tilePool[#tiles+1] or frame:CreateTexture(nil,"BACKGROUND",nil,6)
     frame.tilePool[#tiles+1]=t
     t:ClearAllPoints()
     tiles[#tiles+1]=t
     t:Hide()
     local id=209802+col*7+row
     if not t.GetTextureFileID or t:SetTexture(id)==false or t:GetTextureFileID()~=id then return false end
     t:SetPoint("TOPLEFT",a,-b) t:SetSize(c-a,d-b)
     t:SetTexCoord((a-x)/size,(c-x)/size,(b-y)/size,(d-y)/size)
     t:SetVertexColor(.68,.68,.68)
    end
   end
  end
  return #tiles>0
 end
 local ok,complete=pcall(bind)
 if not ok or not complete then frame.ground={} return frame.ground end
 frame.ground=tiles
 return tiles
end
-- Shared orthographic projection for route, map tiles and the camera marker.
function locator.project(p,z)
 local s,c=math.sin(p.f),math.cos(p.f)
 return function(x,y)
  local dx,dy=(x-p.x)*z,(y-p.y)*z
  return W*.5+c*dx-s*dy,H*.72+.62*(s*dx+c*dy)
 end
end
local function bindFollowTile(t,id)
 return t:SetTexture(id)~=false and t:GetTextureFileID()==id
end
function locator.terrain(p,z,px)
 local pool=locator.tiles or {}
 locator.tiles=pool
 local span=3200/3
 local radius=math.sqrt((W*.5)^2+(H*.72/.62)^2)/z+2
 local count,complete=0,true
 for i=math.max(0,math.floor((p.x-radius)/span)),math.min(2,math.floor((p.x+radius)/span)) do
  for j=math.max(0,math.floor((p.y-radius)/span)),math.min(6,math.floor((p.y+radius)/span)) do
   local x,y=i*span,j*span
   local a,b=math.max(x,p.x-radius),math.max(y,p.y-radius)
   local d,e=math.min(x+span,p.x+radius),math.min(y+span,p.y+radius)
   count=count+1
   local t=pool[count] or plot:CreateTexture(nil,"BACKGROUND",nil,6)
   pool[count]=t
   local id=209802+7*i+j
   local ready=t.SetVertexOffset and t.GetTextureFileID and t:GetTextureFileID()==id
   if not ready and t.SetVertexOffset and t.GetTextureFileID then
    local ok,loaded=pcall(bindFollowTile,t,id)
    ready=ok and loaded
   end
   if ready then
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT",0,0)
    t:SetSize(W,H)
    t:SetTexCoord((a-x)/span,(d-x)/span,(b-y)/span,(e-y)/span)
    local function corner(n,u,v)
     local sx,sy=px(u,v)
     t:SetVertexOffset(n,sx-(u==d and W or 0),(v==e and H or 0)-sy)
    end
    corner(1,a,b) corner(2,a,e) corner(3,d,b) corner(4,d,e)
    t:SetVertexColor(.72,.72,.72)
   else complete=false end
  end
 end
 for i,t in ipairs(pool) do
  if complete and i<=count then t:Show() else t:Hide() end
 end
end
function locator.clearSteering()
 plot.rejoinDots=0
 plot.goal:Hide()
 for i=1,jcount do joins[i]:Hide() end
 jcount=0

 for i=1,used do ink[i].active:Hide() end
 used=0
end
local function clearMap()
 for _,tile in ipairs(locator.tiles or {}) do tile:Hide() end
 plot.compass:Show()
 locator.clearSteering()
 hud:Hide()
end
local function ribbon(p,tx,ty,gap,k,ax,ay,free,recorded)
 for _,t in ipairs(type(plot.ground)=="table" and plot.ground or {}) do t:Hide() end
 for _,t in ipairs(panel.mapLabels or {}) do t:Hide() end
 local path=recorded or bends[step]
 local previous=jcount
 jcount=0
 local z=db.zfWide and .38 or 1.05
 local px=locator.project(p,z)
 locator.terrain(p,z,px)
 plot.compass:Hide()
 local old=used
 used=0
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
   stroke(x1,y1,x2,y2,4,"BORDER",.65,.52,.34,1)
   joint(c,d,4,"BORDER",.65,.52,.34)
   return
  end
  local route=Theme.colors[7]
  stroke(x1,y1,x2,y2,width+4,"BORDER",.095,.045,.008,1)
  stroke(x1,y1,x2,y2,width,"ARTWORK",route[1],route[2],route[3],1)
  joint(a,b,width+4,"BORDER",.095,.045,.008)
  joint(a,b,width,"ARTWORK",route[1],route[2],route[3])
  local interval=db.zfWide and 24 or 30
  local at=math.max(entered,nextChevron)
  at=at+(interval-(at-12)%interval)%interval
  while at<total do
   local mx,my=a+dx*(at-entered),b+dy*(at-entered)
   if mx>7 and mx<W-7 and my>7 and my<H-7 and (mx-W/2)^2+(my-H*.72)^2>260 then
    local half=width*.95
    for sign=-1,1,2 do
     stroke(mx-(dx+sign*dy)*half*.46,my-(dy-sign*dx)*half*.46,mx+dx*half*.36,my+dy*half*.36,2,"OVERLAY",1,1,1,1)
    end
   end
   at=at+interval
  end
 end
 plot.rejoinDots=0
 if not free then
  local _,_,_,leg,sx,sy=nearest(path,p.x,p.y)
  for i=1,#path-2,2 do
   local x,y,u,v=path[i],path[i+1],path[i+2],path[i+3]
   if i==leg then
    road(x,y,sx,sy,true)
    road(sx,sy,u,v,false)
   else road(x,y,u,v,i<leg) end
  end
  -- Connect to the road itself, never the forward steering target.
  -- Keep the arrow clear and bound the draw cost even far off route.
  local x,y=px(sx,sy)
  local cx,cy=W*.5,H*.72
  local dx,dy=x-cx,y-cy
  local len=math.sqrt(dx*dx+dy*dy)
  -- Outside the pool the short gong segment has no surveyed approach.
  -- Keep the segment visible without drawing a shortcut across the ruins.
  if gap>3 and len>12 and not (step==8 and gap>12 and not recorded) then
   for dist=11,math.min(len-1,W),7 do
    local u,v=cx+dx*dist/len,cy+dy*dist/len
    if u<3 or u>W-3 or v<3 or v>H-3 then break end
    joint(u,v,5,"OVERLAY",.04,.08,.1)
    joint(u,v,3,"OVERLAY",.55,.97,1)
    plot.rejoinDots=plot.rejoinDots+1
   end
  end
 end
 local gx,gy=px(path[#path-1],path[#path])
 -- A destination across unknown terrain is not a walkable segment.
 if free then gx,gy=px(tx,ty) end
 for i=jcount+1,previous do joins[i]:Hide() end
 for i=used+1,old do ink[i].active:Hide() end
 plot.goal:ClearAllPoints()
 plot.goal:SetPoint("CENTER",plot,"TOPLEFT",gx,-gy)
 plot.goal:SetShown(gx>=4 and gy>=4 and gx<=W-4 and gy<=H-4)
 dot:ClearAllPoints()
 dot:SetPoint("CENTER",hud,"TOPLEFT",W*.5,-H*.72)
 dot:SetRotation(0)
 dot:Show()
 hud:Show()
end
-- North-up stage diagram. Markers are landmarks, never a player estimate.
local function demo()
 clearMap()
 for _,t in ipairs(ZFV.ground(plot,W,H,.082,151,12)) do t:Show() end
 local routes,nodes,links=ZFV.overview(.082,151,12)
 local labels=panel.mapLabels or {} panel.mapLabels=labels
 local function draw(p,focus,dotted)
  local col=Theme.colors[focus and 7 or 3]
  for j=1,#p-2,2 do
   local x,y,u,v=unpack(p,j,j+3)
   local length=math.sqrt((u-x)^2+(v-y)^2)
   if length>.1 then
    local count=dotted and math.ceil(length/6) or 1
    for k=0,count-1 do
     local a,b=k/count,(k+(dotted and .5 or 1))/count
     stroke(x+a*(u-x),y+a*(v-y),x+b*(u-x),y+b*(v-y),focus and 3 or 1.5,focus and "ARTWORK" or "BORDER",col[1],col[2],col[3],1)
    end
   end
  end
 end
 for i,p in ipairs(routes) do
  -- Missing sections are not direct paths.
  draw(p,i==step,false)
 end
 for i,v in ipairs(nodes) do
  local c=Theme.colors[i==step and 5 or 4]
  if i==step or (i~=4 and i~=6 and i~=7 and not (step==4 and i==3) and not (step==6 and i==5) and not (step==7 and i==8)) then
   joint(v[1],v[2],i==step and 9 or 5,"OVERLAY",c[1],c[2],c[3])
  end
  local label=labels[i]
  if not label then
   label=hud:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
   label:SetPoint("LEFT",hud,"TOPLEFT",v[1]+9,-v[2])
   labels[i]=label
  end
  label:SetText(v[3]) label:SetTextColor(unpack(Theme.colors[5])) label:SetShown(i==step)
 end
 dot:Hide() plot.goal:Hide() hud:Show()
end
Theme.route=function()
 if not panel then return end
 for i,t in ipairs(bars) do
  t:SetColorTexture(unpack(Theme.colors[i<step and 3 or i==step and 5 or 2]))
 end
 if (preview or panel.waitStage and not panel.zoom:IsShown()) and step then demo() end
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
ZFV.inventory=inventory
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
 local sec=elapsedTime(r)
 return string.format("%d:%02d   Cash %.2fg   Sold %.2fg   Net %.1fg/h",math.floor(sec/60),sec%60,(r.raw or 0)/10000,(r.sold or 0)/10000,earned(r)*.36/math.max(1,sec))
end
-- Approximate center of the blocks from the observed position dot (about 5 yd/pixel).
local block={x=912,y=1662}
local function nearBlocks(p)
 return p and (p.x-block.x)^2+(p.y-block.y)^2<70^2
end
-- Optional sightings never advance a boss or take control of targeting.
local rare={names={[10080]="Sandarr Dunereaver",[10081]="Dustwraith",[10082]="Zerillis"}}
-- Use native loot sources only. Never infer loot from a nearby target or old sighting.
function rare.capture()
 if rare.window or not GetLootSourceInfo or not GetLootSlotLink or not GetNumLootItems then return end
 local slots=GetNumLootItems()
 if not slots or slots<1 then return end
 local items={}
 for slot=1,slots do
  local link=GetLootSlotLink(slot)
  if issecretvalue and issecretvalue(link) then return end
  local id=type(link)=="string" and tonumber((link:match("|Hitem:(%d+)")))
  if id then
   local guid,n,other=GetLootSourceInfo(slot)
   if issecretvalue and (issecretvalue(guid) or issecretvalue(n) or issecretvalue(other)) then return end
   local npc=type(guid)=="string" and tonumber((guid:match("^Creature%-%d+%-%d+%-209%-%d+%-(%d+)%-")))
   -- The same item in multiple slots or from multiple corpses is ambiguous.
   if items[id]~=nil or other or not rare.names[npc] or type(n)~="number" or n<=0 then
    items[id]=false
   else
    items[id]={npc=npc,n=n}
   end
  end
 end
 rare.window={run=run,items=items,accepted={}}
end
function ZFV.repeatRare(origin,id,n)
 -- A single-source slot has a known exact quantity. Do not deduplicate
 -- ambiguous drops or a new loot window by link, name or elapsed time.
 local w=rare.window
 return w and w.run==origin and w.accepted[id]==n
end
function ZFV.rareReceipt(origin,id,n)
 local w=rare.window
 if not w or w.run~=origin or not live or origin~=run then return end
 local item=w.items[id]
 w.items[id]=nil
 if not item or item.n~=n then return end
 w.accepted[id]=n
 local at=time()
 origin.rares=origin.rares or {}
 local r=origin.rares[item.npc] or {stage=step,at=at}
 origin.rares[item.npc]=r
 r.dead=true r.deadAt=r.deadAt or at r.lootedAt=at
 if r.engagedAt and not r.observedSeconds then r.observedSeconds=math.max(0,r.deadAt-r.engagedAt) end
 r.finds=r.finds or {}
 r.finds[id]=(r.finds[id] or 0)+n
 return item.npc
end
rare.tips={
 [10080]="Pull away from the tents and fire.",
 [10081]="Separate from guards before pulling.",
 [10082]="Wait for a gap along the slope."
}
local function routeNote()
 if not step or not note then return end
 if type(panel.wallText)=="string" and (step==4 or step==5) then note:SetText(panel.wallText) return end
 if rare.id and step~=4 and step~=5 then
  note:SetText("|cffffcc66Optional rare   /   "..rare.names[rare.id].."|r\n"..rare.tips[rare.id].."\nLoot if safe, then resume:\n"..steps[step][1])
  return
 end
 note:SetText(steps[step][3])
end
function rare.unit(u)
 if not UnitExists(u) then return end
 local id
 if UnitGUID then
  local g=UnitGUID(u)
  if issecretvalue and issecretvalue(g) then return end
  if type(g)~="string" then return end
  id=tonumber(g:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-%x+$"))
 else
  if UnitPlayerControlled then
   local controlled=UnitPlayerControlled(u)
   if (issecretvalue and issecretvalue(controlled)) or controlled then return end
  end
  if UnitIsPlayer then
   local player=UnitIsPlayer(u)
   if (issecretvalue and issecretvalue(player)) or player then return end
  end
  local n=UnitName(u)
  if (issecretvalue and issecretvalue(n)) or not n then return end
  for npc,name in pairs(rare.names) do if n==name then id=npc break end end
 end
 if not rare.names[id] then return end
 local dead=UnitIsDeadOrGhost(u)
 if (issecretvalue and issecretvalue(dead)) or dead==nil then return end
 return id,dead
end
function rare.observe(u)
 local id,dead=rare.unit(u)
 if not id then return end
 run.rares=run.rares or {}
 local r=run.rares[id] or {stage=step,at=time()}
 run.rares[id]=r
 if dead then
  r.dead=true r.deadAt=r.deadAt or time()
  if r.engagedAt then r.observedSeconds=math.max(0,r.deadAt-r.engagedAt) end
 elseif not r.dead and UnitAffectingCombat then
  if InCombatLockdown() and UnitAffectingCombat(u) then
   r.engagedAt=r.engagedAt or time()
  else
   -- Never bill travel time after a reset as fighting the rare.
   r.engagedAt=nil
  end
 end
 if r.dead then return end
 return id,r
end
function rare.check(unit)
 if not live or not run or (IsInGroup and IsInGroup()) then return end
 local id,r=rare.observe(unit or "target")
 if not id and unit and unit~="target" then
  if not (rare.id and run.rares and run.rares[rare.id] and run.rares[rare.id].dead) then return end
 elseif not id and not InCombatLockdown() then
  for i=1,40 do
   local ok,n,record=pcall(rare.observe,"nameplate"..i)
   if ok and n then id,r=n,record break end
  end
 end
 local safe=step~=4 and step~=5 and not InCombatLockdown()
 -- Record the sighting immediately, but let the active notification finish.
 -- A later poll must still see the rare before offering a detour.
 if safe and id and (id~=rare.id or rare.pendingNote) and ZFV.noticeBusy and ZFV.noticeBusy() then
  if rare.id then rare.id=nil rare.pendingNote=nil routeNote() end
  return
 end
 if rare.id~=id then
  rare.id=id
  rare.pendingNote=true
 end
 -- Death can arrive while the guide is showing combat instructions.
 -- Refresh once on the first safe poll, even if the ID is already nil.
 if safe and rare.pendingNote then
  rare.pendingNote=nil
  routeNote()
 end
 if safe and r and not r.alerted and panel:IsShown() and db and not db.fullUI and
    ZFV.warn and not ZFV.noticeBusy() then
  ZFV.warn("Optional rare  •  "..rare.names[id])
  r.alerted=true
 end
end
-- A read-only layer. Stage changes and live recording continue underneath it.
function ZFV.buildLookAhead()
 local launch=CreateFrame("Button",nil,plot)
 launch:SetPoint("TOPLEFT",35,-6) launch:SetSize(70,23)
 brass(launch,70)
 launch:SetNormalFontObject("GameFontHighlightSmall")
 launch:SetText("Preview")
 launch:Hide()
 panel.inspect=launch
 local f
 local function buildPreview()
  f=CreateFrame("Frame",nil,panel)
  panel.lookAhead=f
  f:Hide()
  ZFV.dismissible(f)
  f:SetPoint("TOPLEFT",6,-48) f:SetSize(338,300)
  f:SetFrameLevel((panel:GetFrameLevel() or 0)+10)
  f:EnableMouse(true)
  paint(f)
  local map=CreateFrame("Frame",nil,f)
  map:SetSize(W,H) map:SetPoint("TOPLEFT",8,-6)
  map:SetClipsChildren(true)
  local routes,nodes=ZFV.overview(.082,151,12)
  local lines={}
  for i,path in ipairs(routes) do
   lines[i]={}
   for j=1,#path-2,2 do
    if path[j]~=path[j+2] or path[j+1]~=path[j+3] then
     local l=map:CreateLine(nil,"ARTWORK")
     l:SetStartPoint("TOPLEFT",map,path[j],-path[j+1])
     l:SetEndPoint("TOPLEFT",map,path[j+2],-path[j+3])
     table.insert(lines[i],l)
    end
   end
  end
  local goal=map:CreateTexture(nil,"ARTWORK",nil,6)
  goal:SetSize(10,10) goal:SetRotation(math.pi/4) Theme.tint(goal,5)
  local player=map:CreateTexture(nil,"OVERLAY")
  player:SetTexture("Interface\\Minimap\\MinimapArrow") player:SetSize(25,25)
  f.player=player
  local function text(y,font)
   local t=f:CreateFontString(nil,"OVERLAY",font)
   t:SetPoint("TOPLEFT",10,-y) t:SetWidth(318) t:SetJustifyH("LEFT")
   Theme.tint(t,6,nil,"text")
   return t
  end
  local head=text(151,"GameFontNormalLarge")
  local detail=text(175,"GameFontHighlight")
  local current=text(245,"GameFontHighlightSmall")
  local function control(x,w,name,action)
   local b=CreateFrame("Button",nil,f)
   b:SetPoint("TOPLEFT",x,-265) b:SetSize(w,26)
   brass(b,w,name=="Return to live")
   b:SetNormalFontObject("GameFontHighlightSmall")
   b:SetText(name) b:SetScript("OnClick",action)
   return b
  end
  f.aid=ZFV.buildWallAid(map)
  function f.select(n)
   n=math.max(1,math.min(n,#steps))
   f.index=n
   f.aid.layer:SetShown(n==4)
   f.aid.show(n==4)
   head:SetText("Preview   /   "..steps[n][1])
   detail:SetText(steps[n][3])
   goal:ClearAllPoints()
   goal:SetPoint("CENTER",map,"TOPLEFT",nodes[n][1],-nodes[n][2])
   for i,row in ipairs(lines) do
    for _,l in ipairs(row) do
     l:SetColorTexture(unpack(Theme.colors[i==n and 7 or 3]))
     l:SetThickness(i==n and 3 or 1.5)
    end
   end
   f.back:SetShown(n>1) f.forward:SetShown(n<#steps)
  end
  f.back=control(9,67,"Back",function() f.select(f.index-1) end)
  f.forward=control(80,67,"Next",function() f.select(f.index+1) end)
  f.resume=control(174,154,"Return to live",function() f:Hide() end)
  local elapsed=0
  local function refresh(_,dt)
   if not live or InCombatLockdown() then f:Hide() return end
   elapsed=elapsed+dt
   if elapsed<.1 then return end
   elapsed=0
   player:Hide()
   local p=pos()
   local fix=not p and locator.read(209,true)
   if fix then p={x=3200-2*fix.w,y=16000/3-2*fix.n,f=fix.yaw} end
   local x,y
   if p then x=151+(p.x-1300)*.082 y=12+(p.y-1500)*.082 end
   if x and x>=0 and x<=W and y>=0 and y<=H then
    player:ClearAllPoints() player:SetPoint("CENTER",map,"TOPLEFT",x,-y)
    player:SetRotation(p.f or 0) player:Show()
   end
   current:SetText("Live   /   "..steps[step][1]..(player:IsShown() and "" or "   /   Locating"))
  end
  f:SetScript("OnUpdate",refresh)
  function f.open()
   if f:IsShown() then return end
   for _,t in ipairs(ZFV.ground(map,W,H,.082,151,12)) do t:Show() end
   f.select(step) f:Show() refresh(nil,1)
  end
  panel:HookScript("OnHide",function() f:Hide() end)
 end
 launch:SetScript("OnClick",function()
  if not live or InCombatLockdown() then return end
  if not f then buildPreview() end
  f.open()
 end)
end
-- Teaching diagram only. Nothing drawn here can become a position fix.
function ZFV.buildWallAid(previewMap)
 local layer=CreateFrame("Frame",nil,previewMap or plot)
 layer:SetAllPoints()
 layer:SetFrameLevel(((previewMap or plot):GetFrameLevel() or 0)+4)
 local image=CreateFrame("Frame",nil,layer)
 image:SetAllPoints()
 image:EnableMouse(true) -- Do not click the camera button through the diagram.
 local toggle=CreateFrame("Button",nil,layer)
 toggle:SetPoint("TOPRIGHT",-23,-5)
 toggle:SetSize(74,23)
 brass(toggle,74)
 toggle:SetNormalFontObject("GameFontHighlightSmall")
 local aid={layer=layer,image=image,toggle=toggle}
 if not previewMap then panel.wallAid=aid end
 local function draw()
  -- High block at right, masonry to the left, narrow channel between.
  inset(image,"BACKGROUND",1,1,1)
  local function edge(x,y,u,v,w,role,level)
   local l=image:CreateLine(nil,level or "ARTWORK")
   l:SetStartPoint("TOPLEFT",image,x,-y)
   l:SetEndPoint("TOPLEFT",image,u,-v)
   l:SetThickness(w)
   Theme.tint(l,role)
  end
  local function face(x,y,w,h,role)
   local t=image:CreateTexture(nil,"BORDER")
   t:SetPoint("TOPLEFT",x,-y) t:SetSize(w,h)
   Theme.tint(t,role)
  end
  local function stone(x,y,w)
   face(x,y,w,108-y,2)
   for i=1,8 do
    edge(x+2*i,y-2*i,x+w+2*i,y-2*i,2.25,3,"BORDER")
    edge(x+w+2*i-1,y-2*i,x+w+2*i-1,108-2*i,2.25,4,"BORDER")
   end
   edge(x,y,x+w,y,1.6,5)
   edge(x+w,y,x+w+16,y-16,1.6,5)
   edge(x+w,y,x+w,108,1,3)
   for v=y+12,107,12 do edge(x,v,x+w,v,1,3) end
   for i=0,math.floor((107-y)/12) do
    local v=y+12*i
    edge(x+24+i%2*22,v,x+24+i%2*22,math.min(v+12,108),1,3)
   end
  end
  local function caption(x,y,w,text)
   local t=image:CreateFontString(nil,"OVERLAY","GameFontHighlight")
   t:SetPoint("TOPLEFT",x,-y) t:SetWidth(w)
   t:SetJustifyH("CENTER") t:SetWordWrap(false)
   Theme.tint(t,6,nil,"text") t:SetText(text)
   return t
  end
  stone(10,56,87)
  stone(196,91,95)
  face(119,86,70,4,3)
  local function arc(x,y,u,v,lift,role)
   local a,b=x,y
   for i=1,14 do
    local f=i/14
    local c,d=x+(u-x)*f,y+(v-y)*f-4*lift*f*(1-f)
    edge(a,b,c,d,2.7,role,"OVERLAY")
    if i==14 then
     local len=math.sqrt((a-c)^2+(b-d)^2)
     local dx,dy=(a-c)/len,(b-d)/len
     for _,k in ipairs({-1,1}) do
      edge(c,d,c+9*dx+5*k*dy,d+9*dy-5*k*dx,3,role,"OVERLAY")
     end
    end
    a,b=c,d
   end
  end
  face(222,79,8,8,5)
  arc(226,79,157,77,37,5)
  arc(145,77,84,44,27,6)
  edge(143,85,149,79,2,5) edge(149,79,155,85,2,5)
  edge(155,85,149,91,2,5) edge(149,91,143,85,2,5)
  caption(9,11,84,"3  Hop up")
  caption(139,13,92,"Ride + jump")
  caption(218,58,54,"Start")
  caption(5,114,96,"Flat wall")
  caption(100,114,99,"2  Dismount")
  caption(200,114,111,"1  High block")
  caption(120,95,58,"Seam")
  aid.drawn=true
 end
 function aid.show(open)
  if open and not aid.drawn then draw() end
  image:SetShown(open)
  toggle:SetText(open and "Map" or "Jump aid")
 end
 function aid.stage()
  aid.choice=nil
  layer:SetShown(step==4)
  aid.show(step==4 and preview or false)
 end
 function aid.near(yards)
  if aid.choice==nil and step==4 and panel.overview~=true then
   if yards<=4 and not image:IsShown() then aid.show(true)
   elseif yards>12 and image:IsShown() then aid.show(false) end
  end
 end
 toggle:SetScript("OnClick",function()
  if not previewMap and step~=4 then return end
  aid.choice=not image:IsShown()
  aid.show(aid.choice)
 end)
 layer:Hide()
 return aid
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
  launch="Move first, then jump off the lip.\nDismount in the gap. Hop onto the wall.",
  seam="Hop out of the seam onto the flat top.\nHold still briefly on top. Auto-checking.",
  exit="Remount on top. Drop between the pillars.\nRide between the jars to the two guards."
 }
 panel.wallText=hints[phase]
 note:SetText(panel.wallText)
 if panel.space then
  panel.space:SetShown(step==4 and phase~="exit")
  panel.space:SetText((phase=="seam" or phase=="launch") and "Retry" or "Pin gate")
 end
end
local function resetWall()
 wall={} panel.wallText=nil
 candidate,last,air=nil,nil,false
 save:SetText("Save")
 if panel.space then panel.space:Hide() end
end
-- Only the ZF boss loop owns this wall. Version one keeps the original
-- character fields so an upgrade never reassigns a player's prior jump.
function locator.wallData()
 local profile=ZFV.activeGuide
 local method=profile and profile.method
 local version=method and method.version
 local valid=db and profile and profile.map==209 and method and method.id=="Zul'Farrak/Boss loop"
  and version and (not live or (run and ZFV.sameRoute(run,method.id)))
 if live and step==4 then
  if not valid or (wall.version and (wall.version~=version or wall.owner~=run)) then resetWall() end
  if valid then wall.version=version wall.owner=run end
 end
 if not valid then return end
 if version==1 then return db end
 db.zfBossJumpVersions=db.zfBossJumpVersions or {}
 local versions=db.zfBossJumpVersions
 versions[version]=versions[version] or {}
 return versions[version]
end
local function gateOrRetry()
 if not locator.wallData() then return end
 if not live or step~=4 or panel.waitStage==4 or wall.phase=="exit" then return end
 if InCombatLockdown() or IsFalling() then return end
 if wall.phase=="seam" or wall.phase=="launch" then
  local gate=wall.gate
  resetWall() wall.gate=gate wall.passed=true
  wallHint("climb")
  panel.wallText="Return to the carved slab.\nClimb back onto the high block.\nLine up with the gap before retrying."
  note:SetText(panel.wallText)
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
local function stage(s,skip)
 step=math.min(9,math.max(1,s))
 if live then
  if run.time then
   local at=(run.baseTime or 0)+math.max(0,time()-run.time)
   if skip and run.stage~=step then run.skipped=true end
   if run.stage and run.stage~=step then
    if not skip and step==run.stage+1 and run.splitAt and at>run.splitAt and not run.partial then
     run.splits=run.splits or {}
     run.splits[run.stage]=run.splits[run.stage] or (at-run.splitAt)
    end
    run.splitAt=at run.partial=nil
   elseif not run.splitAt then run.partial=run.stage and at>0 or nil run.splitAt=at end
  end
  run.stage=step
 end
 if step==4 and panel.routeStage~=4 then resetWall() if live then panel.space:SetText("Pin gate") end end
 if step~=4 and panel.routeStage==4 then
  local landed=step==5 and wall.landing
  resetWall() wall.landing=landed
 elseif step~=4 and step~=5 then wall.landing=nil panel.wallText=nil end
 local number=ZFV.stopNumbers[step]
 Theme.text(title,(number and string.format("|cffffce74%02d|r   ",number) or "")..steps[step][1])
 options:Show()
 panel.space:SetShown(step==4 and live or false)
 for i,t in ipairs(bars) do
  t:SetColorTexture(unpack(Theme.colors[i<step and 3 or i==step and 5 or 2]))
 end

 panel.waitStage=nil
 if panel.routeStage~=step then panel.wallAid.stage() end
 panel.inspect:SetShown(live and not preview or false)
 panel.routeStage=step
 routeNote()


 mark:SetShown(live and step==4 or false)
 save:SetShown(live and step==4 or false)
 if panel.back then panel.back:SetShown(step>1) end
 nextBtn:SetShown(step<#steps)
 nextBtn:SetText(live and step==4 and "Landed" or "Next")
 nav:SetText(preview and "Preview    Drag window to move" or "Finding position...")
 clearMap()
 if panel.zoom then panel.zoom:SetShown(not preview) end
 if panel.overview and not preview then demo() end
 if preview then demo() end
end
local function precise(p)
 return p and p.age<.25 and p.err<=1.5 and GetTime()-p.at<.16
end
local function capture()
 if not locator.wallData() then return end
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
 local cal=locator.wallData()
 if not cal then return end
 if live and step==4 and candidate and not IsFalling() and GetTime()-candidate.at<120 then
  cal.jump=candidate
  cal.jumpApproach=wall.markedPath
  if wall.markedPath then cal.jumpGate=wall.gate end
  cal.jumpLanding=nil cal.jumpBackup=nil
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
 brass(b,w,accent)
 b:SetNormalFontObject("GameFontHighlightSmall")
 b:SetText(txt)
 b:SetScript("OnClick",fn)
 return b
end
local function build()
 panel=CreateFrame("Frame","SoloGoldAtlasGuide",UIParent)
  Theme.parts[panel]="Guide"
 panel.updateRouteNote=routeNote
 panel:SetSize(350,354)
 local function syncExtra() if SoloGoldAtlasLayout then SoloGoldAtlasLayout() end end
 moveable(panel,"zfCard",-math.min(550,UIParent:GetWidth()*.29),UIParent:GetHeight()/2-235)
 panel:HookScript("OnShow",syncExtra)
 panel:HookScript("OnHide",syncExtra)
 panel.refreshDismiss=ZFV.dismissible(panel,function() return preview end)
 paint(panel)
 buildMap()
 ZFV.buildWallAid()
 ZFV.buildLookAhead()
 for i=1,9 do
  local t=panel:CreateTexture(nil,"ARTWORK")
  t:SetPoint("TOPLEFT",15+(i-1)*36,-12)
  t:SetSize(32,3)
  bars[i]=t
 end
 title=label(15,25,150,"GameFontNormalLarge")
 Theme.tint(title,5,nil,"text")
 clockText=label(226,25,53,"GameFontHighlight")
 clockText:SetJustifyH("RIGHT")
 clockText:SetText("")
 panel.dots={}
 for i=1,5 do
  local dot={}
  for k=1,3 do
   local t=panel:CreateTexture(nil,"OVERLAY")
   t:SetPoint("CENTER",panel,"TOPLEFT",169+(i-1)*12,-32)
   t:SetSize(k==2 and 8 or (k==1 and 4 or 10),k==2 and 8 or (k==1 and 10 or 4))
   dot[k]=t
  end
  panel.dots[i]=dot
 end


 panel.space=button("Pin gate",251,316,86,gateOrRetry)
 panel.space:Hide()
 rateText=label(15,300,315,"GameFontHighlightSmall")
 rateText:SetJustifyH("RIGHT")

 note=label(15,234,320,"GameFontHighlight")
 note:SetSpacing(2)
 Theme.tint(note,6,nil,"text")
 nav=label(15,199,320,"GameFontHighlight")
 Theme.tint(nav,5,nil,"text")
 local stats=CreateFrame("Button",nil,panel)
 stats:SetSize(119,25) stats:SetPoint("TOPRIGHT",-70,-20)
 stats:SetScript("OnClick",function() dashboard() end)
 panel.back=button("Back",14,316,49,function() if step>1 then stage(step-1) end end)
 nextBtn=button("Next",67,316,62,function()
  local cal=step==4 and live and locator.wallData()
  if step==4 and live and not cal then return end
  if step==4 and live then
   if IsFalling() or InCombatLockdown() then return end
   local p=pos()
   if precise(p) then wall.landing=p end
   if wall.gate and distance(wall.gate,cal.jump or candidate or block)>5 and not cal.jumpApproach then cal.jumpGate=wall.gate end
  end
  if step==4 and live and (not cal.jump or (wall.markedPath and candidate and candidate.manual)) and candidate and (candidate.manual or nearBlocks(candidate)) and GetTime()-candidate.at<120 and not IsFalling() then
   confirm()
  end
  if step<#steps then stage(step+1) end
 end)
 mark=button("Mark",133,316,49,capture)
 save=button("Save",186,316,61,confirm)
 options=Theme.symbol(panel,"gear",-40,19,"Open Farm Journal",function() SlashCmdList.SGAMENU() end)
 local zoom
 zoom=Theme.symbol(hud,"view",6,6,function()
  return panel.overview and "Return to close guidance" or db.zfWide and "Show route overview" or "Zoom out"
 end,function()
  if panel.overview then
   panel.overview=nil db.zfWide=false
  elseif db.zfWide then
   panel.overview=true
   demo()
  else db.zfWide=true end
  if preview then demo() end
 end)
 panel.zoom=zoom
 panel.minimize=Theme.symbol(panel,"minimize",-12,19,"Minimize guide",Theme.fold(panel,"Goldie Guide",function() end))
end

local function wrap(a) return (a+math.pi)%(2*math.pi)-math.pi end
-- Encounter events advance checkpoints only.
local encounterStage={[595]=1,[596]=2,[597]=3,[600]=6,[593]=7,[594]=8}
local completed
local watcher=CreateFrame("Frame")
local aftermath={
 [1]="Antu'sul down • Clear surviving servants and broodlings",
 [2]="Theka down • Check for loose scarabs",
 [3]="Zum'rah down • Clear surviving undead before looting",
 [7]="Velratha down • Clear the pool before using the gong",
 [8]="Gahz'rilla down • Finish nearby enemies before looting"
}
local function finishEncounter()
 if completed==step then return end
 completed=step
 if aftermath[step] and ZFV.warn and InCombatLockdown() and db and not db.fullUI and panel:IsShown()
   and not IsInGroup() and not UnitIsDeadOrGhost("player") then
  ZFV.warn(aftermath[step])
 end
end
local function recordBoss(unit)
 if not UnitExists(unit) or not UnitIsDeadOrGhost(unit) then return end
 local g=UnitGUID(unit)
 if not g or (issecretvalue and issecretvalue(g)) then return end
 local npc=tonumber(g:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-"))
 if npc and step and steps[step][2]==npc then
  run.killed=run.killed or {}
  run.killed[npc]=true
  finishEncounter()
 end
end
watcher:RegisterEvent("NAME_PLATE_UNIT_ADDED")
watcher:RegisterEvent("PLAYER_TARGET_CHANGED")
watcher:RegisterEvent("UNIT_HEALTH")
watcher:RegisterEvent("ENCOUNTER_START")
watcher:RegisterEvent("ENCOUNTER_END")
for _,event in ipairs({"LOOT_READY","LOOT_OPENED","LOOT_CLOSED","PLAYER_LEAVING_WORLD","GROUP_ROSTER_UPDATE"}) do
 watcher:RegisterEvent(event)
end
watcher:SetScript("OnEvent",function(_,event,id,name,_,_,success)
 if event=="LOOT_CLOSED" or event=="PLAYER_LEAVING_WORLD" or event=="GROUP_ROSTER_UPDATE" then
  rare.window=nil
  return
 end
 if not live or not run or select(8,GetInstanceInfo())~=209 then return end
 if event=="LOOT_READY" or event=="LOOT_OPENED" then
  if not IsInGroup() then pcall(rare.capture) end
  return
 end
 if issecretvalue and (issecretvalue(id) or issecretvalue(success) or issecretvalue(name)) then return end
 if event=="NAME_PLATE_UNIT_ADDED" or event=="PLAYER_TARGET_CHANGED" then
  if not InCombatLockdown() then pcall(rare.check,event=="PLAYER_TARGET_CHANGED" and "target" or id) end
  return
 end
 if event=="UNIT_HEALTH" then
  if type(id)=="string" and (id=="target" or id:match("^nameplate%d+$") or id:match("^boss%d+$")) then
   pcall(recordBoss,id)
   if rare.id then pcall(rare.check,id)
   elseif UnitAffectingCombat and InCombatLockdown() and not IsInGroup() then pcall(rare.observe,id) end
  end
  return
 end
 if id==600 then
  panel.chief=event=="ENCOUNTER_START"
  if panel.chief then run.chiefAnnounced=nil end
  panel.late=false panel.cleanup=false
  if success==1 and (step==5 or step==6) then
   panel.cleanup=true
   if not run.chiefAnnounced and not UnitIsDeadOrGhost("player") and db and not db.fullUI and panel:IsShown() and not IsInGroup() and InCombatLockdown() then
    run.chiefAnnounced=true
    ZFV.warn("Chief down • Check for surviving adds")
   end
  end
 end
 if event=="ENCOUNTER_START" then return end
 if success==1 and id==600 and step==5 then stage(6) end
 if success==1 and step and step<9 and step~=4 and (encounterStage[id]==step or name==steps[step][1]) then
  finishEncounter()
 end
end)
local encounterHints={
 [1]="Destroy healing wards. Interrupt Flash Heal.\nWatch for two late servants.",
 [2]="Watch for scarabs when Theka transforms.",
 [3]="Destroy wards and clear the undead.\nInterrupt Healing Wave.",
 [7]="Keep the fight away from patrols.\nLeave the gong until the pool is clear.",
 [8]="Fight in the pool to soften the knockback.\nWatch for the heal."
}
-- Rejoin the scarab passage from the portal after a death. The wall
-- itself is behind terrain and a straight bearing cuts through it.
local returnPath={}
for i=1,40 do returnPath[i]=entrance[i] end
for _,v in ipairs({1446,1747,1415,1721,1374,1684,1334,1649,1268,1619,1239,1601,1219,1572,1166,1575}) do
 returnPath[#returnPath+1]=v
end
-- Re-entry uses only the known approach. Later objectives share the
-- ravine up to the fork, without implying a surveyed path to the pool.
locator.ravine={}
for i=1,28 do locator.ravine[i]=entrance[i] end
-- Follow the recorded bend east of the fork up to the scarab turn.
-- The next portion of returnPath goes past Theka toward the graveyard.
locator.toTheka={}
for i=1,40 do locator.toTheka[i]=entrance[i] end
-- A recorded detour skirts the east shoulder beyond the usual 25-yard
-- corridor. Keep this exception local rather than widening every leg.
locator.eastShoulder={1598,2364,1603,2334,1600,2324,1583,2311}
-- Theka can finish north of the normal stop. The recorded westbound
-- detour rejoins the graveyard trail without backtracking to the boss.
locator.scarabDetour={1500,1673,1478,1683,1443,1693,1410,1702,1385,1700}
function locator.recovery(s,x,y)
 if s<=1 or s>=9 then return end
 local path
 if s==3 and select(3,nearest(paths[3],x,y))>12
    and select(3,nearest(locator.scarabDetour,x,y))<=6 then
  return locator.scarabDetour
 end
 -- Hand off to the wall route within its rejoin radius, not at a fixed
 -- longitude that still leaves almost 50 yards of the scarab trail.
 if (s==3 and y>1800) or (s==4 and x>1166 and not wall.passed and not wall.crossing
     and select(3,nearest(paths[4],x,y))>12) then
  path=returnPath
 elseif s==2 and y>entrance[40] and select(3,nearest(paths[2],x,y))>5 then
  path=locator.toTheka
 elseif s>=5 and y>entrance[28]+10 then
  path=locator.ravine
 end
 if path and (select(3,nearest(path,x,y))<=25 or select(3,nearest(locator.eastShoulder,x,y))<=5) then return path end
end
-- A pin identifies a landmark, not a surveyed way through the terrain.
local function landmarkCue(gap,k,x,y)
 -- On the entrance shoulder a lateral offset is normal. Keep the measured
 -- dot and connector, and use the visible ravine rather than a detour cue.
 if step==1 and k and k<=3 and gap>12 and gap<=25 then return "Enter the ravine  /  Follow the bend" end
 if step==8 and gap>12 then return "Follow the pool edge to the gong" end
 if step>=5 and step<=7 then
  local route=paths[step]
  if x and y and (x-route[#route-1])^2+(y-route[#route])^2<100 then
   return "Boss area  /  Check your level"
  end
  if step==5 then
   if not k or k<=7 then return "Pass between the braziers to the arch" end
   return "Through the arch  /  Check for guards"
  end
  if step==6 then return "Find the chief on the terrace" end
  if k and k<=7 then return "Back through the arch  /  pool route" end
  if k and k<=11 then return "Drop by the brazier toward the pool" end
  return "Find Velratha by the pool"
 end
 if step==9 and k and k<=#exit-28 then
  return k<13 and "Exit  /  Ride southeast past the huts" or "Exit  /  Keep rocks right to the fork"
 end
 if step==9 and gap>12 then return "Find the south ravine  /  Exit route" end
end
function locator.landingCue(p)
 if step~=5 or not wall.landing then return false end
 if distance(p,wall.landing)>=14 then
  wall.landing=nil panel.wallText=nil routeNote()
  return false
 end
 wallHint("exit")
 ribbon(p,p.x,p.y,0,nil,nil,nil,true)
 plot.goal:Hide()
 nav:SetText("Through the opening   /   Follow the jars")
 return true
end

local function waiting()
 if panel.waitStage~=step then
  demo()
  dot:Hide()
  plot.goal:Hide()
  panel.waitStage=step
  panel.zoom:Hide()
  if step==4 then
   mark:Hide() save:Hide() panel.space:Hide()
  end
 end
 if panel.hintActive then panel.hintActive=nil routeNote() end
 local estimate=locator.display(209)
 if estimate then
  local x,y=3200-2*estimate.w,16000/3-2*estimate.n
  if x>=400 and x<=2200 and y>=1100 and y<=3100 then
   local p={x=x,y=y,f=estimate.yaw}
   -- A turn can keep terrain rotating around the last camera anchor.
   -- Do not turn an expired bearing into a new steering instruction.
   if not locator.read(209,true) then
    if panel.zoom:IsShown() then
     ribbon(p,x,y,0,nil,nil,nil,true)
     plot.goal:Hide()
     nav:SetText("Checking position")
    else
     nav:SetText("Route preview  /  "..steps[step][1])
    end
    return
   end
   local returning=locator.recovery(step,x,y)
   local path=returning or paths[step]
   local tx,ty,gap,k,ax,ay=nearest(path,x,y)
   local cal=step==4 and locator.wallData() or {}
   local gate=step==4 and not returning and x<925 and y>=1600
   if step==4 then panel.wallAid.near(returning and math.huge or distance(p,cal.jump or block)) end

   panel.zoom:Show()
   if not returning and locator.landingCue(p) then return end
   ribbon(p,tx,ty,gap,k,ax,ay,not k,returning and path or nil)
   local landmark=not returning and landmarkCue(gap,k,x,y)
   if landmark then nav:SetText(landmark) return end
   local turn=wrap(math.atan2(x-tx,y-ty)-estimate.yaw)
   local cue=math.abs(turn)<.22 and "Ahead" or (turn>0 and "Left" or "Right")
   local yards=math.sqrt((x-tx)^2+(y-ty)^2)/2
   if returning then cue=cue..((path==locator.ravine or path==locator.toTheka) and " via ravine" or " via scarabs")
   elseif step==4 then
    if gate then plot.goal:Hide() end
    if gate and distance(p,cal.jump or block)<12 then cue="Higher block  /  Aim at the seam" plot.goal:Hide()
    elseif gate then cue="Right of the gate  /  Pass the pot"
    elseif x>1130 then cue="Pass the scarabs  /  Follow the bend"
    else cue="Reach the barred gate before turning" end
   elseif gap>12 then cue="Rejoin the marked path"
   elseif yards<4 then cue=step==9 and "Exit area" or "Boss area" end
   nav:SetText(step==4 and cue or cue.."  /  "..steps[step][1])
   return
  end
 end
 -- The center marker is the camera anchor. Suspend steering while
 -- bearings settle, without clearing the marker between frames.
 if panel.zoom:IsShown() then locator.clearSteering() dot:Show() else dot:Hide() end
 plot.goal:Hide()
 nav:SetText(panel.zoom:IsShown() and "Checking position" or "Route preview  /  "..steps[step][1])
end
local function guide(p)
 if InCombatLockdown() then
  if (step==5 or step==6) and (panel.chief or panel.cleanup) then
   if step==5 and run.killed and run.killed[7797] then stage(6) end
   local tip=panel.cleanup and "Chief down. Clear remaining adds." or step==5 and "Both bosses cleave. Focus Ruuzlu first." or "Watch for late adds and enrage."
   note:SetText(tip)
   panel.hintActive=true
   if panel.chief and not panel.late and not UnitIsDeadOrGhost("player") and UnitHealthMax and UnitCanAttack("player","target") and UnitName("target")=="Chief Ukorz Sandscalp" then
    local hp,maxhp=UnitHealth("target"),UnitHealthMax("target")
    if not (issecretvalue and (issecretvalue(hp) or issecretvalue(maxhp))) and maxhp and maxhp>0 and hp and hp>0 and hp<=maxhp*.35 then
     panel.late=true
     if db and not db.fullUI and panel:IsShown() and not IsInGroup() then
      ZFV.warn("Chief low • Prepare for adds")
     end
    end
   end
   if panel.late then note:SetText("Chief low. Watch for Sandfury adds.") end
  elseif encounterHints[step] then
   note:SetText(completed==step and aftermath[step] or encounterHints[step])
   panel.hintActive=true
  end
  nav:SetText(type(panel.mechanicUntil)=="number" and GetTime()<panel.mechanicUntil and panel.mechanic or "Route paused  /  Last known position")
  return
 end

 panel.cleanup=nil
 if panel.hintActive then panel.hintActive=nil routeNote() end
 if p.err>3 or p.age>.55 then waiting() return end
 if panel.waitStage then
  panel.zoom:Show()
  if step==4 then mark:Show() save:Show() panel.space:Show() panel.space:SetText("Pin gate") end
 end
 panel.waitStage=nil
 do
  local path=locator.recovery(step,p.x,p.y)
  if path then
   if step==4 then panel.wallAid.near(math.huge) end
   local x,y,gap,k,ax,ay=nearest(path,p.x,p.y)
   ribbon(p,x,y,gap,k,ax,ay,false,path)
   local turn=wrap(math.atan2(p.x-x,p.y-y)-p.f)
   local steer=math.abs(turn)<.24 and "Ahead" or (turn>0 and "Left " or "Right ")..math.floor(math.abs(math.deg(turn))+.5).." deg"
   nav:SetText(steer..((path==locator.ravine or path==locator.toTheka) and "  /  Follow ravine" or "  /  Return via scarabs"))
   return
  end
 end
 local x,y,gap,k,ax,ay=nearest(paths[step],p.x,p.y)
 local cal=step==4 and locator.wallData() or {}
 local j=step==4 and cal.jump
 local approach=step==4 and (p.y>=1600 and p.x<925 or wall.passed and distance(p,cal.jump or block)<18)
 local gate=step==4 and cal.jumpGate
 if gate and distance(p,gate)<=18 then approach=true end
 local toGate=false
 if step==4 then
  if candidate and GetTime()-candidate.at>=120 then
   candidate=nil wall.markedPath=nil wall.crossing=nil save:SetText("Save")
  end
  -- Preview the active pin instead of steering to a superseded takeoff.
  if candidate and candidate.manual then j=candidate gate=nil end
  panel.wallAid.near(distance(p,j or block))
  if wall.attempt and wall.attempt.waiting and p.mount then
   wallHint("seam")
   ribbon(p,p.x,p.y,0,nil,nil,nil,true)
   plot.goal:Hide()
   nav:SetText("In the gap? Dismount, then hop up.")
   return
  end
  if wall.crossing or wall.confirmed then
   wallHint("seam")
   if wall.confirmed or not wall.attempt then note:SetText("Already on top? Click Landed.\nIf below the wall, remount and retry.") end
   -- Never point back at takeoff during the crossing.
   local dest=cal.jumpLanding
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
  local path=cal.jumpApproach
  -- Keep drawing the recorded bend around the hill. The gate is still
  -- nearly thirty yards from the high block. A straight line cuts the bend.
  if not j and not gate and p.x<925 and p.y>=1600 and distance(p,block)>=12 then
   wallHint("climb")
   ribbon(p,x,y,gap,k,ax,ay,false)
   nav:SetText("Right of the gate  /  Pass the pot")
   return
  end
  if j and j==candidate then path=nil end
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
 elseif locator.landingCue(p) then return
 end
 ribbon(p,x,y,gap,k,ax,ay,approach or not k)
 local landmark=landmarkCue(gap,k,p.x,p.y)
 if landmark then nav:SetText(landmark) return end
 local dx,dy=(x-p.x)/2,(y-p.y)/2
 local d=math.sqrt(dx*dx+dy*dy)
 local turn=wrap(math.atan2(-dx,-dy)-p.f)
 local text=string.format("%.0f yd  %s",d,gap>30 and "Bearing only" or "Next point")
 if step==4 then
  local direction=math.abs(turn)<.24 and "Ahead" or (turn>0 and "Left " or "Right ")..math.floor(math.abs(math.deg(turn))+.5).." deg"
  if not approach then text=direction.."  /  Graveyard exit"
  elseif toGate then text=string.format("%s  /  %s %.1f yd",direction,cal.jumpGate and "Gate" or "Join trail",d)
  elseif not j then
   if d<12 or (candidate and candidate.manual) then
    nav:SetText(candidate and candidate.manual and "Marked   /   Jump along the seam" or "Higher block   /   Auto-recording")
    return
   end
   text=string.format("%s  /  Blocks ~%.0f yd",direction,d)
  elseif d<15 then
   if not precise(p) or math.abs((p.z or 0)-(j.z or 0))>5 then nav:SetText("Check height or wait for a better fix.") return end
   if j==candidate and d<=math.max(.35,p.err+j.err) and math.abs(wrap(j.f-p.f))<.08 then
    nav:SetText("Marked   /   Jump along the seam")
    return
   end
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
 elseif #paths[step]==2 then mode="BEARING"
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
local function learnLanding(p,a,cal)
 local start=a.start
 local path=a.path
 -- Preserve manual calibration and the previous good approach for recovery.
 local old=cal.jump
 if old and not old.auto then
  if distance(start,old)>4 or math.abs(wrap(start.f-old.f))>.55 then
   wall.landing=p
   stage(5)
   print("ZF: crossing detected. Kept your different manual takeoff.")
   return
  end
  start=old
 end
 if old and cal.jumpApproach and distance(start,old)<3 and (not path or #path<#cal.jumpApproach*.65 or start.err>old.err+.25) then
  path=cal.jumpApproach
  start=old
 end
 if old and not path and distance(start,old)<3 then
  path=cal.jumpApproach
  start=old
 end
 if old and old~=start and old.auto and cal.jumpApproach and not path then
  wall.landing=p stage(5) return
 end
 cal.jumpBackup={jump=old,path=cal.jumpApproach,gate=cal.jumpGate,landing=cal.jumpLanding}
 if path then
  if path~=cal.jumpApproach then path[#path-1],path[#path]=start.x,start.y end
  cal.jumpApproach=path
  if path==a.path then cal.jumpGate=nil end
 elseif start~=old then cal.jumpApproach=nil cal.jumpGate=nil end
 if start~=old then start.auto=true cal.jump=start end
 cal.jumpLanding={x=p.x,y=p.y,z=p.z,err=p.err}
 wall.landing=p
 stage(5)
 print(path and "ZF: landing detected. Approach and takeoff saved." or "ZF: landing detected. Takeoff saved.")
end

SlashCmdList.SGAUNDOJUMP=function()
 local cal=locator.wallData()
 if InCombatLockdown() or not cal or not cal.jumpBackup then
  print("ZF: no automatic crossing to undo or in combat.") return
 end
 local b=cal.jumpBackup
 cal.jump,cal.jumpApproach,cal.jumpGate,cal.jumpLanding=b.jump,b.path,b.gate,b.landing
 cal.jumpBackup=nil
 if live and step==5 and wall.landing then run.splits=run.splits or {} run.splits[4]=nil stage(4,true)
 elseif live and step==4 then resetWall() end
 print("ZF: previous wall guidance restored.")
end
local function landing(p,falling,cal)
 local a=wall.attempt
 if not a then return end
 local now=GetTime()
 local s=a.start
 local d=distance(s,p)
 if now-a.time>35 or (a.dismounted and now-a.dismounted>12) or d>22 or (a.prev and (now-a.prev.at>.65 or distance(p,a.prev)>9)) then abandon() return end
 a.prev=p
 if not wall.crossing then
  if now-a.time>2.5 then
   if now-a.time>30 or not p.mount or d<3 or not p.z or not s.z or p.z<s.z-1 then abandon()
   else a.waiting=true end
  end
  return
 end
 if p.mount then abandon() return end
 if falling or not precise(p) or not p.z or not s.z then a.flat=nil return end
 local rise=p.z-s.z
 if rise < -2 or (d<1.5 and now-a.time>2) then abandon() return end
 local progress=(-(p.x-s.x)*math.sin(s.f)-(p.y-s.y)*math.cos(s.f))/2
 local known=cal.jumpLanding
 local repeatHit=known and distance(p,known)<2.5 and math.abs(p.z-known.z)<1.25
 -- Require movement away from the launch block and a clean, elevated plateau.
 local minRise=math.max(1.25,1.5*(s.err+p.err))
 if d<3 or progress<1.5 or (rise<minRise and not repeatHit) then a.flat=nil return end
 if not a.flat or math.abs(a.flat.z-p.z)>.65 or distance(p,a.flat)>5 then
  a.flat=p a.samples=1 a.fix=p.at-p.age
  return
 end
 if p.at-p.age>a.fix+.015 then a.samples=a.samples+1 a.fix=p.at-p.age end
 if now-a.flat.at>=.38 and a.samples>=3 then learnLanding(a.flat,a,cal) end
end
local function trackWall(p)
 if step==4 then
  local cal=locator.wallData()
  if not cal then return end
  local falling=IsFalling()
  if not live or InCombatLockdown() or (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")) then
   abandon() last=nil air=false wall.ride=nil return
  end
  -- A manual save pins the takeoff, but must not lock out the next mounted jump.
  if wall.confirmed and p.mount and not falling and precise(p) and nearBlocks(p) then
   abandon()
   wall.confirmed=nil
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
  if not wall.confirmed and wall.attempt and candidate and not p.mount and last and last.mount and (air or falling or wall.departed or wall.attempt.waiting) and GetTime()-candidate.at<120 and distance(p,candidate)<22 then
   wall.crossing=true
   wall.attempt.dismounted=GetTime()
  end
  air=falling
  if not falling then last=p end
  if not wall.confirmed then landing(p,falling,cal) end
 end
end
-- Tracking is independent of the selected camera. A display-only fix is
-- never a trace sample or evidence of a landing.
function locator.observeRoute(p)
 if not p then
  last=nil
  if step==4 then abandon() wall.ride=nil end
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
end
local function update(_,dt)
 if live and panel:IsShown() and select(8,GetInstanceInfo())==209 and not pos() then
  locator.poll(209)
 else locator.stop() end
 if not live or select(8,GetInstanceInfo())~=209 then

  return
 end
 elapsed=elapsed+dt
 slow=slow+dt
 if slow>=1 then
  slow=0
  pcall(rare.check)
  if not InCombatLockdown() then
   tally()
   if completed then
    if step==completed then stage(step+1) end
    completed=nil
   end
    while step<9 and step~=4 and run.killed and run.killed[steps[step][2]] do stage(step+1) end
  end
  run.last=time()
  if run.share then ZFV.trackShare(db,run,false) end
  run.seconds=(run.baseTime or 0)+math.max(1,time()-run.time)
  capacity()
  local now=time()
  for i,dot in ipairs(panel.dots) do
   local _,r,g,b=slotTime(i,now)
   for _,t in ipairs(dot) do t:SetColorTexture(r,g,b,1) end
  end
  clockText:SetText(string.format("%02d:%02d",math.floor((run.seconds-(run.excludedSeconds or 0))/60),(run.seconds-(run.excludedSeconds or 0))%60))
  local val,seconds=earned(run),elapsedTime(run)
  Theme.text(rateText,string.format("|cffe6c792Net  %.2fg     %s|r",val/10000,seconds>=60 and string.format("%.1fg/h",val*.36/seconds) or ""))

 end
 if InCombatLockdown() then
  dot:Hide()
  if step==4 then abandon() wall.ride=nil last=nil air=false end
  if elapsed>=.1 then elapsed=0 guide(nil) end
  return
 end
 if elapsed<1/60 then return end
 elapsed=elapsed%(1/60)
 local p=pos()
 locator.observeRoute(p)
 if panel.overview then
  local est=locator.read(209,true) and locator.display(209)
  local x,y,f
  if p then x,y,f=p.x,p.y,p.f
  elseif est then x,y,f=3200-2*est.w,16000/3-2*est.n,est.yaw end
  dot:Hide()
  if x then
   dot:ClearAllPoints()
   dot:SetPoint("CENTER",hud,"TOPLEFT",151+(x-1300)*.082,-12-(y-1500)*.082)
   dot:SetRotation(f) dot:Show()
  end
  nav:SetText("Overview  /  "..steps[step][1])
  return
 end
 if not p then waiting() return end
 guide(p)
end
local function stop()
 locator.stop()
 completed=nil
 if panel then panel.restore:Hide() resetWall() panel.routeStage=nil rare.id=nil panel:Hide() end
 frame:SetScript("OnUpdate",nil)
 if live then
  run.last=time()
  local _,_,_,left=capacity()
  print("ZF  "..summary(run).."    "..left.."/5 ZF resets available (local estimate)")
 end
 live,preview,run,last,candidate,air=nil,nil,nil,nil,nil,false
end
local function inside()
 return ZFV.activeGuide and select(8,GetInstanceInfo())==ZFV.activeGuide.map and not IsInGroup()
end
local resumingUI=false
local function start()
 if not panel then build() end
 if live then panel:Show() return end
 preview=not inside()
 if panel.refreshDismiss then panel.refreshDismiss() end
 if not preview then
  live=true
  local serial=db.serial
  run=newEntry(db,time(),GetMoney(),resumingUI)
  if not UnitIsDeadOrGhost("player") then run.deathPending=nil end
  ZFV.trackShare(db,run,db.serial~=serial)
  resumingUI=false
  baseline=db.packRun==run.id and db.packStart or inventory()
  db.packRun,db.packStart=run.id,baseline
  frame:SetScript("OnUpdate",update)
 end
 save:SetText("Save")

 stage(live and run.stage or 1)

 panel:Show()
 if SoloGoldAtlasLayout then SoloGoldAtlasLayout() end
end
local function sync()
 if not db then return end
 if inside() and not paused then
  if not live then start() end
 elseif live then stop() end
end
frame:RegisterEvent("PLAYER_DEAD")
frame:RegisterEvent("PLAYER_ALIVE")
frame:RegisterEvent("PLAYER_UNGHOST")
frame:RegisterEvent("PLAYER_MONEY")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_LEAVING_WORLD")
frame:RegisterEvent("GROUP_ROSTER_UPDATE")
frame:SetScript("OnEvent",function(_,ev,initialLogin,isReload)
 if ev=="PLAYER_DEAD" or ev=="PLAYER_ALIVE" or ev=="PLAYER_UNGHOST" then
  if live and run and inside() then
   if ev=="PLAYER_DEAD" then
    if not run.deathPending then run.deaths=(run.deaths or 0)+1 end
    run.deathPending=true
   elseif not UnitIsDeadOrGhost("player") then
    run.deathPending=nil
   end
  end
  return
 end
 if ev=="GROUP_ROSTER_UPDATE" and run and IsInGroup() then run.share=nil end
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
  db=data()
  if db.plannedFarm or db.felwoodActive then
   C_Timer.After(1,function() ZFV.plan(db.plannedFarm or (db.felwoodActive and "felwood"),true) end)
  end
  resumingUI=isReload==true and not initialLogin and inside() and not live
  C_Timer.After(1,sync)
 else sync() end
end)
local function duration(s)
 if not s then return "--" end
 s=math.floor(s+.5)
 return string.format("%d:%02d",math.floor(s/60),s%60)
end
function ZFV.finished(r)
 return r.resetAt and r.stage==9 and not r.skipped and not r.partial and (r.seconds or 0)>(r.excludedSeconds or 0)
end
-- Before route versioning the only recordable method was the ZF boss loop.
-- Resolve those rows locally without rewriting them or granting export credit.
function ZFV.sameRoute(r,id)
 id=id or "Zul'Farrak/Boss loop"
 local method=ZFV.methods[id]
 if not method then return false end
 if r.method==nil and r.routeVersion==nil then
  return id=="Zul'Farrak/Boss loop" and method.version==1
 end
 return r.method==id and r.routeVersion==method.version
end
local function averages(history,id)
 local sum,count,totals,counts=0,0,{},{}
 for _,r in ipairs(history) do
  if ZFV.sameRoute(r,id) and ZFV.finished(r) then
   sum=sum+elapsedTime(r) count=count+1
   for i,v in pairs(r.splits or {}) do
    totals[i]=(totals[i] or 0)+v counts[i]=(counts[i] or 0)+1
   end
  end
 end
 for i,v in pairs(totals) do totals[i]=v/counts[i] end
 return count>0 and sum/count or nil,count,totals
end
local function redraw()
 local d=data()
 local n,wait,resets,left=capacity()
 local since,total,t=0,0,0
 local text={}
 for i,r in ipairs(d.history) do
  if i<=5 then
   total=total+earned(r) t=t+elapsedTime(r) since=since+1
   text[#text+1]=string.format("|cffffce74#%d|r   %s   %s",r.id,not ZFV.sameRoute(r) and "Archive" or ZFV.finished(r) and "Finished" or d.openRun==r.id and "Open" or "Partial",summary(r)..((r.deaths or 0)>0 and ("   Deaths "..r.deaths) or ""))
  end
 end
 sheet.cap:SetText(string.format("ZF resets   %d/5 available    •    Local estimate",left))
 local now=time()
 for i=1,5 do
  local v,r,g,b=slotTime(i,now)
  sheet.slots[i]:SetText(i.."   "..v)
  sheet.slots[i]:SetTextColor(r,g,b)
 end
 Theme.text(sheet.head,string.format("|cffffce74%.2fg|r     %.1fg/h     Recent attempts  %d",total/10000,total*.36/math.max(1,t),since))
 Theme.text(sheet.rows,#text>0 and table.concat(text,"\n\n") or "Enter Zul'Farrak solo to start your first run.")
 local latest=d.history[1]
 local avg,count,means=averages(d.history)
 local vendor,auction,unknown=ZFV.stock(latest and latest.id)
 local potential=latest and earned(latest)+vendor+auction or 0
 local rate=latest and elapsedTime(latest)>=60 and string.format("%.1fg/h",potential*.36/elapsedTime(latest)) or "--"
 Theme.text(sheet.estimate,string.format("Latest   •   Vendor %.2fg    AH est. %.2fg    Unpriced %d\nPotential including cash   |cffffce74%.2fg   %s|r",vendor/10000,auction/10000,unknown,potential/10000,rate))
 if InCombatLockdown() then sheet.estimate:SetText("Inventory estimates resume after combat.") end
 sheet.adjust:SetText(latest and string.format("Run #%d   •   Costs %.2fg   •   Other sales %.2fg   •   Extra time %ds",latest.id or 0,(latest.expenses or 0)/10000,(latest.settled or 0)/10000,latest.overhead or 0) or "")
 sheet.avg:SetText("Boss loop v"..ZFV.methods["Zul'Farrak/Boss loop"].version.."   /   Average incl. extra time   "..duration(avg).."    •    "..count.." finished runs")
 for i=1,8 do
  local v=latest and ZFV.sameRoute(latest) and latest.splits and latest.splits[i]
  sheet.split[i]:SetText(steps[i][1].."    |cffffffff"..duration(v).."|r   /   "..duration(means[i]))
 end
end
dashboard=function()
 if not sheet then
  sheet=CreateFrame("Frame","SoloGoldAtlasLedger",UIParent)
  Theme.parts[sheet]="Ledger"
  sheet:SetSize(536,608) sheet:SetFrameStrata("DIALOG")
  moveable(sheet,"ledgerPoint",0,ledgerOffset())
  sheet:Hide()
  paint(sheet)
  ZFV.dismissible(sheet)
  local function row(y,font)
   local l=sheet:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
   l:SetPoint("TOPLEFT",22,-y) l:SetWidth(492) l:SetJustifyH("LEFT") return l
  end
  Theme.text(row(20,"GameFontNormalLarge"),"|cffffce74ZF|r   |cffffffffRun ledger|r")
  sheet.cap=row(56) sheet.head=row(121,"GameFontNormalLarge") sheet.rows=row(163)
  sheet.slots={}
  for i=1,5 do
   local t=sheet:CreateFontString(nil,"OVERLAY","GameFontHighlight")
   t:SetPoint("TOPLEFT",22+(i-1)*98,-84)
   sheet.slots[i]=t
  end
  sheet.estimate=row(307)
  sheet.adjust=row(348,"GameFontHighlightSmall")
  sheet.avg=row(371)
  Theme.text(row(392),"|cffffce74Stage times    /    latest and mean across attempts|r")
  sheet.split={}
  for i=1,8 do
   local t=sheet:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
   t:SetPoint("TOPLEFT",22+math.floor((i-1)/4)*250,-421-((i-1)%4)*23)
   Theme.tint(t,6,nil,"text")
   sheet.split[i]=t
  end
  Theme.text(row(527),"|cffe6c792Net uses recorded costs and extra time. Enter outside totals with /gdcfarm account RUN COSTc SALEc SECONDS. Potential includes unsold items after a 5% AH cut.|r")
  Theme.symbol(sheet,"close",-12,12,"Close ledger",function() sheet:Hide() end)
  local elapsed=0
  sheet:SetScript("OnUpdate",function(_,dt) elapsed=elapsed+dt if elapsed>1 then elapsed=0 redraw() end end)
 end
 if not sheet:IsShown() then anchor(sheet,"ledgerPoint",0,ledgerOffset()) end
 redraw() sheet:Show() ZFV.detail(sheet)
end
local resetWatcher=CreateFrame("Frame")
resetWatcher:RegisterEvent("CHAT_MSG_SYSTEM")
resetWatcher:RegisterEvent("PLAYER_LOGIN")
resetWatcher:SetScript("OnEvent",function(_,e,msg)
 if e=="PLAYER_LOGIN" then
  if SoloGoldAtlasLog then SoloGoldAtlasLog.cameraProbe=nil end
  Theme.apply(data().theme)
  return
 end
 if not msg or not INSTANCE_RESET_SUCCESS or (issecretvalue and issecretvalue(msg)) then return end
 if select(8,GetInstanceInfo())==209 then return end
 if msg==string.format(INSTANCE_RESET_SUCCESS,"Zul'Farrak") then
  if not confirmReset(data(),time()) then return end
  local n,wait,_,left=capacity()
  print("ZF reset confirmed. Local estimate  "..left.."/5 available."..(n>=5 and (" Next slot in "..math.ceil(wait/60).." min.") or ""))
 end
end)
SLASH_SGA1="/gdcfarm"
SLASH_SGA2="/goldatlas"

SlashCmdList.SGA=function(msg)
 if not db then return end
 msg=strtrim(msg or ""):lower()
 if msg=="felwood" then ZFV.felwood() return end
 if msg:match("^waterprice") then
  local q,price=msg:match("^waterprice (%d+) ([%d%.]+)$")
  if not ZFV.reportWater(data().waterSample,q,price) then
   print("Goldie  /  /gdcfarm waterprice <unpaid count> <gold each>. Check the recorded quantity.")
   return
  end
  print("Goldie  /  Reported "..q.." sold at "..price.."g each. Confirm payment in Earnings.")
  if SoloGoldAtlasHub and SoloGoldAtlasHub:IsShown() then SoloGoldAtlasHub.refresh() end
  return
 end
 if msg:match("^trim") then
  local id,value=msg:match("^trim (%d+) (%d+)$")
  local seconds=tonumber(value)
  for _,v in ipairs(db.history) do
   if v.id==tonumber(id) and seconds and seconds<(v.seconds or 0) then
    local measured=0
    for _,n in pairs(v.splits or {}) do measured=measured+n end
    if seconds==0 or (not v.priorSeconds and seconds+measured<v.seconds) then
     v.excludedSeconds=seconds>0 and seconds or nil
     print("Goldie  •  Run #"..id.." excludes "..seconds.." seconds. Original time retained.")
     return
    end
   end
  end
  print("Use /gdcfarm trim RUN SECONDS. Only unmeasured time can be excluded. Set 0 to undo.")
 elseif msg:match("^account") then
  local id,cost,sales,extra=msg:match("^account (%d+) (%d+) (%d+) (%d+)$")
  if id and #cost<=10 and #sales<=10 and tonumber(extra)<=604800 then
   for _,v in ipairs(db.history) do
    if v.id==tonumber(id) then
     v.expenses,v.settled,v.overhead=tonumber(cost),tonumber(sales),tonumber(extra)
     print("Goldie  •  Replaced outside totals for run #"..id)
     return
    end
   end
  end
  print("Use /gdcfarm account RUN COST_IN_COPPER OUTSIDE_SALES_IN_COPPER EXTRA_SECONDS")
 elseif msg=="locate" then
  local _,kind,_,_,_,_,_,map=GetInstanceInfo()
  if kind~="party" or InCombatLockdown() then print("Goldie  •  Check position inside a dungeon out of combat.") return end
  if locator.scan then return end
  local scan=CreateFrame("Frame")
  locator.scan=scan
  local deadline=GetTime()+3
  scan:SetScript("OnUpdate",function()
   local here=select(8,GetInstanceInfo())
   local active=live and panel and panel:IsShown()
   local safe=here==map and not InCombatLockdown()
   if safe and not active then locator.poll(map) end
   local p=safe and locator.read(map)
   if not safe or p or GetTime()>deadline then
    scan:SetScript("OnUpdate",nil)
    locator.scan=nil
    if not active then locator.stop() end
    print(p and ("Goldie  •  Map %d  /  Estimated N %.1f  W %.1f  /  Camera %.0f°"):format(map,p.n,p.w,math.deg(p.yaw)%360) or "Goldie  •  No reliable position")
   end
  end)
 elseif msg=="spec" then
  print("Zul'Farrak   •   See Farm Journal > Class reports for route evidence.")
 elseif msg=="history" then SlashCmdList.SGASHOP("history")
 elseif msg=="sales" then SlashCmdList.SGASHOP(true)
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
 elseif msg~="" and msg~="guide" and not tonumber(msg) and msg~="off" and msg~="mark" and msg~="save" then SlashCmdList.SGAMENU()
 elseif msg=="off" then paused=true stop()
 elseif msg=="mark" then capture()
 elseif msg=="save" then confirm()
 elseif tonumber(msg) then paused=nil start() stage(math.floor(tonumber(msg)),true)
 elseif panel and panel:IsShown() then return
 else paused=nil start() end
end
end

do
 local bandages={14530,14529,8545,8544,6451,6450,3531,3530,2581,1251}
 local healing={13446,3928,1710,929,858,118}
 local mana={2455,3385,3827,6149,13443,13444}
 local stones={9421,19012,19013,5510,19010,19011,5509,19008,19009,5511,19006,19007,5512,19004,19005}
 local lists={mana,healing,stones,bandages}
 local variant={}
 for i,id in ipairs(stones) do variant[id]=({"Base","+1","+2"})[(i-1)%3+1] end
 local function supplyName(id)
  local label=C_Item.GetItemInfo(id) or ("Item "..id)
  return variant[id] and (label.."  •  "..variant[id]) or label
 end
 local titles={"Mana","Health","Stones","Bandages"}
 local shopping,showShop,showHub,updateShop,iconButton
 local function caption(o,x,y,w,title)
  local t=o:CreateFontString(nil,"OVERLAY",title and "GameFontHighlight" or "GameFontHighlightSmall")
  t:SetPoint("TOPLEFT",x,-y) t:SetJustifyH("LEFT") t:SetWidth(w) t:SetWordWrap(false)
  Theme.tint(t,6,nil,"text")
  return t
 end
 local function control(o,x,y,w,h,title,fn)
  local b=CreateFrame("Button",nil,o)
  b:SetSize(w,h) b:SetPoint("TOPLEFT",x,-y)
  brass(b,w)
  b:SetNormalFontObject(h>=32 and "GameFontHighlight" or "GameFontHighlightSmall") b:SetText(title)
  if b.GetFontString and b:GetFontString() then Theme.tint(b:GetFontString(),5,nil,"text") end
  b:SetScript("OnClick",fn)
  return b
 end
 local page=1
 local opts={}
 local function settings()
  local d=data()
  if not d.minimum then
   d.minimum=d.fight and d.fight.minimum or {}
  end
  d.fight=nil
  opts.minimum=d.minimum
 end
 local targets
 local function openTargets()
  if InCombatLockdown() then return end
  settings()
  if targets then targets.refresh() targets:Show() ZFV.detail(targets) return end
  local w=CreateFrame("Frame","SoloGoldAtlasTargets",UIParent)
  Theme.parts[w]="Loot"
  targets=w w:SetSize(390,394) w:SetPoint("CENTER") w:SetFrameStrata("DIALOG")
  w:EnableMouse(true) ZFV.dismissible(w)
  paint(w)
  Theme.text(caption(w,16,16,270,true),"|cffffce74GoldieDaCoPilot|r    Pack targets")
  Theme.symbol(w,"close",-10,9,"Close pack targets",function() w:Hide() end)
  local tab,first,rows,filters=1,1,{},{}
  function w.refresh()
   for i,row in ipairs(rows) do
    local id=lists[tab][first+i-1]
    row.id=id row:SetShown(id~=nil)
    if id then
     row.icon:SetTexture(C_Item.GetItemIconByID(id) or 134400)
     row.name:SetText(supplyName(id))
     row.qty:SetText((C_Item.GetItemCount(id) or 0).." / "..(opts.minimum[id] or 0))
    end
   end
   for i,b in ipairs(filters) do b.selected:SetShown(tab==i) end
   w.label:SetText(titles[tab].."    •    Bag / goal")
   w.more:SetShown(#lists[tab]>8)
   w.more:SetText(first==1 and "Next" or "Back")
  end
  for i,title in ipairs(titles) do
   filters[i]=control(w,16+(i-1)*90,46,87,25,title,function() tab=i first=1 w.refresh() end)
  end
  w.label=caption(w,16,84,270,false)
  w.more=control(w,312,77,62,22,"Next",function() first=first==1 and 9 or 1 w.refresh() end)
  for i=1,8 do
   local row=CreateFrame("Frame",nil,w)
   rows[i]=row row:SetSize(358,29) row:SetPoint("TOPLEFT",16,-103-(i-1)*32)
   paint(row,2)
   row.icon=row:CreateTexture(nil,"ARTWORK") row.icon:SetSize(21,21) row.icon:SetPoint("LEFT",4,0)
   row:EnableMouse(true)
   row:SetScript("OnEnter",function(self)
    if not self.id then return end
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
    GameTooltip:SetItemByID(self.id)
    if variant[self.id] then GameTooltip:AddLine("Improved Healthstone  •  "..variant[self.id],1,.82,.46,true) end
    GameTooltip:Show()
   end)
   row:SetScript("OnLeave",function() GameTooltip:Hide() end)
   row.name=caption(row,32,8,172,false) row.qty=caption(row,208,8,77,false)
   local function adjust(delta)
    if not row.id then return end
    opts.minimum[row.id]=math.max(0,math.min(variant[row.id] and 1 or 999,(opts.minimum[row.id] or 0)+delta*(IsShiftKeyDown() and 5 or 1)))
    w.refresh() updateShop()
   end
   control(row,292,2,29,25,"-",function() adjust(-1) end)
   control(row,326,2,29,25,"+",function() adjust(1) end)
  end
  caption(w,16,368,358,false):SetText("Shift changes five at a time. Zero hides an item.")
  w.refresh() ZFV.detail(w)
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
 local saleView=false
 local function shoppingRows()
  if saleView=="history" then return ZFV.history() end
  if saleView then return ZFV.auctions() end
  local out={}
  local mallet=malletRow()
  if mallet then out[1]=mallet end
  for k,category in ipairs(lists) do
   for _,id in ipairs(category) do
    local target=opts.minimum and opts.minimum[id] or 0
    if target>0 then
     local n=C_Item.GetItemCount(id) or 0
     if n<target then
      local name=supplyName(id)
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
  shopping.tab:SetText(saleView and "Shopping" or "Sale list")
  local history=saleView=="history"
  Theme.text(shopping.heading,history and "|cffffcf64Goldie|r    History" or saleView and "|cffffcf64Goldie|r    Sale list" or "|cffffcf64Goldie|r    Shopping")
  shopping.subtitle:SetText(history and "ZF DROPS" or saleView and "AUCTION HOUSE" or #records>0 and "ITEM" or "PACK CHECK")
  shopping.middle:SetText(history and "FOUND" or saleView and "QTY" or #records>0 and "BAG / GOAL" or "")
  shopping.last:SetText(history and "HELD" or saleView and "EST. NET" or #records>0 and "NEED" or "")
  shopping.empty:SetShown(#records==0)
  local any=false
  for _,v in pairs(opts.minimum) do if v>0 then any=true break end end
  Theme.text(shopping.empty,history and "No recorded ZF drops yet." or saleView and "No tracked AH drops in your bags." or any and "|cffffce74Ready   •   All targets met|r" or "Choose your starting quantities below.")
  for i,b in ipairs(shopping.rows) do
   local r=records[(page-1)*size+i]
   b:SetShown(r~=nil)
   if r then
    b.id=r.id b.icon:SetTexture(C_Item.GetItemIconByID(r.id) or 134400)
    b.kept=history and data().zfVendor.keep and data().zfVendor.keep[r.id]
    Theme.text(b.name,b.kept and ("|cffffce74Keep |r"..r.name) or r.name)
    b.help,b.quest,b.sale,b.link=r.help,r.quest,r.sale,r.link
    b.have:SetText(r.where or (r.have.." / "..r.target))
    b.need:SetText(r.task or ("Get "..r.need))
   end
  end
  local y=66+math.max(1,shown)*27
  for i,b in ipairs(shopping.footer) do
   b:ClearAllPoints() b:SetPoint("TOPLEFT",({12,168,264})[i],-y)
   if i==1 then b:SetText(history and "Sale list" or saleView and "Drop history" or "Set pack targets") end
   if i==2 then b:SetShown(#records>size) b:SetText((page*size>=#records and "First   " or "Next   ")..page.."/"..math.ceil(#records/size)) end
  end
 end
 local function makeShop()
  shopping=CreateFrame("Frame","SoloGoldAtlasShopping",UIParent)
  Theme.parts[shopping]="Loot"
  local s=shopping
  s:Hide() s:SetWidth(320) s:SetClampedToScreen(true)
  s:EnableMouse(true) s:SetMovable(true) s:RegisterForDrag("LeftButton")
  local point=data().shopPoint
  if point then s:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",point[1]*UIParent:GetWidth(),point[2]*UIParent:GetHeight())
  -- Allow space for the two upper-left rows of stock action buttons.
  else s:SetPoint("TOPLEFT",UIParent,"TOPLEFT",26,-164) end
  s:SetScript("OnHide",function(self) self.manual=nil end)
  s:SetScript("OnDragStart",function(self) self:StartMoving() end)
  s:SetScript("OnDragStop",function(self)
   self:StopMovingOrSizing()
   data().shopPoint={self:GetLeft()/UIParent:GetWidth(),self:GetTop()/UIParent:GetHeight()}
  end)
  paint(s)
  s.heading=caption(s,14,13,148,true)
  s.tab=control(s,166,8,86,22,"Sale list",function() saleView=not saleView page=1 drawShop() end)
  s.subtitle=caption(s,14,40,166,false)
  s.middle=caption(s,180,40,72,false) s.middle:SetJustifyH("CENTER")
  s.last=caption(s,238,40,63,false) s.last:SetJustifyH("RIGHT")
  s.empty=caption(s,15,64,293,true)
  Theme.symbol(s,"minimize",-9,6,"Minimize supplies",Theme.fold(s,"Supplies",function(folded)
   data().shopHidden=folded
   data().shopOpen=not folded
   if not folded then drawShop() end
  end))
  Theme.symbol(s,"gear",-37,6,"Open Farm Journal",function()showHub()end)
  s.rows={}
  for i=1,5 do
   local b=CreateFrame("Frame",nil,s)
   b:EnableMouse(true) b:SetSize(296,25) b:SetPoint("TOPLEFT",12,-(56+(i-1)*27))
   s.rows[i]=b paint(b,2)
   b:SetScript("OnMouseUp",function(self,button)
    if button~="RightButton" or saleView~="history" or not self.id or InCombatLockdown() then return end
    SlashCmdList.SGAV((self.kept and "allow " or "keep ")..self.id)
    if GameTooltip then GameTooltip:Hide() end
    drawShop()
   end)
   b.icon=b:CreateTexture(nil,"ARTWORK") b.icon:SetPoint("LEFT",4,0) b.icon:SetSize(18,18)
   b.name=caption(b,27,7,148,false)
   b.have=caption(b,176,7,54,false) b.have:SetJustifyH("CENTER")
   b.need=caption(b,228,7,61,false) b.need:SetJustifyH("RIGHT") Theme.tint(b.need,5,nil,"text")
   b:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
    if self.sale then
     GameTooltip:SetHyperlink(self.link)
     GameTooltip:AddLine(self.sale,1,.82,.46,true)
     if saleView=="history" then
      GameTooltip:AddLine(self.kept and "Right-click to resume normal checks for all copies" or "Right-click to protect all copies, including future drops",.4,.95,.8,true)
     end
    elseif self.help then
     GameTooltip:SetText("Mallet of Zul'Farrak")
     GameTooltip:AddLine(self.help,1,.9,.65,true)
     GameTooltip:AddLine(self.quest,.63,.85,.98,true)
    else GameTooltip:SetItemByID(self.id) end
    GameTooltip:Show()
   end)
   b:SetScript("OnLeave",function()GameTooltip:Hide()end)
  end
  s.footer={control(s,12,0,141,25,"Set pack targets",function() if saleView then saleView=saleView=="history" and true or "history" page=1 drawShop() else SlashCmdList.SGATARGETS() end end),
   control(s,168,0,88,25,"Next",function() page=page*5>=#shoppingRows() and 1 or page+1 drawShop() end)}
  s:SetScript("OnUpdate",function(self,dt) self.delay=(self.delay or 0)+dt if self.delay>=2 then self.delay=0 drawShop() end end)
 end
 updateShop=function()
  settings()
  local d=data()
  if d.shopHidden then
   if not shopping then makeShop() end
   shopping:Hide() shopping.restore:Show()
   return
  end
  if InCombatLockdown() then
   if shopping then shopping:Hide() end
   return
  end
  if not d.shopOpen and #shoppingRows()==0 and not (shopping and shopping:IsShown()) then
   if #ZFV.auctions()==0 then return end
   saleView=true page=1
  end
  if not shopping then makeShop() end
  drawShop() shopping:Show()
 end
 showShop=function(wantSales)
  if InCombatLockdown() then return end
  settings()
  wantSales=wantSales=="history" and "history" or wantSales==true
  if saleView~=wantSales then saleView=wantSales page=1 end
  if not shopping then makeShop() end
  data().shopOpen=true
  shopping.restore:Hide()
  data().shopHidden=false
  drawShop() shopping:Show()
 end
 local hub
 local function layoutDetail()
  if not hub or not hub:IsShown() then return end
  local d=hub.detail
  if d and not d:IsShown() then d=nil hub.detail=nil end
  local w,h=UIParent:GetWidth(),UIParent:GetHeight()
  local dw=d and d:GetWidth() or 0
  local scale=math.min(1,w/(720+dw),h/math.max(470,d and d:GetHeight()+20 or 0))
  local shift=math.min(0,w/(2*scale)-dw-368)
  hub:SetScale(scale) hub:ClearAllPoints()
  hub:SetPoint("CENTER",UIParent,"CENTER",shift,0)
  if d then
   d:SetScale(scale) d:ClearAllPoints()
   d:SetPoint("LEFT",hub,"RIGHT",10,0)
   if d.Raise then d:Raise() end
  end
 end
 function ZFV.detail(d)
  if not d then return end
  if not hub or not hub:IsShown() then
   if d~=SoloGoldAtlasLedger then d:ClearAllPoints() d:SetPoint("CENTER") end
   d:SetScale(math.min(1,UIParent:GetHeight()/(d:GetHeight()+20),UIParent:GetWidth()/(d:GetWidth()+20)))
   return
  end
  local old=hub.detail
  hub.detail=d
  if old and old~=d then old:Hide() end
  if not d.goldieDocked then
   d.goldieDocked=true
   d:HookScript("OnHide",function(self)
    if hub.detail==self then hub.detail=nil layoutDetail() end
    self:SetScale(1)
   end)
  end
  layoutDetail()
 end
 local function attachOpen()
  for _,key in ipairs({"SoloGoldAtlasTargets","SoloGoldAtlasSpace","SoloGoldAtlasLedger","SoloGoldAtlasReview"}) do
   local d=_G[key]
   if d and d:IsShown() then ZFV.detail(d) end
  end
  layoutDetail()
 end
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
   local t=b:CreateTexture(nil,"BACKGROUND") t:SetAllPoints() t:SetTexture("Interface\\Buttons\\WHITE8X8") Theme.tint(t,2,1,"vertex")
   local mask=b:CreateMaskTexture() mask:SetAllPoints() mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask") t:AddMaskTexture(mask)
   local edge=b:CreateTexture(nil,"ARTWORK") edge:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder") edge:SetSize(53,53) edge:SetPoint("TOPLEFT",-1,1)
   Theme.bind(function(p)
    local k=Theme.style("Journal")
    edge:SetShown(k~=1)
    edge:SetVertexColor(unpack(k==4 and {.74,.74,.74} or k==3 and {1,.81,.35} or p[5]))
   end)
  local l=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall") l:SetPoint("CENTER",0,0) Theme.text(l,"|cffffce74GDC|r")
   b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
   b:SetScript("OnClick",function(_,button)
    if InCombatLockdown() then return end
    if button=="RightButton" then showHub()
    elseif button=="MiddleButton" then SlashCmdList.SGA("stats")
    elseif select(8,GetInstanceInfo())==209 then SlashCmdList.SGA("")
    else showHub() end
   end)
   b:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_LEFT") GameTooltip:SetText("GoldieDaCoPilot")
    GameTooltip:AddLine("Left   •   Farm Journal or ZF guide",.45,1,.86)
    GameTooltip:AddLine("Right   •   Farm Journal and settings",1,1,1)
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
  if hub then hub:Show() attachOpen() hub.refresh() return end
  local h=CreateFrame("Frame","SoloGoldAtlasHub",UIParent)
  hub=h h:SetSize(696,442) h:SetPoint("CENTER") h:SetFrameStrata("DIALOG") h:EnableMouse(true)
  h:SetScale(math.min(1,UIParent:GetWidth()/720,UIParent:GetHeight()/470))
  paint(h)
  local function block(parent,x,y,w,ht,r,g,b)
   local f=CreateFrame("Frame",nil,parent)
   f:SetPoint("TOPLEFT",x,-y) f:SetSize(w,ht) paint(f,r==.174 and 2 or 1)
   return f
  end
  local function title(parent,x,y,w,text)
   local t=caption(parent,x,y,w,true)
   t:SetFontObject("GameFontNormalLarge") t:SetText(text) Theme.tint(t,5,nil,"text")
   return t
  end
  title(h,20,17,320,"GoldieDaCoPilot")
  Theme.symbol(h,"close",-12,12,"Close Farm Journal",function()h:Hide()end)
  local rail=block(h,12,54,156,375,.174,.121,.071)
  local pages,tabs={},{}
  local function pick(index)
   if h.active~=index then
    ZFV.stopTest()
    if h.detail then h.detail:Hide() h.detail=nil end
    if h.closeReport then h.closeReport() end
   end
   rail:SetShown(index~=9)
   h.active=index
   if tabs[10] then tabs[10].selected:SetShown(index==10) end

   -- Detail pages can exist before the optional upload panel.
   for i,v in pairs(pages) do
    v:SetShown(i==index)
    if i<=5 then
     local active=i==index or (i==4 and index==6) or (i==1 and (index==7 or index==8 or index==11))
     tabs[i].stripe:SetShown(active) tabs[i].selected:SetShown(active)
    end
   end
   h.refresh()
  end
  for i,label in ipairs({"Farm Journal","Supplies & loot","Earnings","Settings","Alert options"}) do
   local index=i
   pages[i]=block(h,180,54,504,375,.174,.121,.071)
   local b=control(rail,8,10+(i-1)*42,140,36,label,function()pick(index==1 and 8 or index)end)
   tabs[i]=b
   b.stripe=b:CreateTexture(nil,"OVERLAY") b.stripe:SetPoint("LEFT") b.stripe:SetSize(3,36)
   Theme.tint(b.stripe,5)
  end
  local function go(cmd)
   return function()
    if InCombatLockdown() then return end
    SlashCmdList.SGA(cmd)
   end
  end
  local farm,supply,stats,prefs=unpack(pages)
  do
   local directory=block(h,180,54,504,375,.174,.121,.071)
   pages[8]=directory
   local metadata=C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
   local entries=ZFV.browserEntries(metadata and metadata("SoloGoldAtlas","Version"))
   local info={
    ["Zul'Farrak"]={"Tanaris","42-50","INV_Misc_Idol_01"},
    Felwood={"Felwood","52-54","Spell_Frost_SummonWaterElemental"},
    ["Dire Maul East"]={"Feralas","54-60","INV_Misc_Herb_02"},
    ["Dire Maul North"]={"Feralas","54-60","INV_Crown_01"},
    ["Lower Blackrock Spire"]={"Burning Steppes","55-60","INV_Misc_Head_Dragon_Black",continent="Eastern Kingdoms"},
    Maraudon={"Desolace","45-52","INV_Misc_Gem_Amethyst_02"}
   }
   -- Sensitivity ranges belong to the modeled kills and costs of a single method.
   local bounds={
    ["Zul'Farrak/Boss loop"]={43.28,54.10},
    ["Dire Maul East/Lasher packs"]={22.69,42.47},
    ["Dire Maul East/Lasher packs with Herbalism"]={22.69,42.47},
    ["Lower Blackrock Spire/Two bosses"]={14.76,18.46},
    ["Maraudon/Princess loop"]={14,17.5}
   }
   local paintings={["Zul'Farrak"]=608230,["Dire Maul East"]=608200,["Dire Maul North"]=608200,
    ["Lower Blackrock Spire"]=608197,Maraudon=608209,Felwood="Interface\\Icons\\Achievement_Zone_Felwood"}
   local detail=block(h,180,54,504,375,.174,.121,.071)
   pages[11]=detail
   local buttons,fields={},{}
   local sort="Default"
   local function quotes(r)
    local d=data()
    local range=bounds[r.farm.id]
    local lo,hi=range and range[1],range and range[2]
    if r.world then
     local price,localPrice=ZFV.waterPrice()
     r.localPrice,r.unitPrice=localPrice,price
     lo,hi=60*.16*price,100*.16*price
     local s=d.waterSample
     if s and s.seconds>=600 then
      local g=ZFV.waterValue(s,price)*3600/s.seconds
      return g,g,"Your loot",g
     end
    else
     local count,sum,seconds,l,u=0,0,0
     for _,v in ipairs(d.history) do
      if ZFV.sameRoute(v,r.farm.id) and ZFV.finished(v) and elapsedTime(v)>0 then
       local rate=earned(v)*.36/elapsedTime(v)
       count=count+1 sum=sum+earned(v) seconds=seconds+elapsedTime(v)
       l=math.min(l or rate,rate) u=math.max(u or rate,rate)
      end
     end
     if count>0 then return l,u,"Yours",sum*.36/seconds end
    end
    local g,source=ZFV.benchmark(r.farm.id,time(),not d.shareRuns)
    if source=="Community" then
     local report=ZFV.reports[r.farm.id]
     return report.low or g,report.high or g,"Community",g
    end
    if lo then return lo,hi,r.world and (r.localPrice and "Local AH" or "Est. AH") or "Est.",g or (lo+hi)/2 end
    return g,g,"Est.",g
   end
   local function describe(r)
    if not r.avg then return "Awaiting data" end
    local range=r.lo~=r.hi and string.format("%.0f-%.0f",r.lo,r.hi) or string.format("%.1f",r.avg)
    if r.source=="Yours" or r.source=="Community" then range=string.format("%.1f",r.avg) end
    return range.." g/h   "..r.source
   end
   local dtitle=title(detail,16,18,339,"")
   local sub=caption(detail,16,55,472,true)
   local intro=caption(detail,16,88,470,true) intro:SetWordWrap(true)
   local head=title(detail,16,149,470,"")
   local body=caption(detail,16,182,470,true) body:SetWordWrap(true)
   local note=caption(detail,16,272,470,false) note:SetWordWrap(true)
   control(detail,371,10,118,30,"All farms",function()pick(8)end)
   local current,prev,nextStep,choose,spec
   local function review(delta)
    local r=current
    dtitle:SetText(r[1])
    sub:SetText(r[2].."    /    "..r.meta[1].."    /    "..describe(r))
    choose:SetShown(r.world==true) spec:SetShown(not r.world)
    prev:Hide() nextStep:Hide()
    if r.world then
     local unit,live=ZFV.waterPrice()
     intro:SetText("Irontree Woods   /   Northern Felwood, Kalimdor\nStart at the green pools near 49.6, 23.0. No profession needed.")
     head:SetText("Circle the shoreline")
     body:SetText("Pull one Toxic Horror at a time. Work west and south, then return along the east bank. If the pools are crowded, try a quieter layer. Auction Essence of Water.")
     note:SetText(string.format("16%% drop model at 60-100 kills/h. %.2fg each after fees (%s). End with X after 10+ minutes to use your own bag gains. Loot value assumes sales.",unit,live and "local quote" or "3g example"))
    else
     local stages=r.preview
     r.index=math.max(1,math.min(#stages,(r.index or 1)+delta))
     local step=stages[r.index]
     intro:SetText(r[4])
     head:SetText(string.format("%d / %d   %s",r.index,#stages,step[2]))
     body:SetText(step[3])
     note:SetText(r.farm.id=="Lower Blackrock Spire/Three-boss proposal" and "Preview only. No complete three-boss estimate or trinket buyer assumed." or "Route preview only. Live guidance is still in testing.")
     prev:SetShown(r.index>1) nextStep:SetShown(r.index<#stages)
    end
   end
   prev=control(detail,16,324,118,34,"Previous step",function()review(-1)end)
   nextStep=control(detail,141,324,110,34,"Next step",function()review(1)end)
   spec=control(detail,332,324,156,34,"Class reports",function() h.showSpecs(11,current.farm.place,current.farm.method) end)
   choose=control(detail,16,320,472,40,"Select farm",function() ZFV.plan("felwood") h:Hide() end)
   choose.selected:Show()
   local function open(b)
    current=b.row
    if not current then return end
    if not current.world and not current.preview then
     if current.farm.id=="Zul'Farrak/Boss loop" then h.openFarmMap(8)
     else current.farm.profile.openJournal(h,current,8) end
     return
    end
    review(0) pick(11)
   end
   local redraw
   local function input(x,w,label,key,numeric)
    local holder=block(directory,x,43,w,27,.075,.05,.03)
    caption(holder,7,7,40,false):SetText(label)
    local e=CreateFrame("EditBox",nil,holder)
    fields[key]=e
    e:SetPoint("TOPLEFT",42,0) e:SetSize(w-47,27) e:SetFontObject("GameFontHighlight")
    e:SetAutoFocus(false) e:SetMaxLetters(numeric and 5 or 26)
    if numeric then e:SetNumeric(true) end
    e:SetScript("OnEscapePressed",function(self)self:ClearFocus()end)
    e:SetScript("OnEnterPressed",function(self)self:ClearFocus()end)
    e:SetScript("OnTextChanged",function()if redraw then redraw() end end)
   end
   input(12,132,"Find","query") input(150,77,"Min","low",true) input(233,78,"Max","high",true)
   local function field(key) local e=fields[key] return e.GetText and e:GetText() or "" end
   -- Empty sets are unrestricted. Selections in one menu are alternatives.
   local menus={}
   h.farmMenus=menus
   local function closeMenus(except)
    for _,m in pairs(menus) do if m~=except then m.popup:Hide() end end
   end
   directory:HookScript("OnHide",function()closeMenus()end)
   for _,e in pairs(fields) do e:HookScript("OnEditFocusGained",function()closeMenus()end) end
   local function dropdown(key,x,y,w,label,values,single)
    local m={values=values,checked={},rows={}}
    menus[key]=m
    local trigger=control(directory,x,y,w,29,"",function()
     for _,e in pairs(fields) do e:ClearFocus() end
     closeMenus(m)
     m.popup:SetShown(not m.popup:IsShown())
    end)
    m.trigger=trigger
    local summary=caption(trigger,9,8,w-30,true)
    local arrow=trigger:CreateTexture(nil,"OVERLAY")
    arrow:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
    arrow:SetPoint("RIGHT",-4,0) arrow:SetSize(19,19)
    local width=math.max(w,185)
    local popup=block(directory,math.min(x,492-width),y+30,width,12+26*#values+(single and 0 or 31))
    m.popup=popup
    popup:SetFrameLevel(directory:GetFrameLevel()+40)
    popup:EnableMouse(true) popup:Hide()
    ZFV.dismissible(popup)
    popup:HookScript("OnShow",function()arrow:SetTexCoord(0,1,1,0)end)
    popup:HookScript("OnHide",function()arrow:SetTexCoord(0,1,0,1)end)
    if popup.IsMouseOver then
     popup:RegisterEvent("GLOBAL_MOUSE_DOWN")
     popup:SetScript("OnEvent",function()
      if popup:IsShown() and not popup:IsMouseOver() and not trigger:IsMouseOver() then popup:Hide() end
     end)
    end
    function m.refresh()
     local names={}
     for _,name in ipairs(values) do
      local checked=single and (sort==name) or m.checked[name]==true
      m.rows[name].check:SetShown(checked)
      if checked then names[#names+1]=name end
     end
     summary:SetText(single and sort or #names==0 and "All "..label or #names==1 and names[1] or #names.." "..label)
     trigger.selected:SetShown(single and sort~="Default" or not single and #names>0)
     m.names=names
    end
    trigger:SetScript("OnEnter",function(self)
     if single or #m.names<2 or popup:IsShown() then return end
     GameTooltip:SetOwner(self,"ANCHOR_TOP") GameTooltip:SetText(table.concat(m.names,", ")) GameTooltip:Show()
    end)
    trigger:SetScript("OnLeave",function()GameTooltip:Hide()end)
    for i,value in ipairs(values) do
     local name=value
     local row=CreateFrame("Button",nil,popup)
     row:SetPoint("TOPLEFT",6,-6-(i-1)*26) row:SetSize(width-12,26)
     local glow=row:CreateTexture(nil,"HIGHLIGHT") glow:SetAllPoints() Theme.tint(glow,5,.18)
     local box=row:CreateTexture(nil,"ARTWORK")
     box:SetPoint("LEFT",3,0) box:SetSize(21,21) box:SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
     row.check=row:CreateTexture(nil,"OVERLAY")
     row.check:SetPoint("LEFT",3,0) row.check:SetSize(21,21) row.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
     caption(row,28,7,width-44,true):SetText(name)
     row:SetScript("OnClick",function()
      if single then sort=name popup:Hide() else m.checked[name]=not m.checked[name] or nil end
      m.refresh() redraw()
     end)
     m.rows[name]=row
    end
    if not single then
     local y0=8+#values*26
     control(popup,7,y0,76,26,"Clear",function()m.checked={} m.refresh() redraw()end)
     control(popup,width-85,y0,78,26,"Close",function()popup:Hide()end)
    end
    m.refresh()
   end
   local zones,continents,seen,worlds={},{},{},{}
   for _,r in ipairs(entries) do
    local meta=info[r[1]]
    if meta then
     local z,c=meta[1],meta.continent or "Kalimdor"
     if not seen[z] then seen[z]=true zones[#zones+1]=z end
     if not worlds[c] then worlds[c]=true continents[#continents+1]=c end
    end
   end
   table.sort(zones) table.sort(continents)
   dropdown("kind",12,9,126,"types",{"Dungeon","Open world"})
   dropdown("land",144,9,178,"continents",continents)
   dropdown("zone",328,9,164,"zones",zones)
   dropdown("sort",317,42,101,"order",{"Default","Top GPH","Low GPH","Name"},true)
   control(directory,424,42,68,29,"Reset",function()
    closeMenus() sort="Default"
    for _,m in pairs(menus) do m.checked={} m.refresh() end
    for _,e in pairs(fields) do e:SetText("") e:ClearFocus() end redraw()
   end)
   local function accepts(group,value)
    local choices=menus[group].checked
    return not next(choices) or choices[value]
   end
   local empty=caption(directory,40,157,421,true)
   empty:SetText(#entries==0 and "No approved farms in this build." or "No matching farms. Reset the filters to see all routes.")
   for i=1,6 do
    local b=control(directory,12+243*((i-1)%2),78+91*math.floor((i-1)/2),236,85,"",open)
    buttons[i]=b
    b.banner=b:CreateTexture(nil,"ARTWORK",nil,-1)
    b.banner:SetPoint("TOPLEFT",3,-3) b.banner:SetSize(230,79)
    local function shade(y,height,alpha)
     local t=b:CreateTexture(nil,"ARTWORK")
     t:SetPoint("TOPLEFT",3,-y) t:SetSize(230,height) t:SetColorTexture(.028,.016,.008,alpha)
    end
    shade(3,20,.58) shade(23,14,.11) shade(37,9,.32) shade(46,36,.75)
    b.place=caption(b,10,48,213,true)
    b.method=caption(b,10,66,217,false)
    b.level=caption(b,10,6,78,false)
    b.status=caption(b,84,6,141,true) b.status:SetJustifyH("RIGHT") Theme.tint(b.status,5,nil,"text")
    for _,v in ipairs({b.place,b.method,b.level,b.status}) do v:SetShadowColor(0,0,0,1) v:SetShadowOffset(1,-1) end
    b:SetScript("OnEnter",function(self)
     local r=self.row if not r then return end
     GameTooltip:SetOwner(self,"ANCHOR_RIGHT") GameTooltip:SetText(r[1].." / "..r[2])
     GameTooltip:AddLine(r.meta[1].."  -  "..(r.meta.continent or "Kalimdor"))
     if r.avg then GameTooltip:AddLine(string.format("%.1f g/h average  (%.1f - %.1f)",r.avg,r.lo,r.hi)) end
     if r.world and r.source~="Community" then
      local s=data().waterSample
      if r.source=="Your loot" and s then
       GameTooltip:AddLine(string.format("%d:%02d active   /   %d Essence",math.floor(s.seconds/60),s.seconds%60,s.units))
       GameTooltip:AddLine(string.format("%d paid   /   %.2fg net",s.sold or 0,(s.net or 0)/10000))
       if s.reported then GameTooltip:AddLine(string.format("%d reported sold at %.2fg each. Payout unverified.",s.reported,s.listPrice/10000)) end
      end
      GameTooltip:AddLine(string.format("%.2fg per Essence after fees (%s)",r.unitPrice,r.localPrice and "local AH" or "model"))
     elseif r.source~="Community" and r.source~="Yours" then
      GameTooltip:AddLine(not r.avg and "Awaiting data for this route." or r.preview and "Preview only. Modeled loot." or
       r.farm.id=="Zul'Farrak/Boss loop" and "Seven bosses. Vendor gear model before costs." or "Modeled loot for this route.")
     end
     GameTooltip:Show()
    end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
   end
   local footer=caption(directory,14,355,320,false)
   local sheet=1
   local earlier=control(directory,346,350,70,22,"Previous",function()redraw(sheet-1)end)
   local later=control(directory,421,350,70,22,"Next",function()redraw(sheet+1)end)
   h.farmCards=buttons h.filters=fields
   redraw=function(requested)
    local found={}
    local q=string.lower(field("query"))
    local low,high=tonumber(field("low")),tonumber(field("high"))
    for _,r in ipairs(entries) do
     r.meta=info[r[1]] or {"Unknown","?", "INV_Misc_QuestionMark"}
     r.lo,r.hi,r.source,r.avg=quotes(r)
     if accepts("kind",r.world and "Open world" or "Dungeon") and accepts("land",r.meta.continent or "Kalimdor") and accepts("zone",r.meta[1])
      and string.lower(r[1].." "..r[2].." "..r.meta[1].." "..(r.world and "Irontree Woods" or r.farm.method or "")):find(q,1,true)
      and (not low or r.avg and r.avg>=low) and (not high or r.avg and r.avg<=high) then found[#found+1]=r end
    end
    if sort~="Default" then
     table.sort(found,function(a,b)
      if sort=="Name" or a.avg==b.avg then return a.farm.id<b.farm.id end
      if not a.avg or not b.avg then return a.avg~=nil end
      if sort=="Low GPH" then return a.avg<b.avg end
      return a.avg>b.avg
     end)
    end
    empty:SetShown(#found==0)
    local total=math.max(1,math.ceil(#found/#buttons))
    sheet=math.min(total,math.max(1,requested or 1))
    earlier:SetShown(sheet>1) later:SetShown(sheet<total)
    for i,b in ipairs(buttons) do
     local r=found[(sheet-1)*#buttons+i] b.row=r b:SetShown(r~=nil)
     if r then
      local icon="Interface\\Icons\\"..r.meta[3]
      b.banner:SetTexture(paintings[r[1]] or icon)
      if r.world then b.banner:SetTexCoord(.08,.92,.31,.61) else b.banner:SetTexCoord(.045,.635,.14,.59) end
      local planned=not r.preview and data().plannedFarm==(r.world and "felwood" or r.farm.id=="Zul'Farrak/Boss loop" and "zf" or r.farm.id)
      b.place:SetText((planned and "|cff84efae> |r" or "")..r[1]..(r.preview and "   |cffebc380Preview|r" or ""))
      b.method:SetText(r[2].."   /   "..(r.world and "Open world" or r.meta[1]))
      b.level:SetText("Lv "..r.meta[2])
      b.status:SetText(describe(r))
      b.selected:SetShown(planned)
     end
    end
    footer:SetWidth(total>1 and 320 or 478)
    footer:SetText(total>1 and string.format("Page %d of %d   /   %d farms",sheet,total,#found) or
     (#entries>0 and "Min and Max use average gold per hour. Levels show enemies." or ""))
   end
   h.drawFarms=function()redraw(sheet)end
  end
  local card=block(farm,16,12,472,108,.08,.05,.03)
  local art=card:CreateTexture(nil,"BORDER")
  art:SetPoint("TOPLEFT",3,-3) art:SetSize(466,102)
  art:SetTexture(608230) art:SetTexCoord(.04,.64,.19,.47)
  local function band(anchor,height)
   local t=card:CreateTexture(nil,"ARTWORK")
   t:SetPoint(anchor) t:SetSize(466,height) t:SetColorTexture(.035,.018,.006,.73)
  end
  band("TOP",32) band("BOTTOM",24)
  title(card,12,7,260,"Zul'Farrak")
  caption(card,350,10,110,true):SetText("Tanaris")
  caption(card,12,89,448,true):SetText("Wall jump   •   9 stages   •   Skip the pyramid")
  local function metric(parent,x,y,label)
   local tile=block(parent,x,y,150,62,.111,.075,.046)
   local heading=caption(tile,10,10,132,false) heading:SetText(label)
   return title(tile,10,30,132,"—"),heading
  end
  local rate=metric(farm,16,128,"Your net gold / hr")
  local avg=metric(farm,177,128,"Avg. run time")
  local reference,refLabel=metric(farm,338,128,"Est. vendor g/h")
  local basis=caption(farm,16,202,472,false)
  local fit=caption(farm,16,220,346,false)
  caption(farm,16,238,346,false):SetText("Check solo clears for this boss loop.")
  control(farm,365,220,123,30,"Class reports",function() h.showSpecs(1,"Zul'Farrak","Boss loop") end)
  do
   local reports=block(h,180,54,504,375,.174,.121,.071)
   pages[7]=reports
   local heading=title(reports,16,15,356,"Class reports")
   control(reports,383,10,104,28,"Back",function() pick(h.reportFrom or 1) end)
   local check="|TInterface\\RaidFrame\\ReadyCheck-Ready:15:15|t"
   local cross="|TInterface\\RaidFrame\\ReadyCheck-NotReady:15:15|t"
   caption(reports,16,46,470,false):SetText(check.." Solo clear     "..cross.." Blocked by mechanic     ?  Unverified")
   local rows={
    {"Druid","Balance","Feral","Restoration","Balance  •  Moonkin at the pool. Run totals at 3:00."},
    {"Hunter","Beast Mastery","Marksmanship","Survival","Partial runs alone cannot rule out a clear."},
    {"Mage","Arcane","Fire","Frost","Graveyard farming is separate from this boss loop."},
    {"Paladin","Holy","Protection","Retribution","Protection  •  All six objectives at 5:14. Retribution  •  Loot at 10:52."},
    {"Priest","Discipline","Holy","Shadow"},
    {"Rogue","Assassination","Combat","Subtlety"},
    {"Shaman","Elemental","Enhancement","Restoration","Enhancement  •  Pool clear at 17:23. Exit time excluded."},
    {"Warlock","Affliction","Demonology","Destruction","Affliction  •  Gahz'rilla loot at 9:38. Exit via the huts."},
    {"Warrior","Arms","Fury","Protection","Protection  /  Wall skip and final loot at 4:36."}
   }
   local confirmed={["Zul'Farrak/Boss loop"]={
    ["Warrior/Protection"]={video="NBk53EO7ozQ",clear=276},
    ["Warlock/Affliction"]={video="F6W_lkjLMyw",clear=578},
    ["Shaman/Enhancement"]={video="zQUZ6Ckw3Wc",clear=1043},
    ["Druid/Balance"]={video="4SjrMPdpe7c",clear=180},
    ["Paladin/Protection"]={video="KmDl3lyW5NY",clear=314},
    ["Paladin/Retribution"]={video="mmtnEH0kiac",clear=652}
   }}
   -- Reviewed aggregates ship with a release. A pasted payload never enters this table.
   local approved={}
   local evidence,labels,community={},{},{}
   function ZFV.methodClears(source,key,version)
    local route=source[key]
    return route and route[version] or {}
   end
   function ZFV.hasClear(count)
    return type(count)=="number" and count>0 and count%1==0
   end
   function ZFV.specMark(record,count)
    if ZFV.hasClear(count) then return check end
    if not record then return "?" end
    if record.video and record.clear and not record.blocker then return check end
    if record.blocker and record.source and not record.clear then return cross end
    return "?"
   end
   function ZFV.sources(row,evidence,community)
    local verified,video={},{}
    for j=2,4 do
     local name=row[j]
     local key=row[1].."/"..name
     local record=evidence[key]
     if ZFV.hasClear(community[key]) then verified[#verified+1]=name end
     if record and record.video and record.clear and not record.blocker then video[#video+1]=name end
    end
    if #verified==0 then return end
    return "Community clear  •  "..table.concat(verified,", "),
     #video>0 and "Video clear  •  "..table.concat(video,", ") or nil
   end
   local detail=caption(reports,16,322,472,true)
   local methodLabel=caption(reports,16,350,470,false)
   local methodText
   local picks={}
   local function choose(i)
    for k,b in ipairs(picks) do b.selected:SetShown(k==i) end
    local verified,video=ZFV.sources(rows[i],evidence,community)
    methodLabel:SetText(video or methodText)
    if verified then detail:SetText(verified) return end
    detail:SetText((evidence==confirmed["Zul'Farrak/Boss loop"] and rows[i][5]) or (rows[i][1].."  •  No verified solo clear for this loop yet."))
   end
   for i,r in ipairs(rows) do
    local k=i
    local b=control(reports,14,67+27*(i-1),476,26,"",function() choose(k) end)
    picks[i]=b
    caption(b,7,7,65,false):SetText(r[1])
    for j=1,3 do
     labels[#labels+1]={caption(b,76+133*(j-1),6,131,false),r[1],r[j+1]}
    end
   end
   function h.showSpecs(from,dungeon,method)
    h.reportFrom=from
    Theme.text(heading,dungeon.."   /   Specs")
    methodText=method.."   •   Choose a class for details."
    local key=dungeon.."/"..method
    evidence=ZFV.methods[key].version==1 and confirmed[key] or {}
    community=data().shareRuns and ZFV.methodClears(approved,key,ZFV.methods[key].version) or {}
    for _,v in ipairs(labels) do
     v[1]:SetText(v[3].."  "..ZFV.specMark(evidence[v[2].."/"..v[3]],community[v[2].."/"..v[3]]))
    end
    choose(1)
    pick(7)
   end
  end
  do
   -- Numbering follows the guided farm. Optional spawns are search areas.
   local bosses={
    {"Antu'sul",233,66,"Cave",9641,9640,9639,9379},
    {"Theka the Martyr",191,62,"Scarab field",274638,274639,274641,10660},
    {"Witch Doctor Zum'rah",159,39,"Graveyard",18083,18082,274642},
    {"Ruuzlu",101,40,"Terrace after jump",274654,274655,9479},
    {"Chief Ukorz Sandscalp",119,41,"Terrace",9476,9478,9477,11086},
    {"Hydromancer Velratha",125,85,"Pool patrol",274651,274652,274653,9234,10661},
    {"Gahz'rilla",108,102,"Summon at gong",9469,9467,274657,8707},
    {"Sandfury Executioner",84,37,"Pyramid",8444},
    {"Sergeant Bly",68,55,"Pyramid",8548,274646,274647,274648},
    {"Nekrum Gutchewer",85,72,"Pyramid",274643,274644,274645,9471},
    {"Shadowpriest Sezz'ziz",103,63,"Pyramid",9470,9473,9474,9475},
    {"Sandarr Dunereaver",97,118,"Pool exit route",274659,274660,9523},
    {"Dustwraith",183,14,"Huts beyond graveyard",12471,12469},
    {"Zerillis",219,101,"Slope west of fork",12470,274658},
   }
   local atlas=block(h,12,54,672,375,.174,.121,.071)
   pages[9]=atlas
   local backTo=1
   local function openMap(from) backTo=from pick(9) end
   h.openFarmMap=openMap
   control(farm,365,291,123,23,"All farms",function()pick(8)end)
   control(farm,365,259,123,30,"Map & loot",function() openMap(1) end)
   local cardHit=CreateFrame("Button",nil,card)
   cardHit:SetAllPoints() cardHit:SetScript("OnClick",function() openMap(1) end)
   title(atlas,15,13,280,"Zul'Farrak   /   Boss loop")
   control(atlas,303,8,113,28,"Overview",function()pick(1)end)
   control(atlas,423,8,139,28,"Select farm",function()ZFV.plan("zf") h:Hide()end).selected:Show()
   control(atlas,570,8,88,28,"Return",function()pick(backTo)end)
   local map=block(atlas,14,45,348,232)
   -- Only minimap tiles share the verified scale of the route projection.
   local function stroke(o,x,y,u,v,w,r,g,b,layer,order)
    local l=o:CreateLine(nil,layer or "OVERLAY")
    if order and l.SetDrawLayer then l:SetDrawLayer(layer or "OVERLAY",order) end
    l:SetStartPoint("TOPLEFT",o,x,-y) l:SetEndPoint("TOPLEFT",o,u,-v)
    l:SetThickness(w) l:SetColorTexture(r,g,b,1)
   end
   do
    local scale,ox,oy=.136,168,24
    local routes,stops=ZFV.overview(scale,ox,oy)
    for i,stage in ipairs(ZFV.stopStages) do
     local p=stops[stage]
     local dx=({0,0,0,-10,10,10,-10})[i]
     bosses[i][2],bosses[i][3]=p[1]+dx,p[2]
    end
    for i,p in ipairs({{48,40},{75,40},{48,66},{75,66}}) do
     bosses[i+7][2],bosses[i+7][3]=p[1],p[2]
    end
    for _,v in ipairs({{29,10,"Pyramid"},{89,9,"Graveyard"},{255,49,"Cave"},
      {206,26,"Scarabs"},{47,79,"Pool"},{105,146,"Ruins"},{212,208,"Entrance"},{88,40,"Wall jump"}}) do
     caption(map,v[1],v[2],84,false):SetText(v[3])
    end
    for i,p in ipairs(routes) do
     local out=i==9
     for j=1,#p-2,2 do
      local x,y,u,v=unpack(p,j,j+3)
      -- The exit retraces the first leg. Keep both journeys centered
      -- on the corridor with a separate edge for each direction.
      local shared=i==1 and j<27
      if out then
       stroke(map,x,y,u,v,4,.04,.09,.13,"OVERLAY",1)
       stroke(map,x,y,u,v,2,.22,.94,1,"OVERLAY",2)
      else
       stroke(map,x,y,u,v,shared and 10 or 5,.08,.05,.03,"ARTWORK")
       stroke(map,x,y,u,v,shared and 8 or 3,1,.77,.16)
      end
     end
    end
    -- Search-area callouts end beside the landmark, never on the route.
    -- Zerillis first combat contact, rounded to the nearest route unit.
    -- This identifies a search area only. Never steer to the combat location.
    local south,huts=routes[9],routes[4]
    for i,anchor in ipairs({{south[5]-5,south[6]+4},
       {huts[23]+3,huts[24]-5},{ox+(1403-1300)*scale,oy+(1919-1500)*scale}}) do
     local pin=bosses[11+i]
     stroke(map,pin[2],pin[3],anchor[1],anchor[2],2,.05,.08,.09,"ARTWORK")
     stroke(map,pin[2],pin[3],anchor[1],anchor[2],1,.47,.89,.95,"OVERLAY",5)
    end
    local p=routes[9]
    for j=5,#p-2,8 do
     local x,y,u,v=unpack(p,j,j+3)
     local dx,dy=u-x,v-y
     local length=math.sqrt(dx*dx+dy*dy)
     if length>5 then
      dx,dy=dx/length,dy/length
      for side=-1,1,2 do
       local a,b=u-4*dx+side*3*dy,v-4*dy-side*3*dx
       stroke(map,a,b,u,v,4,.04,.09,.13,"OVERLAY",3)
       stroke(map,a,b,u,v,2,.22,.94,1,"OVERLAY",4)
      end
     end
    end
   end
   local name=title(atlas,378,49,282,"")
   local role=caption(atlas,378,76,278,false)
   local pins,rows,chosen={},{},1
   local function render()
    local boss=bosses[chosen]
    name:SetText(boss[1])
    role:SetText((chosen<=7 and ("Stop "..chosen.." of 7") or chosen<=11 and "Skip" or "Optional rare").."   •   "..boss[4])
    for i,pin in ipairs(pins) do pin.selected:SetShown(i==chosen) end
    for j,row in ipairs(rows) do
     local id=boss[4+j]
     row:SetShown(id~=nil) row.item=id
     if id then
      local label,action,value=ZFV.catalogValue(id)
      row.icon:SetTexture(C_Item.GetItemIconByID(id) or 134400)
      row.label:SetText(label or "Loading item…")
      row.action:SetText(action) row.value:SetText(value)
     end
    end
   end
   local function choose(i) chosen=(i-1)%#bosses+1 render() end
   for j=1,5 do
    local row=block(atlas,374,98+(j-1)*44,284,42)
    rows[j]=row row:EnableMouse(true)
    row.icon=row:CreateTexture(nil,"ARTWORK") row.icon:SetPoint("LEFT",6,0) row.icon:SetSize(30,30)
    row.label=caption(row,44,5,233,true)
    row.action=caption(row,44,23,104,false) row.value=caption(row,146,23,130,false)
    row.value:SetJustifyH("RIGHT")
    row:SetScript("OnEnter",function(s)
     if s.item then GameTooltip:SetOwner(s,"ANCHOR_RIGHT") GameTooltip:SetItemByID(s.item) GameTooltip:Show() end
    end)
    row:SetScript("OnLeave",function()GameTooltip:Hide()end)
   end
   -- Small original silhouettes keep the route readable without portrait files.
   -- Each seven-row silhouette gets the whole pin. Badges expand away
   -- from the paired bosses and stay outside the artwork.
   local badgeOffset={
    [1]={0,17},[2]={0,-17},[3]={16,0},[4]={0,-17},[5]={16,0},
    [6]={0,17},[7]={0,17},[12]={16,0},[13]={16,0},[14]={0,17}
   }
   local symbols={
    [1]={"..##...","..####.",".#####.","..#..#.","..#....","..#....","..#...."}, -- mallet
    [2]={"..#.#..",".#####.","#.#.#.#",".##.##.","#.#.#.#",".###...","#......"}, -- scarab
    [3]={".####..","######.","#..#.#.","######.",".####..",".#.#...","......."}, -- skull
    [4]={"#....#.","##..##.",".####..","..##...",".####..","##..#..",".#....."}, -- paired blades
    [5]={"...#...","#..#..#","##.#.##",".#####.",".#####.",".......",".###..."}, -- crown
    [6]={"...###.","..##..#",".##....",".##....","#.##...","###....",".##...."}, -- wave
    [7]={".#####.","##.#...","##.....",".####..","...##..","..##...","###...."}, -- serpent
    [12]={"..##...","######.","#.####.","#.###..",".###...",".###...","..#...."}, -- shield
    [13]={".......","..###..",".#...#.","#..#..#",".#...#.","..##...","......."}, -- eye
    [14]={"#......",".###...",".#..#..","#######",".#..#..",".###...","#......"}, -- bow
   }
   local function insignia(pin,k)
    local mask=symbols[k]
    if not mask then return end
    local optional=k>11
    local r,g,b=1,.82,.42
    if optional then r,g,b=.39,.92,1 end
    pin.selected:ClearAllPoints()
    pin.selected:SetPoint("TOPLEFT",-2,2)
    pin.selected:SetPoint("BOTTOMRIGHT",2,-2)
    pin.selected:SetDrawLayer("ARTWORK",0)
    pin.selected:SetColorTexture(1,1,1,1)
    local function rect(x,y,w,h,order)
     local t=pin:CreateTexture(nil,"ARTWORK",nil,order)
     t:SetPoint("TOPLEFT",x,-y) t:SetSize(w,h)
     if order==2 or order==4 then t:SetColorTexture(r,g,b,1)
     elseif optional then t:SetColorTexture(.01,.09,.14,1)
     else t:SetColorTexture(.04,.03,.03,1) end
    end
    rect(0,0,16,16,1)
    if optional then
     rect(0,0,16,1,4) rect(0,15,16,1,4)
     rect(0,1,1,14,4) rect(15,1,1,14,4)
    end
    for row,bits in ipairs(mask) do
     for start,span in bits:gmatch("()(#+)") do
       rect(1+(start-1)*2,1+(row-1)*2,#span*2,2,2)
     end
    end
    local dx,dy=unpack(badgeOffset[k])
    rect(1+dx,dy,14,16,3)
    local tag=pin:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    tag:SetPoint("CENTER",dx,-dy) tag:SetTextColor(r,g,b)
    -- Clicks on the attached number select the same encounter.
    pin:SetHitRectInsets(math.min(0,dx+1),math.min(0,1-dx),math.min(0,dy),math.min(0,-dy))
    tag:SetShadowOffset(1,-1) tag:SetShadowColor(0,0,0,1)
    tag:SetText(optional and "R" or tostring(k))
    pin.badge=tag
   end
   for i,boss in ipairs(bosses) do
    local k=i
    local pin=control(map,boss[2]-8,boss[3]-8,16,16,"",function()choose(k)end)
    pins[k]=pin pin.bossIndex=k
    insignia(pin,k)
    if i>=8 and i<=11 then
     for n=0,11 do
      local a,b=n*math.pi/6,(n+1)*math.pi/6
      stroke(pin,8+6*math.cos(a),8+6*math.sin(a),8+6*math.cos(b),8+6*math.sin(b),2,1,.25,.2)
     end
     stroke(pin,4,4,12,12,2,1,.25,.2)
    end
    pin:SetScript("OnEnter",function(s)
     GameTooltip:SetOwner(h,"ANCHOR_TOP") GameTooltip:SetText(bosses[k][1])
     GameTooltip:AddLine(k<=7 and "Farm stop" or k<=11 and "Skip this event" or "Search area: "..bosses[k][4])
     if k>11 then GameTooltip:AddLine("Possible location only. Check for a sighting.") end
     if k==12 then GameTooltip:AddLine("Watch the lane beside the tents and campfire.") end
     if k==14 then GameTooltip:AddLine("Scan the sandy slope opposite the pair of jars.") end
     if k==13 then GameTooltip:AddLine("Scan the huts before the stairs, then the pool shore.") end
     GameTooltip:Show()
    end)
    pin:SetScript("OnLeave",function()GameTooltip:Hide()end)
   end
   caption(atlas,16,288,348,true):SetText("|cffffd45e1–7  Route|r     |cff6beaffExit|r     |cffff8272Slash  Skip|r     R  Search area")
   local exitHint=caption(atlas,16,312,348,false)
   local function refreshGround()
    local tiles=ZFV.ground(map,348,232,.136,168,24)
    for _,tile in ipairs(tiles) do tile:Show() end
    exitHint:SetText(#tiles>0 and "Pool to portal  /  Follow the cyan arrows." or "Exit  /  Take the south ravine to the portal.")
   end

   caption(atlas,16,338,348,false):SetText("Skip the pyramid. Bring the Mallet. Vendor gear.")
   control(atlas,374,332,134,30,"Previous boss",function()choose(chosen-1)end)
   control(atlas,524,332,134,30,"Next boss",function()choose(chosen+1)end)
   atlas:RegisterEvent("GET_ITEM_INFO_RECEIVED")
   atlas:SetScript("OnEvent",function(_,_,id,ok)
    if ok and h.active==9 then for _,r in ipairs(rows) do if r.item==id then render() break end end end
   end)
   h.refreshMap=function() refreshGround() render() end
  end
  caption(farm,16,258,340,true):SetText("Bring the Mallet of Zul'Farrak for Gahz'rilla.")
  local hint=caption(farm,16,288,344,false)
  local primary=control(farm,16,318,228,40,"Preview guide",function()
   if InCombatLockdown() then return end
   SlashCmdList.SGA("guide")
  end)
  primary.selected:Show() primary:SetNormalFontObject("GameFontNormalLarge")
  if primary.GetFontString and primary:GetFontString() then Theme.tint(primary:GetFontString(),5,nil,"text") end
  control(farm,256,318,232,40,"Check supplies",function()pick(2)end)
  title(supply,16,20,464,"Supplies & loot")
  caption(supply,16,60,468,true):SetText("Before you enter")
  control(supply,16,87,228,36,"Shopping list",go("shop"))
  control(supply,256,87,232,36,"Pack targets",go("supplies"))
  caption(supply,16,151,468,true):SetText("After a run")
  control(supply,16,178,228,36,"Sale list",go("sales"))
  control(supply,256,178,232,36,"Drop history",go("history"))
  control(supply,16,226,228,36,"Bag space",go("bags"))
  control(supply,256,226,232,36,"Selling settings",function()pick(4)end)
  local sell=caption(supply,16,302,233,true)
  control(supply,256,288,232,36,"Preview vendor list",ZFV.previewStock)
  title(stats,16,20,464,"Earnings   /   Finished dungeon runs")
  local total=metric(stats,16,69,"Net gold")
  local spent=metric(stats,177,69,"Logged hours")
  local runs=metric(stats,338,69,"Finished runs")
  do
   local summary=caption(stats,16,145,470,true)
   local projected=caption(stats,16,168,470,false)
   local help=caption(stats,16,193,470,false)
   local function field(x,w,label)
    local heading=caption(stats,x,217,w,false) heading:SetText(label)
    local box=CreateFrame("EditBox",nil,stats)
    box.heading=heading
    box:SetPoint("TOPLEFT",x,-236) box:SetSize(w,28) paint(box)
    box:SetAutoFocus(false) box:SetFontObject("GameFontHighlight") box:SetMaxLetters(14)
    box:SetScript("OnEscapePressed",function(self) self:ClearFocus() h.refreshWater(true) end)
    return box
   end
   local qty=field(16,100,"Total sold")
   local gold=field(130,142,"Total net gold")
   local status=caption(stats,16,276,472,false)
   function h.refreshWater(reset)
    local s=data().waterSample
    local show=s and s.units>0 or false
    qty:SetShown(show) gold:SetShown(show) h.saveWater:SetShown(show)
    qty.heading:SetShown(show) gold.heading:SetShown(show)
    if not s then
     summary:SetText("Felwood   /   No saved sessions")
     projected:SetText("Finish a 10+ minute farm to record your drops.")
     help:SetText("") status:SetText("") return
    end
    summary:SetText(string.format("Felwood   /   %d Essence   /   %d paid   /   %.2fg net",s.units,s.sold or 0,(s.net or 0)/10000))
    local value=ZFV.waterValue(s,ZFV.waterPrice())
    local cash=s.cash and not s.incompleteCash and string.format("Cash + sales %.2fg",(s.cash+(s.net or 0))/10000) or "Past cash unavailable"
    projected:SetText(string.format("%s   /   With loot %.2fg est.   /   %.1f g/h",cash,value,value*3600/s.seconds))
    help:SetText(show and "Confirm lifetime Felwood totals after fees. Exclude returned deposits." or "")
    if reset or not h.waterEditing then
     qty:SetText(tostring((s.sold or 0)+(s.mailCount or 0)))
     gold:SetText(string.format("%.4f",((s.net or 0)+(s.mailNet or 0))/10000))
     status:SetText(s.mailCount and string.format("Review mail: %d Essence, %.2fg net. Adjust totals before saving.",s.mailCount,s.mailNet/10000) or s.reported and string.format("%d sold at %.2fg each. Confirm the net payout when received.",s.reported,s.listPrice/10000) or "Saving replaces prior totals. Use 0 and 0 to clear.")
     h.waterEditing=nil
    end
   end
   for _,b in ipairs({qty,gold}) do
    b:SetScript("OnTextChanged",function(_,user) if user then h.waterEditing=true end end)
   end
   h.saveWater=control(stats,286,236,202,28,"Save sale totals",function()
    if not ZFV.waterSettle(data().waterSample,qty:GetText(),gold:GetText()) then
     status:SetText("Check the drop count and enter net gold with up to 4 decimals.") return
    end
    qty:ClearFocus() gold:ClearFocus() h.refreshWater(true)
    status:SetText("Felwood totals saved. Only unsold drops use market prices.")
   end)
   stats:SetScript("OnHide",function() qty:ClearFocus() gold:ClearFocus() h.waterEditing=nil end)
  end
  control(stats,16,315,228,40,"Run ledger",go("stats"))
  control(stats,256,315,232,40,"Drop history",go("history"))
  title(prefs,16,20,464,"Settings")
  local mode=caption(prefs,16,63,468,true)
  local function pref(cmd)
   return function() if not InCombatLockdown() then SlashCmdList.SGA(cmd) h.refresh() end end
  end
  local offButton=control(prefs,16,90,150,34,"Off",pref("vendor off"))
  local reviewButton=control(prefs,177,90,150,34,"Review first",pref("vendor review"))
  local autoButton=control(prefs,338,90,150,34,"Automatic",pref("vendor auto"))
  caption(prefs,16,137,470,false):SetText("Automatic sells eligible drops on merchant open, including possible upgrades.")
  local function margin(on)
   if InCombatLockdown() then return end
   local v=data().zfVendor
   if not v then return end
   v.allMargins=on
   if SoloGoldAtlasMerchant and SoloGoldAtlasMerchant:IsShown() then SlashCmdList.SGAV("list") end
   if ZFV.cancelReview then ZFV.cancelReview() end
   h.refresh()
  end
  local quick=control(prefs,16,156,228,29,"ZF quick sales",function() margin(false) end)
  local every=control(prefs,256,156,232,29,"Any AH profit",function() margin(true) end)
  caption(prefs,16,193,470,false):SetText("Quick sells spare cloth without a quote and ordinary stacks below 1g profit.")
  local alerts=caption(prefs,16,221,470,true)
  local cleanButton=control(prefs,16,243,228,34,"Guide alerts",pref("clean"))
  local fullButton=control(prefs,256,243,232,34,"Alerts off",pref("full"))
  caption(prefs,16,285,470,false):SetText("Only Goldie warnings change. Other addons keep their own settings.")
  local appearance=block(h,180,54,504,375,.174,.121,.071)
  pages[6]=appearance
  tabs[6]=tabs[4]
  local scope="All"
  control(prefs,16,305,472,44,"Appearance",function() scope="All" pick(6) end)
  title(appearance,16,18,310,"Appearance")
  control(appearance,392,12,96,27,"Settings",function()pick(4)end)
  local scopes,cards={},{}
  for i,key in ipairs({"All","Journal","Guide","Loot","Ledger","Alerts"}) do
   local target=key
   scopes[key]=control(appearance,16+(i-1)*80,51,72,28,key=="Journal" and "Menu" or key,function()
    scope=target h.refresh()
   end)
  end
  local hintStyle=caption(appearance,16,91,470,false)
  local function applyStyle(k)
   local d=data()
   if type(d.styles)~="table" then d.styles={} end
   for _,module in ipairs(Theme.modules) do
    if scope=="All" or scope==module then d.styles[module]=k end
   end
   Theme.apply(d.theme) h.refresh()
  end
  for i,name in ipairs(Theme.styles) do
   local k=i
   local card=block(appearance,16+(i-1)*120,115,112,151)
   local label=caption(card,4,12,104,true)
   label:SetJustifyH("CENTER") label:SetText(name)
   local sample=CreateFrame("Frame",nil,card)
   sample:SetPoint("TOPLEFT",9,-35) sample:SetSize(94,66)
   inset(sample,"BACKGROUND",0,0,2)
   Theme.art(sample,"frame",k)
   local bar=sample:CreateTexture(nil,"BORDER")
   bar:SetPoint("TOPLEFT",10,-15) bar:SetSize(74,6) Theme.tint(bar,7)
   local track=sample:CreateTexture(nil,"BORDER")
   track:SetPoint("TOPLEFT",10,-24) track:SetSize(45,3) Theme.tint(track,6)
   local mock=CreateFrame("Frame",nil,sample)
   mock:SetSize(72,19) mock:SetPoint("BOTTOM",0,10)
   inset(mock,"BACKGROUND",0,0,4) Theme.art(mock,"button",k)
   local line=mock:CreateTexture(nil,"BORDER")
   line:SetSize(32,2) line:SetPoint("CENTER") Theme.tint(line,5)
   cards[k]=control(card,6,111,100,30,"Apply to All",function() applyStyle(k) end)
  end
  caption(appearance,16,282,470,true):SetText("Colors    /    All windows")
  local function refreshStyles()
   for target,b in pairs(scopes) do b.selected:SetShown(scope==target) end
   local current=Theme.style(scope=="All" and "Journal" or scope)
   if scope=="All" then
    for _,key in ipairs(Theme.modules) do if Theme.style(key)~=current then current=0 break end end
   end
   local info={All="All windows",Journal="Journal, settings and reports",Guide="Route and preview",Loot="Shopping, history, bags and vendor",Ledger="Run ledger",Alerts="Encounter warnings"}
   hintStyle:SetText(info[scope].."    /    "..(Theme.styles[current] or "Mixed styles"))
   for k,b in ipairs(cards) do
    b.selected:SetShown(current==k)
    b:SetText(current==k and "In use" or scope=="All" and "Apply to All" or "Apply")
   end
  end
  local themeButtons={}
  for i,name in ipairs(Theme.names) do
   local key=name
   local b=control(appearance,16+(i-1)*120,309,112,40,key,function()
    data().theme=key
    Theme.apply(key)
    h.refresh()
   end)
   Theme.swatch(b,key)
   themeButtons[key]=b
  end
  local warning=pages[5]
  title(warning,16,20,470,"Guide alerts")
  caption(warning,16,52,472,true):SetText("Customize solo warnings. Preview works outside combat.")
  local options={}
  local function option(key,name,x,y,invert)
   local button=control(warning,x,y,228,36,name,function()
    local d=data()
    d[key]=not d[key]
    ZFV.stopTest() h.refresh()
   end)
   options[#options+1]=function(d)
    local on=(not not d[key])~=invert
    button.selected:SetShown(on)
    button:SetText(name..(on and "   •   On" or "   •   Off"))
   end
  end
  option("hideNotice","Warning text",16,90,true)
  option("muteNotice","Sound",256,90,true)
  option("noticePulse","Red screen pulse",16,138,false)
  option("smallNotice","Large type",256,138,true)
  caption(warning,16,198,470,true):SetText("The optional red tint fades once. Sound and tint have a cooldown.")
  caption(warning,16,229,470,true):SetText("Drag the sample text to move it. Release to save its position.")
  caption(warning,16,254,470,false):SetText("Preview shows text for 15 seconds even if live text is off.")
  local preview=control(warning,16,315,228,40,"Test & move alerts",function()
   ZFV.warn("TEST   •   Interrupt Healing Wave",nil,true)
  end)
  preview.selected:Show()
  control(warning,256,315,232,40,"Reset position",function()
   local d=data() d.noticeX=nil d.noticeY=nil ZFV.stopTest()
  end)
  h:HookScript("OnHide",function()
   ZFV.stopTest()
   if h.detail then h.detail:Hide() h.detail=nil end
  end)
  local slots=block(h,466,13,132,26,.102,.067,.033)
  h.resetLights={}
  for i=1,5 do
   local light=slots:CreateTexture(nil,"OVERLAY")
   light:SetPoint("CENTER",slots,"LEFT",18+(i-1)*24,0)
   light:SetTexture("Interface\\Buttons\\WHITE8X8")
   light:SetRotation(math.pi/4)
   h.resetLights[i]=light
  end
  local function refreshLights()
   local _,_,_,free=capacity()
   local now=time()
   if slots.hover then GameTooltip:SetText("Zul'Farrak  •  "..free.."/5  •  Local estimate") end
   for i,light in ipairs(h.resetLights) do
    local text,r,g,b=slotTime(i,now)
    local ready=text=="Ready"
    local soon=not ready and g>.5
    light.state=ready and "ready" or soon and "soon" or "spent"
    light:SetSize(10,ready and 10 or soon and 6 or 3)
    light:SetVertexColor(r,g,b)
    if slots.hover then GameTooltip:AddDoubleLine("Reset "..i,text,1,.85,.55,r,g,b) end
   end
   if slots.hover then
    GameTooltip:AddLine("Only confirmed Zul'Farrak resets recorded here count. Earlier resets or other instance limits may still prevent entry.",1,.82,.44,true)
    GameTooltip:Show()
   end
  end
  slots:EnableMouse(true)
  slots:SetScript("OnEnter",function(self)
   self.hover=true GameTooltip:SetOwner(self,"ANCHOR_BOTTOM") refreshLights()
  end)
  local function leave(self)
   if self.hover then self.hover=nil GameTooltip:Hide() end
  end
  slots:SetScript("OnLeave",leave)
  slots:SetScript("OnHide",leave)
  slots:SetScript("OnUpdate",function(self)
   if self.tick~=time() then self.tick=time() refreshLights() end
  end)
  h.refresh=function()
   local d=data()
   if h.active==3 then h.refreshWater() end
   if h.active==8 then h.drawFarms() end
   if h.active==9 then h.refreshMap() end
   refreshStyles()
   for key,b in pairs(themeButtons) do b.selected:SetShown(key==Theme.name) end
   for _,update in ipairs(options) do update(d) end
   local gold,seconds,n=0,0,0
   for _,v in ipairs(d.history) do
    if ZFV.sameRoute(v) and ZFV.finished(v) then
     gold=gold+earned(v) seconds=seconds+elapsedTime(v) n=n+1
    end
   end
   rate:SetText(n>0 and string.format("%.1f",gold*.36/seconds) or "—")
   avg:SetText(n>0 and string.format("%d:%02d",math.floor(seconds/n/60),math.floor(seconds/n)%60) or "—")
   runs:SetText(tostring(n))
   local value,source,samples=ZFV.benchmark("Zul'Farrak/Boss loop",time(),not d.shareRuns)
   refLabel:SetText(samples>0 and "Community g/h" or "Est. vendor g/h")
   reference:SetText(string.format("%.1f",value))
   basis:SetText(samples>0 and string.format("%d community runs. Your net includes recorded costs.",samples)
    or "Estimate: 7 bosses, 5 runs/hr. Gear only, before costs.")
   total:SetText(n>0 and string.format("%.2f",gold/10000) or "—")
   spent:SetText(n>0 and string.format("%.2f",seconds/3600) or "—")
   local v=d.zfVendor or {}
   local text="Vendor mode   •   "..(v.pause and "Off" or v.reviewOnly and "Review first" or "Automatic")
   quick.selected:SetShown(not v.allMargins)
   every.selected:SetShown(not not v.allMargins)
   sell:SetText(text) mode:SetText(text)
   offButton.selected:SetShown(not not v.pause)
   reviewButton.selected:SetShown(not v.pause and not not v.reviewOnly)
   autoButton.selected:SetShown(not v.pause and not v.reviewOnly)
   cleanButton.selected:SetShown(not d.fullUI)
   fullButton.selected:SetShown(not not d.fullUI)
   alerts:SetText("Encounter display   •   "..(d.fullUI and "Alerts off" or "Guide alerts"))
   fit:SetText("Solo farm reports across all 9 classes")
   local here=select(8,GetInstanceInfo())==209 and not IsInGroup()
   primary:SetText(here and "Show guide" or "Preview guide")
   hint:SetText(here and "Solo route active in Zul'Farrak." or "Enter Zul'Farrak solo to begin tracking.")
   refreshLights()
  end
  h:SetScript("OnShow",function() h.refresh() end)
  pick(8) attachOpen()
  do
   local page=block(h,180,54,504,375,.174,.121,.071)
   pages[10]=page
   page:Hide()
   title(page,16,16,440,"Community Upload")
   local status=caption(page,16,92,470,true)
   local note=caption(page,16,115,470,false)
   local summary
   local function cancel(self)
    self:ClearFocus()
    status:SetText(summary)
   end
   local function field(y)
    local b=CreateFrame("EditBox",nil,page)
    b:SetSize(464,30) b:SetPoint("TOPLEFT",16,-y)
    b:SetAutoFocus(false) b:SetFontObject("GameFontHighlightSmall") paint(b)
    b:SetMaxLetters(50000)
    b:SetScript("OnEscapePressed",cancel)
    b:SetScript("OnEnterPressed",cancel)
    b:SetScript("OnEditFocusLost",function() status:SetText(summary) end)
    b:SetScript("OnTextChanged",function(self,user)
     if user and self.original then self:SetText(self.original) self:HighlightText() end
    end)
    b:SetScript("OnMouseUp",function(self)
     if not self.ready then cancel(self) return end
     self:SetFocus() self:HighlightText()
     status:SetText("Selected  •  Press Ctrl+C to copy or Esc to cancel.")
    end)
    return b
   end
   local link,batch=field(165),field(240)
   local function fill(box,value,fallback)
    box:ClearFocus()
    box.original=value or fallback
    box:SetText(box.original)
    if value and box:GetText()~=value then
     box.original="Text did not fit. No partial copy available."
     box:SetText(box.original)
     value=nil
    end
    box.ready=value~=nil
    box:EnableMouse(box.ready)
   end
   local refresh
   local toggle=control(page,16,46,224,32,"Sharing off",function()
    local db=data()
    db.shareRuns=not db.shareRuns
    if not db.shareRuns then ZFV.clearShare(db) end
    refresh() h.refresh()
   end)
   local clear=control(page,252,46,228,32,"Clear pending data",function()
    ZFV.clearShare(data()) refresh()
    status:SetText("Cleared locally. Past submissions are unchanged.")
   end)
   caption(page,16,143,460,true):SetText("1   Copy the form link with Ctrl+C and open it in a browser.")
   caption(page,16,218,460,true):SetText("2   Select the run data and press Ctrl+C.")
   caption(page,16,293,460,true):SetText("3   Paste once in Google Forms. Review and submit there.")
   caption(page,16,320,465,false):SetText("Pasting shares the data with Google. Goldie sends nothing.")
   caption(page,16,342,465,false):SetText("No character name, chat, account or bag contents are included.")
   refresh=function()
    local d=data()
    local text,n,first,last,oversized=ZFV.shareText(d)
    toggle:SetText(d.shareRuns and "Sharing on" or "Sharing off")
    local pending=false
    for _,r in ipairs(d.history) do if r.share then pending=true break end end
    clear:SetShown(d.shareRuns and pending or false)
    summary=d.shareRuns and (n.." eligible runs   /   Only new solo clears qualify") or "Off   /   Personal history stays private"
    if n>0 and first and last and date then
     summary=string.format("%d runs  •  Zul'Farrak v1  •  %s – %s",n,date("%d %b %Y",first),date("%d %b %Y",last))
    end
    if oversized then summary="Batch too large. Nothing was copied or cleared." end
    status:SetText(summary)
    note:SetText("Route, class, spec, time, coins, sales, costs, net, run key and drops.")
    fill(link,d.shareRuns and ZFV.formURL or nil,d.shareRuns and "Form unavailable during testing" or "Sharing is off")
    fill(batch,n>0 and not oversized and text or nil,oversized and "Too large for a single form response." or "No eligible completed runs")
   end
   page:SetScript("OnHide",function() link:ClearFocus() batch:ClearFocus() status:SetText(summary) end)
   tabs[10]=control(rail,8,267,140,34,"Community Upload",function() pick(10) refresh() end)
  end
  local report=CreateFrame("Frame",nil,h)
  report:SetSize(506,132) report:SetPoint("CENTER") report:SetFrameLevel(h:GetFrameLevel()+10)
  report:EnableMouse(true) paint(report)
  caption(report,14,12,360,true):SetText("Report a bug on GitHub")
  caption(report,14,36,360,false):SetText("Press Ctrl+C to copy, then paste into your browser.")
  local box=CreateFrame("EditBox",nil,report)
  box:SetSize(478,26) box:SetPoint("TOPLEFT",14,-55)
  box:SetFontObject("GameFontHighlightSmall") box:SetAutoFocus(false)
  paint(box)
  local function closeReport() box:ClearFocus() report:Hide() end
  h.closeReport=closeReport
  Theme.symbol(report,"close",-8,5,"Close report",closeReport)
  box:SetScript("OnEscapePressed",closeReport)
  box:SetScript("OnEnterPressed",closeReport)
  box:SetScript("OnMouseUp",function() box:HighlightText() end)
  control(report,396,92,96,26,"Done",closeReport)
  h:HookScript("OnHide",closeReport)
  report:Hide()
  ZFV.dismissible(h)
  ZFV.dismissible(report)
  control(rail,8,329,140,34,"Report a bug",function()
   ZFV.stopTest()
   report:Show()
   box:SetText("https://github.com/majhealth/GoldieDaCoPilot/issues/new?template=bug_report.md")
   box:SetFocus() box:HighlightText()
  end)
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
  if event=="UI_SCALE_CHANGED" then layoutDetail() end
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
 local leaving=false
 local function compact()
  return not leaving and SoloGoldAtlasGuide and SoloGoldAtlasGuide:IsShown() and SoloGoldAtlasLog and not SoloGoldAtlasLog.fullUI and select(8,GetInstanceInfo())==209 and not IsInGroup()
 end
 -- Local notices only. Never change a target, binding or action.
 local alerts=CreateFrame("Frame")
 local casts={
  [11895]="Interrupt Healing Wave", [15982]="Interrupt Healing Wave",
  [12491]="Interrupt Healing Wave", [4971]="Destroy the healing ward",
  [11899]="Destroy the healing ward", [17843]="Interrupt Flash Heal",
  [8600]="Fevered Plague incoming", [3256]="Move away from Plague Cloud",
  [8376]="Earthgrab totem incoming", [15245]="Interrupt Shadow Bolt Volley",
  [11836]="Freeze Solid incoming", [12039]="Interrupt the heal", [8362]="Interrupt Renew"
 }
 local instant={
  [11899]="Destroy the healing ward", [11894]="Switch to the summoned adds", [11086]="Destroy Ward of Zum'rah",
  [11902]="Slam • Watch your landing", [11089]="Theka transformed • Watch scarabs",
  [8269]="Enrage active"
 }
 local function wardText(n)
  if issecretvalue and issecretvalue(n) then return end
  if n=="Ward of Zum'rah" then return "Destroy Ward of Zum'rah" end
  if n=="Greater Healing Ward" or n=="Greater Healing Totem" or n=="Healing Ward" then return "Destroy the healing ward" end
 end
 local shownAt={}
 local interruptUntil=0
 local activeCast,lastAnnounce
 local function cue()
  local panel=SoloGoldAtlasGuide
  if not compact() or not InCombatLockdown() or not UnitCastingInfo or not UnitCanAttack("player","target") or UnitIsDeadOrGhost("target") or UnitIsDeadOrGhost("player") then return end
  local cast,_,_,_,finish,_,guid,locked,id=UnitCastingInfo("target")
  if not cast or locked~=false or not finish or finish<=GetTime()*1000 then return end
  local line=casts[id]
  if not line or not line:find("^Interrupt") then return end
  local key=guid or (id..":"..finish)
  if key~=activeCast then
   activeCast=key
   if panel then panel.mechanic=line panel.mechanicUntil=finish/1000 end
   interruptUntil=finish/1000
   if lastAnnounce~=key then
    lastAnnounce=key
    ZFV.warn(line,finish/1000)
   end
   if live and run then run.stopCues=(run.stopCues or 0)+1 end
  end
  return true
 end
 local function clearCue()
  local panel=SoloGoldAtlasGuide
  if activeCast then
   if panel and panel.mechanicUntil==interruptUntil then panel.mechanicUntil=nil end
   ZFV.endCast()
   activeCast,interruptUntil=nil,0
  end
 end
 local ticker=CreateFrame("Frame")
 ticker:RegisterEvent("PLAYER_TARGET_CHANGED")
 ticker:SetScript("OnEvent",clearCue)
 local delay=0
 ticker:SetScript("OnUpdate",function(_,dt)
  delay=delay-dt
  if delay>0 then return end
  delay=.12
  local ok,on=pcall(cue)
  if not ok or not on then clearCue() end
 end)
 local function notify(unit,text,priority)
  local panel=SoloGoldAtlasGuide
  if not text or not compact() or not UnitCanAttack("player",unit) or UnitIsDeadOrGhost(unit) or UnitIsDeadOrGhost("player") then return end
  local now=GetTime()
  if activeCast and now<interruptUntil then return end
  if priority or text:find("^Interrupt") then interruptUntil=now+2.5
  elseif now<interruptUntil then return end
  if shownAt[text] and now-shownAt[text]<2 then return end
  shownAt[text]=now
  if panel then
   panel.mechanic="|cffffcc66"..text.."|r"
   panel.mechanicUntil=now+3
  end
  ZFV.warn(text)
  if live and run then
   run.notices=run.notices or {}
   run.notices[text]=(run.notices[text] or 0)+1
  end
 end
 local function watch(_,event,unit,_,spell)
  if not unit or not compact() or not InCombatLockdown() then return end
  if event=="NAME_PLATE_UNIT_ADDED" or event=="PLAYER_TARGET_CHANGED" then
   local n=UnitName(unit)
   local ward=wardText(n)
   if n=="Sandfury Slave" and SoloGoldAtlasGuide.chief and UnitAffectingCombat and UnitAffectingCombat(unit) then notify(unit,"Sandfury adds active")
   elseif ward then notify(unit,ward)
   elseif n=="Earthgrab Totem" then notify(unit,"Earthgrab totem active")
   elseif n=="Servant of Antu'sul" and UnitAffectingCombat and UnitAffectingCombat(unit) then notify(unit,"Switch to the summoned adds")
   elseif n=="Sul'lithuz Broodling" and UnitAffectingCombat and UnitAffectingCombat(unit) then notify(unit,"Clear the broodlings") end
  elseif spell then
   local msg=(event=="UNIT_SPELLCAST_START" and casts or instant)[spell]
   if msg and event=="UNIT_SPELLCAST_START" and (unit=="target" or (UnitIsUnit and UnitIsUnit(unit,"target"))) then
    local ok,on=pcall(cue)
    if ok and on then return end
    end
   local priority=msg and msg:find("^Interrupt")
   if UnitCastingInfo and priority then msg=msg:sub(11).." incoming" end
   notify(unit,msg,priority)
  end
 end
 alerts:RegisterEvent("UNIT_SPELLCAST_START")
 alerts:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
 alerts:RegisterEvent("NAME_PLATE_UNIT_ADDED")
 alerts:RegisterEvent("PLAYER_TARGET_CHANGED")
 alerts:SetScript("OnEvent",function(self,event,unit,...)
  if event=="PLAYER_TARGET_CHANGED" then unit="target" end
  if not SoloGoldAtlasLog or SoloGoldAtlasLog.fullUI then return end
  pcall(watch,self,event,unit,...)
 end)
 -- A ward can outlive its cast notice. Recheck only the visible live plates.
 local function visibleThreats()
  if UnitIsDeadOrGhost("player") then return end
  local servants,brood,slave,ward=0,0,nil,nil
  local example
  for i=1,40 do
   local unit="nameplate"..i
   if UnitExists(unit) and UnitCanAttack("player",unit) and not UnitIsDeadOrGhost(unit) then
    local n=UnitName(unit)
    if not (issecretvalue and issecretvalue(n)) then
     local text=wardText(n)
     if text then
      ward=ward or {unit,text}
     elseif UnitAffectingCombat and UnitAffectingCombat(unit) then
      if n=="Sandfury Slave" and (SoloGoldAtlasGuide.chief or SoloGoldAtlasGuide.cleanup) then slave=unit
      elseif n=="Servant of Antu'sul" then servants=servants+1 example=unit
      elseif n=="Sul'lithuz Broodling" then brood=brood+1 example=unit end
     end
    end
   end
  end
  local unit,key
  if ward then unit,key=ward[1],ward[2]
  elseif servants>=2 then unit,key=example,"Multiple servants • Clear the adds"
  elseif servants>0 and brood>0 then unit,key=example,"Servant and broodlings • Clear the adds"
  elseif servants>0 then unit,key=example,"Switch to the summoned adds"
  elseif brood>0 then unit,key=example,"Clear the broodlings"
  elseif slave then unit,key=slave,"Sandfury adds active" end
  if key and (not shownAt[key] or GetTime()-shownAt[key]>=5) then notify(unit,key) end
 end
 local nextCheck=0
 alerts:SetScript("OnUpdate",function(_,dt)
  nextCheck=nextCheck-dt
  if nextCheck>0 then return end
  nextCheck=.6
  if not InCombatLockdown() or not compact() then return end
  if GetTime()<interruptUntil then return end
  pcall(visibleThreats)
 end)
 local hooked
 SoloGoldAtlasLayout=function()
  local g=SoloGoldAtlasGuide
  if g and g~=hooked and g.HookScript then
   hooked=g
   g:HookScript("OnHide",SoloGoldAtlasLayout)
  end
  if not compact() then
   clearCue()
   if not SoloGoldAtlasWarning.test then ZFV.clearNotice() end
  end
 end
 for _,ev in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD","GROUP_ROSTER_UPDATE","ZONE_CHANGED_NEW_AREA"}) do w:RegisterEvent(ev) end
 w:SetScript("OnEvent",function(_,ev)
  if ev=="PLAYER_LEAVING_WORLD" then leaving=true
  elseif ev=="PLAYER_ENTERING_WORLD" then leaving=false end
  SoloGoldAtlasLayout()
 end)
end
