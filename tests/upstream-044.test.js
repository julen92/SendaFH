'use strict';
const { test } = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');
const { ADDONS, runAddon } = require('./helpers/lua');
const file = (name) => JSON.stringify(path.join(ADDONS, name).replace(/\\/g, '/'));
const files = ['Core/Core.xml', 'Lookup/Lookup.xml', 'Dungeons/Dungeons.xml'];
function run(script, locale = 'esES') {
	return runAddon({
		stubs: ['stub_world.lua'], before: `GetLocale=function() return "${locale}" end`,
		addons: [{ name: 'SendaFH', files }], script: 'stub.login()\nlocal ns = SendaFH\n' + script,
	}).emitted;
}

for (const locale of ['esES', 'esMX']) test('the native engine accepts all twelve new guides in ' + locale, () => {
	const [count] = run(`
	ns.PartWants = function() return true end
	local register = ns.RegisterGuide
	ns.RegisterGuide = function(g)
		local ok, why = register(g)
		if g.id:match("dungeon%-set%-2$") or g.id:match("/lockpicking$") or g.id:match("/herbalism%-mining$") or g.id:match("/fishing%-cooking$") then
			assert(ok, g.id.." "..tostring(why))
		end
		return ok, why
	end
	assert(loadfile(${file('SendaFH_Guides/Pack.lua')}))("SendaFH_Guides", {})
	assert(loadfile(${file('SendaFH_Guides/Guides.lua')}))("SendaFH_Guides", {})
	assert(loadfile(${file('SendaFH_Guides/Polestar044.lua')}))("SendaFH_Guides", {})
	assert(loadfile(${file('SendaFH_Guides/AoE.lua')}))("SendaFH_Guides", {})
	local sizes = {lockpicking=14, ["herbalism-mining"]=27, ["fishing-cooking"]=83}
	for name, size in pairs(sizes) do
		local guide = assert(ns.Guides.Get("forever/professions/"..name), name)
		assert(#guide.steps == size)
	end
	for _, class in ipairs({"warrior","mage","druid","hunter","priest","warlock","shaman","paladin","rogue"}) do
		local g = assert(ns.Guides.Get("forever/class/"..class.."/dungeon-set-2"), class)
		assert(#g.steps == 61 and g.classes[1] == class:upper())
	end
	assert(ns.Guides.Get("forever-hispano/mago-escarcha-aoe"))
	local fishing = ns.Guides.Get("forever/professions/fishing-cooking")
	local goal = fishing.steps[4].goals[1]
	assert(goal.t == "equip" and goal.item == 6256)
	local worn = 0
	IsEquippedItem = function(item) return worn == item end
	assert(not ns.Compat.IsItemEquipped(6256))
	worn = 6256
	assert(ns.Compat.IsItemEquipped(6256))
	emit(12)`, locale);
	assert.equal(count, 12);
});

