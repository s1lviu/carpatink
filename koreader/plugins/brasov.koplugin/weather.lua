-- Meteo Brașov. The service returns hourly amounts for the PRECEDING hour.
-- Using Unix timestamps keeps the two occurrences of 03:00 distinct in October.
local W = {}
W.url = "https://api.open-meteo.com/v1/forecast?latitude=45.6427&longitude=25.5887&timezone=Europe%2FBucharest&forecast_days=2&past_days=1&timeformat=unixtime&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,wind_direction_10m,pressure_msl,weather_code,is_day&hourly=temperature_2m,precipitation_probability,precipitation,snowfall,weather_code,is_day,pressure_msl&daily=sunrise,sunset"
local floor, max, min = math.floor, math.max, math.min
local months = {"ianuarie","februarie","martie","aprilie","mai","iunie","iulie","august","septembrie","octombrie","noiembrie","decembrie"}
local week = {"Duminică","Luni","Marți","Miercuri","Joi","Vineri","Sâmbătă"}
local dirs = {"N","NE","E","SE","S","SV","V","NV"}
local function valid(n,lo,hi) return type(n)=="number" and n>=lo and n<=hi end
local function round(n) return n<0 and -floor(-n+0.5) or floor(n+0.5) end
-- LuaJIT keeps the sign of a negative value rounded to zero.
local function number(n)
    if n==0 then return "0" end
    return n<0 and "−"..tostring(-n) or tostring(n)
end
local function fmt(n) return (string.format("%.1f",n):gsub("[.,]0$",""):gsub("%.",",")) end
local function clock(t) return string.format("%02d:%02d",t.hour,t.min) end
function W.clockNow(epoch) return clock(W.localTime(epoch)) end
-- EET/EEST: the European switch is the last Sunday of March/October, 01:00 UTC.
function W.localTime(epoch)
    local u=os.date("!*t",epoch)
    local dst=u.month>3 and u.month<10
    if u.month==3 or u.month==10 then
        local sunday=u.day-(u.wday-1)
        local changed=sunday>=25 and (u.wday~=1 or u.hour>=1)
        dst=(u.month==3 and changed) or (u.month==10 and not changed)
    end
    return os.date("!*t",epoch+(dst and 10800 or 7200))
end
local conditions={
 [0]={"Senin","sun","fair"},[1]={"Mai mult senin","cloud-sun","fair"},
 [2]={"Parțial noros","cloud-sun","fair"},[3]={"Cer acoperit","cloudy","cloud"},
 [45]={"Ceață","cloud-fog","fog"},[48]={"Ceață cu chiciură","cloud-fog","fog"},
 [51]={"Burniță fină","cloud-drizzle","wet"},[53]={"Burniță","cloud-drizzle","wet"},
 [55]={"Burniță deasă","cloud-drizzle","wet"},[56]={"Burniță rece","cloud-drizzle","wet"},
 [57]={"Burniță rece","cloud-drizzle","wet"},[61]={"Ploaie slabă","cloud-rain","wet"},
 [63]={"Ploaie","cloud-rain","wet"},[65]={"Ploaie intensă","cloud-rain","wet"},
 [66]={"Ploaie înghețată","cloud-rain","wet"},[67]={"Ploaie înghețată","cloud-rain","wet"},
 [71]={"Ninsoare slabă","cloud-snow","snow"},[73]={"Ninsoare","cloud-snow","snow"},
 [75]={"Ninsoare deasă","cloud-snow","snow"},[77]={"Zăpadă grăunțoasă","cloud-snow","snow"},
 [80]={"Averse slabe","cloud-rain","wet"},[81]={"Averse","cloud-rain","wet"},
 [82]={"Averse intense","cloud-rain","wet"},[85]={"Fulguială","cloud-snow","snow"},
 [86]={"Averse de nea","cloud-snow","snow"},[95]={"Furtună","cloud-lightning","wet"},
 [96]={"Grindină","cloud-lightning","wet"},[99]={"Grindină","cloud-lightning","wet"}
}
local function describe(code,day)
    local v=conditions[code] or {"Nori","cloud","cloud"}
    local icon=v[2]
    if day==0 then
        if code==0 then icon="moon" elseif code==1 or code==2 then icon="cloud-moon" end
    end
    return v[1],icon,v[3]
