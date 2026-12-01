'use strict';
// The welcome (addon/SendaFH/UI/Welcome.lua) against the real Core + Theme +
// UI manifests and the fake Engine of tests/lua/stub_ui.lua: once per new
// character (SendaFHCharDB.welcomeSeen = 1), with setup only while the
// account has not had one (SendaFHDB.welcomeSeen = 1); never in combat,
// never during a cinematic, never over the route choice; three pages
// (welcome, setup, start; two for a later character) with step dots; setup
// choices that write their settings, the scheme cards applying live; a start
// page that names the suggested guide for the character, the beta callout
// while the routes are in beta, the Discord invite and guide packs; opened
// from About and by /sendafh welcome.

const { test } = require('node:test');
const assert = require('node:assert/strict');
const { runAddon } = require('./helpers/lua');

const FILES = ['Core/Core.xml', 'Theme/Theme.xml', 'UI/UI.xml'];

// Saved variables: an account that has had its welcome, a character SendaFH
// knew before the welcome had a flag, one that has seen it, one still due.
const ACCOUNT_SEEN = 'SendaFHDB = { schema = 1, settings = {}, welcomeSeen = 1 }';
const ACCOUNT_NEW = 'SendaFHDB = { schema = 1, settings = {} }';
const CHAR_KNOWN = 'SendaFHCharDB = { schema = 1 }';
const CHAR_SEEN = 'SendaFHCharDB = { schema = 1, welcomeSeen = 1 }';
const CHAR_DUE = 'SendaFHCharDB = { schema = 1, welcomeSeen = 0 }';

// uistub.install marks the welcome seen for every other UI test; here the
// account and the character keep what their saved variables (and the addon
// loading) made of them.
function run(script, opts = {}) {
	return runAddon({
		stubs: ['stub_ui.lua'],
		addons: [{ name: 'SendaFH', files: FILES }],
		saved: opts.saved && { SendaFH: opts.saved },
		script: `local savedSeen = SendaFHDB and SendaFHDB.welcomeSeen
local savedChar = SendaFHCharDB and SendaFHCharDB.welcomeSeen
uistub.install()
SendaFH.DB().welcomeSeen = savedSeen
SendaFH.CharState().welcomeSeen = savedChar
${opts.before || ''}
stub.login()
local Wel = SendaFH.UI.Welcome
function shown() return SendaFHWelcome ~= nil and SendaFHWelcome:IsShown() end
function title() return (select(4, Wel.Page())) end
function key() return (Wel.Page()) end
-- "2 of 3": the page's place, as the step dots show it.
function step() local _, at, n = Wel.Page(); return at .. " of " .. n end
-- The dots: how many show, which one is the accent capsule.
function dots()
	local n, on = 0, nil
	for i, d in ipairs(SendaFHWelcome.Dots.list) do
		if d:IsShown() then
			n = n + 1
			if d.psW > d:GetHeight() then on = i end
		end
	end
	return n .. ":" .. tostring(on)
end
function titles()
	local out = {}
	repeat
		out[#out + 1] = title()
		if not SendaFHWelcome.Next:IsShown() then break end
		SendaFHWelcome.Next:Click(); stub.advance(0.3)
	until not shown() or #out > 6
	return out
end
function plain(s) return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
${script}`,
	}).emitted;
}

test('a new character sees the welcome once, shortly after login; opening it marks the character, closing it the account', () => {
	const [out] = run(`
		local atLogin = shown()
		stub.advance(3)
		local after = shown()
		local first = title()
		local at = { step = step(), dots = dots() }
		local open = { char = SendaFHCharDB.welcomeSeen, account = SendaFHDB.welcomeSeen or false }
		SendaFHWelcome.Skip:Click()
		emit({ atLogin = atLogin, after = after, first = first, at = at, open = open, closed = not shown(),
			char = SendaFHCharDB.welcomeSeen, account = SendaFHDB.welcomeSeen })`);
	assert.deepEqual(out, { atLogin: false, after: true, first: 'Hello, Testchar', at: { step: '1 of 6', dots: '6:1' },
		open: { char: 1, account: false }, closed: true, char: 1, account: 1 },
	'a reload or logout with it still up does not show it again');
});

