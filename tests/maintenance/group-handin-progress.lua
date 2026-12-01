-- Restore the signatures written before the 0.4.4 ready-to-turn-in
-- conditions. Test every hand-in and ensure neighbouring rows stay intact.
local h = dofile("tests/maintenance/harness.lua")
h.root = assert(arg[1])
local ns = h.ns
SendaFH = ns
h.load("SendaFH/Core/Guides.lua")
h.load("SendaFH/Core/Engine.lua")
h.load("SendaFH/Core/ProgressMigrations.lua")
local own = h.find(ns.Engine.SelectTab, "Own")
local quests = {
    [91923]=true, [92446]=true, [92959]=true, [94679]=true, [95912]=true,
    [95986]=true, [95991]=true, [3701]=true, [96105]=true, [94533]=true,
    [95992]=true, [95882]=true, [3062]=true, [8283]=true,
}
local seen = {}
ns.KeepLevelingRoute = function() return false end
ns.PartWants = function() return true end
ns.RetireGuides = function() end
ns.RegisterGuide = function(guide)
    if guide.category ~= "Leveling" then return end
    local prior = { id=guide.id, faction=guide.faction, classes=guide.classes, races=guide.races, steps={} }
    local affected = {}
    for i, step in ipairs(guide.steps) do
        prior.steps[i] = step
        local gate = step.when and step.when[1]
        if gate and gate.k=="complete" and quests[gate.q] then
            for _, goal in ipairs(step.goals) do
                if goal.t=="turnin" and goal.quest==gate.q then
                    local original = {}
                    for field,value in pairs(step) do original[field]=value end
                    original.when = #step.when > 1 and {unpack(step.when,2)} or nil
                    prior.steps[i], affected[i], seen[gate.q] = original,true,true
                end
            end
        end
    end
    if not next(affected) then return end
    local old, new = own.progressKeys(prior).steps, own.progressKeys(guide).steps
    local steps, goals, refresh = ns.MaintenanceProgress(guide.id,old,new)
    assert(steps and goals and refresh, guide.id)
    for i, row in ipairs(old) do
        assert(steps[i]==i and (refresh[i] or false)==(affected[i] or false), guide.id.." step "..i)
        for j in ipairs(row) do
            local slot=i..":"..j
            assert(goals[slot]==slot, guide.id.." goal "..slot)
        end
    end
end
for _,pack in ipairs({"SendaFH_Guides","SendaFH_Guides_Alliance","SendaFH_Guides_Horde"}) do
    h.load(pack.."/Guides.lua")
end
for q in pairs(quests) do assert(seen[q],q) end
print("All 14 group hand-ins retain their marks and recheck readiness.")
