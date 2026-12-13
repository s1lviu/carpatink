local path=arg[1] or "koreader/plugins/brasov.koplugin"
package.path="tests/support/?.lua;"..package.path
table.pack=table.pack or function(...)return {n=select('#',...),...}end
table.unpack=table.unpack or unpack
local function read(p) local f=assert(io.open(p,"rb"));local s=f:read("*a");f:close();return s end
local function write(p,s) local f=assert(io.open(p,"wb"));f:write(s);f:close() end
local JSON=dofile("tests/support/json.lua")
local raw=read("tests/fixtures/forecast.json")
local W=dofile(path.."/weather.lua")
local L=dofile(path.."/layout.lua")
local a=dofile(path.."/atlas.lua")
local d=JSON.decode(raw)
local oldModel=W.model(d)
assert(#oldModel.pressureSeries==1)
for i=1,#d.hourly.time do d.hourly.pressure_msl=d.hourly.pressure_msl or {};d.hourly.pressure_msl[i]=1005+i*0.3 end
local now=d.current.time+60
os.time=function()return now end
local model=W.model(d)
assert(model.pressure==math.floor(d.current.pressure_msl*0.750061683+0.5))
assert(#model.pressureSeries==7 and model.pressureSeries[1]<model.pressureSeries[6])
assert(W.clockNow(now)=="12:16" and W.clockNow(now+120)=="12:18")
assert(model.date=="Duminică, 13 decembrie" and model.when=="12:15" and model.sunset=="16:33")
assert(model.hours[1].when=="13:00" and model.hours[6].when=="23:00")
assert(W.localTime(1774745999).hour==2 and W.localTime(1774746000).hour==4)
assert(W.localTime(1792889999).hour==3 and W.localTime(1792890000).hour==3)
assert(W.localTime(1792889999).min==59 and W.localTime(1792890000).min==0)
assert(W.interval(model,90,false,false,now)==600)
assert(W.interval(model,14,false,false,now)==21600)
assert(W.interval(model,20,false,false,1797202800)==10800)
assert(W.interval(model,50,false,true,now)==1800)
assert(W.interval({kind="fair"},90,false,false,now)==3600)
assert(not pcall(W.model,{}))
local function checked(ops)
 for _,o in ipairs(ops)do
  local w,h
  if o[1]=="s" then
    w,h=o[6],o[7]
    assert(o[4]>=0 and o[5]>=0 and o[4]+w<=a.width and o[5]+h<=a.height)
  else w,h=o[4],o[5] end
  assert(o[2]>=0 and o[3]>=0 and o[2]+w<=800 and o[3]+h<=600,JSON.encode(o))
 end
end
for c=0,99 do
 for t=0,1 do
  d.current.weather_code=c;d.current.is_day=t;d.current.temperature_2m=t==1 and 44 or -35
  d.current.apparent_temperature=-44.5;d.current.wind_speed_10m=110;d.current.relative_humidity_2m=100
  checked(L.draw(a,W.model(d),100,"ok"))
 end
end
for _,state in ipairs{"offline","loading","low","stale"}do checked(L.draw(a,model,82,state));checked(L.draw(a,nil,nil,state))end
d=JSON.decode(raw)
for i=1,48 do d.hourly.precipitation[i]=0;d.hourly.snowfall[i]=0;d.hourly.precipitation_probability[i]=4;d.hourly.weather_code[i]=1 end
for i=0,23 do
 d.current.time=d.daily.time[1]+3600*i+120
 local m=W.model(d);checked(L.draw(a,m,99));assert(m.hours[1].when==string.format("%02d:00",(i+1)%24))
end
d.hourly.precipitation_probability[27]=75
assert(W.model(d).alert:find("01:00") and W.model(d).alert:find("02:00"))
d.hourly.precipitation_probability[28]=nil
assert(not pcall(W.model,d))
print("OK: 200 WMO day/night variants, 24 hours, forecast windows, DST, offline, low power, corrupt data")
-- Real KOReader rendering classes and gesture dispatch. Mock network, clock and physical power events.
local ffi=require("ffi")
ffi.cdef[[void *malloc(size_t); void *calloc(size_t,size_t); void free(void*);]]
package.loaded["ffi/posix_h"]=true
package.loaded["ffi/util"]={idiv=function(a,b)return math.floor(a/b) end}
local BB=dofile("tests/support/blitbuffer.lua")
package.loaded["ffi/blitbuffer"]=BB
local power={level=82,charging=false}
function power:getCapacity()return self.level end
function power:isCharging()return self.charging end
function power:isCharged()return false end
local rtc={alarms={}}
function rtc:removeTasks(_,f) self.alarms[f]=nil end
function rtc:addTask(sec,f) self.alarms[f]=sec end
local function alarm() local f,s=next(rtc.alarms);return f,s end
local screen={w=600,h=800}
function screen:getWidth()return self.w end
function screen:getHeight()return self.h end
local powerd={state="active",toggles=0}
function powerd:getPowerdState() return self.state end
function powerd:toggleSuspend() self.toggles=self.toggles+1 end
local D={screen=screen,wakeup_mgr=rtc,powerd=powerd,hasKeys=function()return false end,isKindle=function()return true end,
    supportsScreensaver=function()return true end,getPowerDevice=function()return power end}
package.loaded.device=D
local wifi={on=false,fail=false}
function wifi:isWifiOn()return self.on end
function wifi:isConnected()return self.on and not self.fail end
function wifi:turnOffWifi()self.on=false end
function wifi:restoreWifiAsync()self.on=true end
package.loaded["ui/network/manager"]=wifi
package.loaded["json"]=JSON
local response=raw
package.loaded["socket.http"]={request=function(req)assert(req.url==W.url);req.sink(response);req.sink(nil);return 1,200 end}
package.loaded.socketutil={set_timeout=function()end,reset_timeout=function()end}
package.loaded.logger={warn=function(...)print(...)end,info=function(...)print(...)end}
package.loaded.gettext=function(v)return v end
package.loaded.optmath={}
package.loaded["ui/time"]={}
package.loaded["ui/widget/infomessage"]={new=function(_,t)error(t.text)end}
local E=require("ui/event")
local UI={stack={},timers={},repaints=0}
function UI:unschedule(cb)self.timers[cb]=nil end
function UI:scheduleIn(sec,cb)self.timers[cb]=sec end
function UI:show(w)table.insert(self.stack,w)end
function UI:setDirty(...)self.lastDirty={...}end
function UI:forceRePaint() self.repaints=self.repaints+1 end
function UI:close(w)
 w:handleEvent(E:new("CloseWidget"))
 for i,v in ipairs(self.stack)do if v==w then table.remove(self.stack,i) break end end
end
local function run(cb) assert(UI.timers[cb],"expected timer");UI.timers[cb]=nil;cb() end
package.loaded["ui/uimanager"]=UI
G_reader_settings={nilOrTrue=function(s,k)return s[k]~=false end,isTrue=function(s,k)return s[k]==true end,saveSetting=function(s,k,v)s[k]=v end}
local P=dofile(path.."/main.lua")
P.path=path
local station=P:new{ui={menu={registerToMainMenu=function()end}}}
local menu={};station:addToMainMenu(menu)
menu.brasov.sub_item_table[1].callback()
local b=assert(station.board)
b.cache=os.tmpname();os.remove(b.cache)
run(b.timer);assert(wifi.on);run(b.poll);assert(b.state=="ok");wifi.on=false
assert(b.state=="ok" and b.data.when=="12:15")
local bb=BB.new(600,800,BB.TYPE_BB8)
b:paintTo(bb,0,0)
local landscape=BB.new(800,600,BB.TYPE_BB8)
b:paintTo(landscape,0,0)
assert(BB.tostring(bb:rotatedCopy(90))==BB.tostring(landscape))
assert(UI.timers[b.clockTick]>0 and UI.timers[b.clockTick]<=60.1)
local before=BB.tostring(bb)
now=now+120
run(b.clockTick)
assert(UI.lastDirty[2]=="ui" and UI.lastDirty[3].w<100 and UI.timers[b.clockTick])
b:paintTo(bb,0,0)
local after=BB.tostring(bb)
local changed=0
local region=UI.lastDirty[3]
for i=1,#after do
 if before:byte(i)~=after:byte(i) then
  local x,y=(i-1)%600,math.floor((i-1)/600)
  assert(x>=region.x and x<region.x+region.w and y>=region.y and y<region.y+region.h,
      string.format("clock pixel %d,%d outside %d,%d %dx%d",x,y,region.x,region.y,region.w,region.h))
  changed=changed+1
 end
end
assert(changed>0)
local function event(key,...)return b:handleEvent(E:new(key,...))end
event("Suspend");assert(b.overlay and rtc.alarms[b.wake]==3600 and #UI.stack==2)
powerd.state="screenSaver"
assert(rtc.alarms[b.clockWake]==900-now%900+0.1 and rtc.alarms[b.clockWake]>60)
assert(not UI.timers[b.clockTick])
b.clockWake();rtc.alarms[b.clockWake]=nil
assert(UI.repaints==1 and UI.lastDirty[2]=="ui", "RTC clock must repaint e-ink before the callback returns")
run(b.clockRearm);assert(rtc.alarms[b.clockWake])
b.wake();rtc.alarms[b.wake]=nil
run(b.weatherWakeTask)
assert(powerd.toggles==1, "RTC weather refresh must briefly wake Kindle into active mode")
powerd.state="active";event("Resume")
run(b.timer);run(b.poll)
assert(b.state=="ok" and UI.timers[b.autoSleepTask], "weather refresh must return to sleep")
run(b.autoSleepTask);assert(powerd.toggles==2)
event("Suspend");powerd.state="screenSaver"
power.charging=true;event("Charging");assert(rtc.alarms[b.wake]==600 and rtc.alarms[b.clockWake] and not UI.timers[b.timer])
power.charging=false;event("NotCharging");assert(rtc.alarms[b.wake])
local beforeResume=BB.tostring(b.frame)
local repaintsBeforeResume=UI.repaints
now=now+120
event("Resume");assert(not alarm() and not b.overlay and #UI.stack==1)
assert(UI.repaints==repaintsBeforeResume+1,"manual wake must repaint the current clock immediately")
assert(UI.timers[b.clockTick]>0 and UI.timers[b.clockTick]<=60.1)
assert(BB.tostring(b.frame)~=beforeResume and UI.lastDirty[2]=="ui")
local pos=require("ui/geometry"):new{x=25,y=26,w=1,h=1}
local function gesture(k) return event("Gesture",{ges=k,pos=pos}) end
wifi.on=true;response="bad json"
assert(gesture("tap"));while UI.timers[b.poll] do run(b.poll) end
assert(b.state=="offline" and b.data and wifi.on)
response=raw;wifi.on=true;wifi.fail=true
assert(gesture("tap"));for _=1,4 do run(b.poll)end;assert(b.state=="ok" and wifi.on)
response="bad json";wifi.on=false
assert(gesture("tap"));while UI.timers[b.poll] do run(b.poll) end;assert(b.state=="offline");wifi.on=false
response=raw;wifi.fail=false;power.level=4;run(b.timer);assert(b.state=="low" and UI.timers[b.clockTick] and not UI.timers[b.timer])
power.charging=true;event("Charging");run(b.poll);assert(b.state=="ok")
assert(gesture("hold"));assert(not station.board and #UI.stack==0 and not next(UI.timers) and not alarm())
os.remove(b.cache)
print("OK: KOReader blitbuffer, widgets, gestures, schedule on charge / RTC, saved forecast, failure recovery, close")
