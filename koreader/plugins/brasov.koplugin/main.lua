-- Kindle Basic 2019, KOReader. Direct weather requests; no local server.
local Device = require("device")
local Screen = Device.screen
local UI = require("ui/uimanager")
local Input = require("ui/widget/container/inputcontainer")
local Container = require("ui/widget/container/widgetcontainer")
local Geom = require("ui/geometry")
local Range = require("ui/gesturerange")
local BB = require("ffi/blitbuffer")
local Network = require("ui/network/manager")
local Info = require("ui/widget/infomessage")
local JSON = require("json")
local http = require("socket.http")
local socketutil = require("socketutil")
local log = require("logger")
local Station = Container:extend{ name="brasov", is_doc_only=false }
local openOnLaunch = os.getenv("BRASOV_PANORAMA")=="1"
local Board = Input:extend{ modal=true, covers_fullscreen=true, stop_events_propagation=true }
local Cover = Container:extend{ modal=true, covers_fullscreen=true }
local function size()
    return Geom:new{x=0,y=0,w=Screen:getWidth(),h=Screen:getHeight()}
end
local function read(path,maximum)
    local f=io.open(path,"rb")
    if not f then return end
    local body=f:read(maximum+1)
    f:close()
    if body and #body<=maximum then return body end
end
local function store(path,body)
    local f=io.open(path..".new","wb")
    if not f then return end
    local ok=f:write(body)
    if f:close() and ok then os.rename(path..".new",path) end
end
local function energy()
    local power=Device:getPowerDevice()
    local value=tonumber(power:getCapacity())
    if not value or value<0 or value>100 then value=nil end
    return value,power:isCharging() or power:isCharged()