test('a character with saved data and no flag never gets it unasked, even on an account that never saw it', () => {
	const [out] = run('stub.advance(10)\nemit({ shown = shown(), char = SendaFHCharDB.welcomeSeen, account = SendaFHDB.welcomeSeen or false })', {
		saved: `${ACCOUNT_NEW}\n${CHAR_KNOWN}`,
	});
	assert.deepEqual(out, { shown: false, char: 1, account: false });
});

test('upgrading keeps a picked skin and scheme when the setup is reopened or skipped', () => {
	const [result] = run(`
		local T = SendaFH.Theme
		local tab = SendaFH.CharState().activeTab
		Wel.Show("appearance"); SendaFHWelcome.Skip:Click(); Wel.Show("look")
		emit({ skin = T.SkinKey(), scheme = T.SchemeKey(), tabPreserved = SendaFH.CharState().activeTab == tab })
	`, { saved: 'SendaFHDB={schema=1,settings={ui={skin="polestar",polestarScheme="aurora"}}}\nSendaFHCharDB={schema=1,welcomeSeen=1,activeTab=1}' });
	assert.deepEqual(result, { skin: 'polestar', scheme: 'aurora', tabPreserved: true });
});

// An existing account may use a skin retired from the picker. Its sixth
// card lasts until the player explicitly switches looks.
for (const [client, savedSkin, visible, selected, resolved] of [
	['forever', 'umbra', 6, 'Umbra', 'umbra'],
	['era', 'blizzard', 5, 'Classic', 'classic'],
]) {
	test(`the ${client} picker preserves the saved ${savedSkin} look`, () => {
		const [out] = run(`
			local ns, T = SendaFH, SendaFH.Theme
			ns.Compat.GetClientInfo = function() return { kind = "${client}" } end
			local char = ns.CharState()
			local active = char.activeTab
			Wel.Show("look")
			local f = SendaFHWelcome
			local count, card = 0, nil
			for _, r in ipairs(f.Skins) do
				if r:IsShown() then
					count = count+1
					if r.psSelected then assert(not card); card = r end
				end
			end
			assert(count == ${visible} and card.psLook == "${savedSkin}")
			assert(card.Name:GetText() == "${selected}" and T.SkinKey() == "${resolved}")
			f.Skip:Click()
			ns.UI.ShowOptions("appearance")
			local O = ns.UI.Options
			O.Select("appearance", "Windows")
			local picker = O.Controls("appearance", "Windows")["ui.skin"]
			assert(picker.Button.Label:GetText() == "${selected}")
			picker.Button:Click()
			local names = {}
			for _, r in ipairs(SendaFHMenu.rows) do
				if r:IsShown() then names[#names+1] = r.Text:GetText() end
			end
			assert(#names == count and names[count] == "${selected}")
			assert(ns.Get("ui.skin") == "${savedSkin}")
			SendaFHMenu.rows[1]:Click()
			Wel.Show("look")
			local list = T.SkinChoices()
			assert(#list==5 and list[1].value=="sendafh")
			assert(f.Skins[1].psSelected and (not f.Skins[6] or not f.Skins[6]:IsShown()))
			emit({skin=T.SkinKey(), active=char.activeTab==active})`,
		{ saved: `SendaFHDB={schema=1,settings={ui={skin="${savedSkin}"}}}
			SendaFHCharDB={schema=1,welcomeSeen=1,activeTab=1}` });
		assert.deepEqual(out, {skin: 'sendafh', active: true});
	});
}

test('a later login of a character that has seen it does not show it', () => {
	const [out] = run('stub.advance(10)\nemit({ shown = shown() })', { saved: `${ACCOUNT_SEEN}\n${CHAR_SEEN}` });
	assert.equal(out.shown, false);
});

