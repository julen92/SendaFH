'use strict';
const { test } = require('node:test');
const assert = require('node:assert/strict');
const { runAddon } = require('./helpers/lua');

// Capture the public game chat API, independently of Senda's private addon channel.
function chat(script, { locale = 'esES', instance = false, saved } = {}) {
	return runAddon({
		stubs: ['stub_world.lua', 'stub_party.lua'],
		before: `
			function GetLocale() return "${locale}" end
			LE_PARTY_CATEGORY_INSTANCE = 2
			local grouped = IsInGroup
			function IsInGroup(category)
				return grouped() and (category ~= LE_PARTY_CATEGORY_INSTANCE or ${instance})
			end
			local function capture(text, channel) table.insert(stub.chatLines, {channel, text}) end
			stub.chatLines = {}
			stub.partyFilters = {}
			ChatFrame_AddMessageEventFilter = function(event, fn) stub.partyFilters[event] = fn end
			${instance ? 'C_ChatInfo.SendChatMessage = capture' : 'SendChatMessage = capture'}
		`,
		saved: saved && { SendaFH: saved },
		addons: [{ name: 'SendaFH', files: ['Core/Core.xml', 'Quests/Party.lua', 'Quests/PartyChat.lua'] }],
		login: true,
		script: `
			local w, p = stub.world, stub.party
			${script}
			emit(#stub.chatLines)
			for _, line in ipairs(stub.chatLines) do emit(line) end
		`,
	}).emitted;
}

for (const [locale, instance] of [['esES', false], ['esMX', true]]) {
	test(`public quest chat in ${locale}: partial counts stay quiet, completion and ready are sent once`, () => {
		const sent = chat(`
			w.onQuest(179, {{text="Lobos", required=8}, 1}, "La caza")
			w.onQuest(180, {{required=1, fulfilled=1}}, "Ya terminada")
			p.join("Ana"); stub.advance(6)
			w.progress(179, 1, 7); stub.advance(4)
			w.progress(179, 1, 8); stub.advance(4)
			w.progress(179, 1, 7); stub.advance(1)
			w.progress(179, 1, 8); stub.advance(4)
			w.progress(179, 2, 1); stub.advance(4)
			stub.fire("QUEST_LOG_UPDATE"); stub.advance(4)
		`, { locale, instance });
		const channel = instance ? 'INSTANCE_CHAT' : 'PARTY';
		assert.deepEqual(sent, [2,
			[channel, '{rt1} SendaFH: La caza — Objetivo completado: Lobos 8/8'],
			[channel, '{rt1} SendaFH: La caza está lista para entregar'],
		]);
	});
}

test('groups objectives of a quest, keeps its link and replaces pending objectives with the ready message', () => {
	const link = '|cffffff00|Hquest:7:5|h[Patrulla]|h|r';
	const actual = chat(`
		function GetQuestLink(q) if q == 7 then return "${link}" end end
		w.onQuest(7, {{text="Lobos"}, {text="Pieles"}, {text="Informe"}, 1})
		p.join("Ana"); stub.advance(6)
		w.progress(7, 1, 1); stub.advance(1)
		w.progress(7, 2, 1); stub.advance(4)
		w.progress(7, 3, 1); stub.advance(1)
		w.progress(7, 4, 1); stub.advance(6)
	`);
	assert.deepEqual(actual, [2,
		['PARTY', `{rt1} SendaFH: ${link} — Objetivos completados: Lobos 1/1, Pieles 1/1`],
		['PARTY', `{rt1} SendaFH: ${link} está lista para entregar`],
	]);
});

test('an explicit opt-out survives login and a group change; solo and raid progress is never announced', () => {
	const actual = chat(`
		w.onQuest(2, {1,1,1,1,1}, "Patrulla")
		p.join("Ana"); stub.advance(6)
		w.progress(2,1,1); stub.advance(4)
		p.disband(); SendaFH.Set("party.chat", true)
		w.progress(2,2,1); stub.advance(4)
		p.join("Ana"); stub.advance(6)
		w.progress(2,3,1); stub.advance(1)
		p.raid(true); stub.advance(5)
		w.progress(2,4,1); stub.advance(4)
		p.raid(false); stub.advance(6)
		w.progress(2,5,1); stub.advance(4)
	`, { saved: 'SendaFHDB = {settings={party={chat=false}}}' });
	assert.deepEqual(actual, [1, ['PARTY', '{rt1} SendaFH: Patrulla está lista para entregar']]);
});

test('locked chat discards superseded objectives and respects disabling progress while loot chat stays enabled', () => {
	const actual = chat(`
		SendaFH.Set("party.chatLoot", true)
		local locked = true
		function C_ChatInfo.InChatMessagingLockdown() return locked end
		w.onQuest(1, {1,1}, "Primera"); w.onQuest(2, {1,1}, "Segunda")
		p.join("Ana"); stub.advance(6)
		w.progress(1,1,1); stub.advance(4)
		w.progress(1,2,1); stub.advance(1)
		locked = false; stub.advance(6)
		locked = true; w.progress(2,1,1); stub.advance(4)
		SendaFH.Set("party.chat", false)
		locked = false; stub.advance(6)
	`);
	assert.deepEqual(actual, [1, ['PARTY', '{rt1} SendaFH: Primera está lista para entregar']]);
});