for (const locale of ['esES', 'esMX']) test('six profession routes load with translated steps and mutually exclusive branches in ' + locale, () => {
	const [total] = run(`
		local E, w = ns.Engine, stub.world
		assert(loadfile(${file('SendaFH_Guides/Pack.lua')}))("SendaFH_Guides", {})
		assert(loadfile(${file('SendaFH_Guides/Professions044.lua')}))("SendaFH_Guides", {})
		assert(loadfile(${file('SendaFH_Guides_' + locale + '/Texts.lua')}))()
		local sizes = {camping=59, ["mining-engineering"]=268, ["mining-blacksmithing"]=392,
			["herbalism-alchemy"]=89, ["skinning-leatherworking"]=230, ["tailoring-enchanting"]=201}
		local guides, total = {}, 0
		for name, size in pairs(sizes) do
			local g=assert(ns.Guides.Get("forever/professions/"..name),name)
			ns.GuideTexts.Refresh(g)
			assert(#g.steps==size and #g.steps[1].goals[1].candidates>0)
			for i,step in ipairs(g.steps) do
				local gather,auction = step.goals[1],step.goals[2]
				if gather.t=="collect" and auction and auction.auctionHouse then
					assert(gather.item==auction.item and gather.count==auction.count)
					assert(gather.either and auction.either, name.." step "..i)
				end
			end
			guides[name], total = g, total + #g.steps
		end
		local camp = guides.camping
		assert(camp.title=="Acampada" and camp.steps[59].title:find("Siéntate",1,true))
		local function sample(id,steps)
			local key="forever/professions/test-"..id
			local route={}
			for i,s in ipairs(steps) do route[i]={title=s.title, goals=s.goals, when=s.when} end
			assert(ns.RegisterGuide({id=key, pack="guides", title=id, zone=1453, steps=route}))
			assert(E.SetGuide(key)); stub.advance(0.5)
		end
		local task = function(t) return {goals={{t="task",text=t}}} end
		w.addMap(1453,{name="Stormwind",c=0,left=3000,right=1500,top=1500,bottom=500})
		w.addMap(1454,{name="Orgrimmar",c=1,left=3000,right=1500,top=1500,bottom=500})
		for _,side in ipairs({"Horde","Alliance"}) do
			w.faction=side
			w.moveTo(side=="Horde" and 1454 or 1453,50,50)
			for name,route in pairs(guides) do
				assert(E.SetGuide(route.id));stub.advance(0.5)
				local view=assert(E.GetStepView(1))
				local waypoint=assert(E.GetWaypoint(),name.." first trainer for "..side)
				assert(view.goals[1].npc and waypoint.map and waypoint.x and waypoint.y)
			end
		end
		w.moveTo(1453,50,50)
		local choices=guides["mining-blacksmithing"].steps[100]
		local opt
		for i,goal in ipairs(choices.goals) do
			if goal.t=="spec" and goal.spell==9788 and ns.Guides.Matches(goal.only,{faction="Alliance"}) then opt=i;break end
		end
		assert(opt,"Alliance armorsmith")
		local branch=task("armour");branch.when={{k="spec",spell=9788,specs={9787,9788}}}
		sample("spec",{choices,branch,task("finish")})
		assert(E.GetStepIndex()==1 and E.ToggleGoal(1,opt))
		assert(E.GetStepIndex()==2 and E.GoalDone(1,opt),"chosen branch")
		assert(ns.CharState().professionPicks["9787,9788"]==9788)
		w.learnSpell(9787);stub.advance(0.5)
		assert(not E.GoalDone(1,opt) and not E.ToggleGoal(1,opt),"learned profession wins")
		local unavailable=guides["tailoring-enchanting"].steps[144]
		sample("auction",{unavailable,task("finish")})
		assert(unavailable.goals[1].auctionHouse and E.GetStepIndex()==1)
		assert(E.ToggleGoal(1,2) and E.GetStepIndex()==2,"no stock: continue without buying")
		local materials=guides["tailoring-enchanting"].steps[4]
		assert(materials.goals[1].either and materials.goals[2].auctionHouse)
		sample("materials",{materials,task("finish")})
		assert(E.GetStepIndex()==1)
		w.addItem(materials.goals[1].item,materials.goals[1].count);stub.advance(0.5)
		assert(E.GetStepIndex()==2,"items in bags satisfy both sources")
		local leather=guides["mining-engineering"].steps[153]
		sample("leather",{{goals=leather.goals},task("finish")})
		local rows=E.GetStepView(1).goals
		assert(rows[1].status=="na" and rows[2].status=="active","auction route without Skinning")
		w.learnSkill(393,"Skinning",150,225);stub.advance(0.5)
		assert(E.GetStepView(1).goals[1].map==nil,"dangerous gathering areas hidden at level one")
		w.setLevel(60);stub.advance(0.5)
		assert(E.GetStepView(1).goals[1].map,"gathering destination at a safe level")
		local aura
		C_UnitAuras={GetPlayerAuraBySpellID=function(id) assert(id==1229741);return aura end}
		sample("camp",{camp.steps[59],task("finish")})
		assert(E.GetStepIndex()==1)
		aura={spellId=1229741};stub.fire("UNIT_AURA","player");stub.advance(0.5)
		assert(E.GetStepIndex()==2 and E.GoalDone(1,1),"benefit detected")
		aura=nil;stub.fire("UNIT_AURA","player");stub.advance(0.5)
		assert(E.GoalDone(1,1),"camp completion survives expiry")
		emit(total)
	`, locale);
	assert.equal(total, 1239);
});

