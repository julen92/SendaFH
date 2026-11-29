-- Formats 7/8: race/faction guides and baked walks in ordinary LoD Lua files.
-- Parts are owned by a registered pack; neither names alone nor another
-- addon's metadata can make us load it. Unknown identity/combat postpones
-- loading without treating a saved guide as deleted.
local _, ns = ...
local Parts = {}
ns.GuideParts = Parts

-- Capture the previous edition once per character, before registering any new
-- chapters. A newly started chapter must still use the new edition after logout.
function ns.KeepLevelingRoute(id)
	local state = ns.CharState()
	if type(state.leveling063Previous) ~= "table" then
		local previous = {}
		for _, key in ipairs({ "manual", "skipped", "when", "pins", "guideEnds", "goalKeys", "stepKeys", "shapes" }) do
			for guide, value in pairs(type(state[key]) == "table" and state[key] or {}) do
				if type(guide) == "string" and (type(value) ~= "table" or next(value)) then previous[guide] = true end
			end
		end
		for _, guide in ipairs(type(state.tabs) == "table" and state.tabs or {}) do
			if type(guide) == "string" then previous[guide] = true end
		end
		if type(state.guide) == "string" then previous[state.guide] = true end
		state.leveling063Previous = previous
	end
	return state.leveling063Previous[id] == true
end
local races = { "Human", "Orc", "Dwarf", "NightElf", "Scourge", "Tauren", "Gnome", "Troll", "Skyborne" }
local validRace = {}
for _, race in ipairs(races) do validRace[race] = true end
local pending, busy = {}, {}
local factions, requested = {"Alliance", "Horde"}, {}
local raceFaction = { Human="Alliance", Dwarf="Alliance", NightElf="Alliance", Gnome="Alliance",
	Orc="Horde", Scourge="Horde", Tauren="Horde", Troll="Horde" }

local function meta(name, key)
	local get = C_AddOns and C_AddOns.GetAddOnMetadata
	if not get then return nil end
	local ok, v = pcall(get, name, key)
	v = ok and ns.Compat.Readable(v) or nil
	return type(v) == "string" and v ~= "" and v or nil
end

local function declared(r, race)
	for token in (meta(r.addon, "X-SendaFH-Parts") or ""):gmatch("[%a]+") do
		if token == race then return true end
	end
	return false
end

local function owned(r, race)
	local name = r.addon .. "_" .. race
	local field = (race == "Alliance" or race == "Horde") and "X-Polestar-Faction" or "X-Polestar-Race"
	return meta(name, "X-Polestar-Part") == r.id and meta(name, field) == race
end

function Parts.Has(r)
	if not r or not r.addon or not r.format or r.format < 7 then return false end
	for _, race in ipairs(races) do if declared(r, race) or owned(r, race) then return true end end
	if r.format >= 8 then for _, side in ipairs(factions) do if declared(r, side) or owned(r, side) then return true end end end
	return false
end

local function identity()
	local _, race, class
	if UnitRace then _, race = UnitRace("player") end
	if UnitClass then _, class = UnitClass("player") end
	race, class = ns.Compat.Readable(race), ns.Compat.Readable(class)
	local faction = ns.Compat.GetPlayerFaction()
	if not validRace[race] or type(class) ~= "string" or class == "" or not faction then return nil end
	return race, class, faction
end

-- Evaluated before constructing a guide's table. The loader waits for a
-- readable identity so an unknown class cannot permanently skip a route.
function ns.PartWants(classes, faction, category)
	local race, class, mine = identity()
	if not race then return false end
	if faction and faction ~= "Both" and faction ~= "Neutral" and faction ~= mine then return false end
	if category == "Leveling" then return true end
	if type(classes) ~= "table" or #classes == 0 then return true end
	for _, wanted in ipairs(classes) do if wanted == class then return true end end
	return false
end