test('a new character and the welcome command both offer the full setup available to the loaded modules', () => {
	const [out] = run(`
		stub.advance(3)
		local login = titles()
		local loginDots = dots()
		SlashCmdList.SENDAFH("welcome")
		local asked = titles()
		emit({ login = login, loginDots = loginDots, asked = asked, askedDots = dots(), char = SendaFHCharDB.welcomeSeen })`, { saved: ACCOUNT_SEEN });
	assert.deepEqual(out.login, ['Hello, Testchar', 'Questing', 'Groups', 'Your route', 'Your look', 'Elwynn Forest']);
	assert.equal(out.loginDots, '6:6');
	assert.deepEqual(out.asked, out.login);
	assert.equal(out.askedDots, '6:6');
	assert.equal(out.char, 1);
});

test('a due welcome that never opened shows at the next login', () => {
	const [out] = run('stub.advance(3)\nemit({ shown = shown() })', { saved: `${ACCOUNT_SEEN}\n${CHAR_DUE}` });
	assert.equal(out.shown, true);
});

test('an account that saw the old beta notice still gets the welcome on a new character, and the old flag goes', () => {
	const [out] = run('stub.advance(3)\nemit({ shown = shown(), old = SendaFHDB.betaNoticeSeen or false })', {
		saved: 'SendaFHDB = { schema = 1, settings = {}, betaNoticeSeen = true }',
	});
	assert.deepEqual(out, { shown: true, old: false });
});

test('the first page greets the character by name, says what SendaFH does and shows its three parts', () => {
	const [out] = run(`
		Wel.Show()
		local F = SendaFHWelcome
		local named = title()
		local parts = {}
		for _, s in ipairs({ "The guide window", "The arrow", "Every guide", "The map marks each place.", "Goals tick off as you play.",
			"Leveling guides for World of Warcraft: Forever", "who to talk to" }) do
			parts[s] = uistub.findText(F, s) ~= nil
		end
		F:Hide()
		uistub.player = {}
		Wel.Show()
		emit({ named = named, parts = parts, anonymous = title() })`);
	assert.equal(out.named, 'Hello, Testchar');
	assert.equal(out.anonymous, 'Welcome to SendaFH', 'without a name');
	for (const [part, found] of Object.entries(out.parts)) assert.equal(found, true, part);
});

test('the start page names the suggested guide on its painting, for this character, leaving out what is unknown', () => {
	const [out] = run(`
		local g = uistub.guides[uistub.suggest]
		local function facts() return plain(SendaFHWelcome.pages.finish.Hero.For:GetText()) end
		local function again() SendaFHWelcome:Hide(); Wel.Show("start"); return facts() end
		Wel.Show("start")
		local h = SendaFHWelcome.pages.finish.Hero
		local first = { title = title(), chip = h.Chip:IsShown() and h.Chip.Text:GetText(), facts = facts(),
			start = SendaFHWelcome.Start.Label:GetText() }
		g.title = "First Steps"
		local other = again()
		uistub.player = { name = "Testchar", level = 7 }
		local levelOnly = again()
		uistub.player = {}
		SendaFH.Compat.GetZoneText = function() return nil end
		local nothing = again()
		uistub.suggest = nil
		local none = again()
		emit({ first = first, other = other, levelOnly = levelOnly, nothing = nothing,
			none = { title = title(), facts = none, chip = h.Chip:IsShown(), start = SendaFHWelcome.Start.Label:GetText() } })`);
	assert.deepEqual(out.first, { title: 'Elwynn Forest', chip: 'Levels 1\u201313',
		facts: 'Your first guide, for your level 4 Human Warrior', start: 'Start guide' }, 'a guide named for the zone already says where');
	assert.equal(out.other, 'Your first guide, for your level 4 Human Warrior in Elwynn Forest');
	assert.equal(out.levelOnly, 'Your first guide, for your level 7 character in Elwynn Forest');
	assert.equal(out.nothing, 'Your first guide');
	assert.deepEqual(out.none, { title: 'Choose your first guide', facts: 'SendaFH has no guide to suggest for where you are.',
		chip: false, start: 'Choose a guide' });
});