test('quests without objective counters can become ready, and pre-existing completions stay quiet', () => {
	const actual = chat(`
		local ready = false
		function C_QuestLog.IsComplete(q) return q == 23 or ready end
		C_QuestLog.ReadyForTurnIn = C_QuestLog.IsComplete
		w.onQuest(22, {}, "La visita"); w.onQuest(23, {}, "Ya lista")
		p.join("Ana"); stub.advance(6)
		ready = true; stub.fire("QUEST_LOG_UPDATE"); stub.advance(2)
		stub.fire("PLAYER_ENTERING_WORLD"); stub.fire("QUEST_LOG_UPDATE"); stub.advance(6)
	`);
	assert.deepEqual(actual, [1, ['PARTY', '{rt1} SendaFH: La visita está lista para entregar']]);
});

test('a party formed with a loaded log sees new progress immediately and skips already completed objectives', () => {
	const actual = chat(`
		w.onQuest(17, {{text="Runas",required=2}, {text="Sellos",fulfilled=1}, 1}, "El paso")
		p.join("Ana")
		w.progress(17,1,2); stub.advance(4)
	`);
	assert.deepEqual(actual, [1, ['PARTY', '{rt1} SendaFH: El paso — Objetivo completado: Runas 2/2']]);
});

test('instance membership can be visible only through its category; player echo follows the actual option', () => {
	const actual = chat(`
		local grouped = IsInGroup
		function IsInGroup(category) return category == LE_PARTY_CATEGORY_INSTANCE and grouped(category) end
		w.onQuest(314, {1}, "La mina"); p.join("Ana"); stub.advance(6)
		w.finish(314); stub.advance(4)
		local channel, line = unpack(stub.chatLines[1])
		assert(channel == "INSTANCE_CHAT")
		local filter = assert(stub.partyFilters.CHAT_MSG_INSTANCE_CHAT)
		local me = UnitName("player")
		local hide, text = filter(nil, nil, line, me)
		assert(hide == false and text:find(SendaFH.PartyChat.ICON,1,true) == 1)
		SendaFH.Set("party.chatEcho",false)
		assert(filter(nil,nil,line,me) == true and filter(nil,nil,line,"Ana") == false)
		SendaFH.Set("party.chatHideOthers",true)
		assert(filter(nil,nil,line,"Ana") == true)
	`, { instance: true, locale: 'esMX' });
	assert.equal(actual[0], 1);
});

test('a player who hid their own messages can enable them again in group settings', () => {
	const actual = chat(`
		local options = {}
		for _,c in ipairs(SendaFH.Party.OPTIONS.controls) do options[c.key] = c.label end
		assert(options["party.chatEcho"] == "Ver mis propios avisos en el chat de grupo")
		assert(options["party.chatHideOthers"])
		w.onQuest(21, {1}, "La prueba")
		p.join("Ana"); stub.advance(6); w.progress(21,1,1); stub.advance(4)
		local filter = stub.partyFilters.CHAT_MSG_PARTY
		local msg, author = stub.chatLines[1][2], UnitName("player")
		assert(filter(nil,nil,msg,author) == true)
		SendaFH.Set("party.chatEcho",true)
		assert(filter(nil,nil,msg,author) == false)
	`, { saved: 'SendaFHDB={settings={party={chat=true,chatEcho=false}}}' });
	assert.deepEqual(actual, [1, ['PARTY', '{rt1} SendaFH: La prueba está lista para entregar']]);
});

test('player and watch events report a known quest even under a collapsed header', () => {
	const actual = chat(`
		w.onQuest(19, {{text="Runas"}, 1}, "La prueba")
		p.join("Ana"); stub.advance(6)
		C_QuestLog.GetNumQuestLogEntries = function() return 1,1 end
		C_QuestLog.GetInfo = function() return {isHeader=true} end
		w.log[19].objectives[1].finished, w.log[19].objectives[1].numFulfilled = true,1
		stub.fire("UNIT_QUEST_LOG_CHANGED","party1"); stub.advance(4)
		assert(#stub.chatLines == 0)
		stub.fire("UNIT_QUEST_LOG_CHANGED","player"); stub.advance(4)
		w.log[19].objectives[2].finished, w.log[19].objectives[2].numFulfilled = true,1
		stub.fire("QUEST_WATCH_UPDATE",19); stub.advance(4)
	`);
	assert.deepEqual(actual, [2,
		['PARTY', '{rt1} SendaFH: La prueba — Objetivo completado: Runas 1/1'],
		['PARTY', '{rt1} SendaFH: La prueba está lista para entregar'],
	]);
});

test('fast turn-ins and delayed notices report delivery once and abandoning a quest cancels the queued notice', () => {
	const actual = chat(`
		w.onQuest(21, {1}, "Entrega rápida"); w.onQuest(22, {1}, "Entrega en espera")
		w.onQuest(23, {1}, "Abandonada")
		p.join("Ana"); stub.advance(6)
		w.finish(21); w.turnIn(21); stub.advance(4)
		local locked = true
		C_ChatInfo.InChatMessagingLockdown = function() return locked end
		w.finish(22); stub.advance(1)
		w.turnIn(22); w.finish(23); stub.advance(1); w.abandon(23); stub.advance(2)
		locked = false; stub.advance(4)
	`);
	assert.deepEqual(actual, [2,
		['PARTY', '{rt1} SendaFH: Misión entregada: Entrega rápida'],
		['PARTY', '{rt1} SendaFH: Misión entregada: Entrega en espera'],
	]);
});
