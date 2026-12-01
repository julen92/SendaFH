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
for _, file in ipairs({"Meta.lua", "Quests1.lua", "Quests2.lua", "RouteQuest1.lua"}) do
    loadPack("SendaFH_Codex", file)
end
loadPack("SendaFH_QuestDB", "Quests.lua")
N.KeepLevelingRoute = function() return legacy end
-- Inspect every class, race and faction, including parts normally loaded on demand.
N.PartWants = function() return true end
N.RetireGuides = function() end
local seen, missing, fields = {}, {}, 0
local steps, goals, questGoals = 0, 0, 0
local questLimits = {}
local function questLimit(id)
    if questLimits[id] then return questLimits[id] end
    local db = N.QuestDB.QuestRecord(id)
    local codex = N.Codex.Quest(id)
    assert(db or codex, "Unknown quest "..id)
    local limit = #(codex and codex.objectives or {})
    -- The quest table stores triples with optional counts, so it can have holes.
    for i in pairs(db and db[N.QuestDB.F.OBJ] or {}) do
        if (i - 1) % 3 == 0 then limit = math.max(limit, (i + 2) / 3) end
    end
    questLimits[id] = limit
    return limit
end
local native = false
N.RegisterGuide = function(g)
    assert(not seen[g.id], "Duplicate guide "..g.id)
    seen[g.id] = true
    if g.stepsSrc then g.steps = assert(loadstring(g.stepsSrc))() end
    local invalid = N.Guides.Validate(g)
    assert(not invalid, g.id .. " rejected by the guide engine: " .. tostring(invalid))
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
    for si,step in ipairs(g.steps) do
        steps = steps + 1
        local whole = {}
        check(step.title); check(step.note)
        for gi,goal in ipairs(step.goals) do
            goals = goals + 1
            local at = g.id.." step "..si.." goal "..gi
            if goal.quest then
                questGoals = questGoals + 1
                local limit = questLimit(goal.quest)
                assert(not goal.oi or (goal.oi >= 1 and goal.oi % 1 == 0 and (limit == 0 or goal.oi <= limit)), "Unknown objective at "..at)
                if goal.t == "complete" and not goal.oi and not goal.only and not goal.optional then
                    assert(not whole[goal.quest], "Repeated whole-quest objective at "..at)
                    whole[goal.quest] = true
                end
            end
            assert((goal.x == nil) == (goal.y == nil) and
                (not goal.x or goal.map and goal.x >= 0 and goal.x <= 100 and goal.y >= 0 and goal.y <= 100), "Invalid coordinates at "..at)
            check(goal.note); check(goal.text)
            if goal.t == "kill" and not goal.npc then check(goal.target) end
        end
    end
end
for _,folder in ipairs(folders) do loadPack(folder, "Guides.lua") end
loadPack("SendaFH_Guides", "Polestar044.lua")
loadPack("SendaFH_Guides", "Professions044.lua")
-- The two original AoE guides are authored directly in Spanish.
native = true
loadPack("SendaFH_Guides", "AoE.lua")
local ids = {}
for id in pairs(seen) do ids[#ids+1] = id end
table.sort(ids)
return {ids=ids, fields=fields, missing=missing, steps=steps, goals=goals, questGoals=questGoals}