local function loadOne(r, race)
	local name, part = r.addon, r.addon .. "_" .. race
	if not owned(r, race) and not declared(r, race) then return end
	r.parts = r.parts or {}
	local reason, ok = nil, false
	if not owned(r, race) then
		reason = "metadata"
	elseif meta(part, "Version") ~= meta(name, "Version") then
		reason = "version"
	elseif r.parts[part] and r.parts[part].loaded then
		-- ADDON_LOADED may have confirmed an external load after Data cached
		-- a disabled/missing result. Browsing again cannot undo that fact.
		ok = true
	else
		ok, reason = ns.Data.Pack(part)
	end
	r.parts[part] = { loaded = ok == true, reason = reason }
	if reason == "combat" then pending[name] = true end
	-- A failed optional part is visible in the pack diagnostic, while the
	-- main pack remains usable and saved tabs stay available for recovery.
	if not ok and reason ~= "combat" then
		r.partProblems = r.partProblems or {}
		if r.partProblems[part] ~= reason then
			r.partProblems[part] = reason
			r.problems[#r.problems + 1] = { kind = "part-unavailable", message = part .. ": " .. tostring(reason) }
		end
	end
end

function Parts.Load(name)
	if type(name) ~= "string" or busy[name] then return false end
	local r
	for _, record in ipairs(ns.Guides.Packs()) do
		if record.addon == name and (record.status == "on" or record.status == "off") then r = record; break end
	end
	if not Parts.Has(r) then return false end
	local race, _, faction = identity()
	if not race then pending[name] = true; return false end
	pending[name] = nil
	local before = r.guideCount or 0
	busy[name] = true
	if r.format >= 8 then for _, side in ipairs(factions) do
		if side == faction or (requested[name] and requested[name][side]) then loadOne(r,side) end
	end end
	loadOne(r,race)
	-- Other starts stay lazy until the player browses their faction (or needs
	-- to restore a saved tab). Loading a part never selects one of its guides.
	for _, other in ipairs(races) do
		local want = requested[name]
		if other ~= race and want and (want[raceFaction[other]] or (other == "Skyborne" and (want.Alliance or want.Horde))) then
			loadOne(r, other)
		end
	end
	busy[name] = nil
	local changed = (r.guideCount or 0) ~= before
	if changed and ns.IsLoggedIn() then
		ns.Fire("GUIDES_REGISTERED")
		ns.Fire("PACKS_CHANGED", r.id)
	end
	return changed
end

function ns.Guides.LoadFaction(filter)
	if filter ~= "Alliance" and filter ~= "Horde" and filter ~= "All" then return false end
	local changed = false
	for _, r in ipairs(ns.Guides.Packs()) do
		if r.addon and r.format and r.format >= 7 and (r.status == "on" or r.status == "off") then
			requested[r.addon] = requested[r.addon] or {}
			for _, side in ipairs(factions) do if filter == "All" or side == filter then requested[r.addon][side] = true end end
			changed = Parts.Load(r.addon) or changed
		end
	end
	return changed
end

function Parts.LoadSaved()
	local s = ns.CharState and ns.CharState()
	if type(s) ~= "table" then return end
	local function missing(id)
		if type(id) ~= "string" or ns.Guides.Get(id) then return false end
		for _, r in ipairs(ns.Guides.Packs()) do
			if r.status == "on" and r.format and r.format >= 7 then
				local own = r.id == "guides" and (id:sub(1,8) == "forever/" or id:sub(1,6) == "draft/") or id:sub(1,#r.id+1) == r.id .. "/"
				if own then return true end
			end
		end
		return false
	end
	local wanted = missing(s.guide)
	for _, id in ipairs(type(s.tabs) == "table" and s.tabs or {}) do wanted = missing(id) or wanted end
	if wanted then ns.Guides.LoadFaction("All") end
end

function Parts.Retry()
	local list = {}
	for name in pairs(pending) do list[#list + 1] = name end
	table.sort(list)
	for _, name in ipairs(list) do Parts.Load(name) end
end

-- A partial catalogue must not decide the replacement of a retired route.
-- Only the player's parts matter; browsing the other faction is optional.
function Parts.ReadyForPlayer(r)
	local race, _, faction = identity()
	if not race then return false end
	if not Parts.Has(r) then return true end
	if busy[r.addon] then return false end
	for _, suffix in ipairs({race, faction}) do
		if (suffix == race or r.format >= 8) and (declared(r, suffix) or owned(r, suffix)) then
			local name = r.addon .. "_" .. suffix
			if not owned(r, suffix) or meta(name, "Version") ~= meta(r.addon, "Version")
				or not (r.parts and r.parts[name] and r.parts[name].loaded) then return false end
		end
	end
	return true
end

-- Another caller may load an enabled LoD part after our first attempt was
-- refused. Its ADDON_LOADED is authoritative, even if Data cached a failure.
function Parts.AddonLoaded(name)
	Parts.Load(name)
	local race = identity()
	if not race then return end
	for _, r in ipairs(ns.Guides.Packs()) do
		local suffix = r.addon and name:sub(1, #r.addon + 1) == r.addon .. "_" and name:sub(#r.addon + 2)
		if suffix and not (validRace[suffix] or suffix == "Alliance" or suffix == "Horde") then suffix = nil end
		if suffix and not busy[r.addon] and (r.status == "on" or r.status == "off") and owned(r, suffix) then
			r.parts = r.parts or {}
			r.parts[name] = { loaded = true }
			if ns.IsLoggedIn() then Parts.Retry(); ns.Fire("GUIDES_REGISTERED"); ns.Fire("PACKS_CHANGED", r.id) end
		end
	end
end

ns.RegisterEvent("PLAYER_ENTERING_WORLD", Parts.Retry)
