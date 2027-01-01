-- Run inside the merchant fixture from check.py. No game or real sales.
do
 local savedGold,savedUse,savedTimer=gold,C_Container.UseContainerItem,C_Timer.After
 local oldAuc,oldTSM,oldPrice=AucAdvanced,TSM_API,NaowhForever
 local state=SoloGoldAtlasLog
 local savedHistory,savedDb=state.history,state.zfVendor
 local function reset(id,q,c,bind,n)
  items={}
  state.history={{id=22}}
  state.zfVendor={items={},sales={}}
  handler(nil,"PLAYER_ENTERING_WORLD")
  put(1,id,q,c,bind,n)
  state.zfVendor.items.guid1={id=id,n=n,at=1,map=209,run=22}
 end
 local function visit()
  delayed=nil
  handler(nil,"MERCHANT_SHOW")
  assert(delayed)
  delayed()
  handler(nil,"MERCHANT_CLOSED")
 end
 reset(4338,1,7,0,10)
 NaowhForever=nil
 TSM_API={GetCustomPriceValue=function() return 20 end}
 AucAdvanced={API={GetMarketValue=function() return 2000 end}}
 assert(ZFV.category(4338,0,1)=="hold","Auctioneer conflict masked by TSM")
 visit()
 assert(items[1] and gold==savedGold)
 AucAdvanced=nil
 NaowhForever={AuctionPrice=function() return 2000 end}
 assert(ZFV.category(4338,0,1)=="hold","Additional market feed ignored")
 TSM_API.GetCustomPriceValue=function() return 80 end
 assert(ZFV.category(4338,0,1)=="hold","Feeds straddle quick margin")
 visit()
 assert(items[1] and gold==savedGold)
 NaowhForever=nil
 assert(ZFV.category(4338,0,1)=="vendor")
 TSM_API.GetCustomPriceValue=function() return 2000 end
 assert(ZFV.category(4338,0,1)=="AH")
 TSM_API.GetCustomPriceValue=function() return 0/0 end
 assert(ZFV.category(4338,0,1)=="check","Expired AH evidence must not allow quick sale")
 TSM_API.GetCustomPriceValue=function() return 1 end
 reset(412,4,4,2,1)
 assert(ZFV.category(412,0,1)=="hold","Epic under vendor")
 for _,quest in ipairs({8444,8548,9523}) do
  reset(quest,1,0,0,1)
  assert(ZFV.category(quest,0,1)=="hold","Protected quest drop")
 end
 TSM_API=nil
 reset(551,0,15,0,1)
 local run=state.openRun
 state.openRun=22
 assert(#select(2,ZFV.space())==1)
 state.zfVendor.items.guid1.manualReview=true
 assert(#select(2,ZFV.space())==0,"Uncertain history must never suggest disposal")
 state.openRun=run
 local function stack()
  reset(500,3,4,1,1)
  gold=savedGold
 end
 local function unpaid()
  assert(#state.zfVendor.sales==0 and not state.history[1].sold)
 end
 stack()
 C_Container.UseContainerItem=function()
  items[2],items[1]=items[1],nil
  gold=gold+30
 end
 visit()
 unpaid()
 assert(state.zfVendor.items.guid1 and items[2])
 stack()
 C_Container.UseContainerItem=function() items[1]=nil gold=gold+31 end
 visit()
 unpaid()
 stack()
 local settle
 C_Timer.After=function(t,f)
  if t==.15 then settle=f else savedTimer(t,f) end
 end
 C_Container.UseContainerItem=savedUse
 visit()
 assert(settle)
 settle()
 unpaid()
 stack()
 C_Timer.After=savedTimer
 visit()
 assert(state.history[1].sold==30 and #state.zfVendor.sales==1)
 visit()
 assert(state.history[1].sold==30 and #state.zfVendor.sales==1)
 state.history,state.zfVendor=savedHistory,savedDb
 AucAdvanced,TSM_API,NaowhForever=oldAuc,oldTSM,oldPrice
 gold=savedGold
 print("Merchant quote conflicts, protected loot and wallet races passed")
end