test('the ✕ and Escape close it and mark it seen too', () => {
	const [out] = run(`
		stub.advance(3)
		SendaFHWelcome.Close:Click()
		local x = { closed = not shown(), seen = SendaFHCharDB.welcomeSeen }
		SendaFHCharDB.welcomeSeen = 0
		Wel.Show()
		local special = false
		for _, n in ipairs(UISpecialFrames) do if n == "SendaFHWelcome" then special = true end end
		SendaFHWelcome:Hide()
		emit({ x = x, special = special, seen = SendaFHCharDB.welcomeSeen })`);
	assert.deepEqual(out, { x: { closed: true, seen: 1 }, special: true, seen: 1 });
});

test('in combat it waits for the fight to end', () => {
	const [out] = run(`
		stub.advance(3)
		local during = { shown = shown(), char = SendaFHCharDB.welcomeSeen }
		stub.inCombat = false
		stub.fire("PLAYER_REGEN_ENABLED")
		emit({ during = during, after = shown(), seen = SendaFHDB.welcomeSeen or false })`, { before: 'stub.inCombat = true' });
	assert.deepEqual(out, { during: { shown: false, char: 0 }, after: true, seen: false });
});

// A new character's first login plays the intro cinematic. As it starts, the
// client's CinematicFrame opens as a full-screen panel: CloseAllWindows hides
// every special window (the welcome is one) and the UI hides until it ends.
const CINEMATIC = `
function InCinematic() return stub.cinematic == true end
function cinematic(on)
	stub.cinematic = on
	if on then
		for _, name in ipairs(UISpecialFrames) do local f = _G[name]; if f and f:IsShown() then f:Hide() end end
		stub.fire("CINEMATIC_START", true, 0)
	else
		stub.fire("CINEMATIC_STOP")
	end
end`;

test('the intro cinematic does not use it up: closed as the cinematic starts, it comes back on the same page after it', () => {
	const [out] = run(`
		stub.advance(3)
		SendaFHWelcome.Next:Click(); stub.advance(0.3)
		local before = { shown = shown(), step = step() }
		cinematic(true)
		stub.advance(5)
		local during = { shown = shown(), account = SendaFHDB.welcomeSeen or false }
		cinematic(false)
		stub.advance(2)
		emit({ before = before, during = during, after = shown(), step = step(), key = key(),
			account = SendaFHDB.welcomeSeen or false })`, { before: CINEMATIC });
	assert.deepEqual(out, {
		before: { shown: true, step: '2 of 6' },
		during: { shown: false, account: false },
		after: true, step: '2 of 6', key: 'questing', account: false,
	});
});

test('a cinematic playing when the welcome is due holds it until the cinematic ends', () => {
	const [out] = run(`
		cinematic(true)
		stub.advance(3)
		local during = { shown = shown(), char = SendaFHCharDB.welcomeSeen }
		cinematic(false)
		stub.advance(2)
		emit({ during = during, after = shown(), first = title(), char = SendaFHCharDB.welcomeSeen })`, { before: CINEMATIC });
	assert.deepEqual(out, { during: { shown: false, char: 0 }, after: true, first: 'Hello, Testchar', char: 1 });
});