test('a journal route orders held quests, offers ready hand-ins and preserves the previous guide', () => {
	const [result] = run(`
	local L, C = ns.Lookup, ns.Compat
	ns.Codex.Load = function() return true end
	ns.PlayerPoint = function() return {map=1413,x=0,y=0} end
	local held = {23,15,12,23,70}
	C.GetLogQuests = function() return held end
	C.IsOnQuest = function() return true end
	C.IsQuestReadyForTurnIn = function(id) return id == 15 or id == 12 end
	ns.Codex.Quest = function(id)
		if id == 70 then return end
		return {id=id,title="Quest "..id, objectives={}, ["end"]={npc={id}}}
	end
	L.QuestEnd = function(ends)
		if not ends then return end
		local id = ends.npc[1]
		return {npc=id,name="NPC "..id,spawn={map=1413,x=id,y=10}}
	end
	L.Travel = function(_,to) return to.x end
	local tabs = {{guideId="forever-hispano/mago-escarcha-aoe"}}
	ns.Engine.GetTabs = function() return tabs end
	ns.Engine.OpenTab = function(id) tabs[#tabs+1]={guideId=id};return #tabs end
	ns.Engine.CloseTab = function(i) table.remove(tabs,i) end
	ns.Engine.SelectTab = function(i) assert(tabs[i]) end
	local id = assert(L.OpenJournal(false))
	assert(id=="lookup/journal/r12.r15.q23")
	local guide = assert(ns.Guides.Get(id))
	assert(#guide.steps==3 and guide.steps[1].goals[1].t=="turnin" and guide.steps[3].goals[1].t=="complete")
	assert(L.OpenJournal(false)==id and #tabs==2)
	assert(L.OpenJournal(true)=="lookup/handins/r12.r15" and #tabs==3)
	held = {}
	assert(not L.OpenJournal(false) and #tabs==3)
	local kind, snapshot = L.ParseGuideId(id)
	local restored=assert(L.BuildGuide(kind,snapshot))
	assert(restored.steps[3].goals[1].quest==23 and restored.steps[1].goals[1].quest==12)
	emit(tabs[1].guideId)`);
	assert.equal(result, 'forever-hispano/mago-escarcha-aoe');
});

test('the shipped dungeon data handles encounter, secret and public unit deaths, reloads and a fresh run', () => {
	const [passed] = run(`
	local D, C = ns.Dungeons, ns.Compat
	assert(loadfile(${file('SendaFH_Codex/Dungeons1.lua')}))("SendaFH_Codex", {})
	D.Load=function() return true end
	local instance, stamp = true, 10
	C.IsInInstance = function() return instance, "party" end
	C.GetInstanceMapID = function() return 43 end
	C.GetLogQuests = function() return nil end
	ns.Maps = {GetInstanceStatus=function() return {run={entered=stamp}} end}
	assert(D.ForMap(43) == "wailing-caverns")
	local normal, rare
	for _, b in ipairs(D.Bosses("wailing-caverns")) do
		if b.encounter == 592 then normal=b end
		if b.npc == 5912 then rare=b end
	end
	assert(normal and rare)
	D.Run.Check()
	local function dead(b) return D.Run.IsDead("wailing-caverns",b.order) end
	stub.fire("ENCOUNTER_END", 592,"Mutanus",1,5,0)
	assert(not dead(normal))
	stub.fire("ENCOUNTER_END", 592,"Mutanus",1,5,1)
	assert(dead(normal))
	local m=D.Run.Model()
	assert(m and m.loot[1].item==10441)
	stub.fire("ENCOUNTER_END", 592,"Mutanus",1,5,1)
	assert(#D.Run.Model().loot==1)
	local guid="Creature-0-0-0-0-5912-0"
	issecretvalue=function(v) return v==guid end
	stub.fire("UNIT_DIED",guid)
	assert(not dead(rare))
	issecretvalue=function() return false end
	stub.fire("UNIT_DIED",guid)
	assert(dead(rare))
	instance=false;D.Run.Check();assert(not D.Run.Key())
	instance=true;D.Run.Check();assert(dead(normal) and dead(rare))
	stamp=20;D.Run.Check();assert(not dead(normal) and not dead(rare))
	for _, f in ipairs(stub.frames) do assert(not f.events.COMBAT_LOG_EVENT_UNFILTERED) end
	emit(true)`);
	assert.equal(passed, true);
});

