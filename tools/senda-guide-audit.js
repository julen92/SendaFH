'use strict';
const fs = require('node:fs');
const path = require('node:path');
const { ADDONS, runAddon } = require('../tests/helpers/lua');

const norm = p => JSON.stringify(p.split(path.sep).join('/'));
const fixture = norm(path.join(__dirname,'lib','guide-coverage.lua'));
const folders = fs.readdirSync(ADDONS).filter(name =>
	/^SendaFH_Guides(?:_|$)/.test(name) && fs.existsSync(path.join(ADDONS,name,'Guides.lua')));
const report = {};
for (const locale of ['esES','esMX']) {
	report[locale] = {};
	for (const [edition, legacy, expected] of [['current',false,286], ['legacy',true,287]]) {
		const [r] = runAddon({
			before: 'GetLocale=function() return '+JSON.stringify(locale)+' end',
			addons: ['SendaFH'],
			script: 'emit(assert(loadfile('+fixture+'))('+norm(ADDONS)+','+JSON.stringify(locale)+','+legacy+',{'+folders.map(norm).join(',')+'}))',
		}).emitted;
		report[locale][edition] = { guides:r.ids.length, steps:r.steps, goals:r.goals, questGoals:r.questGoals, fields:r.fields, missing:r.missing };
		if (r.ids.length !== expected || Object.keys(r.missing).length) process.exitCode = 1;
	}
}
const output = JSON.stringify(report,null,2)+'\n';
process.stdout.write(output);
if (process.argv[2]) fs.writeFileSync(process.argv[2],output);
