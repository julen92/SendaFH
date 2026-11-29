-- Hearthstone state for the UI: cooldown and bind location. The button that
-- casts it lives in Buttons.lua (shown while a `hearth` goal is active).
--
--   SendaFH.QoL.GetHearth() -> { item, have, bind, ready, remaining, start, duration }
--     (one reused table: read it, do not keep it)
--   message QOL_HEARTH_CHANGED (fired on bind and cooldown changes)

local ADDON, ns = ...
local QoL = ns.QoL
local Client = QoL.Client

local GCD = 1.5 -- a cooldown this short is the global cooldown, not the Hearthstone's

local info = { item = Client.HEARTHSTONE }

function QoL.GetHearth()
	local id = Client.HEARTHSTONE
	local start, duration = Client.ItemCooldown(id)
	local remaining = 0
	if duration > GCD then
		remaining = start + duration - GetTime()
		if remaining < 0 then remaining = 0 end
	end
	info.have = Client.ItemCount(id) > 0
	info.bind = ns.Compat and ns.Compat.GetBindLocation and ns.Compat.GetBindLocation() or nil
	info.start, info.duration = start, duration
	info.remaining = remaining
	info.ready = info.have and remaining == 0
	return info
end

-- A guide's English place name can differ from the client's bind text.
-- Compare learned inn identities and native area names before the literal
-- fallback, as Engine's located sethome does. Unknown binds are not a reason
-- to send the player somewhere else. Packs without a location retain their
-- old button behaviour.
function QoL.HearthMatches(goal)
	if not goal or type(goal.location) ~= "string" then return true end
	local C, nav = ns.Compat, ns.Nav
	local bind = C and C.GetBindLocation and C.GetBindLocation()
	if type(bind) ~= "string" or bind == "" then return false end
	local want = nav and nav.FindInn and nav.FindInn(nil, goal.location)
	local bound = nav and nav.BoundInn and nav.BoundInn()
	if want and bound then return want == bound end
	local function same(name) return type(name) == "string" and name ~= "" and string.lower(bind) == string.lower(name) end
	if C.GetAreaName and (same(C.GetAreaName(goal.area)) or (want and same(C.GetAreaName(want.area)))) then return true end
	return same(goal.location)
end

local lastRemaining
local function changed()
	ns.Fire("QOL_HEARTH_CHANGED", QoL.GetHearth())
end

ns.RegisterEvent("HEARTHSTONE_BOUND", changed)
ns.RegisterEvent("BAG_UPDATE_COOLDOWN", function()
	-- Fire only when the Hearthstone's own cooldown moved.
	local start, duration = Client.ItemCooldown(Client.HEARTHSTONE)
	local key = duration > GCD and start or 0
	if key ~= lastRemaining then
		lastRemaining = key
		changed()
	end
end)
