-- SendaFH.Dungeons, handing in a dungeon's quests after the run: the page's
-- quests in the log, each routed to where it is turned in once its
-- objectives are done, and the follow-ups those turn-ins open, taken from the
-- same NPC or one close by. The guide is a Lookup planner kind ("handin",
-- Lookup/Guide.lua): registered as "lookup/handin/<key>", opened in a new tab
-- (in the place of the dungeon's pick-up guide once that one is finished or
-- at its last step), rebuilt after /reload.
--
--   Dungeons.HandinPlan(key) -> plan | nil, reason
--       plan = { dungeon, hand = { { quest, rec, ender, talks } }, unfinished = { quest, ... },
--         inside = { quest, ... }, unplaced = { quest, ... } }
--       the page's quests in the log: hand (objectives done, or only located talk lines left, turned in
--       outside at `ender`, a point { kind, id, name, map, x, y, f }: the
--       page's own place first, else the Codex's ender nearest the player),
--       unfinished (objectives still open), inside (done, turned in inside
--       the dungeon), unplaced (done, nowhere known). No follow-up search:
--       the Dungeons page asks for the plan on every render.
--   Dungeons.HandinFollowUps(plan) -> { { rec, giver, after = { questId, ... } } }
--       the quests the `hand` quests open (Codex.FollowUps: every `pre`
--       done or handed in here, and one of `preAny` when it has any) that
--       this character can take (Lookup.QuestBlock: faction, race, class,
--       level), not done or in the log, from a giver (NPC or object) that is
--       the one a quest of `after` is turned in to or within NEAR seconds of
--       it (ns.TravelCost)
--   Dungeons.HandinGuide(key) -> def | nil, reason   -- "nothing" when no quest can be handed in
--   Dungeons.HandIn(key) -> guideId | nil, reason    -- builds, registers and opens it
--   Dungeons.HandinText(plan) -> text                -- why nothing can be handed in, one line
--
-- Route: one stop per place a quest is turned in (every quest turned in
-- there, then the follow-ups that place gives once what they wait on is
-- turned in there), one per NPC a quest's talk line is at (before the
-- place it is turned in), and one per other giver of follow-ups (after the
-- turn-ins they wait on), in the order of Dungeons.OrderStops from where the
-- player stands, with no fixed end (kept per character as
-- CharState().dungeonHandin[key]). Stops at the same NPC in a row are one
-- step. The last step lists the quests not handed in as notes.

local ADDON, ns = ...
local L = ns.L
local Dungeons = ns.Dungeons

local type, ipairs, format, concat, sort = type, ipairs, string.format, table.concat, table.sort

local KIND = "handin"
local NEAR = 60 -- seconds of travel from a turn-in to a follow-up's giver

local function LK() return ns.Lookup end

local function done(id) return ns.Compat.IsQuestCompleted(id) and true or false end
local function inLog(id) return ns.Compat.IsOnQuest(id) and true or false end

local function located(p)
	return type(p) == "table" and p.map ~= nil and p.x ~= nil and p.y ~= nil
end

-- Lookup.QuestEnd's { npc|object, name, spawn } -> a point.
local function endPoint(e)
	if not (e and e.spawn) then return nil end
	local s = e.spawn
	return { kind = e.npc and "npc" or "object", id = e.npc or e.object, name = e.name, map = s.map, x = s.x, y = s.y, z = s.z, f = s.f }
end

local function pointKey(p) return p.kind .. p.id end

local function carriedDelivery(rec, giver)
	local C = ns.Compat
	local objectives = rec.objectives or {}
	for _, objective in ipairs(objectives) do
		if objective.type ~= "item" or not objective.id
			or C.GetItemCount(objective.id) < (objective.count or 1) then return nil end
	end
	local ender = endPoint(LK().QuestEnd(rec["end"], giver))
	if not (ender and C.GetContinentMap) then return nil end
	local continent = C.GetContinentMap(giver.map)
	if continent and continent == C.GetContinentMap(ender.map) then return ender end
end

-- Its objectives done: the client says so, or the quest has none (a
-- delivery), which some clients never flag complete.
local function finished(id, rec)
	local C = ns.Compat
	if C.IsQuestReadyForTurnIn(id) then return true end
	return rec ~= nil and #(rec.objectives or {}) == 0 and C.GetQuestObjectives(id) == nil
end

-- A page quest's turn-in outside the dungeon -> point | nil. The page's own
-- place first (DungeonJournal), else the Codex ender nearest `from`.
local function enderOf(pq, rec, from)
	local f = pq.finish
	if f and (f.kind == "npc" or f.kind == "object") and f.id and located(f) then
		return { kind = f.kind, id = f.id, name = f.name, map = f.map, x = f.x, y = f.y, z = f.z, f = f.f }
	end
	return rec and endPoint(LK().QuestEnd(rec["end"], from)) or nil
