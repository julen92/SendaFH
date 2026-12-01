-- Compare a direct upgrade with opening the same save in the intermediate release first.
local target, middle, origin = assert(arg[1]), assert(arg[2]), assert(arg[3])
local ids = {
    'forever/class/druid/bear-form', 'forever/alliance/30-40/01-hillsbrad-foothills',
    'forever/alliance/40-50/01b-riverglades', 'forever/horde/40-50/06-azshara',
    'forever/50-60/mount-hyjal', 'forever/40-50/shendralas', 'forever/professions/tailoring',
}

local function equal(a, b)
    if type(a) ~= 'table' or type(b) ~= 'table' then return a == b end
    for k,v in pairs(a) do if not equal(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end

local function engine(path, side, legacy)
    local h = dofile('tests/maintenance/harness.lua')
    local ns = h.ns
    h.root, SendaFH = path, ns
    h.load('SendaFH/Core/Guides.lua')
    h.load('SendaFH/Core/Engine.lua')
    h.load('SendaFH/Core/ProgressMigrations.lua')
    ns.KeepLevelingRoute = function() return legacy end
    ns.PartWants = function() return true end
    ns.RetireGuides = function() end
    ns.Compat.GetPlayerFaction = function() return side end
    h.guides = {}
    ns.RegisterGuide = function(g) h.guides[g.id] = g end
    for _, pack in ipairs({'SendaFH_Guides','SendaFH_Guides_Horde','SendaFH_Guides_Alliance'}) do
        h.load(pack..'/Guides.lua')
    end
    h.own = h.find(ns.Engine.SelectTab, 'Own')
    for _, fn in ipairs(h.login) do h.restore = h.restore or h.find(fn, 'restoredTab') end
    return h
end

local function save(old, id)
    local marks, skips, held = {}, {}, {}
    for i, step in ipairs(old.guides[id].steps) do
        held[i] = true
        for j, goal in ipairs(step.goals) do
            local key = i..':'..j
            if goal.t ~= 'accept' then marks[key] = 'tick' end
            if j == 1 then skips[key] = true end
        end
    end
    return { tabs={id}, guide=id, activeTab=1, manual={[id]=marks}, skipped={[id]=skips},
        pins={[id]={step=10,done=false}}, pinnedQuests={[783]=true}, when={[id]=held},
        goalKeys={[id]=old.own.progressKeys(old.guides[id])}, guideEnds={[id]={shown=true}}, flags={custom=true} }
end

local function restore(h, char, id)
    h.char, SendaFH = char, h.ns
    local tab = h.restore(h.guides[id])
    assert(tab.pin and h.char.flags.custom and h.char.pinnedQuests[783], id)
end

local count = 0
for _, side in ipairs({'Alliance','Horde'}) do
    for _, legacy in ipairs({false,true}) do
        local old, mid, current = engine(origin,side,legacy), engine(middle,side,legacy), engine(target,side,legacy)
        for _, id in ipairs(ids) do
            local direct, staged = save(old,id), save(old,id)
            restore(mid,staged,id)
            for pass=1,2 do
                restore(current,direct,id)
                restore(current,staged,id)
                for _, field in ipairs({'tabs','guide','activeTab','manual','skipped','pins','pinnedQuests','when','goalKeys','guideEnds','flags'}) do
                    assert(equal(direct[field],staged[field]), id..' '..side..' '..field..' login '..pass)
                end
            end
            count = count + 1
        end
    end
end
print(count..' direct upgrades match staged upgrades on two logins')
