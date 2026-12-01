'use strict';
const { test } = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');
const { runAddon, ADDONS } = require('./helpers/lua');
const file = (name) => JSON.stringify(path.join(ADDONS, name).replace(/\\/g, '/'));

for (const locale of ['esES', 'esMX']) test(`all nine dungeon sets fit a scrolling details pane in ${locale}`, () => {
	const [cases] = runAddon({
		stubs: ['stub_ui.lua'],
		before: `GetLocale = function() return "${locale}" end`,
		addons: [{ name: 'SendaFH', files: ['Core/Core.xml', 'Theme/Theme.xml', 'UI/UI.xml'] }],
		script: `
			uistub.install()
			local ns, classes = SendaFH, {"warrior","paladin","hunter","rogue","priest","shaman","mage","warlock","druid"}
			ns.RegisterGuide = function(g)
				if g.id:match("dungeon%-set%-2$") then
					g.stepCount = #g.steps
					uistub.guides[g.id] = g
					table.insert(uistub.order, g.id)
				end
			end
			assert(loadfile(${file('SendaFH_Guides/Polestar044.lua')}))()
			stub.login()
			ns.UI.ShowPicker()
			local P, results = ns.UI.Picker, {}
			for _, class in ipairs(classes) do
				local id = "forever/class/"..class.."/dungeon-set-2"
				P.Select(id)
				local d = P.details
				local groups, expectedChoices = {}, 0
				for _, reward in ipairs(uistub.guides[id].reward) do
					if reward.choice and not groups[reward.group or false] then
						groups[reward.group or false] = true
						expectedChoices = expectedChoices + 1
					end
				end
				for _, height in ipairs({550, 700, 900}) do
					SendaFHPicker:SetHeight(height)
					P.Render()
					local sf, clipped, count = d.Scroll, true, 0
					local choices = 0
					for _, fact in ipairs(P.detail.facts) do
						if fact[1] == ns.L["Choose one"] then choices = choices + 1 end
					end
					for _, t in ipairs(d.Rewards) do
						if t:IsShown() then
							count = count + 1
							clipped = clipped and t:GetParent() == sf.Child
						end
					end
					for _, f in ipairs(d.Facts) do
						clipped = clipped and f.Label:GetParent() == sf.Child and f.Value:GetParent() == sf.Child
					end
					local _, _, _, _, top = sf:GetPoint(1)
					local _, _, _, _, bottom = sf:GetPoint(2)
					local view = height + top - bottom
					stub.RunScript(sf, "OnMouseWheel", -100)
					local offset = sf:GetVerticalScroll()
					P.Render()
					results[#results+1] = {class=class, height=height, clipped=clipped,
						count=count, expected=#uistub.guides[id].reward, choices=choices, expectedChoices=expectedChoices, view=view, content=sf.psContent,
						offset=offset, kept=sf:GetVerticalScroll(), bar=sf.Bar:IsShown(),
						fixed=d.Load:GetParent()==d and d.Load:IsShown(), credits=d.Credits:GetParent()==sf.Child}
				end
			end
			P.Select("forever/alliance/02-westfall")
			assert(P.details.Scroll:GetVerticalScroll()==0, "a different guide starts at the top")
			P.LoadSelected()
			assert(uistub.calls[#uistub.calls][2]=="forever/alliance/02-westfall", "the button loads the selected guide")
			emit(results)
		`,
	}).emitted;
	assert.equal(cases.length, 27);
	for (const row of cases) {
		const label = `${row.class} at ${row.height}px`;
		assert.equal(row.clipped, true, `${label}: rewards and facts must be clipped by the scroll area`);
		assert.equal(row.credits, true, `${label}: credits must scroll too`);
		assert.equal(row.count, row.expected, `${label}: no reward is lost`);
		assert.equal(row.choices, row.expectedChoices, `${label}: choose one per armor slot, not one from the whole set`);
		assert.ok(row.view > 0, `${label}: viewport has positive height`);
		assert.equal(row.offset, Math.max(0, row.content - row.view), `${label}: the last line is reachable`);
		assert.equal(row.kept, row.offset, `${label}: refresh preserves the reading position`);
		assert.equal(row.bar, row.content > row.view, `${label}: scrollbar reflects overflow`);
		assert.equal(row.fixed, true, `${label}: load button stays outside the scroller`);
	}
});

for (const locale of ['esES', 'esMX']) test(`Silithus retains its name in the shipped ${locale} dictionaries and guide steps`, () => {
	const [out] = runAddon({
		before: `GetLocale = function() return "${locale}" end`,
		addons: [{ name: 'SendaFH', files: ['Core/Core.xml'] }],
		script: `
			local g = {pack="guides", title="Silithus", steps={{title="Silithus", goals={{t="note", text="Silithus"}}}}}
			SendaFH.LocalizeGuide(g)
			emit({guide=SendaFH.SendaGuideText.Silithus, content=SendaFH.SendaContentText.Silithus,
				title=g.title, step=g.steps[1].title, text=g.steps[1].goals[1].text})
		`,
	}).emitted;
	assert.deepEqual(out, {guide:'Silithus', content:'Silithus', title:'Silithus', step:'Silithus', text:'Silithus'});
});

for (const locale of ['esES', 'esMX']) test(`the paladin set uses the same Forjaalma name as its items in ${locale}`, () => {
	const [title] = runAddon({
		before: `GetLocale = function() return "${locale}" end`,
		addons: [{ name: 'SendaFH', files: ['Core/Core.xml'] }],
		script: `
			assert(loadfile(${file('SendaFH_Guides_' + locale + '/Texts.lua')}))()
			local g = {id="forever/class/paladin/dungeon-set-2", pack="guides", title="Soulforge Armor (Dungeon Set 2)", steps={}}
			SendaFH.GuideTexts.Prepare(g, true)
			emit(g.title)
		`,
	}).emitted;
	assert.equal(title, `Armadura Forjaalma (Conjunto de ${locale === 'esMX' ? 'calabozo' : 'mazmorra'} 2)`);
});