end

-- The talks left before quest `id` can be handed in: its open quest-log
-- lines when each is a talk objective of the Codex quest at an NPC with a
-- place this character may speak to (Lookup.QuestEnd), as points with the
-- line's `oi`; nil when a line is anything else (a kill, an item, an event,
-- one the Codex does not know) or none is open. The client's lines decide
-- which are open; without them, every line of the Codex quest is.
local function talksLeft(id, rec, from, p)
	local objs = rec and rec.objectives
	if type(objs) ~= "table" or #objs == 0 then return nil end
	local lines = ns.Compat.GetQuestObjectives(id)
	local Lk, out = LK(), {}
	for oi = 1, math.max(#objs, lines and #lines or 0) do
		local line = lines and lines[oi]
		if not (line and line.finished) then
			local o = objs[oi]
			if not (o and o.type == "talk" and o.id) then return nil end
			local e = Lk.QuestEnd({ npc = { o.id } }, from, p)
			local at = e and not e.hostile and endPoint(e)
			if not at then return nil end
			at.oi = oi
			out[#out + 1] = at
		end
	end
	return #out > 0 and out or nil
end

local function titleOf(pq, rec) return pq.title or (rec and rec.title) or "" end

function Dungeons.HandinPlan(key)
	local d = Dungeons.Get(key)
	if not d then return nil, "unknown" end
	local Lk, C = LK(), ns.Codex
	if not (Lk and Lk.QuestEnd and C) then return nil, "missing" end
	local from = ns.PlayerPoint()
	local p = Lk.PlayerInfo()
	local plan = { dungeon = d, hand = {}, unfinished = {}, inside = {}, unplaced = {} }
	for _, pq in ipairs(Dungeons.Quests(key)) do
		if inLog(pq.id) and not done(pq.id) then
			local rec = C.Quest(pq.id)
			local ready = finished(pq.id, rec)
			local talks = not ready and talksLeft(pq.id, rec, from, p) or nil
			if not (ready or talks) then
				plan.unfinished[#plan.unfinished + 1] = pq
			elseif pq.finish and pq.finish.inside then
				plan.inside[#plan.inside + 1] = pq
			else
				local ender = enderOf(pq, rec, from)
				if ender then
					plan.hand[#plan.hand + 1] = { quest = pq, rec = rec, ender = ender, talks = talks }
				else
					plan.unplaced[#plan.unplaced + 1] = pq
				end
			end
		end
	end
	return plan
end

function Dungeons.HandinFollowUps(plan)
	local Lk, C = LK(), ns.Codex
	local out = {}
	if not (Lk and C and C.FollowUps and #plan.hand > 0) then return out end
	local p = Lk.PlayerInfo()
	local handed = {}
	for _, h in ipairs(plan.hand) do handed[h.quest.id] = h end
	local function behind(id) return done(id) or handed[id] ~= nil end
	local seen = {}
	for _, h in ipairs(plan.hand) do
		for _, f in ipairs(C.FollowUps(h.quest.id)) do
			if not seen[f.id] then
				seen[f.id] = true
				local open = not (done(f.id) or inLog(f.id) or Lk.QuestBlock(f, p))
				local after = {}
				for _, id in ipairs(f.pre or {}) do
					open = open and behind(id)
					if handed[id] then after[#after + 1] = id end
				end
				local any = f.preAny or {}
				if #any > 0 then
					local one = false
					for _, id in ipairs(any) do
						one = one or behind(id)
						if handed[id] then after[#after + 1] = id end
					end
					open = open and one
				end
				local giver = open and endPoint(Lk.QuestEnd(f.start, h.ender)) or nil
				local near = false
				if giver then
					for _, id in ipairs(after) do
						local e = handed[id].ender
						local t = pointKey(e) ~= pointKey(giver) and Lk.Travel(e, giver) or 0
						near = near or (t ~= nil and t <= NEAR)
					end
				end
				if near then
					out[#out + 1] = { rec = f, giver = giver, after = after, ender = carriedDelivery(f, giver) }
				end
			end
		end
	end
	return out
end

local function questGoal(t, id, title, at)
	local goal = { t = t, quest = id, title = title, map = at.map, x = at.x, y = at.y, z = at.z, f = at.f }
	if at.kind == "object" then
		goal.object, goal.objName = at.id, at.name
	else
		goal.npc, goal.npcName = at.id, at.name
	end
	return goal
end

-- plan, follow-ups -> stops: one per place a quest is turned in, the
-- follow-ups its NPC gives once what they wait on is turned in there, after
-- the stops at the NPCs its quests' talk lines are at; one per other giver
-- and set of turn-ins its follow-ups wait on.
local function stopsOf(plan, follow)
	local stops, byKey = {}, {}
	local function add(s)
		stops[#stops + 1] = s
		byKey[s.key] = #stops
		return s
	end
	local enderStop = {}
	for _, h in ipairs(plan.hand) do
		local before = {}
		for _, t in ipairs(h.talks or {}) do
			local k = "t" .. pointKey(t)
			local s = stops[byKey[k] or 0] or add({ key = k, npcKey = pointKey(t), at = t, inP = t, outP = t,
				deps = {}, talks = {}, turnins = {}, accepts = {} })
			s.talks[#s.talks + 1] = { quest = h.quest, rec = h.rec, at = t }
			before[#before + 1] = byKey[k]
		end
		local k = "e" .. pointKey(h.ender)
		local s = stops[byKey[k] or 0] or add({ key = k, npcKey = pointKey(h.ender), at = h.ender, inP = h.ender, outP = h.ender,
			deps = {}, talks = {}, turnins = {}, accepts = {} })
		s.turnins[#s.turnins + 1] = h
		enderStop[h.quest.id] = byKey[k]
		for _, i in ipairs(before) do
			local dup = false
			for _, d in ipairs(s.deps) do dup = dup or d == i end
			if not dup then s.deps[#s.deps + 1] = i end
		end
	end
	for _, f in ipairs(follow) do
		local deps, set = {}, {}
		for _, id in ipairs(f.after) do
			local i = enderStop[id]
			if not set[i] then
				set[i] = true
				deps[#deps + 1] = i
			end
		end
		sort(deps)
		local gk = pointKey(f.giver)
		local s
		if #deps == 1 and stops[deps[1]].npcKey == gk then
			s = stops[deps[1]]
		else
			local keys = {}
			for i, d in ipairs(deps) do keys[i] = stops[d].key end
			local k = "g" .. gk .. "<" .. concat(keys, ",")
			s = stops[byKey[k] or 0] or add({ key = k, npcKey = gk, at = f.giver, inP = f.giver, outP = f.giver,
				deps = deps, talks = {}, turnins = {}, accepts = {} })
		end
		s.accepts[#s.accepts + 1] = f
		if f.ender then
			local deliveryKey = pointKey(f.ender)
			local delivery = s
			if deliveryKey ~= s.npcKey then
				delivery = add({ key = "f" .. f.rec.id, npcKey = deliveryKey, at = f.ender,
					inP = f.ender, outP = f.ender, deps = { byKey[s.key] }, talks = {}, turnins = {}, accepts = {} })
			end
			delivery.deliveries = delivery.deliveries or {}
			delivery.deliveries[#delivery.deliveries + 1] = f.rec
		end
	end
	return stops
end

function Dungeons.HandinGuide(key)
	local plan, err = Dungeons.HandinPlan(key)
	if not plan then return nil, err end
	if #plan.hand == 0 then return nil, "nothing" end
	local d = plan.dungeon
	local from = ns.PlayerPoint()
	local stops = stopsOf(plan, Dungeons.HandinFollowUps(plan))
	local order = Dungeons.OrderStops(stops, from, nil, "dungeonHandin", key)
	local steps, lastKey = {}, nil
	for _, i in ipairs(order) do
		local s = stops[i]
		-- Stops at the same NPC in a row are one step.
		local step = lastKey == s.npcKey and steps[#steps] or nil
		if not step then
			step = { title = s.at.name or L["Quest giver"], goals = {} }
			steps[#steps + 1] = step
		end
		-- A talk line: the engine ticks it by the quest's objective line (Lookup.QuestStep's talk goal).
		for _, t in ipairs(s.talks) do
			local goal = questGoal("talk", t.quest.id, titleOf(t.quest, t.rec), t.at)
			goal.oi = t.at.oi
			step.goals[#step.goals + 1] = goal
		end
		for _, h in ipairs(s.turnins) do
			step.goals[#step.goals + 1] = questGoal("turnin", h.quest.id, titleOf(h.quest, h.rec), s.at)
		end
		for _, f in ipairs(s.accepts) do
			local goal = questGoal("accept", f.rec.id, f.rec.title, s.at)
			goal.minLevel = f.rec.minLevel
			step.goals[#step.goals + 1] = goal
		end
		for _, f in ipairs(s.deliveries or {}) do
			step.goals[#step.goals + 1] = questGoal("turnin", f.id, f.title, s.at)
		end
		lastKey = s.npcKey
	end
	if #steps == 0 then return nil, "nothing" end
	local last = steps[#steps]
	local function note(pattern, list)
		for _, pq in ipairs(list) do
			last.goals[#last.goals + 1] = { t = "note", text = format(pattern, pq.title or "") }
		end
	end
	note(L["Not finished yet: %s"], plan.unfinished)
	note(L["Turned in inside the dungeon: %s"], plan.inside)
	note(L["Where it is turned in is not known: %s"], plan.unplaced)
	return { title = format(L["%s: hand in the quests"], d.name), steps = steps, dungeon = key }
end

-- Why a plan has nothing to hand in, in one line.
function Dungeons.HandinText(plan)
	if not plan then return L["None of this dungeon's quests is in your log."] end
	local function titles(list)
		local out = {}
		for i, pq in ipairs(list) do out[i] = pq.title or "" end
		return concat(out, ", ")
	end
	local parts = {}
	if #plan.unfinished > 0 then parts[#parts + 1] = format(L["Not finished yet: %s."], titles(plan.unfinished)) end
	if #plan.inside > 0 then parts[#parts + 1] = format(L["Turned in inside the dungeon: %s."], titles(plan.inside)) end
	if #plan.unplaced > 0 then parts[#parts + 1] = format(L["Where it is turned in is not known: %s."], titles(plan.unplaced)) end
	if #parts == 0 then return L["None of this dungeon's quests is in your log."] end
	return concat(parts, " ")
end

-- The dungeon's pick-up guide in a tab: its index once it is finished or at
-- its last step (its job ends at the entrance), else nil.
local function pickupDone(key)
	local E, Lk = ns.Engine, LK()
	if not (E and E.GetTabs and Lk.GuideId) then return nil end
	local id = Lk.GuideId("pickup", key)
	for i, t in ipairs(E.GetTabs()) do
		if t.guideId == id and (t.complete or t.stepIndex == t.stepCount) then return i, id end
	end
	return nil
end

function Dungeons.HandIn(key)
	if not Dungeons.IsEnabled() then return nil, "off" end
	local Lk = LK()
	if not (Lk and Lk.Guide) then return nil, "missing" end
	local E = ns.Engine
	local done, pickupId = pickupDone(key)
	local gid, reason = Lk.Guide(KIND, key)
	if not gid and reason == "tabs" and done then
		-- Six tabs: the finished pick-up guide gives up its tab first.
		E.CloseTab(done)
		gid, reason = Lk.Guide(KIND, key)
		if not gid then return gid, reason end
		for i, t in ipairs(E.GetTabs()) do
			if t.guideId == gid and i ~= done then E.MoveTab(i, done) end
		end
		return gid
	end
	if not (gid and pickupId) then return gid, reason end
	-- The hand-in takes the finished pick-up guide's place.
	local at, from
	for i, t in ipairs(E.GetTabs()) do
		if t.guideId == pickupId then at = i end
		if t.guideId == gid then from = i end
	end
	if at and from then
		E.CloseTab(at)
		if at < from then from = from - 1 end
		E.MoveTab(from, at)
	end
	return gid
end

-- The handin kind builds only while Dungeons is on.
if ns.Lookup and ns.Lookup.RegisterPlanner then
	ns.Lookup.RegisterPlanner(KIND, function(key)
		if not Dungeons.IsEnabled() then return nil, "off" end
		local ok, reason = Dungeons.Load()
		if not ok then return nil, reason end
		return Dungeons.HandinGuide(key)
	end)
end

-- An open hand-in can gain quests while the player is still running the
-- dungeon. Append the new stops so existing step and goal indices stay valid.
local refreshPending
local function refreshOpenHandins()
	refreshPending = nil
	local E, Lk = ns.Engine, LK()
	if not (E and Lk and Dungeons.IsEnabled()) then return end
	local changed
	for id in pairs(E.TabIds()) do
		local kind, key = Lk.ParseGuideId(id)
		if kind == KIND then
			local open = ns.Guides.Get(id)
			local updated = open and Lk.BuildGuide(kind, key)
			if updated then
				local previousCount = #open.steps
				local seen = {}
				for _, step in ipairs(open.steps) do
					for _, goal in ipairs(step.goals) do
						if goal.quest then seen[goal.t .. ":" .. goal.quest .. ":" .. (goal.oi or 0)] = true end
					end
				end
				for _, step in ipairs(updated.steps) do
					local goals = {}
					for _, goal in ipairs(step.goals) do
						if goal.quest and not seen[goal.t .. ":" .. goal.quest .. ":" .. (goal.oi or 0)] then
							goals[#goals + 1] = goal
						end
					end
					if #goals > 0 then
						open.steps[#open.steps + 1] = { title = step.title, goals = goals }
					end
				end
				if #open.steps > previousCount then
					E.InvalidateGuideProgress(open)
					changed = true
				end
			end
		end
	end
	if changed then E.RequestUpdate() end
end

for _, event in ipairs({ "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "QUEST_ACCEPTED" }) do
	ns.RegisterEvent(event, function()
		if refreshPending then return end
		refreshPending = true
		C_Timer.After(0.25, refreshOpenHandins)
	end)
end
