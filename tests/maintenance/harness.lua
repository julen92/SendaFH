-- Isolated Lua 5.1 harness: real addon modules, controlled game inputs.
local H = {}
H.time, H.c, H.x, H.y, H.z, H.indoors = 100, 0, 0, 0, nil, false
H.settings, H.events, H.callbacks, H.login = {}, {}, {}, {}
H.ns = { L = setmetatable({}, { __index = function(_, k) return k end }) }
local ns = H.ns
GetTime = function() return H.time end
debugprofilestop = function() return 0 end
UnitAffectingCombat = function() return H.combat or false end
ns.RegisterDefaults = function(prefix, values)
    for k,v in pairs(values) do if H.settings[prefix..'.'..k] == nil then H.settings[prefix..'.'..k] = v end end
end
ns.Get = function(k) return H.settings[k] end
ns.Set = function(k,v) H.settings[k]=v end
ns.On = function(name, fn) H.events[name] = H.events[name] or {}; table.insert(H.events[name],fn) end
ns.Fire = function(name, ...)
    for _,fn in ipairs(H.events[name] or {}) do fn(...) end
end
ns.SafeCall = function(fn,...) return fn(...) end
H.gameEvents={}
ns.RegisterEvent = function(name,fn)
    H.gameEvents[name]=H.gameEvents[name] or {}; table.insert(H.gameEvents[name],fn)
end
function H.gameEvent(name)
    for _,fn in ipairs(H.gameEvents[name] or {}) do fn(nil,name) end
end
ns.RegisterCommand = function() end
ns.OnInit = function() end
ns.OnLogin = function(fn) table.insert(H.login,fn) end
ns.IsLoggedIn = function() return true end
ns.Print = function() end
ns.CharState = function() H.char=H.char or {flags={}}; return H.char end
ns.State = ns.CharState
ns.Hidden = function() return false end
ns.ArrowHidden = function() return false end
ns.PlaySound = function() H.sounds=(H.sounds or 0)+1 end
PlaySound = ns.PlaySound
C_Timer = { NewTicker = function() return {Cancel=function() end} end, After=function(_,fn) table.insert(H.callbacks,fn) end }
ns.Compat = {
    MapToWorld=function(map,x,y) return map,x,y end,
    GetPlayerWorldPosition=function() return H.c,H.x,H.y end,
    GetPlayerMapPosition=function() return H.c,H.x,H.y end,
    GetPlayerUnitPosition=function() return H.x,H.y,H.z,H.c end,
    GetPlayerFacing=function() return H.facing or 0 end,
    GetPlayerFaction=function() return 'Alliance' end,
    GetPlayerLevel=function() return 20 end,
    InCombat=function() return H.combat or false end,
    IsIndoors=function() return H.indoors end,
    IsOnTaxi=function() return H.taxi or false end,
    IsInInstance=function() return false end,
    IsGhost=function() return false end,
    GetRunSpeed=function() return 7 end,
    GetMapName=function() return 'Test map' end,
    GetItemCount=function() return 0 end,
    GetItemCooldown=function() return nil end,
    GetQuestTimers=function() return {} end,
}
ns.Guides = {}
ns.Engine = { GetWaypoint=function() return H.target end, GetStepIndex=function() return 1 end }
function H.load(path)
    assert(loadfile(H.root..'/'..path))('SendaFH',ns)
end
function H.find(fn,name,seen)
    seen=seen or {}; if seen[fn] then return end; seen[fn]=true
    for i=1,100 do
        local k,v=debug.getupvalue(fn,i); if not k then break end
        if k==name then return v end
        if type(v)=='function' then local got=H.find(v,name,seen); if got~=nil then return got end end
    end
end
-- Real waypoint-selection functions with quest/UI predicates supplied by the fixture.
return H