test('it never opens over the route choice: it waits for that window to close, and steps aside if one opens', () => {
	const [out] = run(`
		local E = SendaFH.Engine
		E.GetRouteChoice = function(id)
			return { from = id, options = { { id = "a", title = "A", recommended = true }, { id = "b", title = "B" } } }
		end
		E.PendingRouteChoice = function() return "x" end
		local RC = SendaFH.UI.RouteChoice
		SendaFH.Fire("ROUTE_CHOICE", "x")
		stub.advance(3)
		local underChoice = shown()
		RC.Hide()
		local afterChoice = shown()
		SendaFHWelcome.Next:Click(); stub.advance(0.3)
		SendaFH.Fire("ROUTE_CHOICE", "x")
		local overWelcome = { welcome = shown(), choice = RC.IsShown(), char = SendaFHCharDB.welcomeSeen }
		RC.Hide()
		emit({ underChoice = underChoice, afterChoice = afterChoice, overWelcome = overWelcome, back = shown(), key = key(),
			step = step() })`, { saved: ACCOUNT_SEEN });
	assert.equal(out.underChoice, false);
	assert.equal(out.afterChoice, true);
	assert.deepEqual(out.overWelcome, { welcome: false, choice: true, char: 1 }, 'stepped aside, already marked shown');
	assert.equal(out.back, true);
	assert.equal(out.key, 'questing', 'it comes back on the page it left');
	assert.equal(out.step, '2 of 6', 'with the pages it started with');
});

test('all available pages with Next and Back and the step dots; the last page holds the guide buttons', () => {
	const [out] = run(`
		Wel.Show()
		local F = SendaFHWelcome
		local keys, steps, marks, buttons = {}, {}, {}, {}
		for i = 1, 6 do
			keys[i], steps[i], marks[i] = key(), step(), dots()
			buttons[i] = { skip = F.Skip:IsShown(), back = F.Back:IsShown(), next = F.Next:IsShown(),
				start = F.Start:IsShown(), browse = F.Browse:IsVisible() }
			if i < 6 then F.Next:Click(); stub.advance(0.3) end
		end
		local height = F:GetHeight()
		F.Back:Click(); stub.advance(0.3)
		local back = { key = key(), height = F:GetHeight() }
		for i = 1, 6 do F.Back:Click(); stub.advance(0.3) end
		local first = key()
		stub.advance(1)
		emit({ keys = keys, steps = steps, marks = marks, buttons = buttons, height = height, back = back, first = first,
			idle = SendaFH.Anim.Active() })`);
	assert.deepEqual(out.keys, ['welcome', 'questing', 'groups', 'route', 'look', 'finish']);
	assert.deepEqual(out.steps, out.keys.map((_, i) => (i + 1) + ' of 6'));
	assert.deepEqual(out.marks, out.keys.map((_, i) => '6:' + (i + 1)));
	assert.deepEqual(out.buttons, out.keys.map((_, i) => ({
		skip: i < 5, back: i > 0, next: i < 5, start: i === 5, browse: i === 5,
	})));
	assert.equal(out.back.key, 'look');
	assert.ok(out.height > 0 && out.back.height > 0);
	assert.equal(out.first, 'welcome', 'Back stops at the first page');
	assert.equal(out.idle, 0, 'nothing runs per frame once it has settled');
});

test('the beta callout on the start page follows ns.routesBeta', () => {
	const [out] = run(`
		Wel.Show("start")
		local F = SendaFHWelcome
		local p = F.pages.finish.Body
		local beta = { chip = p.Beta.Chip:IsShown() and p.Beta.Chip.Text:GetText(),
			text = uistub.findText(F, "not yet by players") ~= nil,
			report = plain(p.Beta.Text:GetText()):find("Skip in the guide window and tell us on Discord", 1, true) ~= nil }
		F:Hide()
		SendaFH.routesBeta = false
		Wel.Show("start")
		emit({ beta = beta, proven = { chip = p.Beta.Chip:IsShown(), head = uistub.findText(F, "still in beta") ~= nil } })`);
	assert.deepEqual(out.beta, { chip: 'BETA', text: true, report: true });
	assert.deepEqual(out.proven, { chip: false, head: false });
});

