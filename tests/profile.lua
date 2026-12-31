event("PLAYER_ENTERING_WORLD")
check(binding=="F6" and bound=="ZFSoloKeyTile1","binding")
check(diagnostics().Plan==spec,"spec")
local function refresh()event("SPELLS_CHANGED")end
local function damage()return tile(1).attr.zffight:gsub(", ",",") end
local function hasSpell(n,s) return has(macro(n),s) end
local function eligible(k)return k~="WARRIOR" and k~="ROGUE" end
local function item(s)return ({["Healing potion"]="item:3928",Healthstone="item:9421"})[s] or s end
local function checkStock()
 local before=ZFSoloLog.fight.items
 ZFSoloLog.fight.items={} refresh()
 for i=1,5 do check(not hasSpell(i,"item:"),"unapproved item on tile "..i) end
 ZFSoloLog.fight.items=before
 local bag=stock stock={[9240]=1} event("BAG_UPDATE_DELAYED")
 for i=1,5 do check(not hasSpell(i,"item:"),"missing item on tile "..i) end
 stock=bag refresh()
end
local d=diagnostics()
check(d.Plan==spec and d.Sustain==sustain,"effective sustain "..tostring(d.Sustain))
check(hasSpell(2,item(sustain)),"sustain target")
check(hasSpell(3,item(rescue)),"rescue action "..macro(3))
check(hasSpell(4,"item:13443")==eligible(cls),"mana eligibility")
ZFSoloGuide.incomplete=true
check(ZFSoloGuide.packCue(0,0,false)=="Check pack","unknown pack called single")
ZFSoloGuide.incomplete=false
if cls=="DRUID" and index<=2 then check(not hasSpell(3,"/cast Barkskin"),"rescue lost to GCD") end
check(has(tile(1).notice:GetText(),"alone will not heal"),"missing recovery warning")
local baseline=damage()
if cls=="DRUID" then
 check(has(baseline,"[@mouseover,combat,harm,nodead] reset=4 Moonfire,Insect Swarm")== (index==1),"paired Balance hover")
 check(#tile(1).attr.zffight<=255,"secure macro length")
end
check(has(baseline,chain),"sequence "..baseline)
check(has(baseline,"[harm,nodead]"),"target conditions")
check((pack=="-" and macro(5)=="") or (pack~="-" and hasSpell(5,pack)),"pack "..macro(5))
for i=1,5 do
 local s=macro(i)
 if s~="" then
  check(#s<=255 and has(s,"/stopmacro [channeling]"),"guard or length "..i)
  check(not has(s,"/stopcasting") and not has(s,"/target ") and not has(s,"/targetexact"),"retarget or interrupt")
 end
end
local start=tile(1).attr.zfpull
if cls=="DRUID" and index<=2 then
 check(has(start,"[harm,nodead] Wrath") and not has(start,"Moonfire"),"double Moonfire opener")
 check(has(tile(3).message:GetText(),"Stand still"),"missing cast warning")
end
if prep=="-" then check(start==tile(1).attr.zffight,"unexpected opener")
else
 local offset=1
 for s in prep:gmatch("[^,]+") do
  local a,b=start:find(s,offset,true)
  check(a,"missing opener "..s) offset=b+1
 end
end
combat=true
tick(low,1) check(tile(3).bg.color[1]==.76,"emergency priority")
tick(high,100) check(tile(2).bg.color[1]==.02,"sustain threshold")
tick(high+1,100) check(tile(1).bg.color[1]==.02,"attack threshold")
ZFSoloGuide.packCue(4,0,false)
tick(100,100)
if pack~="-" then check(tile(5).bg.color[1]==.02,"pack highlight") end
tick(low,1) check(tile(3).bg.color[1]==.76,"critical during pack")
event("BAG_UPDATE_DELAYED") check(damage()==baseline,"binding changed during combat")
combat=false event("PLAYER_REGEN_ENABLED")
checkStock()
-- Resource pressure while a pack is active must not overwrite emergency priority.
local function status()return ZFSoloGuide.resourceText.text end
local function green(i)return tile(i).bg.color[1]==.02 end
local function blue(i)return tile(i).bg.color[3]==.68 end
local function resetCosts()now=now+1 end
local form=tile(1).returnSpell
ZFSoloGuide.packCue(1,0,false)
combat=true tick(100,100)
check(has(status(),kind==1 and "Rage" or kind==3 and "Energy" or "Mana"),"pool "..tostring(status()))
if kind==3 then
 for _,cp in ipairs({0,1,5}) do points=cp tick(100,100) check(has(status(),"CP "..cp),"combo count") end
 energy=9 tick(100,100) check(not green(1) and has(status(),"Pool"),"energy floor")
 energy=10 tick(100,100) check(green(1),"minimum vs optional energy") energy=100
elseif kind==1 then
 rage=0 tick(100,100) check(not green(1) and has(status(),"Pool"),"rage starvation")
 rage=10 tick(100,100) check(green(1)==(cls~="DRUID"),"rage recovery reserve") rage=100
else
 tick(100,1) check(blue(4),"low mana")
 tick(low,1) check(tile(3).bg.color[1]==.76,"rescue below mana floor")
 tick(100,100) check(green(1),"adequate mana")
end
if form then
 tile(1).attr["state-zfphase"]="unshifted"
 local reserve=(cls=="DRUID" and index==4) and 0 or 25
 tick(100,29+reserve)
 check(has(status(),"Hold form") and not green(1),"shift reserve "..status())
 tick(100,30+reserve)
 check(has(status(),"Shift 30") and green(1),"shift boundary "..status())
 tick(low,1) check(tile(3).bg.color[1]==.76,"emergency despite shift cost")
 tile(1).attr["state-zfphase"]="fight"
end
if cls=="DRUID" and index==1 then
 tick(high,44) check(has(status(),"Heal first") and green(2),"return mana after sustain")
 tick(high,45) check(not has(status(),"Heal first") and green(2),"exact sustain plus return")
 tick(100,64) check(not green(1),"damage reserve")
 tick(100,65) check(green(1),"damage boundary")
end
if kind==0 then
 customCost=95 resetCosts() tick(100,90)
 check(not green(1) and has(status(),"Conserve"),"temporary high cost")
 customCost=nil resetCosts()
end
hiddenPower=true tick(100,100) check(has(status(),"unavailable"),"hidden power")
tick(low,1) check(tile(3).bg.color[1]==.76,"critical even if resource hidden")
hiddenPower=false
do
 local oldPower,oldSecret=UnitPower,issecretvalue
 local restricted={}
 UnitPower=function(_,k) if k==kind then return restricted end return oldPower(_,k) end
 issecretvalue=function(value) return value==restricted end
 local label=ZFSoloGuide.resourceText
 local prior=label.SetFormattedText
 label.SetFormattedText=function(self,fmt,value)
  if value==restricted then self.text=fmt end
 end
 tick(100,100)
 check(has(status(),kind==0 and "Reserve " or "Pool "),"restricted resource budget")
 if kind==3 then check(has(status(),"CP %d"),"restricted combo display") end
 tick(low,1) check(tile(3).bg.color[1]==.76,"restricted pool must preserve rescue")
 label.SetFormattedText=prior UnitPower=oldPower issecretvalue=oldSecret
end
hiddenCost=true resetCosts() tick(low,1)
check(tile(3).bg.color[1]==.76 and has(status(),"unavailable"),"hidden cost and critical")
hiddenCost=false missingCost=true resetCosts() tick(100,100)
check(has(status(),"Check spell costs"),"missing cost")
missingCost=false resetCosts() tick(100,100)
check(green(1),"cost query recovery")
if rescue=="Healing potion" or rescue=="Healthstone" then
 local id=rescue=="Healing potion" and 3928 or 9421
 local old=stock[id] stock[id]=0 tick(low,100)
 check(has(status(),"Empty") and tile(3).bg.color[1]~=.76,"consumed recovery still recommended")
 stock[id]=old tick(100,100)
end
if eligible(cls) then
 stock[13443]=0 tick(100,1) check(not blue(4),"depleted mana item")
 stock[13443]=3 tick(100,100)
end
if cls=="DRUID" and (index==3 or index==4) then
 tick(100,28) check(has(status(),"Save mana"),"hidden druid mana while shifted")
 tick(100,100)
end
if pack~="-" then
 ZFSoloGuide.packCue(4,0,false)
 if kind==0 then
  expensive=pack resetCosts() tick(100,75) check(not green(5),"expensive pack")
  expensive=nil resetCosts()
 else
  rage=0 energy=0 tick(100,100) check(not green(5),"starved pack")
  rage=100 energy=100
 end
 ZFSoloGuide.packCue(1,0,false) tick(100,100)
end
combat=false
-- A different build of the same spec must replace cached costs without changing the chain.
local function inspectCosts()
 local saved=print local output={}
 print=function(k,v)output[k]=v end
 SlashCmdList.ZFSOLOCOSTS()
 print=saved
 return output
end
local lead=chain:match("[^,]+")
local normal=inspectCosts()
check(has(normal[lead],"   10 "),"client full mana / minimum physical cost")
discount=.5 event("TRAIT_CONFIG_UPDATED")
local reduced=inspectCosts()
check(has(reduced[lead],"   5 ") and damage()==baseline,"talent cost refresh")
if cls=="DRUID" and index==1 then
 check(has(reduced["Moonkin Form"],"15 mana") and has(reduced["Healing Touch"],"12 mana"),"discounted shift and heal")
elseif cls=="DRUID" and index==2 then
 check(has(reduced.Rejuvenation,"7 mana") and has(reduced.Regrowth,"12 mana"),"restoration talents")
end
group=2 discount=.8 event("PLAYER_TALENT_UPDATE")
if spec=="Feral Bear" then
 check(diagnostics().Plan=="Feral Cat","Bear choice leaked across groups")
 ZFSoloLog.fight.slots[2]=4 event("PLAYER_TALENT_UPDATE")
 check(diagnostics().Plan=="Feral Bear","second Bear build assignment")
end
check(has(inspectCosts()[lead],"   8 "),"loadout cost")
group=1 discount=nil event("PLAYER_TALENT_UPDATE")
check(inspectCosts()[lead]==normal[lead],"restored talent costs")
local id=1 for j,s in ipairs(book) do if s==lead then id=j break end end
do
 local base=C_Spell.GetSpellPowerCost
 local hidden={}
 local previous=issecretvalue
 issecretvalue=function(v)return v==hidden end
 C_Spell.GetOverrideSpell=function(n) if n==id then return 800001 end end
 local row={type=kind,cost=7,minCost=7}
 C_Spell.GetSpellPowerCost=function(n)
  if n==800001 then return {row} end
  return base(n)
 end
 check(has(inspectCosts()[lead],"#800001   7 "),"effective variant")
 row.costPerSec=2
 check(has(inspectCosts()[lead],"unavailable"),"channel budget")
 row.costPerSec=nil row.requiredAuraID=8 row.hasRequiredAura=hidden
 check(has(inspectCosts()[lead],"unavailable"),"hidden aura")
 row.hasRequiredAura=true
 check(has(inspectCosts()[lead],"   7 "),"active aura")
 row.minCost=hidden row.cost=hidden
 check(has(inspectCosts()[lead],"unavailable"),"hidden amount")
 C_Spell.GetOverrideSpell=nil C_Spell.GetSpellPowerCost=base issecretvalue=previous
end
local info=C_Spell.GetSpellInfo
C_Spell.GetSpellInfo=function(s)if s==lead then return {spellID=id} else return info(s) end end
table.insert(book,lead) refresh()
check(has(inspectCosts()[lead],"#"..id.." "),"duplicate rank selected wrong spell")
table.remove(book) C_Spell.GetSpellInfo=info refresh()
if form then
 combat=true tile(1).attr["state-zfphase"]="unshifted"
 tick(100,28) check(not green(1),"base shift veto")
 discount=.5 event("UNIT_AURA") tick(100,28) check(green(1),"live modifier refresh")
 discount=nil event("UNIT_AURA") tick(100,28) check(not green(1),"modifier removed")
 tile(1).attr["state-zfphase"]="fight" combat=false
end
freeCast=true event("UNIT_AURA")
check(has(inspectCosts()[lead],"0 mana/rage/energy reported"),"zero cost modifier")
freeCast=nil event("UNIT_AURA")
if prep~="-" then
 tile(1).attr["state-zfphase"]="pull" tick(100,1)
 check(tile(1).txt.text=="Wait","low prep mana")
 tick(100,100) check(tile(1).txt.text=="F6","prep restored")
 tile(1).attr["state-zfphase"]="fight"
end
if cls=="DRUID" then
 if index==1 then
  blocked["Starfire"]=true refresh() check(not has(damage(),"Starfire") and has(damage(),"Wrath"),"missing Starfire")
 elseif index==2 then
  table.insert(book,"Insect Swarm") refresh() check(not has(damage(),"Insect Swarm"),"Resto inherited Balance talent")
 elseif index==3 then
  blocked.Claw=true refresh() check(not has(damage(),"Ferocious Bite") and not has(damage(),"Wrath"),"finisher without builder or caster fallback in Cat")
 else
  blocked["Dire Bear Form"]=true refresh() check(has(tile(1).attr.zfreturn,"!Bear Form"),"rank fallback")
  check(hasSpell(5,"[harm,nodead] Swipe"),"bear pack targeting")
 end
elseif cls=="ROGUE" then
 if index==1 then check(hasSpell(5,"Blade Flurry"),"cleave missing") end
 if index==2 then
  gear[17]=44 event("PLAYER_EQUIPMENT_CHANGED")
  check(not has(damage(),"Mutilate") and has(damage(),"Sinister Strike"),"non-dagger fallback")
  gear[17]=43
 end
 if index==3 then check(not has(baseline,"Slice and Dice") and not hasSpell(3,"Vanish"),"stealth/reset") end
 blocked["Sinister Strike"]=true blocked.Mutilate=true refresh()
 check(not has(damage(),"Eviscerate") and not has(damage(),"Slice and Dice"),"finisher without builder")
elseif cls=="MAGE" then
 check(not hasSpell(3,"cancelaura"),"immunity cancellation")
 if index==1 then blocked.Blizzard=true refresh() check(hasSpell(5,"Arcane Explosion"),"missing Blizzard fallback")
 elseif index==2 then blocked["Arcane Blast"]=true refresh() check(has(damage(),"Arcane Missiles"),"missing Blast")
 else blocked.Fireball=true refresh() check(has(damage(),"Frostbolt"),"missing Fireball") end
elseif cls=="HUNTER" then
 check(has(baseline,"/petattack [harm,nodead]"),"pet action")
 check(not hasSpell(2,"Mend Pet") and not hasSpell(3,"Feign Death"),"unsafe player recovery")
 if index<3 then
  check(has(baseline,"!Auto Shot") and hasSpell(5,"[harm,nodead] Multi-Shot"),"bow toggle")
  blocked["Multi-Shot"]=true refresh() check(hasSpell(5,"[@player] Volley"),"Volley ground")
  if index==2 then blocked["Aimed Shot"]=true refresh() check(not has(damage(),"Aimed Shot"),"aimed unavailable") end
 else
  check(not has(baseline,"Auto Shot") and has(baseline,"/startattack"),"melee stance")
  blocked["Raptor Strike"]=true blocked["Strider Kick"]=true refresh()
  check(not has(damage(),"Arcane Shot"),"melee ranged fallback")
 end
elseif cls=="PRIEST" then
 check(hasSpell(3,"[@player] Flash Heal"),"Flash Heal self")
 if index==1 then
  check(not hasSpell(2,"cancelaura") and hasSpell(3,"/cancelaura Shadowform"),"form loss")
  blocked["Shadow Word: Pain"]=true blocked["Mind Blast"]=true blocked["Mind Flay"]=true refresh()
  check(not has(damage(),"Smite"),"holy fallback in Shadowform")
 elseif index==2 then check(hasSpell(2,"[@player] Power Word: Shield"),"self shield")
 else blocked["Holy Fire"]=true refresh() check(has(damage(),"Smite"),"Holy Fire missing") end
elseif cls=="SHAMAN" then
 check(hasSpell(5,"[harm,nodead] Chain Lightning"),"chain target")
 check(has(baseline,"/startattack")== (index==2),"melee engagement")
 blocked[index==2 and "Stormstrike" or "Flame Shock"]=true refresh()
 check(has(damage(),index==2 and "Earth Shock" or "Lightning Bolt"),"fallback")
elseif cls=="PALADIN" then
 check(hasSpell(2,"[@player] Flash of Light") and hasSpell(3,"Divine Shield"),"shield and light")
 if index==2 then gear[17]=44 event("PLAYER_EQUIPMENT_CHANGED") check(not has(tile(1).attr.zfpull,"Holy Shield"),"shieldless prep")
 elseif index==3 then blocked["Holy Shock"]=true refresh() check(not has(damage(),"Holy Shock"),"Holy Shock missing")
 else blocked.Judgement=true refresh() check(has(damage(),"Holy Strike"),"missing Judgement") end
elseif cls=="WARRIOR" then
 check(has(baseline,"/startattack"),"auto melee")
 if index==3 then
  gear[17]=44 event("PLAYER_EQUIPMENT_CHANGED")
  check(not has(damage(),"Shield Slam") and not hasSpell(3,"Shield Wall"),"shield removed")
 else
  check(not hasSpell(2,"Shield Wall"),"shieldless warrior fallback")
  blocked[chain]=true refresh() check(has(damage(),"!Heroic Strike"),"queued attack toggle")
 end
elseif cls=="WARLOCK" then
 check(hasSpell(2,"[harm,nodead]") and not hasSpell(2,"[@player]"),"drain target")
 check(hasSpell(5,"[@player] Rain of Fire") and not has(baseline,"Life Tap"),"ground/health safety")
 if index==1 then blocked.Wrack=true refresh() check(has(damage(),"Shadow Bolt"),"missing filler")
 elseif index==2 then check(not has(baseline,"/petattack"),"unwanted pet pull")
 else blocked.Immolate=true refresh() check(not has(damage(),"Conflagrate"),"missing Immolate") end
end
blocked={} gear[17]=shield and 42 or 43 refresh() check(damage()==baseline,"recovery after spell or gear change")
grouped=true event("GROUP_ROSTER_UPDATE") check(not binding and not tile(1).visible,"group override")
grouped=false zone=1 event("ZONE_CHANGED_NEW_AREA") check(not binding,"outside instance")
zone=209 conflict=true refresh() check(not binding,"binding collision")
conflict=false refresh() check(binding=="F6" and damage()==baseline,"solo re-entry")

-- Real setup for both fixed schedules. Keep the original control suite above.
do
 local cvar={autoSelfCast="1",autoUnshift="1"}
 C_CVar={GetCVar=function(k)return cvar[k]end}
 local prefs=ZFSoloLog.fight
 local function schedule(s)
  local saved=print print=function()end
  SlashCmdList.ZFSOLOSEQ(s)
  print=saved
 end
 local expected=({DRUID={"Rejuvenation","Rejuvenation"},PRIEST={[2]="Renew",[3]="Renew"},
  SHAMAN={"Lesser Healing Wave","Lesser Healing Wave","Lesser Healing Wave"},
  PALADIN={"Flash of Light","Flash of Light","Flash of Light"},
  WARLOCK={"Drain Life","Drain Life","Drain Life"}})[cls]
 local heal=expected and expected[index]
 prefs.sequence=nil refresh()
 local steady=damage()
 for route=1,9 do
  ZFSoloGuide.routeStage=route refresh()
  if route==3 and cls=="DRUID" and index<=2 then
   check(has(tile(1).attr.zfpick,"/targetexact Ward of Zum'rah") and has(damage(),"Rejuvenation"),"graveyard priority")
  elseif cls=="DRUID" and index==1 then
   check(has(damage(),"Moonfire,Insect Swarm,Wrath,Starfire,Starfire,Wrath,"..(route==1 and "Wrath,Wrath," or "").."Rejuvenation"),"route "..route)
   if route==1 then
    local entrance=damage()
    ZFSoloGuide.cavePull=true refresh()
    check(has(damage(),"/stopmacro [channeling]\n/castsequence [@player,combat] reset=combat Hurricane,null"),"one cave channel")
    check(#tile(1).attr.zffight<=255 and not has(damage(),"@mouseover") and has(damage(),"Starfire,Starfire,Moonfire,Rejuvenation"),"cave actions")
    check(not has(tile(1).attr.zfpull,"Hurricane") and not has(tile(1).attr.zfreturn,"Hurricane"),"early AoE")
    blocked.Hurricane=true refresh() check(not has(damage(),"Hurricane"),"untrained AoE")
    blocked.Hurricane=nil ZFSoloGuide.cavePull=false refresh()
    check(damage()==entrance,"disarm cave")

    ZFSoloGuide.onAntu=true
    check(has(ZFSoloGuide.packCue(4,3,false),"Hurricane"),"pack overrides boss")
    check(has(ZFSoloGuide.packCue(4,3,true),"priority"),"healing ward")
    ZFSoloGuide.onAntu=false
   end
  else check(damage()==steady,"Balance routing leaked") end
 end
 for _,choice in ipairs({"steady","guard"}) do
  prefs.sequence=choice ZFSoloGuide.routeStage=1 ZFSoloGuide.cavePull=false refresh()
  local original=damage()
  local rescueBody=ZFSoloSHIFTKey and ZFSoloSHIFTKey.attr.macrotext
  ZFSoloGuide.cavePull=true refresh()
  do
   local b=tile(1)
   local a=b.attr
   check(a.zfpick and a.zfseek and #a.zfpick<=255 and #a.zfseek<=255,"priority budget")
   check(has(a.zfpick,"/targetexact Greater Healing Ward") and has(a.zfpick,"/targetexact Servant of Antu'sul"),"named targeting")
   check(has(a.zfpick,"/stopmacro [channeling][nocombat]") and has(a.zfseek,"/stopmacro [channeling][nocombat]"),"guard targeting")
   -- Model only the target commands, assuming absent names leave the target alone.
   local ward,servant,boss="Greater Healing Ward","Servant of Antu'sul","Antu'sul"
   local function aim(body,current,units,channel,pull)
    local previous
    for line in body:gmatch("[^\n]+") do
     local cmd,arg=line:match("^/(%a+)%s*(.*)")
     local condition=arg:match("^%[.-%]")
     local applies=not condition or (has(arg,"[dead]") and units[current]=="dead") or (has(arg,"[noexists]") and not current)
     if cmd=="stopmacro" and ((channel and has(arg,"[channeling]")) or (pull and has(arg,"[nocombat]"))) then break end
     if applies then
      local name=arg:gsub("^%[.-%] ","")
      if cmd=="targetexact" and units[name] then previous,current=current,name
      elseif cmd=="targetlasttarget" then current=previous
      elseif cmd=="cleartarget" then current=nil
      elseif cmd=="targetenemy" then current="nearest" end
     end
    end
    return current
   end
   local units={[ward]=true,[servant]=true,[boss]=true}
   check(aim(a.zfpick,boss,units)==ward and aim(a.zfseek,nil,units)==ward,"live ward first")
   check(aim(a.zfpick,boss,units,true)==boss and aim(a.zfseek,nil,units,false,true)==nil,"no channel or pull retarget")
   units[ward]="dead"
   check(aim(a.zfpick,boss,units)==servant and aim(a.zfseek,ward,units)==servant,"skip dead ward")
   units[servant]="dead"
   check(aim(a.zfpick,boss,units)==boss and aim(a.zfseek,servant,units)==boss,"skip dead servant")
   check(aim(a.zfseek,nil,{})=="nearest","replacement fallback")
   local driver=assert(loadstring("return function(self,newstate) "..a["_onstate-zfphase"].." end"))()
   local function state(s) a["state-zfphase"]=s driver(b,s) end
   local function tap() b:testClick("LeftButton",true) b:testClick("LeftButton",false) return a.macrotext end
   state("seek") check(tap()==a.zfseek and not has(a.zfseek,"/cast"),"target loss")
   state("fight") check(tap()==a.zffight and tap()==a.zfpick and tap()==a.zffight,"priority cadence")
   state("unshifted") tap() check(tap()==(a.zfform and a.zfreturn or a.zfpick),"form protection")
   state("pull") check(tap()==a.zfpull,"no auto pull")
   if cls=="DRUID" and index==1 then
    state("ready")
    check(has(tap(),"Rejuvenation") and has(a.macrotext,"Moonkin Form") and not has(a.macrotext,"Wrath") and not has(a.macrotext,"targetenemy"),"safe prep")
   end
   state("fight")
   prefs.targetMode="off" refresh() check(not a.zfpick and not a.zfseek,"manual targeting")
   prefs.targetMode="replace" refresh() check(not a.zfpick and has(a.zfseek,"/targetenemy"),"replace")
   prefs.targetMode=nil refresh()
  end
  local body=damage()
  check(#tile(1).attr.zffight<=255 and has(body,"/stopmacro [channeling]"),"cave guard "..choice)
  check(not rescueBody or ZFSoloSHIFTKey.attr.macrotext==rescueBody,"rescue changed")
  if pack=="-" then
   check(body==original,"no pack fallback")
  else
   check(has(body,pack..",null"),"missing cave "..choice.." "..pack.." "..body)
   check(has(ZFSoloGuide.packCue(3,1,false),pack) and not has(ZFSoloGuide.packCue(2,1,false),pack),"count switch")
   check(has(ZFSoloGuide.packCue(4,1,true),"priority"),"priority lost to pack")
   if heal then check(has(body,heal),"pack displaced sustain") end
   blocked[pack]=true refresh() check(not has(damage(),pack..",null"),"untrained pack action")
   blocked[pack]=nil
  end
  if cls=="DRUID" and index==1 and choice=="steady" then
   check(has(original,"Wrath,Wrath,Wrath,Rejuvenation"),"entrance pacing")
   original=original:gsub("Wrath,Wrath,Wrath,Rejuvenation","Wrath,Rejuvenation")
  end
  ZFSoloGuide.routeStage=2 refresh() check(damage()==original,"cave leaked")
  ZFSoloGuide.cavePull=false
 end
 prefs.sequence=nil
 ZFSoloGuide.routeStage=nil refresh()
 -- The emergency builder must work with both full and partial spellbooks.
 do
  local additions={
   WARRIOR={"Defensive Stance","Disarm","Enraged Regeneration"},
   WARLOCK={"Shadow Ward"},HUNTER={"Deterrence"},MAGE={"Ice Barrier","Ice Block"},
   SHAMAN={"Nature's Swiftness"},ROGUE={"Sprint"},DRUID={"Nature's Swiftness"}
  }
  local original=#book
  for _,name in ipairs(additions[cls] or {}) do
   local found=false
   for _,s in ipairs(book) do if s==name then found=true end end
   if not found then book[#book+1]=name end
  end
  refresh()
  local pair=({
   DRUID=index==4 and {"Frenzied Regeneration","Barkskin"} or {"Regrowth","Rejuvenation"},
   ROGUE={"Vanish","Evasion"},MAGE={"Ice Barrier","Ice Block"},
   PRIEST={"Power Word: Shield","Flash Heal"},HUNTER={"Feign Death","Deterrence"},
   WARRIOR=index==3 and {"Last Stand","Shield Wall"} or {"Disarm","Enraged Regeneration"},
   SHAMAN={"Nature's Swiftness",index==3 and "Healing Wave" or "Lesser Healing Wave"},
   PALADIN={"Divine Shield","Flash of Light"},WARLOCK={"Shadow Ward","Drain Life"}
  })[cls]
  check(boundKeys["SHIFT-F6"]=="ZFSoloSHIFTKey","missing emergency binding")
  local body=ZFSoloSHIFTKey.attr.macrotext
  check(#body<=255 and has(body,"/stopmacro [channeling]") and not has(body,"/stopcasting") and not has(body,"/use "),"unsafe key")
  check(has(body,pair[1]) and has(body,pair[2]) and body:find(pair[1],1,true)<body:find(pair[2],1,true),"order "..body)
  if cls=="DRUID" and index==4 then check(not has(body,"cancelform"),"bear dropped armor") end
  if cls=="WARRIOR" and index~=3 then check(not has(body,"Shield Wall"),"shieldless wall") end
  local function success(name)
   for id,s in ipairs(book) do
    if s==name then ZFSoloRescueEvents.scripts.OnEvent(nil,nil,"player",nil,id) return end
   end
   error(name)
  end
  combat=true
  local available=pair[2]
  C_Spell.GetSpellCooldown=function(id)
   return {startTime=now,duration=book[id]==available and 1.5 or 60}
  end
  tick(10,100)
  check(showing("SHIFT + F6"),"one cooling spell hid chain")
  ZFSoloSHIFTKey.scripts.PreClick()
  success(pair[2]) tick(10,100)
  if cls=="MAGE" then
   check(showing("Ice Block") and not showing("Resume rotation"),"immunity broken")
   now=now+11
  else
   check(not showing("Resume rotation"),"early release")
   tick(95,100) check(showing("Resume rotation"),"later spell ignored")
  end
  available=nil
  C_Item.GetItemCooldown=function()return now,120 end
  tick(10,100)
  check(showing("Defenses on cooldown") and not showing("SHIFT + F6"),"exhaustion")
  if cls=="ROGUE" or cls=="HUNTER" then
   ZFSoloSHIFTKey.scripts.PreClick() success(pair[1]) tick(95,100)
   check(showing("Hold attacks") and not showing("Resume rotation"),"escape broken")
  end
  combat=false C_Spell.GetSpellCooldown=nil C_Item.GetItemCooldown=nil
  blocked[pair[1]]=true refresh()
  check(not has(ZFSoloSHIFTKey.attr.macrotext,pair[1]) and has(ZFSoloSHIFTKey.attr.macrotext,pair[2]),"untrained spell retained")
  blocked[pair[1]]=nil
  while #book>original do table.remove(book) end
  refresh()
 end
 do
  local macro,picked,created=nil,nil,0
  GetMacroIndexByName=function() return macro and 121 or 0 end
  GetMacroBody=function() return macro end
  CreateMacro=function(name,icon,body,char) assert(char and name=="ZF Solo") created=created+1 macro=body return 121 end
  PickupMacro=function(id) picked=id end
  local function bar(arg)
   local old=print print=function()end SlashCmdList.ZFSOLOBAR(arg) print=old
  end
  cvar.ActionButtonUseKeyDown="1"
  bar("") bar("")
  check(created==1 and picked==121 and has(macro,"[nomod] ZFSoloKeyTile1 LeftButton 1"),"bar create or reuse")
  check(has(macro,"[mod:shift] ZFSoloSHIFTKey") and has(macro,"[mod:ctrl,nomod:shift] ZFSoloCTRLKey"),"modifier dispatch")
  macro="private" picked=nil bar("") check(not picked and macro=="private","macro collision")
  grouped=true refresh()
  check(not tile(1).attr.type and ZFSoloCTRLKey.attr.macrotext=="/stopmacro","bar disabled outside solo")
  grouped=false refresh()
  ZFSoloGuide.targetLabel="Ward > Servant" ZFSoloGuide.wardSeen="Greater Healing Ward"
  combat=true tick(95,100)
  check(showing("F6    /    Find ward"),"bar priority prompt")
  ZFSoloGuide.wardSelected=true tick(95,100)
  check(showing("Finish ward"),"ward confirmation")
  tick(10,100) check(not showing("Finish ward"),"emergency takes precedence")
  combat=false
  ActionButton2={IsVisible=function()return true end,action=2}
  GetBindingKey=function(k) if k=="ACTIONBUTTON2" then return "2" end end
  GetActionInfo=function(slot) if slot==2 then return "macro",121 end end
  ZFSoloGuide.wardSelected=false macro=nil bar("")
  ZFSoloGuide.wardSeen="Greater Healing Ward" ZFSoloGuide.targetLabel="Ward > Servant"
  combat=true tick(95,100) check(showing("2    /    Find ward"),"slot detection")
  combat=false
  EABButton62=CreateFrame("Button")
  EABButton62.IsVisible=function()return true end
  EABButton62:SetAttribute("action",62)
  GetActionInfo=function(slot) if slot==62 then return "macro",121 end end
  macro=macro.."\n"
  refresh()
  check(ZFSoloBarControl.visible and ZFSoloBarControl.slot==62,"Ellesmere slot")
  check(ZFSoloBarControl.attr.type=="macro" and ZFSoloBarControl.attr.macrotext==tile(1).attr.macrotext and ZFSoloBarControl.attr["shift-macrotext1"]==ZFSoloSHIFTKey.attr.macrotext and ZFSoloBarControl.attr["ctrl-macrotext1"]~=nil,"bar destinations")
  EABButton62:SetAttribute("action",63) refresh()
  check(not ZFSoloBarControl.visible,"unrelated slot covered")
  EABButton62=nil
  ActionButton2=nil
  combat=false ZFSoloGuide.wardSelected=false ZFSoloGuide.wardSeen=nil
  macro=nil cvar.ActionButtonUseKeyDown="0" bar("")
  check(not has(macro,"LeftButton 1"),"key up dispatch")
  bar("off")
 end
 if cls=="DRUID" and index<=2 then
  combat=true tick(20,100)
  check(showing("SHIFT + F6"),"missing emergency")
  tick(20,1) check(showing("Low mana") and showing("SHIFT + F6"),"mana and rescue coexist")
  tick(20,100) check(not showing("Low mana"),"mana warning cleared")
  ZFSoloSHIFTKey.scripts.PreClick()
  tick(95,100) check(not showing("Resume rotation"),"failed cast confirmed")
  for id,s in ipairs(book) do if s=="Regrowth" then ZFSoloRescueEvents.scripts.OnEvent(nil,nil,"player",nil,id) break end end
  tick(20,100) check(showing("SHIFT + F6") and not showing("Resume rotation"),"early resume")
  tick(95,100) check(showing("Resume rotation"),"missing confirmed resume")
  C_Spell.GetSpellCooldown=function() return {startTime=now,duration=30} end
  tick(20,100) check(not showing("SHIFT + F6") and showing("CTRL + F6"),"cooldown fallback")
  C_Spell.GetSpellCooldown=nil
  local oldHealth=UnitHealth
  UnitHealth=function()error("protected")end
  Enum.LuaCurveType={Step=1}
  function CreateColor(r,g,b,a)return {GetRGBA=function()return r,g,b,a end}end
  C_CurveUtil={CreateColorCurve=function()
   return {SetType=function()end,AddPoint=function(self,x,c)self[#self+1]={x,c}end}
  end}
  UnitHealthPercent=function(_,_,curve)
   local color
   for _,point in ipairs(curve) do if hp/100>=point[1] then color=point[2] end end
   return color
  end
  local boundary=index==1 and 45 or 41
  tick(boundary,100) check(showing("SHIFT + F6") and not showing("Resume rotation"),"curve at emergency")
  tick(boundary+1,100) check(not showing("SHIFT + F6") and showing("Resume rotation"),"curve above emergency")
  tick(0,100) check(not showing("SHIFT + F6") and not showing("Resume rotation"),"death")
  UnitHealth=oldHealth C_CurveUtil=nil UnitHealthPercent=nil CreateColor=nil Enum.LuaCurveType=nil
  combat=false tick(100,100)
 elseif cls=="ROGUE" then
  combat=true tick(50,100)
  check(showing("CTRL + F6"),"rogue supply cue")
  ZFSoloCTRLKey.scripts.PreClick()
  stock[9421]=0 tick(50,100)
  check(not showing("CTRL + F6") and showing("Resume rotation"),"supply spent")
  stock[9421]=1 combat=false tick(100,100)
 end
 check(boundKeys["CTRL-F6"]=="ZFSoloCTRLKey" and has(ZFSoloCTRLKey.attr.macrotext,"item:9421"),"approved stone")
 local savedItems=ZFSoloLog.fight.items
 ZFSoloLog.fight.items={[3928]=true} refresh()
 check(has(ZFSoloCTRLKey.attr.macrotext,"item:3928"),"select only approved potion")
 ZFSoloLog.fight.items={} refresh()
 check(not boundKeys["CTRL-F6"],"unapproved item bound")
 ZFSoloLog.fight.items=savedItems busyKey="SHIFT-F6" refresh()
 check(not boundKeys["SHIFT-F6"] and boundKeys["CTRL-F6"],"collision")
 busyKey=nil refresh()
 local rescueBefore=boundKeys["SHIFT-F6"]
 SlashCmdList.ZFSOLO123("on")
 check(boundKeys["1"]=="ZFSoloKeyTile1" and boundKeys["2"]==rescueBefore and not boundKeys["SHIFT-F6"],"number rotation and rescue")
 check(not tile(5) or not tile(5):IsShown() or boundKeys["3"]=="ZFSoloKeyTile5","number area")
 if cls=="DRUID" and index<=2 then
  if index==1 then
   ZFSoloGuide.routeStage=1 ZFSoloGuide.cavePull=false refresh()
   check(has(damage(),"reset=target/combat Moonfire,Insect Swarm,Wrath,Wrath,Starfire,Starfire,Moonfire,Insect Swarm,Wrath,Wrath,Starfire,Starfire,Rejuvenation") and #tile(1).attr.zffight<=255,"number trash DoT reset "..damage())
   check(not boundKeys["4"] and not has(damage(),"@mouseover"),"spread must be optional")
   SlashCmdList.ZFSOLOSPREAD("on")
   local oldPower=UnitPower
   UnitPower=function() return 1 end
   check(has(ZFSoloGuide.dotCard(),"Skip spread"),"preserve rescue mana")
   UnitPower=function() return 99999 end
   check(not has(ZFSoloGuide.dotCard(),"Skip spread"),"allow spread after recovery")
   UnitPower=oldPower
   local spread=ZFSoloSPREADKey.attr.macrotext
   check(boundKeys["4"]=="ZFSoloSPREADKey" and has(spread,"[@mouseover,combat,harm,nodead] reset=4 Moonfire,Insect Swarm") and not has(spread,"/target") and has(spread,"/stopmacro [channeling]"),"spread requires a live hover")
   check(boundKeys["3"]=="ZFSoloKeyTile5" and has(tile(5).attr.macrotext,"[@player] Hurricane"),"Hurricane preserved")
   local ex,dead,attack,engaged,auras=UnitExists,UnitIsDeadOrGhost,UnitCanAttack,UnitAffectingCombat,C_UnitAuras
   UnitExists=function()return true end UnitIsDeadOrGhost=function()return false end UnitCanAttack=UnitExists UnitAffectingCombat=UnitExists
   C_UnitAuras={GetAuraDataByIndex=function(unit,i,filter) if i==1 and filter=="HARMFUL|PLAYER" then return {name=unit=="target" and "Moonfire" or "Insect Swarm",expirationTime=now+8} end end}
   check(has(ZFSoloGuide.dotCard(),"Moonfire 8s") and has(ZFSoloGuide.dotCard(),"Swarm 8s"),"distinct target and hover")
   C_UnitAuras.GetAuraDataByIndex=function(unit,i) if unit=="player" and i==1 then return {name="Thorns",expirationTime=now+30} end end
   now=now+2 tick(100,100) check(showing("Refresh before pull"),"pre-pull thorns")
   combat=true tick(100,100) check(not showing("Refresh before pull"),"thorns in combat") combat=false
   C_UnitAuras.GetAuraDataByIndex=function()error("restricted")end
   check(has(ZFSoloGuide.dotCard(),"Check target"),"restricted auras")
   UnitExists,UnitIsDeadOrGhost,UnitCanAttack,UnitAffectingCombat,C_UnitAuras=ex,dead,attack,engaged,auras
   combat=true SlashCmdList.ZFSOLOSPREAD("off") tick(52,100)
   check(boundKeys["4"] and showing("Self heal"),"early rescue and combat guard")
   combat=false
   blocked["Insect Swarm"]=true refresh()
   check(not has(ZFSoloSPREADKey.attr.macrotext,"Insect Swarm"),"no missing spread talent")
   SlashCmdList.ZFSOLOSPREAD("off") check(not boundKeys["4"],"release 4")
   check(has(damage(),"target/combat Moonfire,Wrath") and not has(damage(),"Insect Swarm"),"optional DoT")
   blocked["Insect Swarm"]=nil ZFSoloGuide.cavePull=true refresh()
   check(has(damage(),"Hurricane,null") and has(damage(),"15/combat"),"cave sustain preserved")
   ZFSoloGuide.routeStage=nil ZFSoloGuide.cavePull=false refresh()
  end
  check(has(ZFSoloSHIFTKey.attr.macrotext,"/cast [@player] Regrowth"),"direct number heal")
  combat=true ZFSoloSHIFTKey.scripts.PreClick() tick(80,100)
  check(showing("Regrowth requested"),"missing key acknowledgement")
  for id,s in ipairs(book) do if s=="Regrowth" then ZFSoloRescueEvents.scripts.OnEvent(nil,nil,"player",nil,id) break end end
  tick(80,100) check(showing("Regrowth landed"),"no direct heal confirmation")
 end
 combat=true SlashCmdList.ZFSOLO123("off") combat=false
 check(boundKeys["1"] and ZFSoloLog.fight.numbers,"combat guard")
 SlashCmdList.ZFSOLO123("off")
 check(not boundKeys["1"] and not boundKeys["2"] and not boundKeys["3"] and boundKeys["F6"],"restore bar")
 if cls=="DRUID" and index<=2 then
  check(boundKeys["SHIFT-F6"] and has(ZFSoloSHIFTKey.attr.macrotext,"[@player] reset=7/combat Regrowth"),"self rescue")
 end
 if cls=="ROGUE" and boundKeys["SHIFT-F6"] then
  check(has(ZFSoloSHIFTKey.attr.macrotext,"Vanish") or has(ZFSoloSHIFTKey.attr.macrotext,"Evasion"),"rogue escape")
 end
 check(tile(1).attr.fixed and tile(4).attr.fixed and binding=="F6","plain F6, no hover remapping")
 local hoverDruid=cls=="DRUID" and index<=2
 check(has(steady,"/castsequence [harm,nodead]") and has(steady,"mouseover")==hoverDruid,"hover eligibility")
 if hoverDruid then
  check(has(steady,"/castsequence [@mouseover,combat,harm,nodead] reset=4 Moonfire,null\n/castsequence"),"ward bypass or corpse guard")
  check(not has(tile(1).attr.zfpull,"mouseover"),"hover pull")
 end
 check(has(tile(1).baseHint,"No health trigger"),"scheduled limitation")
 if heal then
  check(has(steady,","..heal),"missing sustain "..steady)
  check(has(steady,"15/combat"),"target swap lost periodic heal")
  blocked[heal]=true refresh() check(not has(damage(),heal),"untrained heal")
  blocked={} refresh()
  cvar.autoSelfCast="0" refresh()
  check(has(damage(),heal)==(cls=="WARLOCK"),"self cast fallback")
  cvar.autoSelfCast="1" refresh()
 end
 if cls=="DRUID" and index==1 then
  check(has(steady,"Starfire") and has(steady,"Wrath") and has(tile(1).attr.zfreturn,"!Moonkin Form"),"damage and form")
  cvar.autoUnshift="0" refresh() check(not has(damage(),"Rejuvenation"),"auto unshift disabled")
  cvar.autoUnshift="1" refresh()
  blocked["Insect Swarm"]=true refresh() check(not has(damage(),"Insect Swarm") and has(damage(),"Rejuvenation"),"talent removal")
  blocked={} refresh()
 elseif cls=="DRUID" and index==2 then
  check(not has(steady,"Insect Swarm") and not has(steady,"Moonkin"),"foreign talent")
 elseif cls=="DRUID" and index==4 then check(not has(steady,"Rejuvenation"),"bear armor loss")
 elseif cls=="PRIEST" and index==1 then check(not has(steady,"Renew"),"shadowform loss")
 end
 combat=true tick(1,1) schedule("off") check(damage()==steady and prefs.sequence==nil,"unsafe combat edit")
 combat=false tick(100,100)
 schedule("guard")
 if cls=="DRUID" and index==1 then check(has(tile(1).attr.zfreturn,"Regrowth,!Moonkin Form"),"paired recovery") end
 if cls=="DRUID" and index==2 then check(has(damage(),"Rejuvenation,Regrowth"),"restoration pair") end
 if cls=="ROGUE" then check(has(damage(),"Evasion,null"),"rogue optional defense") end
 local guarded=damage()
 for _,s in ipairs({steady,guarded,tile(1).attr.zfpull,tile(1).attr.zfreturn}) do
  check(#s<=255 and has(s,"/stopmacro [channeling]"),"guard or length")
  check(not has(s,"/stopcasting") and not has(s,"/use ") and not has(s,"/targetenemy"),"interrupt, item or pull")
 end
 schedule("steady") check(damage()==steady,"schedule restored")
 grouped=true event("GROUP_ROSTER_UPDATE") check(not binding,"fixed key leaked to group")
 grouped=false refresh()
 schedule("off") check(damage()==baseline and not tile(1).attr.fixed,"original controls")
end

-- Synthetic dispatch by tree ordinal, not a claim that cross-class builds exist.
local original=treeID
for _,id in ipairs(nodeIDs) do
 treeID=id event("TRAIT_CONFIG_UPDATED")
 local result=diagnostics()
 check(result.Plan==spec and result.source=="talents","definition "..id.." "..tostring(result.source))
end
treeID=999999 event("TRAIT_CONFIG_UPDATED")
check(diagnostics().source~="talents","unknown definition treated as a match")
local uncertain=2
C_Traits.GetTreeNodes=function() return {1,2,3} end
C_Traits.GetNodeInfo=function(_,id)
 return {ranksPurchased=({5,3,uncertain})[id],activeEntry={entryID=id}}
end
C_Traits.GetEntryInfo=function(_,id) return {definitionID=({original,otherID,999999})[id]} end
event("TRAIT_CONFIG_UPDATED")
check(diagnostics().source~="talents","unresolved ranks can tie")
uncertain=1 event("TRAIT_CONFIG_UPDATED")
check(diagnostics().source=="talents" and diagnostics().Plan==spec,"unambiguous majority")
