-- Read-only hand-in planning over the selected guide chain. Inspecting another
-- step must never change this answer or the player's progress.
local ADDON, ns = ...
local L = ns.L
local Plan = {}
ns.RoutePlan = Plan
local cached

local function nextGuide(g, player)
	local G = ns.Guides
	if not g.nextChoices then
		local target = g.next and G.Get(g.next)
		if target and not G.BrowseMatches(target, player) then return nil, false end
		return g.next, false
	end
	local options, remembered = {}, (ns.CharState().routes or {})[g.id]
	local unloaded, conditional = false, false
	for _, id in ipairs(g.nextChoices) do
		local target = G.Get(id)
		-- An option with `when` (nextWhen) is decided at the hand-off, on the
		-- character as they are then: not yet known here.
		local cond = g.nextWhen ~= nil and g.nextWhen[id] ~= nil
		if not target then
			unloaded = true
			if id == remembered and not cond then return id, false end
		elseif G.BrowseMatches(target, player) then
			options[#options + 1] = id
			if cond then conditional = true end
			if id == remembered and not cond then return id, false end
		end
	end
	-- A missing option may apply to this character. Do not silently choose
	-- the only loaded branch and promise its hand-ins as the selected route.
	if unloaded then return nil, false, true end
	if conditional then return nil, true end
	if #options == 1 then return options[1], false end
	-- A recommendation can depend on where the player stands. Do not promise
	-- a hand-in in a branch that has not actually been chosen yet.
	return nil, #options > 1
end

local function build(active)
	local G, player = ns.Guides, ns.Compat.GetPlayerInfo() or {}
	local route, seen, before = {}, {}, {}
	local first = active
	-- Include unambiguous predecessors to identify an already-passed hand-in.
	-- Unrelated open tabs and unchosen branches do not count as this route.
	while first and not before[first.id] do
		before[first.id] = true
		local predecessor, ambiguous
		for _, h in ipairs(G.List()) do
			local g = G.Get(h.id)
			if g and g.id ~= first.id and G.GuideMatches(g, player) and nextGuide(g, player) == first.id then
				if predecessor then ambiguous = true; break end
				predecessor = g
			end
		end
		if ambiguous or not predecessor or before[predecessor.id] then break end
		first = predecessor
	end
	local current, pending, missing = first, false, false
	while current and not seen[current.id] do
		seen[current.id] = #route + 1
		route[#route + 1] = current
		local id, unloaded
		id, pending, unloaded = nextGuide(current, player)
		current = id and G.Get(id) or nil
		if unloaded or (id and not current) then missing = true end
	end
	local index = {}
	for chapter, g in ipairs(route) do
		for si, step in ipairs(g.steps or {}) do
			if G.Matches(step.only, player) then
				for gi, goal in ipairs(step.goals or {}) do
					if goal.t == "turnin" and goal.quest and G.Matches(goal.only, player) then
						local entries = index[goal.quest] or {}
						index[goal.quest] = entries
						entries[#entries + 1] = { guide = g.id, title = g.title, step = si, goal = gi,
							chapter = chapter, optional = goal.optional or step.optional or false }
					end
				end
			end
		end
	end
	return { active = active, route = route, chapter = seen[active.id], index = index, pending = pending, missing = missing }
end

function Plan.Invalidate() cached = nil end

function Plan.GetTurnIn(questId)
	local E = ns.Engine
	local active = E and E.GetGuide and E.GetGuide()
	if not active then return { status = "noGuide" } end
	if not cached or cached.active ~= active then cached = build(active) end
	local step
	if E.GetLiveStep then step = E.GetLiveStep() else step = E.GetStepIndex() end
	step = step or math.huge -- nil live step means the chapter is complete
	local past, skipped
	local flags = ns.CharState().skipped or {}
	-- Quest omissions span chapters. Read the live mark rather than caching
	-- it with the route's layout, so undo updates tooltips immediately too.
	local questSkipped = E.IsQuestSkipped and E.IsQuestSkipped(questId)
	for _, entry in ipairs(cached.index[questId] or {}) do
		local s = flags[entry.guide] or {}
		local isSkipped = questSkipped or s[entry.step] or s[entry.step .. ":" .. entry.goal]
		local behind = entry.chapter < cached.chapter or (entry.chapter == cached.chapter and entry.step < step)
		if isSkipped then skipped = entry
		elseif behind then past = entry
		else
			local out = {}
			for k, v in pairs(entry) do out[k] = v end
			out.status = entry.chapter > cached.chapter and "later" or (entry.step == step and "now" or "future")
			return out
		end
	end
	local entry = past or skipped
	if entry then
		local out = {}
		for k, v in pairs(entry) do out[k] = v end
		out.status = past and "missed" or "skipped"
		return out
	end
	return { status = cached.pending and "choice" or cached.missing and "unloaded" or "unplanned" }
end

function Plan.Describe(result)
	local r = result or { status = "noGuide" }
	local where = r.step and L["step %d"]:format(r.step) or ""
	local active = ns.Engine and ns.Engine.GetGuide and ns.Engine.GetGuide()
	if r.guide and (not active or active.id ~= r.guide) then where = L["%s · %s"]:format(r.title or r.guide, where) end
	local text
	-- A numbered step can visit several NPCs. Being on that step does not
	-- mean this hand-in is the current interaction or that we should navigate.
	if r.status == "now" then text = L["Turn in at this step · %s"]:format(where)
	elseif r.status == "future" or r.status == "later" then text = L["Turn in at %s"]:format(where)
	elseif r.status == "missed" then text = L["Earlier turn-in · %s — check"]:format(where)
	elseif r.status == "skipped" then text = L["Skipped turn-in · %s — check"]:format(where)
	elseif r.status == "choice" then text = L["Turn-in plan depends on your next route choice"]
	elseif r.status == "unloaded" then text = L["Next guide is not loaded; turn-in plan unavailable"]
	elseif r.status == "unplanned" then text = L["No turn-in in this route"]
	else text = L["Select a guide to see its turn-in plan"] end
	if r.optional then text = L["%s (optional)"]:format(text) end
	return text
end

-- Quest room, adapted from Polestar 0.3.0 (GPL-3.0-only). Even a known past
-- hand-in may be needed by an unloaded or unchosen continuation; do not offer
-- removal recommendations until the selected route is fully known.
function Plan.Unneeded()
	local E, C = ns.Engine, ns.Compat
	local active = E and E.GetGuide and E.GetGuide()
	if not active then return nil end
	if not cached or cached.active ~= active then cached = build(active) end
	if cached.pending or cached.missing then return nil end
	local log = C.GetLogQuests()
	if not log then return nil end
	-- Protect dependencies even when their own hand-in was passed or skipped.
	-- All OR alternatives stay protected: abandoning one is not reversible here.
	local protected, queue = {}, {}
	local function protect(q)
		if type(q) ~= "number" or q == 0 then return end
		q = math.abs(q)
		if not protected[q] then
			protected[q] = true
			if not C.IsQuestCompleted(q) then queue[#queue + 1] = q end
		end
	end
	local function protectList(list)
		if type(list) == "table" then for _, q in ipairs(list) do protect(q) end end
	end
	local player = C.GetPlayerInfo() or {}
	local function protectGuide(g, first)
		for si, step in ipairs(g.steps or {}) do
			if si >= first and ns.Guides.Matches(step.only, player) then
				for _, goal in ipairs(step.goals or {}) do
					if goal.t ~= "abandon" and ns.Guides.Matches(goal.only, player) then
						protect(goal.quest)
						protectList(goal.pre)
						protectList(goal.preAll)
						protect(goal.parent)
					end
				end
			end
		end
	end
	local live
	if E.GetLiveStep then live = E.GetLiveStep() else live = E.GetStepIndex() end
	for chapter, guide in ipairs(cached.route) do
		if chapter >= cached.chapter then
			protectGuide(guide, chapter == cached.chapter and (live or math.huge) or 1)
		end
	end
	for id in pairs(E.TabIds and E.TabIds() or {}) do
		if id ~= active.id then
			local guide = ns.Guides.Get(id)
			if not guide then return nil end
			protectGuide(guide, 1)
		end
	end
	local D = ns.Dungeons
	if D and (not D.IsEnabled or D.IsEnabled()) then
		if not D.Load() then return nil end
		-- The journal includes quests absent from the Codex. Its explicit chains
		-- protect those too, without making an unrelated missing record block
		-- every selected route. Pages need decoding only once per route layout.
		if not cached.dungeonProtected then
			local keep = {}
			for _, dungeon in ipairs(D.List()) do
				for _, quest in ipairs(D.Quests(dungeon.key)) do
					keep[quest.id] = true
					for _, q in ipairs(quest.chain or {}) do keep[q] = true end
				end
			end
			cached.dungeonProtected = keep
		end
		for q in pairs(cached.dungeonProtected) do protected[q] = true end
	end
	local codex = ns.Codex
	if #queue > 0 and not (codex and codex.Load() and codex.Quest) then return nil end
	local head = 1
	while queue[head] do
		-- Unknown or excessive dependency data: withhold removal recommendations.
		if head > 10000 then return nil end
		local rec = codex.Quest(queue[head])
		if not rec then return nil end
		protectList(rec.pre)
		protectList(rec.preAny)
		protect(rec.parent)
		head = head + 1
	end
	local out = {}
	for _, q in ipairs(log) do
		local r = Plan.GetTurnIn(q)
		if not protected[q] and (r.status == "missed" or r.status == "skipped" or r.status == "unplanned") then
			out[#out + 1] = { quest = q, title = C.GetQuestTitle(q), status = r.status }
		end
	end
	return out
end

-- Only warns about space. Never suggests dropping quests needed later.
function Plan.LogOverflow()
	local E, C = ns.Engine, ns.Compat
	local live = E and E.GetLiveStep and E.GetLiveStep()
	local view = live and E.GetStepView(live)
	if not view then return nil end
	local take, seen = 0, {}
	for _, g in ipairs(view.goals or {}) do
		if g.t == "accept" and g.quest and not seen[g.quest]
			and (g.status == "active" or g.status == "pending") and not C.IsOnQuest(g.quest) then
			take, seen[g.quest] = take + 1, true
		end
	end
	if take == 0 then return nil end
	local log, cap = C.GetLogQuests(), C.GetLogCap()
	if not log or not cap then return nil end
	local free = math.max(0, cap - #log)
	if take <= free then return nil end
	return { take = take, free = free, needed = take - free }
end

for _, event in ipairs({ "GUIDES_REGISTERED", "PACKS_CHANGED", "GUIDE_CHANGED", "ROUTE_CHOSEN", "TABS_CHANGED" }) do
	ns.On(event, Plan.Invalidate)
end