test('the start page invites the player to the Discord community: its mark, and the invite as a link that opens the copy window', () => {
	const [out] = run(`
		Wel.Show("start")
		local F = SendaFHWelcome
		local mark = F.pages.finish.Body.Discord.Glyph
		local r, g, b = mark:GetVertexColor()
		local dr, dg, db = SendaFH.Theme.Color("discord")
		local link = F.Discord
		local seen = { link = link:IsVisible() and link.Label:GetText(),
			head = uistub.findText(F, "Join us on Discord") ~= nil, line = uistub.findText(F, "Feedback, bug reports and news") ~= nil,
			mark = mark:IsVisible() and tostring(mark:GetTexture()):find("discord", 1, true) ~= nil,
			own = r == dr and g == dg and b == db, kind = link:GetObjectType() }
		link:Click()
		emit({ seen = seen, copy = SendaFHCopy ~= nil and SendaFHCopy:IsShown() and SendaFHCopy.Box:GetText(),
			shared = SendaFH.DiscordURL })`);
	assert.deepEqual(out.seen, { link: 'discord.gg/qkW5Y8yzk6', head: true, line: true, mark: true, own: true, kind: 'Button' },
		'the address reads as a link, not a field');
	assert.ok(out.shared && out.copy === out.shared, `the copy window holds the shared invite: ${out.copy}`);
});

test('the start page says what guide packs are and where to learn more', () => {
	const [out] = run(`
		Wel.Show("start")
		local F = SendaFHWelcome
		local t = plain(F.pages.finish.Body.Packs.Text:GetText())
		emit({ head = uistub.findText(F, "Community guides") ~= nil,
			others = t:find("Guides by other players", 1, true) ~= nil,
			addon = t:find("installed like any addon", 1, true) ~= nil,
			where = t:find("under Community guides in the guide list", 1, true) ~= nil })`);
	assert.deepEqual(out, { head: true, others: true, addon: true, where: true });
});

test('the setup page writes its settings: quest automation both ways, the login guide, and the scheme from its cards', () => {
	const [out] = run(`
		Wel.Show("setup")
		local get = SendaFH.Get
		local F = SendaFHWelcome
		local start = { title = title(), on = F.AutoQuest.checked,
			desc = uistub.findText(F, "Never picks between rewards") ~= nil, login = uistub.findText(F, "when no tab is open") ~= nil }
		F.AutoQuest:Click()
		local off = { get("behavior.autoAccept"), get("behavior.autoTurnin"), F.AutoQuest.checked }
		F.AutoQuest:Click()
		local on = { get("behavior.autoAccept"), get("behavior.autoTurnin"), F.AutoQuest.checked }
		SendaFH.Set("behavior.autoTurnin", false)
		local partly = F.AutoQuest.checked
		F.AutoGuide:Click()
		local guide = get("behavior.autoSelectGuide")
		Wel.Show("appearance")
		local cards, selected = {}, nil
		for i, c in ipairs(F.Schemes) do
			if c:IsShown() then
				cards[#cards + 1] = c.Name:GetText()
				if c.psSelected then selected = c.Name:GetText() end
			end
		end
		local before = { SendaFH.Theme.Color("bg") }
		F.Schemes[4]:Click()
		local after = { SendaFH.Theme.Color("bg") }
		local now
		for _, c in ipairs(F.Schemes) do if c.psSelected then now = c.Name:GetText() end end
		F.Schemes[4]:Click("RightButton")
		emit({ start = start, off = off, on = on, partly = partly, guide = guide, cards = cards, selected = selected,
			scheme = F.Schemes[4].psValue, now = now, live = before[1] ~= after[1], reset = get("ui.scheme") or "default",
			stillShown = shown() })`);
	assert.deepEqual(out.start, { title: 'Questing', on: true, desc: true, login: true }, 'descriptions shown inline');
	assert.deepEqual(out.off, [false, false, false], 'one switch turns both accepting and turning in off');
	assert.deepEqual(out.on, [true, true, true]);
	assert.equal(out.partly, false, 'on only while both are on');
	assert.equal(out.guide, false);
	assert.deepEqual(out.cards, ['Hispano', 'Dusk', 'Night', 'Graphite', 'EllesmereUI', 'Aurora', 'Beacon', 'Umbra'], 'one card per scheme on offer');
	assert.equal(out.selected, 'Hispano');
	assert.equal(out.scheme, 'graphite');
	assert.equal(out.now, 'Graphite', 'the clicked card is marked at once');
	assert.equal(out.live, true, 'the window re-themes in front of the player');
	assert.notEqual(out.reset, 'graphite', 'right-click puts the default back');
	assert.equal(out.stillShown, true);
});

