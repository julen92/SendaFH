'use strict';
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { ADDONS, runAddon, tocFiles } = require('./helpers/lua');
const release = JSON.parse(fs.readFileSync(path.join(ADDONS, 'SendaFH/RELEASE.json'), 'utf8'));
const modules = release.toc_files.map(toc => path.dirname(toc));
const lua = JSON.stringify;

// The real loader exposes TOC metadata even before a load-on-demand module runs.
const metadata = release.toc_files.map(toc => {
	const name = path.dirname(toc);
	const text = fs.readFileSync(path.join(ADDONS, toc), 'utf8');
	const entries = [...text.matchAll(/^## ([^:\r\n]+):\s*([^\r\n]*)/gm)]
		.map(([,key,value]) => '['+lua(key)+']='+lua(value));
	return 'stub.addons[#stub.addons+1]={name='+lua(name)+'}; stub.addonMeta['+lua(name)+']={'+entries.join(',')+'}';
}).join('\n');

const optionalModules = modules.filter(name => name !== 'SendaFH');
const loadTable = optionalModules.map(name => {
	const files = tocFiles(name).map(file => lua(file.split(path.sep).join('/')));
	return '['+lua(name)+']={'+files.join(',')+'}';
}).join(',');
const clientLoader = `
local available={${loadTable}}
local loading={}
function C_AddOns.LoadAddOn(name)
	if stub.addonsLoaded[name] or loading[name] then return true end
	if not available[name] then return false, "MISSING" end
	loading[name]=true
	local namespace={}
	for _,f in ipairs(available[name]) do assert(loadfile(f))(name,namespace) end
	stub.addonLoaded(name)
	loading[name]=nil
	return true
end`;

for (const locale of ['esES','esMX']) {
	test('All release modules load, localize and register their guides on '+locale, () => {
		const [result] = runAddon({
			stubs: ['stub_world.lua','stub_ui.lua'],
			before: 'GetLocale=function() return '+lua(locale)+' end\nstub.addons={}\n' +
				'C_EncodingUtil={DecodeBase64=function() error("unexpected terrain decode during load") end, DecompressString=function() error("unexpected terrain inflate during load") end}\n'+metadata+'\n'+clientLoader,
			addons: ['SendaFH'],
			script: [
				'for _,name in ipairs({'+optionalModules.map(lua).join(',')+'}) do assert(C_AddOns.LoadAddOn(name)) end',
				'stub.login()',
				'local N=SendaFH; local pack=N.Guides.Pack("guides")',
				'N.UI.ShowReport(); SendaFHReport.Invite:Click()',
				`local welcome = N.UI.Welcome
				assert(N.Theme.SkinKey() == "sendafh" and N.Theme.SchemeKey() == "hispano", "fresh account theme")
				welcome.Show("look")
				SendaFHWelcome.Skip:Click()
				assert(N.Theme.SkinKey() == "sendafh", "skipping setup changed the skin")
				welcome.Show()
				local pages = {"welcome","questing","targeting","groups","route","look","finish"}
				for i, key in ipairs(pages) do
					local page, at, count = welcome.Page()
					assert(page == key and at == i and count == 7, key .. " " .. tostring(page) .. " " .. tostring(count))
					if i < #pages then SendaFHWelcome.Next:Click(); stub.advance(0.3) end
				end
				SendaFHWelcome.Back:Click(); stub.advance(0.3)
				assert(welcome.Page() == "look")
				SendaFHWelcome.Next:Click(); stub.advance(0.3)
				SendaFHWelcome.Finish:Click()
				assert(not welcome.IsShown())
				local f = SendaFHWelcome
				welcome.Show("groups")
				for _,card in ipairs(f.GroupQuests.cards) do
					card:Click("LeftButton")
					assert(N.Get("behavior.groupQuests") == card.psValue)
				end
				welcome.Show("route")
				assert(#f.Styles == 3 and #f.Lines == 3)
				for _,card in ipairs(f.Styles) do card:Click("LeftButton"); assert(N.Get("nav.routeStyle") == card.psStyle) end
				for _,card in ipairs(f.Lines) do card:Click("LeftButton"); assert(N.Get("nav.lineStyle") == card.psStyle) end
				welcome.Show("look")
				local expected = { "sendafh", "polestar", "atlas", "vellum", "forever" }
				local choices = N.Theme.SkinChoices()
				assert(#choices == #expected and #f.Skins == #expected)
				for index,card in ipairs(f.Skins) do
					assert(card.psLook == expected[index] and choices[index].value == card.psLook)
					assert(card:IsShown() and choices[index].text == card.Name:GetText())
					if card.psLook == "vellum" then assert(card.Name:GetText() == "Pergamino") end
					card:Click("LeftButton")
					assert(N.Theme.RequestedSkinKey() == card.psLook, card.psLook)
					local palette = N.Theme.Palette()
					assert(card.Art.psSwatches[7] and palette.bg, "miniature: " .. card.psLook)
					if card.psLook == "vellum" then
						assert(N.Theme.Luminance(unpack(palette.bg)) > N.Theme.Luminance(unpack(palette.text)), "light parchment")
					end
				end
				N.Set("ui.skin", "sendafh")
				assert(f.pages.look.Body.PreviewName:GetText() == "Senda Original")
				for _,card in ipairs(f.Schemes) do
					card:Click("LeftButton")
					assert(N.Theme.SchemeKey() == card.psValue)
					assert(f.pages.look.Body.Preview.Art.psSwatchPalette == N.Theme.Palette(), "stale scheme preview")
				end
				N.Set("ui.scheme", nil)
				N.Set("ui.skin", "polestar")
				for _,card in ipairs(f.Schemes) do
					card:Click("LeftButton")
					assert(N.Theme.SchemeKey() == card.psValue, card.psValue)
				end
				assert(N.Get("ui.scheme") == "hispano")
				for _,card in ipairs(f.LayoutPick.cards) do
					card:Click("LeftButton")
					assert(N.Theme.LayoutId() == card.psValue)
				end
				welcome.Show("finish")
				f.Browse:Click()
				assert(not welcome.IsShown())
				local picker = N.UI.Picker
				local id = "forever/50-60/mount-hyjal"
				picker.Select(id); assert(picker.Selected() == id)
				picker.ToggleFavorite(id); assert(picker.IsFavorite(id))
				picker.ToggleFavorite(id); assert(not picker.IsFavorite(id))
				SlashCmdList.SENDAFH("install")
				assert(welcome.IsShown() and welcome.Page() == "welcome")
				welcome.Show("finish")
				f.Recorder:Click(); assert(SendaFHReport:IsShown())
				welcome.Hide()`,
				'local hyjal=N.Guides.Get("forever/50-60/mount-hyjal")',
				'emit({wolf=N.SendaTranslateText("Young Wolves"), npc=N.Names.Npc(196),',
				'invite=SendaFHCopy.Box:GetText(), command=SLASH_SENDAFH3, errors=N.Errors(),',
				'pack=pack and pack.status, problems=pack and pack.problems, title=hyjal and hyjal.title,',
				'paladin=N.Guides.Get("forever/class/paladin/aoe-protection")~=nil,',
				'mage=N.Guides.HasBundledFrost(), upstream=N.upstreamPatchVersion, version=N.version})',
			].join('\n'),
		}).emitted;
		assert.equal(result.version, release.version);
		assert.equal('v'+result.upstream, release.upstream_version);
		assert.equal(Object.keys(result.errors).length, 0, JSON.stringify(result.errors));
		assert.equal(result.pack,'on',JSON.stringify(result.problems));
		assert.equal(Object.keys(result.problems || {}).length,0,JSON.stringify(result.problems));
		assert.match(result.title,/Hyjal/i);
		assert.equal(result.mage,true);
		assert.equal(result.paladin,true);
		assert.equal(result.npc,'Eagan Desollapelambres');
		assert.equal(result.wolf,'Lobos jóvenes');
		assert.equal(result.invite,'https://discord.gg/qkW5Y8yzk6');
		assert.equal(result.command,'/senda');
	});
}

for (const locale of ['esES', 'esMX']) {
	for (const scenario of [
		{ cls: 'MAGE', faction: 'Alliance', race: 'Human', start: 22, rank: 6141 },
		{ cls: 'MAGE', faction: 'Horde', race: 'Undead', start: 22, rank: 10 },
		{ cls: 'PALADIN', faction: 'Alliance', race: 'Human', start: 20, rank: 26573 },
		{ cls: 'PALADIN', faction: 'Horde', race: 'Skyborne', start: 20, rank: 20116 },
	]) {
		const { cls, faction, race, start, rank } = scenario;
		test(`Quest-to-AoE route, camps and targets: ${locale} ${faction} ${cls}`, () => {
			const [errors] = runAddon({
				stubs: ['stub_world.lua', 'stub_ui.lua'],
				before: `GetLocale=function() return ${lua(locale)} end
					stub.world.class, stub.world.faction, stub.world.race = ${lua(cls)}, ${lua(faction)}, ${lua(race)}
					stub.addons={}
					${metadata}
					${clientLoader}`,
				addons: ['SendaFH'],
				script: `local N,E,w=SendaFH,SendaFH.Engine,stub.world
					assert(C_AddOns.LoadAddOn("SendaFH_Guides"))
					stub.login(); stub.advance(4)
					assert(N.UI.Welcome.Busy() and not SendaFHLevelingPath, "wait for setup")
					N.UI.Welcome.Hide(); stub.advance(.1)
					local f=assert(SendaFHLevelingPath,"class prompt")
					assert(f:IsShown() and f.Description:GetText():find("${start}",1,true))
					f.Later:Click(); stub.advance(.1)
					assert(not f:IsShown() and not N.CharState().levelingPath)
					SlashCmdList.SENDAFH("leveo"); stub.advance(.1)
					local original = E.GetGuide()
					local get = N.Guides.Get
					N.Guides.Get = function(id)
						if id and id:find("aoe", 1, true) then return nil end
						return get(id)
					end
					f.AoE:Click(); stub.advance(.2)
					assert(f:IsShown() and N.CharState().levelingPath ~= "aoe" and E.GetGuide() == original)
					assert(f.Description:GetText():find("módulo", 1, true))
					N.Guides.Get = get
					f.AoE:Click(); stub.advance(.4)
					local normal=assert(E.GetGuide(),"no starting chapter").id
					assert(N.CharState().levelingPath=="aoe" and not N.CharState().aoePathStarted)
					assert(E.GetGuide().category == nil or E.GetGuide().category=="Leveling")
					local notice=N.UI.GuideFrame.notices.levelingPath
					assert(notice.guideId==normal and notice.text:find(E.GetGuide().title,1,true))
					assert(notice.text:find("AoE",1,true) and notice.text:find("${start}",1,true))
					local char=N.CharState()
					local oldMarks=char.manual[normal]
					w.setLevel(${start}); stub.advance(.5)
					assert(E.GetGuide().id==normal,"switched without the class spell")
					stub.inCombat=true; stub.fire("PLAYER_REGEN_DISABLED")
					w.learnSpell(${rank}); stub.advance(.2)
					assert(E.GetGuide().id==normal,"switched in combat")
					stub.inCombat=false; stub.fire("PLAYER_REGEN_ENABLED"); stub.advance(.6)
					local g=assert(E.GetGuide())
					assert(g.pack=="guides" and g.category=="Class" and char.aoePathStarted, "handoff "..g.id)
					notice=N.UI.GuideFrame.notices.levelingPath
					assert(notice.guideId==g.id and notice.text:find("flecha",1,true))
					local checked=0
					for _,step in ipairs(g.steps) do
						local goal=step.goals[1]
						if N.Guides.Matches(step.only,N.Compat.GetPlayerInfo()) and goal.level>${start} then
							local current=E.GetStepIndex()
							local view=assert(E.GetStepView(current))
							assert(g.steps[current]==step, "wrong camp at "..w.level.." step "..current.." for "..goal.grind)
							local wp=assert(E.GetWaypoint(),"camp has no waypoint")
							assert(wp.map==goal.map and wp.x and wp.y and wp.x>0 and wp.y>0,"wrong waypoint")
							local arrow=assert(N.Nav.GetTarget(),"arrow has no destination")
							assert(arrow.map==wp.map and arrow.x==wp.x and arrow.y==wp.y,"arrow diverged from the camp")
							assert(view.note and #view.note>30,"missing tactics")
							local names=N.QoL.Buttons.TargetNames()
							assert(names[1] and #names==1,"missing camp target: "..goal.grind)
							assert(wp.label:find(names[1],1,true) and wp.label:find(tostring(goal.level),1,true),"arrow omits its target or level")
							assert(names[1]==N.SendaTranslateText(names[1]),"untranslated camp target "..names[1])
							assert(SendaFHTargetButton:GetAttribute("macrotext"):find(names[1],1,true),"wrong secure target")
							checked=checked+1
							if goal.level<60 then w.setLevel(goal.level); stub.advance(.6) end
						end
					end
					assert(checked>=9 and char.manual[normal]==oldMarks)
					assert(#E.GetTabs()==2,"lost original chapter or opened duplicate tabs")
					SlashCmdList.SENDAFH("leveo"); stub.advance(.1); f.Normal:Click(); stub.advance(.2)
					assert(E.GetGuide().id==normal and char.levelingPath=="normal")
					assert(N.UI.GuideFrame.notices.levelingPath.text:find("misiones activa",1,true))
					stub.fire("SPELLS_CHANGED"); stub.advance(.1)
					assert(not f:IsShown() and E.GetGuide().id==normal)
					emit(N.Errors())`,
			}).emitted;
			assert.deepEqual(Object.keys(errors), [], JSON.stringify(errors));
		});
	}
}

for (const [race, cls, step, locale] of [['Gnome', 'MAGE', 39, 'esES'], ['Dwarf', 'PALADIN', 40, 'esMX']]) {
	test(`Frostmane Hold shows independent kill and exploration objectives for ${race} in ${locale}`, () => {
		const [errors] = runAddon({
			stubs: ['stub_world.lua', 'stub_ui.lua'],
			before: `GetLocale=function() return ${lua(locale)} end
				stub.world.class, stub.world.race, stub.world.faction = ${lua(cls)}, ${lua(race)}, "Alliance"
				stub.world.level=8
				stub.addons={}
				${metadata}
				${clientLoader}`,
			addons: ['SendaFH'],
			script: `local N,w=SendaFH,stub.world
				assert(C_AddOns.LoadAddOn("SendaFH_Guides"))
				stub.login(); stub.advance(2)
				local E=N.Engine
				assert(E.OpenTab("forever/alliance/${race.toLowerCase()}/01-dun-morogh", true))
				local i=${step}
				local kills={text="Rebanacabezas Peloescarcha: 3/5", type="monster", required=5, fulfilled=3}
				local cave={text="Explora a conciencia el Poblado Peloescarcha 0/1", type="event", required=1}
				for _,order in ipairs({{kills,cave}, {cave,kills}}) do
					w.onQuest(287, order, "Poblado Peloescarcha")
					stub.fire("QUEST_LOG_UPDATE"); stub.advance(.6)
					local function rows() return E.GetStepView(i).goals end
					local r=rows()
					assert(r[1].npc==1123 and r[1].progress.cur==3 and r[1].progress.max==5, "wrong kill counter")
					assert(r[2].t=="goto" and r[3].progress.cur==0 and r[3].progress.max==1, "wrong cave counter")
					local killText=N.UI.GoalLine(r[1])
					local caveText=N.UI.GoalLine(r[3])
					assert(killText:find("Rebanacabezas Peloescarcha",1,true) and killText:find("3/5",1,true), killText)
					assert(caveText:find("Explora a conciencia el Poblado Peloescarcha",1,true), caveText)
					assert(select(2,caveText:gsub("0/1",""))==1 and not r[3].objectives, caveText)
					local killLine=order[1]==kills and 1 or 2
					local caveLine=3-killLine
					w.progress(287,caveLine,1); stub.advance(.6)
					assert(E.GoalDone(i,3) and not E.GoalDone(i,1), "exploration completed the kills")
					w.progress(287,caveLine,0); w.progress(287,killLine,5); stub.advance(.6)
					assert(E.GoalDone(i,1) and not E.GoalDone(i,3), "kills completed the exploration")
				end
				emit(N.Errors())`,
		}).emitted;
		assert.deepEqual(Object.keys(errors), [], JSON.stringify(errors));
	});
}

for (const locale of ['esES', 'esMX']) {
	test(`Dun Morogh target cards use Sten and the two local wolves on quest 179 in ${locale}`, () => {
		const [errors] = runAddon({
			stubs: ['stub_world.lua', 'stub_ui.lua'],
			before: `GetLocale=function() return ${lua(locale)} end
				stub.world.class,stub.world.race,stub.world.faction="MAGE","Gnome","Alliance"
				stub.addons={}
				${metadata}
				${clientLoader}`,
			addons: ['SendaFH'],
			script: `local N=SendaFH
				assert(C_AddOns.LoadAddOn("SendaFH_Guides"))
				assert(C_AddOns.LoadAddOn("SendaFH_QuestDB"))
				stub.login(); stub.advance(2)
				local g=assert(N.Guides.Get("forever/alliance/gnome/01-dun-morogh"))
				local function targets(goals)
					local info,view={},{}
					for i,goal in ipairs(goals) do view[i]=setmetatable({status="active"},{__index=goal}) end
					local names=N.QoL.Buttons.TargetNames({goals=view},goals,info)
					return names,info
				end
				local names,meta=targets(g.steps[1].goals)
				assert(#names==1 and meta[names[1]].id==658 and meta[names[1]].friendly)
				names,meta=targets(g.steps[2].goals)
				assert(#names==2 and meta[names[1]].id==705 and meta[names[2]].id==704)
				assert(N.Engine.OpenTab(g.id,true))
				local wolfGoal=N.Engine.GetStepView(2).goals[1]
				assert(wolfGoal.source.name==names[1] and wolfGoal.source.also==names[2])
				assert(wolfGoal.text:find(names[1],1,true) and wolfGoal.text:find(names[2],1,true))
				-- An imported guide without authored sources uses the map and real NPC IDs.
				names,meta=targets({{t="collect",quest=179,oi=1,item=750,map=1426}})
				local found={}
				for _,name in ipairs(names) do found[assert(meta[name].id)]=true end
				assert(found[704] and found[705] and not found[1979] and not found[69] and not found[299])
				emit(N.Errors())`,
		}).emitted;
		assert.deepEqual(Object.keys(errors), [], JSON.stringify(errors));
	});
}

test('AoE resumes after login, waits for space, and preserves the open chapters and marks', () => {
	const [errors] = runAddon({
		stubs: ['stub_world.lua', 'stub_ui.lua'],
		before: `GetLocale=function() return "esES" end
			stub.world.class, stub.world.level = "MAGE", 39
			stub.world.learnSpell(8427)
			stub.addons={}
			${metadata}
			${clientLoader}`,
		addons: ['SendaFH'],
		saved: { SendaFH: `SendaFHDB={separateFrostAoE=true}
			SendaFHCharDB={welcomeSeen=99, levelingPath="aoe"}` },
		script: `local N,E=SendaFH,SendaFH.Engine
			assert(C_AddOns.LoadAddOn("SendaFH_Guides"))
			local ids={}
			for i=1,E.MAX_TABS do
				local id="forever/test/path"..i
				ids[i]=id
				assert(N.RegisterGuide({id=id,pack="guides",title="Chapter "..i,category=i==2 and "Profession" or "Leveling",
					steps={{goals={{t="goto",map=1429,x=31,y=42}}},{goals={{t="goto",map=1429,x=50,y=41}}}}}))
			end
			local s=N.CharState()
			s.tabs, s.activeTab, s.guide = ids,2,ids[2]
			s.manual[ids[1]]={["2:1"]="tick"}
			s.skipped[ids[1]]={["1:1"]=true}
			s.pinnedQuests[783]=true
			stub.login(); stub.advance(.5)
			assert(not SendaFHLevelingPath and E.GetGuide().id==ids[2],"interrupted existing tab")
			E.SelectTab(1); stub.advance(.3)
			assert(E.GetGuide().id==ids[1] and #E.GetTabs()==E.MAX_TABS and not s.aoePathStarted)
			E.SelectTab(3); stub.advance(.2)
			E.CloseTab(E.MAX_TABS); stub.advance(.5)
			assert(E.GetGuide().id=="forever/class/mage/aoe-frost" and s.aoePathStarted,"did not retry the bundled guide")
			local goal=E.GetGuide().steps[E.GetStepIndex()].goals[1]
			assert(goal.level>39 and goal.level<=43,"returning mage was sent back to a starter camp")
			assert(#E.GetTabs()==E.MAX_TABS)
			for i=1,E.MAX_TABS-1 do assert(E.GetTabs()[i].guideId==ids[i]) end
			assert(s.manual[ids[1]]["2:1"]=="tick" and s.skipped[ids[1]]["1:1"] and s.pinnedQuests[783])
			E.SelectTab(2); stub.world.setLevel(40); stub.advance(.3)
			assert(E.GetGuide().id==ids[2],"repeated automatic handoff")
			SlashCmdList.SENDAFH("leveo"); stub.advance(.1)
			SendaFHLevelingPath.Normal:Click(); stub.advance(.2)
			assert(E.GetGuide().id==ids[3], "did not resume the chapter active before AoE")
			assert(s.manual[ids[1]]["2:1"]=="tick" and s.pinnedQuests[783])
			emit(N.Errors())`,
	}).emitted;
	assert.deepEqual(Object.keys(errors), [], JSON.stringify(errors));
});

for (const [cls, level, preference] of [['WARRIOR', 1], ['MAGE', 60], ['PALADIN', 28, 'normal']]) {
	test(`Login respects ${cls} level ${level} and its saved leveling choice`, () => {
		const [result] = runAddon({
			stubs: ['stub_world.lua', 'stub_ui.lua'],
			before: `stub.world.class,stub.world.level=${lua(cls)},${level}`,
			addons: ['SendaFH'],
			saved: { SendaFH: `SendaFHCharDB={welcomeSeen=99,levelingPath=${preference ? lua(preference) : 'nil'}}` },
			login: true,
			script: 'stub.advance(.3); emit({prompt=SendaFHLevelingPath~=nil, errors=SendaFH.Errors()})',
		}).emitted;
		assert.equal(result.prompt, false);
		assert.deepEqual(Object.keys(result.errors), [], JSON.stringify(result.errors));
	});
}
