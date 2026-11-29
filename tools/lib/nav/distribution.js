'use strict';
// The distributed terrain pack loads continent payloads on demand. Its routing
// reader is maintained by Senda and is versioned separately from the terrain.
const fs = require('node:fs');
const path = require('node:path');
const { createHash } = require('node:crypto');
const routing = require('./release-router.json');
const { dirFiles } = require('../../../tests/helpers/lua');

const continents = {'SendaFH_Nav_EK':0, 'SendaFH_Nav_Kalimdor':1};
const header = /^Nav\/(?:Nav(?:0|1|2991)(?:_\d+)?|Chokepoints)\.lua$/;
const sha256 = file => createHash('sha256').update(fs.readFileSync(file)).digest('hex');

function checkDistribution(nav) {
	const parent = path.dirname(nav);
	const manifest = JSON.parse(fs.readFileSync(path.join(nav,'PACK.json'),'utf8'));
	const errors = [];
	const files = manifest.files;
	if (manifest.format !== 2 || !files || !Object.keys(files).length) return ['Invalid format-2 terrain manifest'];
	const folders = {SendaFH_Nav:nav};
	for (const name of Object.keys(continents)) folders[name] = path.join(parent,name);
	const listed = {};
	for (const [name,dir] of Object.entries(folders)) {
		const prefix = name === 'SendaFH_Nav' ? '' : name+'/';
		listed[name] = dirFiles(dir).map(file => prefix+path.relative(dir,file).split(path.sep).join('/'));
	}
	for (const [rel,hash] of Object.entries(files)) {
		const [name,part] = rel.split('/');
		const dir = name === 'Nav' ? path.join(nav,'Nav') : folders[name];
		const valid = header.test(rel) || (name in continents && new RegExp('^Nav'+continents[name]+'_[1-9][0-9]*\\.lua$').test(part) && rel===name+'/'+part);
		if (!valid) { errors.push('Unexpected terrain path '+rel); continue; }
		const file = path.join(dir,part);
		if (!fs.existsSync(file) || sha256(file)!==hash) errors.push('Missing or changed terrain '+rel);
	}
	// Validate exact loader order and detect unlisted files on disk as well.
	for (const [name,dir] of Object.entries(folders)) {
		const core = name === 'SendaFH_Nav';
		const prefix = core ? 'Nav/' : name+'/';
		const expected = Object.keys(files).filter(rel => rel.startsWith(prefix));
		if (!core) expected.sort((a,b) => Number(a.match(/_(\d+)\.lua$/)[1])-Number(b.match(/_(\d+)\.lua$/)[1]));
		const actual = core ? listed[name].filter(rel=>rel.startsWith(prefix)) : listed[name];
		if (!expected.length || expected.join('\n')!==actual.join('\n')) errors.push('Terrain load order or membership differs in '+name);
		for (const file of fs.readdirSync(core ? path.join(dir,'Nav') : dir)) {
			if (file.endsWith('.lua') && !Object.hasOwn(files,prefix+file)) errors.push('Unlisted terrain '+prefix+file);
		}
	}
	const expected = Object.keys(routing);
	const loaded = listed.SendaFH_Nav.filter(rel => !rel.startsWith('Nav/'));
	if (loaded.join('\n')!==expected.join('\n')) errors.push('Navigation reader load order differs');
	for (const [rel,hash] of Object.entries(routing)) {
		const f=path.join(nav,rel);
		if (!fs.existsSync(f) || sha256(f)!==hash) errors.push('Navigation reader differs from the reviewed release: '+rel);
	}
	return errors;
}

module.exports = {checkDistribution};
