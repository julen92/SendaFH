-- Native quest countdowns. Adapted from the deadline/alert design in
-- Polestar 0.3.7 (GPL-3.0-only), retaining Senda's unknown-log safeguards.
-- No guessed durations and no mutations of guide progress or quest state.
local _, ns = ...
local T, deadline, previous, scratch = {}, {}, {}, {}
ns.Timed = T
ns.RegisterDefaults("qol", { questTimerAlerts = true })
local ticker, lastRead

function T.Left(q)
	local d = q and deadline[q]
	return d and math.max(0, d - GetTime()) or nil
end

function T.Soonest()
	local best
	for q, d in pairs(deadline) do
		if d > GetTime() and (not best or d < deadline[best]) then best = q end
	end
	return best
end

function T.Clock(seconds)
	seconds = math.max(0, math.floor(seconds or 0))
	if seconds >= 3600 then return string.format("%d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds / 60) % 60, seconds % 60) end
	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

function T.Badge(goal)
	if not goal or goal.lost or goal.status == "done" or goal.status == "skipped" or goal.status == "na" then return nil end
	local left = T.Left(goal.quest)
	if not left or left <= 0 or ns.Compat.IsQuestFailed(goal.quest) then return nil end
	local role = left <= 60 and "danger" or left <= 120 and "warning" or "text"
	return "|c" .. ns.Theme.Hex(role) .. string.format(ns.L["%s left"], T.Clock(left)) .. "|r"
end

local function alert(q, minutes)
	if not ns.Get("qol.questTimerAlerts") then return end
	local name = ns.Compat.GetQuestTitle(q) or ("#" .. q)
	local key = minutes == 1 and "%s: 1 minute left" or "%s: %d minutes left"
	ns.Print(string.format(ns.L[key], name, minutes))
end

local tick
local function read()
	lastRead = GetTime()
	if not ns.Compat.QuestTimers(scratch) then return end
	for q in pairs(deadline) do
		if scratch[q] == nil then deadline[q], previous[q] = nil, nil end
	end
	for q, left in pairs(scratch) do
		local d = lastRead + left
		-- Stale elapsed values from the client must never extend a clock.
		if left > 0 and (not deadline[q] or d < deadline[q]) then deadline[q] = d end
	end
end

tick = function()
	if not lastRead or GetTime() - lastRead >= 5 then read() end
	for q, d in pairs(deadline) do
		local left, old = d - GetTime(), previous[q]
		if old then
			for _, mark in ipairs({300, 60}) do
				if old > mark and left > 0 and left <= mark then alert(q, mark / 60) end
			end
		end
		previous[q] = left
		-- Expiry is not proof of failure: only the server decides that.
		if left <= 0 then previous[q] = 0 end
	end
	if T.Soonest() then
		if not ticker then ticker = ns.NewTicker(1, tick) end
	else
		if ticker then ticker:Cancel() end
		ticker = nil
	end
	ns.Fire("QUEST_TIMER")
end

function T.Update()
	local had = next(deadline) ~= nil
	read()
	if had or next(deadline) then tick() end
end

ns.RegisterEvent("QUEST_ACCEPTED", function(_, a, b)
	local q = type(b) == "number" and b > 0 and b or a
	if type(q) == "number" then deadline[q], previous[q] = nil, nil end
	T.Update()
end)
for _, event in ipairs({"QUEST_LOG_UPDATE", "QUEST_REMOVED", "PLAYER_ENTERING_WORLD"}) do
	ns.RegisterEvent(event, T.Update)
end
