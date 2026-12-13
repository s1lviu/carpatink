-- Pure drawing instructions, shared by the Kindle and the local desktop viewer.
local L={}
local function pixels(n) return math.floor(n+0.5) end
local function chars(s) return tostring(s):gmatch("[^\128-\191][\128-\191]*") end

function L.draw(a,v,capacity,state,clockNow)
    local out={}
    local function rect(x,y,w,h,gray)
        out[#out+1]={"r",pixels(x),pixels(y),w,h,gray}
    end
    local function put(name,x,y,reverse)
        local f=assert(a[name],"atlas: "..name)
        out[#out+1]={"s",pixels(x),pixels(y),f[1],f[2],f[3],f[4],reverse or false}
    end
    local function width(s,font)
        local n=0
        for c in chars(s) do n=n+assert(a[font..c],"glyph: "..c)[3] end
        return n
    end
    local fonts={b31="b27",b27="b25",b25="b22",b22="r20",r24="r22",r22="r20",r20="r17"}
    local function label(s,font,x,cy,limit,anchor,reverse)
        local span=width(s,font)
        while limit and span>limit and fonts[font] do
            font=fonts[font]
            span=width(s,font)
        end
        assert(not limit or span<=limit,"text overflow: "..s)
        if anchor=="middle" then x=x-span/2 elseif anchor=="end" then x=x-span end
        x=pixels(x)
        for c in chars(s) do
            local tile=font..c
            put(tile,x,cy-a[tile][4]/2,reverse)
            x=x+a[tile][3]
        end
        return x
    end
    local function rule(x,y,h) rect(x,y,2,h,136) end
    rect(0,0,800,600,255)
    put("title",23,7)
    rect(190,21,2,30,0)
    if not v then
        label("Stație meteo","r24",213,35,350)
        put("scenefaird",250,73)
        put("cloud-sun44",35,117)
        label("Brașov","b31",31,191,200)
        label("Open-Meteo","r22",31,231,207)
        rect(0,70,800,3,0)
        rect(0,292,800,54,0)
        label(state=="loading" and "Se descarcă prognoza..." or "Nu am putut actualiza vremea","b27",400,319,748,"middle",true)
        label("Verifică rețeaua Wi-Fi și ora dispozitivului.","r24",400,412,738,"middle")
        label("Atinge pentru actualizare.","b25",400,471,740,"middle")
        label("Pe Kindle, ține apăsat pentru a ieși.","r22",400,529,734,"middle")
        return out
    end
    label(width(v.date,"r24")<=321 and v.date or v.short,"r24",212,36,322)
    put(state=="offline" and "wifi-off23" or "refresh-cw23",553,24)
    label(clockNow or v.when,"b22",585,35,72)
    if capacity then
        rect(674,26,33,19,0)
        rect(707,31,3,9,0)
        rect(677,29,27,13,255)
        local charge=pixels(math.max(0,math.min(capacity,100))*0.23)
        if charge>0 then rect(679,31,charge,9,0) end
        label(tostring(math.floor(capacity)).."%","b22",718,35,78)
    else
        label("Ora RO","r20",775,35,105,"end")
    end
    put(v.scene,250,73)
    -- Clear of the trees even at −20 degrees.
    local large=width(v.temp,"big")<=147
    local last=label(v.temp,large and "big" or "big2",20,140,196)
    label("°C","deg",last+3,114,80)
    rect(0,70,800,3,0)
    label(v.condition,"b31",25,224,221)
    label("Resimțită "..v.feel.." °C","r24",26,263,211)
    local by="Open-Meteo"
    local pane=width(by,"r17")+18
    rect(800-pane,266,pane,26,0)
    label(by,"r17",800-pane+9,279,nil,nil,true)
    rect(0,292,800,54,0)
    local ico,msg,amount=v.alertIcon,v.alert,v.amount
    if state=="offline" then ico,msg,amount="wifi-off","Actualizare eșuată · Date salvate",v.when
    elseif state=="loading" then ico,msg,amount="refresh-cw","Se actualizează prognoza...",v.when
    elseif state=="stale" then ico,msg,amount="wifi-off","Prognoză veche · Ultimele date",v.when
    elseif state=="low" then ico,msg,amount="refresh-cw","Baterie descărcată · Actualizări oprite","" end
    put(ico.."31",23,304,true)
    local boundary=amount~="" and 800-46-width(amount,"b25") or 790
    label(msg,"b25",68,319,boundary-86,nil,true)
    if amount~="" then
        rect(boundary,305,2,28,255)
        label(amount,"b25",776,319,170,"end",true)
    end
    for i,slot in ipairs(v.hours) do
        local center=pixels(8+(i-0.5)*784/6)
        if i>1 then rule(center-66,361,134) end
        label(slot.when,"b22",center,371,120,"middle")
        put(slot.icon.."44",center-22,390)
        label(slot.temp,"b34",center,455,120,"middle")
        local pw=width(slot.chance,"r20")
        put("droplet18",center-(pw+22)/2,477)
        label(slot.chance,"r20",center-(pw+22)/2+22,486,91)
    end
    rect(0,510,800,3,0)
    for i,s in ipairs({{"wind","Vânt "..v.dir,v.wind},{"droplets","Umiditate",v.humidity},
            {"gauge","Presiune",v.pressure},{"sunset","Apus",v.sunset}}) do
        local center=106+(i-1)*196
        if i>1 then rule(center-99,527,58) end
        local left=center-(width(s[2],"r22")+31)/2
        put(s[1].."23",left,526)
        label(s[2],"r22",left+31,538,158)
        if i==3 then
            label(tostring(s[3]),"b27",403,571,60)
            label("mmHg","r17",457,574,55)
            local values=v.pressureSeries or {}
            if #values>=2 then
                local low,high=values[1],values[1]
                for _,value in ipairs(values) do
                    low=math.min(low,value)
                    high=math.max(high,value)
                end
                local middle=(low+high)/2
                local span=math.max(high-low,3)
                local x0,x1=519,587
                local previousX,previousY
                rect(x0,584,x1-x0+2,1,190)
                for index,value in ipairs(values) do
                    local x=pixels(x0+(index-1)*(x1-x0)/(#values-1))
                    local y=pixels(570-(value-middle)*24/span)
                    if previousX then
                        for step=previousX,x do
                            rect(step,previousY+(y-previousY)*(step-previousX)/(x-previousX),2,2,0)
                        end
                    end
                    previousX,previousY=x,y
                end
                rect(previousX-1,previousY-1,4,4,0)
            end
        else
            label(s[3],"b27",center,573,183,"middle")
        end
    end
    return out
end
return L
