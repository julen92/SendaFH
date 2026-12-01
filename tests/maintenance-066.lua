-- Run with Lua 5.1 from the repository root: lua tests/maintenance-066.lua addon
local root = (arg and arg[1]) or "addon"
local function noop() end
local player = {level=60, faction="Alliance", race="Skyborne", class="MAGE"}
local completed, carried = {}, {}
local ns = {
    L=setmetatable({}, {__index=function(_,key) return key end}),
    RegisterDefaults=noop, RegisterCommand=noop, RegisterPack=noop, Debug=noop,
    RegisterEvent=noop, On=noop, OnLogin=noop, OnInit=noop, Hooks={ItemClick=noop},
    Get=function() return true end, Data={Pack=function() return true end},
    Compat={
        IsQuestCompleted=function(q) return completed[q] == true end,
        IsOnQuest=function(q) return carried[q] == true end,
        IsQuestReadyForTurnIn=function() return false end,
        GetPlayerInfo=function() return player end,
        GetPlayerFaction=function() return player.faction end,
        Supports=function() return false end, MapName=tostring
    }
}
SendaFH=ns
local function loadFile(path)
    assert(loadfile(root.."/"..path))("SendaFH",ns)
end
loadFile("SendaFH/Lookup/Codex.lua")
loadFile("SendaFH/Lookup/Sources.lua")
loadFile("SendaFH/Lookup/Guide.lua")
loadFile("SendaFH/Dungeons/Dungeons.lua")
loadFile("SendaFH/Dungeons/Pickup.lua")
loadFile("SendaFH/Quests/QuestDB.lua")
for _,name in ipairs({"Meta","Quests1","Quests2","Npcs1","Npcs2","Npcs3","Dungeons1","RouteQuest1","RouteNpc1"}) do
    loadFile("SendaFH_Codex/"..name..".lua")
