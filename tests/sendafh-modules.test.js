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
				local count = 0
				for _,card in ipairs(f.Skins) do
					card:Click("LeftButton")
					assert(N.Theme.RequestedSkinKey() == card.psLook, card.psLook)
					assert(card.Art.psSwatches[7] and N.Theme.Palette().bg, "miniature: " .. card.psLook)
					count = count + 1
				end
				assert(count == #N.Theme.SkinChoices() and count == 18)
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
