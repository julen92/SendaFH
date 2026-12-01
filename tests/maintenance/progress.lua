-- Both route editions on both factions, including two consecutive logins.
-- Pass a previously published addon directory as the second argument.
local target, origin = assert(arg[1]), assert(arg[2])
local identical = arg[3] == "same"
local function check(side, legacy)
    local H = dofile("tests/maintenance/harness.lua")
    local ns = H.ns
    H.root = target
    SendaFH=ns;H.load('SendaFH/Core/Guides.lua');H.load('SendaFH/Core/Engine.lua');H.load('SendaFH/Core/ProgressMigrations.lua')
    ns.KeepLevelingRoute=function()return legacy end;ns.PartWants=function()return true end;ns.RetireGuides=function()end
    ns.Compat.GetPlayerFaction=function()return side end
    local function defs(path)
     H.root=path;local d={};ns.RegisterGuide=function(g)d[g.id]=g end
     for _,n in ipairs({'SendaFH_Guides','SendaFH_Guides_Alliance','SendaFH_Guides_Horde'})do H.load(n..'/Guides.lua')end
     return d
    end
    local target=H.root
    local a,b=defs(origin),defs(target);local O=H.find(ns.Engine.SelectTab,'Own')
    local restore
    for _,fn in ipairs(H.login)do restore=restore or H.find(fn,'restoredTab')end
    local transitions=0
    for _,id in ipairs({'forever/50-60/mount-hyjal','forever/40-50/shendralas','forever/professions/tailoring','forever/alliance/40-50/01b-riverglades'})do
     local old,new=a[id],b[id];local keys=O.progressKeys(old)
     local steps,goals,refresh=ns.MaintenanceProgress(id,keys.steps,O.progressKeys(new).steps)
     if identical then
      assert(O.sameProgress(keys,O.progressKeys(new)),id..' changed objective identities')
      steps,goals,refresh={},{},{}
      for i,step in ipairs(old.steps) do
       steps[i]=i
       for j=1,#step.goals do local key=i..':'..j;goals[key]=key end
      end
     end
     assert(steps and goals,id)
     local manual,skipped,expected,skippedNew,held={},{},{},{},{}
     for i,s in ipairs(old.steps) do
      assert(steps[i],id..' step '..i)
      held[i]=true
      assert(new.steps[steps[i]].title==s.title or id:find('tailoring'),id..' wrong step '..i)
      for j,g in ipairs(s.goals)do
       local key=i..':'..j;local to=assert(goals[key],id..' '..key)
       local x,y=to:match('^(%d+):(%d+)$');local nextGoal=new.steps[tonumber(x)].goals[tonumber(y)]
       assert(nextGoal.quest==g.quest and nextGoal.spell==g.spell,id..' target '..key)
       if g.quest==96018 and g.t=='kill' then assert(nextGoal.t=='use' and nextGoal.oi==g.oi and nextGoal.item==271882) end
       if not identical and g.spell==12072 and g.t=='learn' then assert(nextGoal.only.factions[1]==side)end
       if g.t~='accept' then manual[key]=true;expected[to]=true end
       if j==1 then skipped[key]=true;skippedNew[to]=true end
      end
     end
     local pin=id:find('hyjal') and 24 or 10;skipped[pin]=true;skippedNew[steps[pin]]=true
     H.char={tabs={id},guide=id,activeTab=1,flags={custom=true},pins={[id]={step=pin,done=false}},
      skipped={[id]=skipped},when={[id]=held},manual={[id]=manual},goalKeys={[id]=keys},guideEnds={[id]={shown=true}}}
     for pass=1,2 do
      local tab=restore(new);assert(tab.pin==steps[pin] and H.char.flags.custom)
      for k in pairs(expected)do assert(H.char.manual[id][k],id..' lost '..k)end
      for k in pairs(H.char.manual[id])do assert(expected[k],id..' gained '..k)end
      for k in pairs(skippedNew)do assert(H.char.skipped[id][k],id..' lost skip '..k)end
      for k in pairs(H.char.skipped[id])do assert(skippedNew[k],id..' gained skip '..k)end
      for i,n in pairs(steps)do assert((H.char.when[id][n] or false)==not refresh[i],id..' condition '..i)end
      assert(H.char.tabs[1]==id and H.char.guideEnds[id].shown and H.char.pins[id].done==false)
     end
     transitions=transitions+1
    end
    assert(transitions == 4)
end
for _,side in ipairs({"Alliance","Horde"}) do
    check(side,false)
    check(side,true)
end
print("16 guide transitions passed for "..origin)