test('right-clicking the quest automation switch puts accepting and turning in back to their defaults', () => {
	const [out] = run(`
		Wel.Show("setup")
		local get = SendaFH.Get
		local F = SendaFHWelcome
		F.AutoQuest:Click()
		local off = { get("behavior.autoAccept"), get("behavior.autoTurnin") }
		F.AutoQuest:Click("RightButton")
		local reset = { get("behavior.autoAccept"), get("behavior.autoTurnin"), F.AutoQuest.checked }
		F.AutoQuest:Click("RightButton")
		emit({ off = off, reset = reset, again = { get("behavior.autoAccept"), get("behavior.autoTurnin"), F.AutoQuest.checked } })`);
	assert.deepEqual(out.off, [false, false]);
	assert.deepEqual(out.reset, [true, true, true]);
	assert.deepEqual(out.again, [true, true, true], 'from the defaults, right-click leaves them as they are');
});

test('the start page: Start guide opens the suggested guide, Browse guides opens the picker, both close it', () => {
	const [out] = run(`
		Wel.Show("start")
		local F = SendaFHWelcome
		F.Start:Click()
		local opened
		for _, c in ipairs(uistub.calls) do if c[1] == "OpenTab" or c[1] == "SetGuide" then opened = c[2] end end
		local closed = not shown()
		Wel.Show("start")
		F.Browse:Click()
		emit({ opened = opened, suggest = uistub.suggest, closed = closed,
			picker = SendaFHPicker ~= nil and SendaFHPicker:IsShown(), browseClosed = not shown(), seen = SendaFHDB.welcomeSeen })`);
	assert.equal(out.opened, out.suggest);
	assert.equal(out.closed, true);
	assert.equal(out.picker, true);
	assert.equal(out.browseClosed, true);
	assert.equal(out.seen, 1);

	const [none] = run(`
		uistub.suggest = nil
		Wel.Show("start")
		SendaFHWelcome.Start:Click()
		emit({ picker = SendaFHPicker ~= nil and SendaFHPicker:IsShown(), closed = not shown() })`);
	assert.deepEqual(none, { picker: true, closed: true });
});

test('Show takes a page by key or by number among the pages shown', () => {
	const [out] = run(`
		Wel.Show(3)
		local three = key()
		Wel.Show("setup")
		local setup = key()
		Wel.Show("beta")
		emit({ three = three, setup = setup, unknown = key() })`);
	assert.deepEqual(out, { three: 'groups', setup: 'questing', unknown: 'welcome' });
});

test('About and /sendafh welcome reopen it on its first page', () => {
	const [out] = run(`
		stub.advance(3)
		SendaFHWelcome.Next:Click(); stub.advance(0.3)
		SendaFHWelcome.Skip:Click()
		SendaFH.UI.ShowOptions("about")
		SendaFH.UI.Options.view.Welcome:Click()
		local about = { shown = shown(), title = title(), step = step() }
		SendaFHWelcome:Hide()
		SlashCmdList.SENDAFH("welcome")
		emit({ about = about, command = shown(), title = title() })`);
	assert.deepEqual(out, { about: { shown: true, title: 'Hello, Testchar', step: '1 of 6' }, command: true, title: 'Hello, Testchar' });
});