end
loadFile("SendaFH_QuestDB/Quests.lua")
ns.PlayerPoint=function() return {map=1455,x=43.5,y=52.6} end
local codex,lookup,dungeons=ns.Codex,ns.Lookup,ns.Dungeons
local closure=assert(codex.Quest(94893))
assert(closure.start.npc[1]==257558 and #closure.start.item==0)
local questDB=assert(ns.QuestDB.GetQuest(94893))
assert(questDB.start.npc[1]==257558 and #questDB.start.item==0)
local hyjal=assert(codex.Quest(95766))
assert(hyjal.pre[1]==91770 and hyjal.pre[2]==91923)
local expectedNames={["Just Compensation"]=true,["Anthion's Parting Words"]=true,["Saving the Best for Last"]=true,["An Earnest Proposition"]=true}
local classes={"WARRIOR","PALADIN","HUNTER","ROGUE","PRIEST","SHAMAN","MAGE","WARLOCK","DRUID"}
local mask={WARRIOR=1,PALADIN=2,HUNTER=4,ROGUE=8,PRIEST=16,SHAMAN=64,MAGE=128,WARLOCK=256,DRUID=1024}
local all, tested, eligible={},0,0
for _,key in ipairs({"stratholme","scholomance","blackrock-spire","blackrock-depths","dire-maul"}) do
    for _,q in ipairs(dungeons.Quests(key)) do
        if expectedNames[q.title] then
            local r=assert(codex.Quest(q.id),q.id)
            assert(r.classes and r.classes>0 and ns.QuestDB.GetQuest(q.id).classes==r.classes,q.id)
            all[q.id]=r
        end
    end
end
for _,side in ipairs({"Alliance","Horde"}) do
    for _,class in ipairs(classes) do
        player.faction,player.class=side,class
        lookup.PlayerInfo()
        for id,r in pairs(all) do
            completed={}
            local own=r.classes==mask[class] and r.faction==(side=="Horde" and "H" or "A")
            local needs=#r.pre>0 or #r.preAny>0
            assert(lookup.SetQuestAvailable(r,player)==(own and not needs),"before "..id.." "..side.." "..class)
            for _,q in ipairs(r.pre) do completed[q]=true end
            if r.preAny[1] then completed[r.preAny[1]]=true end
            assert(lookup.SetQuestAvailable(r,player)==own,"after "..id.." "..side.." "..class)
            if own then eligible=eligible+1 end
            tested=tested+1
        end
    end
end
assert(eligible>35 and tested>=700)
-- Exercise the real dungeon pickup entry point. All unrelated quests have
-- already been turned in so that only one class-set family remains.
local target=84166
assert(all[target])
player.class,player.faction="PALADIN","Alliance"
local baseDone=ns.Compat.IsQuestCompleted
local donePre=false
ns.Compat.IsQuestCompleted=function(id)
    if id==8977 then return donePre end
    if all[id] and all[id].title=="Just Compensation" then return false end
    return true
end
local function selected()
    local plan=assert(dungeons.PickupPlan("stratholme"))
    local ids={}
    for _,entry in ipairs(plan.take) do ids[entry.quest.id]=true end
    return ids
end
assert(not selected()[target])
donePre=true
assert(selected()[target])
player.class="MAGE"
assert(not selected()[target])
player.class="PALADIN";player.faction="Horde"
assert(not selected()[target])
ns.Compat.IsQuestCompleted=baseDone
print("Dungeon sets: "..tested.." class/faction/quest combinations with and without prerequisites; real pickup and quest databases passed.")

local pack
ns.RegisterPack=function(info) pack=info end
loadFile("SendaFH_Guides/Pack.lua")
local toc = assert(io.open(root.."/SendaFH/SendaFH.toc", "r"))
local version = assert(toc:read("*a"):match("## Version: ([^\r\n]+)"))
toc:close()
assert(pack.id == "guides" and pack.version == version)

local paths={"SendaFH_Guides","SendaFH_Guides_Alliance","SendaFH_Guides_Horde"}
ns.PartWants=function() return true end
ns.RetireGuides=noop
for _,legacy in ipairs({false,true}) do
    local defs={}
    ns.RegisterGuide=function(def) defs[def.id]=def end
    ns.KeepLevelingRoute=function() return legacy end
    for _,folder in ipairs(paths) do loadFile(folder.."/Guides.lua") end
    local hy=defs["forever/50-60/mount-hyjal"]
    local completedAt,acceptedAt
    for index,step in ipairs(hy.steps) do
        for _,goal in ipairs(step.goals) do
            if goal.t=="turnin" and goal.quest==91923 then completedAt=index end
            if goal.t=="accept" and goal.quest==95766 then
                assert(not acceptedAt and step.when[1].k=="turnedin" and step.when[1].q==91923)
                assert(goal.preAll[1]==91770 and goal.preAll[2]==91923)
                acceptedAt=index
            end
        end
    end
    assert(completedAt and acceptedAt==completedAt+1)
    local pylons={}
    for _,s in ipairs(defs["forever/40-50/shendralas"].steps) do
        for _,g in ipairs(s.goals) do
            if g.quest==96018 and g.oi then
                assert(g.t=="use" and g.item==271882 and (g.oi==2 or g.oi==3))
                assert(not s.when or #s.when==0)
                pylons[g.oi]=true
            end
        end
    end
    assert(pylons[2] and pylons[3])
    local found=false
    for _,s in ipairs(defs["forever/alliance/40-50/01b-riverglades"].steps) do
        for _,g in ipairs(s.goals) do
            if g.quest==94893 and g.t=="accept" then
                assert(g.npc==257558 and not g.item and g.map==2548 and g.x==66.57 and g.y==80.96)
                found=true
            end
        end
    end
    assert(found)
    local vest,learnAt,trainers=nil,nil,{}
    for i,s in ipairs(defs["forever/professions/tailoring"].steps) do
        for _,g in ipairs(s.goals) do
            if g.t=="craft" and g.spell==12048 then assert(g.untilSkill==200);vest=i end
            if g.t=="learn" and g.spell==12072 then
                trainers[g.only.factions[1]]=g.npc
                assert(g.map and g.x and g.y);learnAt=i
            end
        end
    end
    assert(vest<learnAt and trainers.Alliance==11052 and trainers.Horde==2399)
end
print("Both editions: Hyjal, each pylon, Demar Brant and faction tailoring trainers passed.")
