'use strict';
// Class-training reminder (Engine "Smart logic"): with the shipped
// Core/ClassTrainers.lua, a character whose guide does not send them to
// their class trainer is reminded, with the nearest trainer of their class
// and faction. Real Core manifest, stub world.

const { test } = require('node:test');
const assert = require('node:assert/strict');
const { runAddon } = require('./helpers/lua');
const { TEST_PACK, TEST_SOURCE } = require('./helpers/packs');

const CORE = { name: 'SendaFH', files: ['Core/Core.xml'] };

// An Undead Warrior at the Crossroads (Era frame of the Barrens).
const WORLD = `
local w = stub.world
w.addMap(1413, { name = "The Barrens", c = 1, left = 2622.917, right = -7510.417, top = 1612.5, bottom = -5139.583 })
w.race, w.raceName, w.faction, w.class = "Scourge", "Undead", "Horde", "WARRIOR"
w.level = 12
w.moveTo(1413, 51.9, 30.4)
`;

// The Barrens guide trains Orcs and Trolls in Orgrimmar; nothing for an Undead.
const GUIDES = `
SendaFH.RegisterGuide({ id = "test/barrens", pack = "test", title = "The Barrens", faction = "Horde", minLevel = 10, maxLevel = 20, steps = {
	{ goals = { { t = "accept", quest = 870, title = "The Forgotten Pools", map = 1413, x = 52, y = 31 } } },
	{ only = { races = { "Orc", "Troll" } }, goals = { { t = "train", npc = 3353, npcName = "Grezz Ragefist", only = { classes = { "WARRIOR" } } } } },
	{ goals = { { t = "level", level = 20 } } },
} })
SendaFH.RegisterGuide({ id = "test/trains", pack = "test", title = "Trains soon", faction = "Horde", minLevel = 10, maxLevel = 20, steps = {
	{ goals = { { t = "accept", quest = 870, title = "The Forgotten Pools", map = 1413, x = 52, y = 31 } } },
	{ goals = { { t = "train", class = true, candidates = { { npc = 3353, npcName = "Grezz Ragefist", map = 1454, x = 79.8, y = 31.4, f = "e", faction = "H", classes = { "WARRIOR" } } } } } },
	{ goals = { { t = "level", level = 20 } } },
} })
`;

function run({ saved, pre = '', script }) {
	return runAddon({
		stubs: ['stub_world.lua'],
		before: WORLD,
		addons: [CORE],
		saved,
		script: `${TEST_PACK}
${TEST_SOURCE}
${GUIDES}
DUE = {}
SendaFH.On("TRAIN_DUE", function(level, t) DUE[#DUE + 1] = { level = level, npc = t.npc, map = t.map, faction = t.faction, warrior = (function() for _, c in ipairs(t.classes) do if c == "WARRIOR" then return true end end return false end)() } end)
SendaFH.On("CLASS_TRAINED", function(level) DUE[#DUE + 1] = { trained = level } end)
${pre}
stub.login()
${script}`,
	}).emitted;
}

const TRAINED_AT_10 = { SendaFH: 'SendaFHCharDB = { schema = 1, classTrainLevel = 10 }' };

test('an Undead in the Barrens is reminded at 12, with the nearest Horde warrior trainer; training clears it', () => {
	const [out] = run({
		saved: TRAINED_AT_10,
		script: `
			SendaFH.Engine.SetGuide("test/barrens"); stub.advance(0.5)
			local first = DUE[1]
			-- Once per level: more evaluations do not repeat it.
			stub.advance(0.5); SendaFH.Engine.RequestUpdate(); stub.advance(0.5)
			local count = #DUE
			stub.world.trainer(first.npc); stub.advance(0.5)
			emit({ first = first, count = count, trained = DUE[#DUE], saved = SendaFHCharDB.classTrainLevel })`,
	});
	assert.equal(out.first.level, 12);
	assert.equal(out.first.faction, 'H');
	assert.equal(out.first.warrior, true);
	// Kalimdor, near the Crossroads: Orgrimmar or Durotar, never Undercity.
	assert.ok([1411, 1454].includes(out.first.map), `trainer on map ${out.first.map}`);
	assert.equal(out.count, 1);
	assert.deepEqual(out.trained, { trained: 12 });
	assert.equal(out.saved, 12);
});

test('no reminder when the guide trains the class within its next steps, on odd levels, on first sight, or when off', () => {
	// The open guide sends warriors to their trainer two steps ahead.
	const soon = run({
		saved: { SendaFH: 'SendaFHCharDB = { schema = 1, classTrainLevel = 10, tabs = { "test/trains" }, activeTab = 1 }' },
		script: 'stub.advance(0.5); emit({ due = #DUE, guide = SendaFH.Engine.GetGuide().id })',
	})[0];
	assert.deepEqual(soon, { due: 0, guide: 'test/trains' });

	const odd = run({ saved: TRAINED_AT_10, pre: 'stub.world.level = 11', script: 'stub.advance(0.5); emit({ due = #DUE })' })[0];
	assert.equal(odd.due, 0);

	// No stored level (new install, or lost saved variables): counts as trained now.
	const fresh = run({ script: 'stub.advance(0.5); emit({ due = #DUE, saved = SendaFHCharDB.classTrainLevel })' })[0];
	assert.deepEqual(fresh, { due: 0, saved: 12 });

	const off = run({ saved: TRAINED_AT_10, pre: 'SendaFH.Set("behavior.trainReminder", "off")', script: 'stub.advance(0.5); emit({ due = #DUE })' })[0];
	assert.equal(off.due, 0);
});