end
local function fetch(url)
    local parts,total={},0
    local timeoutSet=pcall(socketutil.set_timeout,socketutil,5,12)
    local ok,res,code=pcall(http.request,{
        method="GET",url=url,redirect=false,
        headers={["Accept"]="application/json",["Accept-Encoding"]="identity"},
        sink=function(chunk)
            if chunk then
                total=total+#chunk
                if total>65536 then return nil,"forecast too large" end
                parts[#parts+1]=chunk
            end
            return 1
        end
    })
    if timeoutSet then pcall(socketutil.reset_timeout,socketutil) end
    if ok and res and tonumber(code)==200 then return table.concat(parts) end
    -- Kindle's system curl still works when KOReader's network state or LuaSocket
    -- has not caught up with a freshly restored Wi-Fi interface.
    if url:find("'",1,true) then return nil end
    local pipe=io.popen("/usr/bin/curl -fsS --connect-timeout 5 --max-time 12 '"..url.."' 2>/dev/null","r")
    if not pipe then return nil end
    local body=pipe:read(65537)
    local closed=pipe:close()
    if closed and body and #body<=65536 then return body end
end
local function blit(self,bb,x,y)
    local frame=self.frame
    if not frame then return end
    -- Rotate the source view only; leave KOReader's global rotation unchanged.
    local portrait=bb:getWidth()<bb:getHeight()
    frame:rotateAbsolute((portrait and 270 or 0)+(self.reverse and 180 or 0))
    bb:blitFrom(frame,x or 0,y or 0,0,0,frame:getWidth(),frame:getHeight())
end
function Board:paintTo(bb,x,y) blit(self,bb,x,y) end
function Cover:paintTo(bb,x,y) blit(self.board,bb,x,y) end
function Board:clockRegion()
    local x,y,w,h,pad=580,17,85,40,4
    local sw,sh=Screen:getWidth(),Screen:getHeight()
    if sw<sh then
        if self.reverse then
            return Geom:new{x=y-pad,y=sh-x-w-pad,w=h+2*pad,h=w+2*pad}
        end
        return Geom:new{x=sw-y-h-pad,y=x-pad,w=h+2*pad,h=w+2*pad}
    end
    if self.reverse then
        return Geom:new{x=sw-x-w-pad,y=sh-y-h-pad,w=w+2*pad,h=h+2*pad}
    end
    return Geom:new{x=x-pad,y=y-pad,w=w+2*pad,h=h+2*pad}
end
function Board:render(state,clockOnly)
    local capacity=energy()
    local instructions=self.layout.draw(self.atlas,self.data,capacity,state,self.weather.clockNow(os.time()))
    local pixel=self.frame
    pixel:rotateAbsolute(0)
    for _,op in ipairs(instructions) do
        if op[1]=="r" then
            pixel:paintRect(op[2],op[3],op[4],op[5],BB.Color8(op[6]))
        else
            local method=op[8] and pixel.invertblitFrom or pixel.blitFrom
            method(pixel,self.sheet,op[2],op[3],op[4],op[5],op[6],op[7])
        end
    end
    self.state=state
    if self.visible then
        if clockOnly and self.data then
            UI:setDirty(self.overlay or self,"ui",self:clockRegion())
        else
            UI:setDirty(self.overlay or self,"full")
        end
    end
end
function Board:load(body)
    if not body then return false end
    local ok,m=pcall(function() return self.weather.model(JSON.decode(body)) end)
    if not ok then log.warn("Meteo Brasov: invalid forecast") return false end
    self.data=m
    return true
end
function Board:init()
    self.dimen=size()
    self.ges_events.TapWeather={Range:new{ges="tap",range=self.dimen}}
    self.ges_events.ExitWeather={Range:new{ges="hold",range=self.dimen}}
    self.weather=dofile(self.dir.."/weather.lua")
    self.layout=dofile(self.dir.."/layout.lua")
    self.atlas=dofile(self.dir.."/atlas.lua")
    local w,h=self.atlas.width,self.atlas.height
    local sheet=read(self.dir.."/sheet.gray",w*h)
    assert(sheet and #sheet==w*h,"Incomplete asset file")
    self.sheet=BB.fromstring(w,h,BB.TYPE_BB8,sheet)
    self.frame=BB.new(800,600,BB.TYPE_BB8)
    self.cache=self.dir.."/ultima-prognoza.json"
    self:load(read(self.cache,65536))
    self.poll=function() self:checkNetwork() end
    self.timer=function() if self.visible then self:refresh(false) end end
    self.wake=function()
        -- WakeupMgr removes its current alarm AFTER the callback returns.
        if self.visible and self.overlay then UI:scheduleIn(0.1,self.weatherWakeTask) end
    end
    self.clockWake=function()
        if self.visible and self.overlay then
            -- Kindle can suspend again before a queued paint reaches the panel.
            -- Drain the paint and e-ink refresh while this RTC wake is active.
            self:render(self.state,true)
            UI:forceRePaint()
            UI:waitForVSync()
            -- Rearm after WakeupMgr has removed the alarm that just fired.
            UI:scheduleIn(0.1,self.clockRearm)
        end
    end
    self.clockRearm=function() if self.visible and self.sleeping then self:armClock() end end
    self.clockTick=function()
        if self.visible and (not self.sleeping or self.overlay) then
            self:render(self.state,true)
            self:armClock()
        end
    end
    self.weatherWakeTask=function() self:startWeatherWake() end
    self.autoSleepTask=function() self:returnToSleep() end
    self:render("loading")
end
function Board:cancelClock()
    UI:unschedule(self.clockTick)
    UI:unschedule(self.clockRearm)
    if self.clockArmed and Device.wakeup_mgr then
        Device.wakeup_mgr:removeTasks(nil,self.clockWake)
        self.clockArmed=false
    end
end
function Board:armClock()
    self:cancelClock()
    if not self.visible then return end
    -- An RTC wakeup costs far more power than repainting while awake.
    -- Keep minute precision in use, but wake only on quarter hours in sleep.
    local period=self.sleeping and 15*60 or 60
    local delay=period-os.time()%period+0.1
    if self.sleeping then
        if self.overlay and Device.wakeup_mgr then
            local ok=pcall(Device.wakeup_mgr.addTask,Device.wakeup_mgr,delay,self.clockWake)
            self.clockArmed=ok
        end
    else
        UI:scheduleIn(delay,self.clockTick)
    end
end
function Board:cancelAlarm()
    UI:unschedule(self.timer)
    if self.armed and Device.wakeup_mgr then
        Device.wakeup_mgr:removeTasks(nil,self.wake)
        self.armed=false
    end
end
function Board:plan()
    self:cancelAlarm()
    if not self.visible or self.busy or (self.sleeping and not self.overlay) then return end
    local battery,charging=energy()
    if battery and not charging and battery<=5 then self:render("low") return end
    local delay=self.weather.interval(self.data,battery,charging,self.state=="offline" or self.state=="stale",os.time())
    -- A network wake briefly resumes the Kindle; limit that cost on battery.
    if self.sleeping and not charging then delay=math.max(delay,3600) end
    if self.overlay and Device.wakeup_mgr then
        local ok=pcall(Device.wakeup_mgr.addTask,Device.wakeup_mgr,delay,self.wake)
        self.armed=ok
        if ok then return end
        log.warn("Meteo Brasov: wakeup timer unavailable")
    end
    UI:scheduleIn(delay,self.timer)
end
function Board:disconnect()
    UI:unschedule(self.poll)
    self.busy=false
    if self.wifiStarted then
        self.wifiStarted=false
        -- Keep the local SSH session reachable when the user has enabled it.
        if not read("/tmp/dropbear_koreader.pid",32) then
            pcall(Network.turnOffWifi,Network)
        end
    end
end
function Board:finish(success)
    self:disconnect()
    if not self.visible then return end
    local state="offline"
    if success then
        state=math.abs(os.time()-self.data.stamp)>5400 and "stale" or "ok"
    else
        log.warn("Meteo Brasov: forecast update failed after",self.attempts or 0,"network checks")
    end
    self:render(state)
    self:plan()
    if self.autoWakeAt then UI:scheduleIn(2,self.autoSleepTask) end
end
function Board:checkNetwork()
    if not self.visible or not self.busy then return end
    if os.time()-self.refreshStarted>=60 then return self:finish(false) end
    self.attempts=self.attempts+1
    local ok,connected=pcall(Network.isConnected,Network)
    if (ok and connected and (self.attempts==1 or self.attempts%4==0)) or self.attempts==4 or self.attempts==8 or self.attempts==12 or self.attempts==16 then
        local worked,body=pcall(fetch,self.weather.url)
        if worked and self:load(body) then
            store(self.cache,body)
            return self:finish(true)
        end
    end
    if self.attempts>=20 then return self:finish(false) end
    UI:scheduleIn(1,self.poll)
end
function Board:refresh(manual)
    if not self.visible or self.busy or (self.sleeping and not self.overlay) then return end
    self:cancelAlarm()
    local battery,charging=energy()
    if not manual and battery and battery<=5 and not charging then self:render("low") return end
    self.busy=true
    self.refreshStarted=os.time()
    self.attempts=0
    if manual and self.data then self:render("loading") end
    local ok,on=pcall(Network.isWifiOn,Network)
    if not ok then return self:finish(false) end
    if not on then
        if not self.autoWifi then return self:finish(false) end
        self.wifiStarted=true
        if not pcall(Network.restoreWifiAsync,Network) then return self:finish(false) end
    else
        local connectedOk,connected=pcall(Network.isConnected,Network)
        if connectedOk and not connected and self.autoWifi then
            pcall(Network.restoreWifiAsync,Network)
        end
    end
    UI:scheduleIn(on and 0.1 or 1.5,self.poll)
end
function Board:onTapWeather()
    if not self.sleeping then
        self.autoWakeAt=nil
        UI:unschedule(self.autoSleepTask)
        self:refresh(true)
    end
    return true
end
function Board:onExitWeather()
    if not self.sleeping then UI:close(self,"full") end
    return true
end
Board.onBack=Board.onExitWeather
function Board:onSuspend()
    if not self.visible or self.sleeping then return end
    self.sleeping=true
    self.autoWakeAt=nil
    UI:unschedule(self.autoSleepTask)
    UI:unschedule(self.weatherWakeTask)
    self:cancelClock()
    self:cancelAlarm()
    self:disconnect()
    -- Kindle has already prepared its regular sleep screen. The modal cover is
    -- scoped to this running board; normal sleep settings are never rewritten.
    if Device:isKindle() and Device:supportsScreensaver() and Device.wakeup_mgr then
        self.overlay=Cover:new{dimen=size(),board=self}
        UI:show(self.overlay,"full")
        if self.state=="loading" then self:render("offline") end
        self:plan()
        self:armClock()
    end
end
function Board:removeCover()
    if self.overlay then
        local old=self.overlay
        self.overlay=nil
        UI:close(old,"full")
    end
end
function Board:onResume()
    if not self.visible or not self.sleeping then return end
    self.sleeping=false
    -- If a requested wake never completed, a later manual wake is not ours.
    if self.autoWakeAt and os.time()-self.autoWakeAt>45 then self.autoWakeAt=nil end
    self:cancelAlarm()
    self:removeCover()
    self.dimen=size()
    -- Sleep may have lasted less than 15 minutes; show the current minute now.
    self:render(self.state,true)
    self:armClock()
    if self.autoWakeAt or (not self.busy and (not self.data or self.state~="ok" or os.time()-self.data.stamp>=900)) then
        UI:scheduleIn(1,self.timer)
    else self:plan() end
end
function Board:startWeatherWake()
    if not self.visible or not self.sleeping or not self.overlay then return end
    -- Keep an RTC fallback if this Kindle cannot leave the screensaver.
    self:plan()
    local powerd=Device.powerd
    if not powerd or not powerd.getPowerdState or not powerd.toggleSuspend then
        return self:refresh(false)
    end
    local ok,state=pcall(powerd.getPowerdState,powerd)
    if not ok or (state~="screenSaver" and state~="suspended") then return end
    self.autoWakeAt=os.time()
    log.info("Meteo Brasov: briefly waking for forecast")
    if not pcall(powerd.toggleSuspend,powerd) then
        self.autoWakeAt=nil
        log.warn("Meteo Brasov: could not wake for forecast")
    end
end
function Board:returnToSleep()
    local started=self.autoWakeAt
    self.autoWakeAt=nil
    if not started or not self.visible or self.sleeping then return end
    local powerd=Device.powerd
    if not powerd or not powerd.getPowerdState or not powerd.toggleSuspend then return end
    local ok,state=pcall(powerd.getPowerdState,powerd)
    if ok and state=="active" then
        log.info("Meteo Brasov: forecast cycle finished; returning to sleep")
        pcall(powerd.toggleSuspend,powerd)
    end
end
function Board:onCharging()
    if not self.visible then return end
    if self.state=="low" then self:refresh(false) else self:plan() end
end
function Board:onNotCharging() self:plan() end
function Board:onCloseWidget()
    if not self.visible then return end
    self.visible=false
    self.autoWakeAt=nil
    UI:unschedule(self.autoSleepTask)
    UI:unschedule(self.weatherWakeTask)
    self:cancelClock()
    self:cancelAlarm()
    self:disconnect()
    self:removeCover()
    self.owner.board=nil
    self.frame:free()
    self.sheet:free()
    self.frame=nil
    self.sheet=nil
end
function Station:init()
    self.ui.menu:registerToMainMenu(self)
    if openOnLaunch then
        openOnLaunch=false
        self.launchTask=function()
            self.launchTask=nil
            self:open()
        end
        UI:scheduleIn(1,self.launchTask)
    end
end
function Station:open()
    if self.board then return end
    if math.min(Screen:getWidth(),Screen:getHeight())~=600 or math.max(Screen:getWidth(),Screen:getHeight())~=800 then
        UI:show(Info:new{text="Meteo Brașov necesită un ecran de 600 × 800 pixeli."})
        return
    end
    local ok,board=pcall(Board.new,Board,{
        owner=self,dir=self.path,autoWifi=G_reader_settings:nilOrTrue("brasov_auto_wifi"),
        reverse=G_reader_settings:isTrue("brasov_reverse")
    })
    if not ok then
        log.warn("Meteo Brasov",board)
        UI:show(Info:new{text="Nu pot deschide stația. Verifică dacă ai copiat integral dosarul brasov.koplugin."})
        return
    end
    self.board=board
    board.visible=true
    UI:show(board,"full")
    board:armClock()
    UI:scheduleIn(0.2,board.timer)
end
function Station:onCloseWidget()
    if self.launchTask then UI:unschedule(self.launchTask) self.launchTask=nil end
    if self.board then UI:close(self.board,"full") end
end
function Station:addToMainMenu(items)
    items.brasov={
        text="Meteo Brașov",sorting_hint="tools",
        sub_item_table={
            {text="Deschide panorama",callback=function() self:open() end},
            {text="Pornește automat Wi-Fi la actualizare",
             checked_func=function() return G_reader_settings:nilOrTrue("brasov_auto_wifi") end,
             callback=function() G_reader_settings:saveSetting("brasov_auto_wifi",not G_reader_settings:nilOrTrue("brasov_auto_wifi")) end},
            {text="Întoarce imaginea cu 180°",
             checked_func=function() return G_reader_settings:isTrue("brasov_reverse") end,
             callback=function() G_reader_settings:saveSetting("brasov_reverse",not G_reader_settings:isTrue("brasov_reverse")) end},
            {text="Utilizare și sursă",callback=function()
                local rtc=Device:isKindle() and Device:supportsScreensaver() and Device.wakeup_mgr
                UI:show(Info:new{text="Atinge pentru actualizare. Ține apăsat pentru ieșire.\n\n"..
                  (rtc and "KOReader oferă temporizator de repaus." or "Reîmprospătarea în repaus nu este disponibilă pe acest dispozitiv.")..
                  "\n\nCeasul arată ora Kindle-ului: la fiecare minut când este treaz, la 15 minute în repaus și imediat la trezire. Pentru prognoză, Kindle-ul se trezește scurt, cel mult o dată pe oră când folosește bateria, apoi adoarme. Presiunea este în mmHg; graficul arată tendința estimată în ultimele șase ore.\n\nPrognoză prelucrată de la Open-Meteo.com · CC BY 4.0"})
            end}
        }
    }
end
return Station