end
local function summary(h,start,current)
    local first,last,total,snow,peak,strong,wetSoon=nil,nil,0,0,0,false,false
    for i=start,start+11 do
        local p=h.precipitation_probability[i]
        peak=max(peak,p)
        local wet=h.precipitation[i]>=0.1 or h.snowfall[i]>=0.1 or p>=55
        if wet and i<=start+1 then wetSoon=true end
        if wet and (not last or last==i-1) then
            first=first or i
            last=i
            total=total+h.precipitation[i]
            snow=snow+h.snowfall[i]
            strong=strong or h.weather_code[i]>=95
        end
    end
    if not first then
        if peak>=25 then return "cloud","Posibile precipitații în următoarele 12 ore",peak.."%",false end
        return "droplet","Șanse mici de precipitații în următoarele 12 ore",peak.."%",false
    end
    local text,icon,amount
    if strong then text,icon="Posibile furtuni","cloud-lightning"
    elseif snow>=0.05 and total>snow/0.7+0.6 then text,icon="Precipitații mixte","cloud-snow"
    elseif snow>=0.05 then text,icon="Ninsoare","snowflake"
    elseif total>=0.05 then text,icon="Ploaie","cloud-rain"
    else text,icon="Posibile precipitații","droplet" end
    if snow>=0.05 and text=="Ninsoare" then amount=fmt(snow).." cm"
    elseif total>=0.05 then amount=fmt(total).." mm"
    else amount=h.precipitation_probability[first].."%" end
    local a,b=h.time[first]-3600,h.time[last]
    if a<=current then text=text.." până la "..clock(W.localTime(b))
    else text=text.." între "..clock(W.localTime(a)).." și "..clock(W.localTime(b)) end
    return icon,text,amount,wetSoon
end
function W.model(data)
    local c,h,d=data.current,data.hourly,data.daily
    assert(c and h and d and data.timezone=="Europe/Bucharest","forecast missing")
    assert(valid(c.time,1609459200,2147300000) and valid(c.temperature_2m,-80,70)
        and valid(c.apparent_temperature,-105,100) and valid(c.relative_humidity_2m,0,100)
        and valid(c.pressure_msl,800,1150) and valid(c.wind_speed_10m,0,450)
        and valid(c.wind_direction_10m,0,360) and valid(c.weather_code,0,99)
        and valid(c.is_day,0,1),"invalid current data")
    local start
    for i,t in ipairs(h.time) do if t>c.time then start=i break end end
    assert(start and h.time[start]-c.time<=3600,"missing hours")
    for i=start,start+11 do
        assert(h.time[i]==h.time[start]+3600*(i-start) and valid(h.temperature_2m[i],-80,70)
            and valid(h.precipitation_probability[i],0,100) and valid(h.precipitation[i],0,500)
            and valid(h.snowfall[i],0,500) and valid(h.weather_code[i],0,99)
            and valid(h.is_day[i],0,1),"incomplete hourly data")
    end
    local t=W.localTime(c.time)
    local v={stamp=c.time,hour=t.hour,when=clock(t),date=week[t.wday]..", "..t.day.." "..months[t.month],
        short=week[t.wday]..", "..t.day.." "..months[t.month]:sub(1,3)..".",
        temp=number(round(c.temperature_2m)),feel=number(round(c.apparent_temperature)),
        wind=round(c.wind_speed_10m).." km/h",dir=dirs[(floor(c.wind_direction_10m/45+0.5)%8)+1],
        humidity=round(c.relative_humidity_2m).."%",
        pressure=round(c.pressure_msl*0.750061683),hours={}}
    -- Older saved responses have no hourly pressure; retain their current value.
    v.pressureSeries={c.pressure_msl*0.750061683}
    if type(h.pressure_msl)=="table" then
        local history={}
        for i=math.max(1,start-7),start-1 do
            if h.time[i] and h.time[i]<=c.time and valid(h.pressure_msl[i],800,1150) then
                history[#history+1]=h.pressure_msl[i]*0.750061683
            end
        end
        if #history>=2 then
            history[#history]=c.pressure_msl*0.750061683
            v.pressureSeries=history
        end
    end
    v.condition,v.icon,v.kind=describe(c.weather_code,c.is_day)
    v.scene="scene"..v.kind..(c.is_day==1 and "d" or "n")
    for _,s in ipairs(d.sunset) do
        if valid(s,1609459200,2147350000) then
            local date=W.localTime(s)
            if date.year==t.year and date.yday==t.yday then v.sunset=clock(date) break end
        end
    end
    assert(v.sunset,"missing sunset")
    for i=start,start+10,2 do
        local _,icon=describe(h.weather_code[i],h.is_day[i])
        v.hours[#v.hours+1]={when=clock(W.localTime(h.time[i])),icon=icon,
            temp=number(round(h.temperature_2m[i])).."°",chance=round(h.precipitation_probability[i]).."%"}
    end
    v.alertIcon,v.alert,v.amount,v.soon=summary(h,start,c.time)
    return v
end
function W.interval(v,battery,charging,failed,now)
    if not charging and battery and battery<15 then return 6*3600 end
    local hour=W.localTime(now).hour
    if hour<6 or hour>=23 then return 3*3600 end
    if failed or not v then return 1800 end
    if v.soon or v.kind=="wet" or v.kind=="snow" then return 600 end
    return 3600
end
return W