test('a class trainer is one the registry holds for the character\'s class; riding trainers and other classes\' are not', () => {
	const [out] = run({
		script: `
			local E = SendaFH.Engine
			emit({ warrior = E.IsClassTrainer(2119), mage = E.IsClassTrainer(198), riding = E.IsClassTrainer(4732), none = E.IsClassTrainer(nil) })`,
	});
	// Dannal Stern (warrior, Tirisfal), Khelden Bremen (mage, Northshire), Randal Hunter (riding, Elwynn).
	assert.deepEqual(out, { warrior: true, mage: false, riding: false, none: false });
});

test('every class trainer counts, not only the reminder\'s one per town: capital trainers the guides use; pet and weapon trainers do not', () => {
	// Xor'juul (hunter, Orgrimmar), Mirket (warlock, Orgrimmar), Dink (mage,
	// Ironforge), Fenthwick (rogue, Ironforge), Grezz Ragefist and Ander
	// Germaine (warriors, Orgrimmar and Stormwind).
	const cases = [
		['HUNTER', 3406],
		['WARLOCK', 3325],
		['MAGE', 7312],
		['ROGUE', 5167],
		['WARRIOR', 3353],
		['WARRIOR', 914],
	];
	for (const [cls, npc] of cases) {
		const [out] = run({ pre: `stub.world.class = "${cls}"`, script: `emit({ yes = SendaFH.Engine.IsClassTrainer(${npc}) })` });
		assert.equal(out.yes, true, `${cls} ${npc}`);
	}
	// Pet trainer (Nalesette Wildbringer), weapon master (Hanashi), riding
	// (Randal Hunter), and Ariyell Skyshadow, a Darnassus weapon merchant.
	const [out] = run({
		pre: 'stub.world.class = "HUNTER"',
		script: 'local E = SendaFH.Engine emit({ pet = E.IsClassTrainer(543), weapon = E.IsClassTrainer(2704), riding = E.IsClassTrainer(4732), merchant = E.IsClassTrainer(4203) })',
	});
	assert.deepEqual(out, { pet: false, weapon: false, riding: false, merchant: false });
});

// Grezz trains warriors in step 1; step 2 holds the route; step 3 trains again.
const AGAIN = `
local grezz = { { npc = 3353, npcName = "Grezz Ragefist", map = 1454, x = 79.8, y = 31.4, f = "e", faction = "H", classes = { "WARRIOR" } } }
SendaFH.RegisterGuide({ id = "test/again", pack = "test", title = "Trains again", faction = "Horde", minLevel = 10, maxLevel = 20, steps = {
	{ goals = { { t = "train", class = true, candidates = grezz } } },
	{ goals = { { t = "accept", quest = 870, title = "The Forgotten Pools", map = 1413, x = 52, y = 31 } } },
	{ goals = { { t = "train", class = true, candidates = grezz } } },
	{ goals = { { t = "level", level = 20 } } },
} })
SendaFH.Engine.SetGuide("test/again")
`;

test('train class asks nothing when there is nothing new: trained at this level, or at the even level below an odd one', () => {
	const at = (level, visit, extra = '') => run({
		saved: { SendaFH: `SendaFHCharDB = { schema = 1, classTrainLevel = ${visit ?? level}${visit ? `, classTrainVisit = ${visit}` : ''} }` },
		pre: `stub.world.level = ${level}`,
		script: `${AGAIN} stub.advance(0.5) ${extra} emit({ step = SendaFH.Engine.GetStepIndex() })`,
	})[0].step;
	assert.equal(at(12, 12), 2, 'trained at 12, still 12');
	assert.equal(at(13, 12), 2, 'trained at 12, now 13: classes learn on even levels');
	assert.equal(at(14, 12), 1, 'trained at 12, now 14: new spells');
	assert.equal(at(13, 11), 1, 'trained at 11, now 13: 12 brought spells');
	// Only a visit counts: a level stored on first sight (no visit) does not.
	assert.equal(at(12, null), 1, 'no visit recorded');
	// Done and passed stays done: the next level does not send the player back.
	assert.equal(at(13, 12, 'stub.world.setLevel(14) stub.advance(0.5)'), 2, 'passed at 13, then 14');
});

test('learning at a class trainer records the level; opening the trainer does not', () => {
	const [out] = run({
		script: `
			stub.advance(0.5)
			local before = SendaFHCharDB.classTrainVisit
			stub.world.trainer(3353); stub.advance(0.5)
			local opened = SendaFHCharDB.classTrainVisit
			stub.world.learnSpell(78); stub.advance(.5)
			emit({ before = before or false, opened = opened or false, visit = SendaFHCharDB.classTrainVisit })`,
	});
	assert.deepEqual(out, { before: false, opened: false, visit: 12 });
});
