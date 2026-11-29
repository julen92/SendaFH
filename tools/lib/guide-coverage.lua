-- Loaded by senda-guide-audit.js after the core, with one Spanish client locale.
local root, locale, legacy, folders = ...
local N = SendaFH
local function loadPack(folder, file)
    assert(loadfile(root .. "/" .. folder .. "/" .. file))(folder, N)
end
local catalog
local registerTexts = N.RegisterGuideTexts
N.RegisterGuideTexts = function(language, pack, entries)
    assert(language == locale and pack == "guides")
    catalog = entries
    return registerTexts(language, pack, entries)
end
loadPack("SendaFH_Guides_" .. locale, "Texts.lua")
N.KeepLevelingRoute = function() return legacy end
-- Inspect every class, race and faction, including parts normally loaded on demand.
N.PartWants = function() return true end
N.RetireGuides = function() end
local seen, missing, fields = {}, {}, 0
local native = false
N.RegisterGuide = function(g)
    assert(not seen[g.id], "Duplicate guide "..g.id)
    seen[g.id] = true
    if g.stepsSrc then g.steps = assert(loadstring(g.stepsSrc))() end
    local entries = catalog.guides[g.id] or {}
    local function check(value)
        if type(value) ~= "string" or value == "" then return end
        fields = fields + 1
        if native or entries[value] or N.SendaGuideText[value] then return end
        local expanded = value:gsub("{([%a]+:%d+)}", g.names or {})
        if N.SendaGuideText[expanded] then return end
        -- A field consisting of entity tokens and punctuation is localized by Names.
        if not value:gsub("{[%a]+:%d+}", ""):find("[%a\128-\255]") then return end
        missing[g.id] = missing[g.id] or {}
        missing[g.id][value] = true
    end
    check(g.title); check(g.why); check(g.pitch)
    for _,v in ipairs(g.pros or {}) do check(v) end
    for _,v in ipairs(g.cons or {}) do check(v) end
    for _,v in ipairs(g.reward or {}) do check(v.text) end
    for _,step in ipairs(g.steps) do
        check(step.title); check(step.note)
        for _,goal in ipairs(step.goals) do
            check(goal.note); check(goal.text)
            if goal.t == "kill" and not goal.npc then check(goal.target) end
        end
    end
end
for _,folder in ipairs(folders) do loadPack(folder, "Guides.lua") end
-- The two original AoE guides are authored directly in Spanish.
native = true
loadPack("SendaFH_Guides", "AoE.lua")
local ids = {}
for id in pairs(seen) do ids[#ids+1] = id end
table.sort(ids)
return {ids=ids, fields=fields, missing=missing}
