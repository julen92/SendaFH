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