test('the dungeon HUD displays loot and live objective counts and follows the visibility setting', () => {
	const [result] = runAddon({
		stubs:['stub_ui.lua'],
		addons:[{name:'SendaFH',files:['Core/Core.xml','Theme/Theme.xml','Dungeons/Dungeons.xml','UI/UI.xml']}],
		script:`
			uistub.install()
			stub.login()
			local ns=SendaFH
			ns.Maps={CompactFrame=function(name) return CreateFrame("Frame",name,UIParent) end}
			local m={name="Cuevas de los Lamentos", loot={{item=10441,itemName="Fragmento"}},
				quests={{title="Pieles",objectives={{text="Piel descarriada",cur=3,max=20}}}}}
			ns.Dungeons.Run.Model=function() return m end
			ns.Fire("DUNGEON_RUN_CHANGED");stub.advance(.2)
			local f=assert(SendaFHDungeonTracker)
			assert(f:IsShown() and f.Title:GetText()==m.name and f.Body:GetText():find("3/20",1,true))
			assert(f.Body:GetText():find("Fragmento",1,true))
			ns.Set("dungeons.tracker",false);stub.advance(.2);assert(not f:IsShown())
			ns.Set("dungeons.tracker",true);m=nil;stub.advance(.2);emit(f:IsShown())
		`,
	}).emitted;
	assert.equal(result,false);
});

test('crafting skill cannot skip a paired gathering step', () => {
    const [positions] = run(`
        assert(loadfile(${file('SendaFH_Guides/Pack.lua')}))("SendaFH_Guides", {})
        local w, E = stub.world, ns.Engine
        w.learnSkill(171,"Alchemy",225,300)
        w.learnSkill(182,"Herbalism",1,75)
        local id = "forever/test/paired-gathering"
        assert(ns.RegisterGuide({id=id,pack="guides",title="Pair",zone=1453,
            sections={{skill="Alchemy",skillLine=171,from=1,to=75}},
            steps={{section=1,goals={{t="skill",skill="Herbalism",skillLine=182,level=15}}},
                   {goals={{t="task",text="Continue"}}}}}))
        assert(E.SetGuide(id)); stub.advance(0.5)
        local before=E.GetStepIndex()
        w.skillUp(182,15); stub.advance(0.5)
        emit({before,E.GetStepIndex()})
    `);
    assert.deepEqual(positions,[1,2]);
});

test('the shipped Skyborne portal only leads from Dalaran to Stormwind', () => {
    const [directions] = run(`
        local found={}
        local N={RegisterCrossings=function() end,RegisterTravelData=function(data)
            for _,p in ipairs(data.portals) do
                if p.id=="portal-skyborne-stormwind" or p.id=="portal-skyborne-dalaran" then
                    found[#found+1]={p.a[1],p.b[1]}
                end
            end
        end}
        assert(loadfile(${file('SendaFH/Nav/TravelData.lua')}))("SendaFH",{Nav=N})
        emit(found)
    `);
    assert.deepEqual(directions,[['Dalaran','Stormwind City']]);
});
