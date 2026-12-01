-- Journal routes in Senda's guide engine. The ordered quest IDs and their
-- phase are part of the guide ID so saved step marks survive a reload.
local _, ns = ...
local Lookup, L = ns.Lookup, ns.L
local kinds = { journal = "Free mode", handins = "Ready to turn in" }

local function build(kind, snapshot)
	if type(snapshot) ~= "string" then return nil, "noguide" end
	local steps, from = {}, ns.PlayerPoint()
	for token in snapshot:gmatch("[^.]+") do
		local phase, id = token:match("^([rq])(%d+)$")
		local q = id and ns.Codex.Quest(tonumber(id))
		local step = q and Lookup.JournalStep(q, from, phase == "r")
		-- Never shift saved marks onto another quest when the local database
		-- cannot reconstruct an old entry.
		if not step then return nil, "noguide" end
		steps[#steps + 1] = step
	end
	return { title = L[kinds[kind]], steps = steps }
end

for kind in pairs(kinds) do
	local routeKind = kind
	Lookup.RegisterPlanner(routeKind, function(snapshot) return build(routeKind, snapshot) end)
end

function Lookup.OpenJournal(handins)
	local kind = handins and "handins" or "journal"
	if not ns.Codex.Load() then ns.Print(L["Quest data is unavailable."]); return end
	local from, rows, seen = ns.PlayerPoint(), {}, {}
	for _, id in ipairs(ns.Compat.GetLogQuests() or {}) do
		local ready = ns.Compat.IsQuestReadyForTurnIn(id) and true or false
		if not seen[id] and (ready or not handins) then
			seen[id] = true
			local q = ns.Codex.Quest(id)
			local step = q and Lookup.JournalStep(q, from, ready)
			if step then
				local cost = math.huge
				for _, goal in ipairs(step.goals) do
					if goal.map then cost = Lookup.Travel(from, goal, true) or cost; break end
				end
				rows[#rows + 1] = { id = id, ready = ready, cost = cost }
			end
		end
	end
	if #rows == 0 then ns.Print(L["No quests with a known destination for this route."]); return end
	table.sort(rows, function(a, b)
		if a.ready ~= b.ready then return a.ready end
		if a.cost ~= b.cost then return a.cost < b.cost end
		return a.id < b.id
	end)
	local keys = {}
	for i, r in ipairs(rows) do keys[i] = (r.ready and "r" or "q") .. r.id end
	local snapshot = table.concat(keys, ".")
	local gid = Lookup.GuideId(kind, snapshot)
	local previous, previousId
	for i, tab in ipairs(ns.Engine.GetTabs()) do
		if tab.guideId == gid then ns.Engine.SelectTab(i); return gid end
		if Lookup.ParseGuideId(tab.guideId) == kind then previous, previousId = i, tab.guideId end
	end
	-- Validate the new route before replacing this mode's old tab.
	local def = Lookup.BuildGuide(kind, snapshot)
	if not def or not ns.RegisterGuide(def) then ns.Print(L["Quest data is unavailable."]); return end
	if previous then ns.Engine.CloseTab(previous) end
	local opened = ns.Engine.OpenTab(gid, true)
	if not opened then
		if previous then
			local restored = ns.Engine.OpenTab(previousId, true)
			if restored and restored ~= previous then ns.Engine.MoveTab(restored, previous) end
		end
		ns.Print(L["Free a guide tab to open your leveling route."])
		return
	end
	if previous and opened ~= previous then ns.Engine.MoveTab(opened, previous) end
	return gid
end

ns.RegisterCommand("libre", function() Lookup.OpenJournal(false) end, L["Free mode"])
ns.RegisterCommand("entregas", function() Lookup.OpenJournal(true) end, L["Ready to turn in"])
