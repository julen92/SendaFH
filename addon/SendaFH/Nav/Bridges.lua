-- Mirrors the target to other navigation systems:
--   TomTom (nav.tomtom): one waypoint, replaced whenever the target changes;
--     nav.useTomTomArrow hands the arrow over to TomTom's, on the target's
--     continent (Nav.TomTomArrowGuides).
--   Blizzard's user waypoint (nav.blizzardWaypoint, off by default):
--     C_Map.SetUserWaypoint plus C_SuperTrack, cleared only if we set it.
-- Both take live-frame map percent, so Era-frame targets are converted first.
-- Neither mirrors while the target is handed to Shortest Path Forever
-- (Nav/Handoff.lua): its TomTom stand-in would start a second journey, and
-- either would be a second arrow.

local ADDON, ns = ...
local Nav = ns.Nav

local Bridges = {}
Nav.bridges = Bridges

local tomtomUid      -- TomTom waypoint we own
local blizzardSet = false

-- Real TomTom only: Nav/Journey.lua's stand-in answers other addons' calls
-- by setting our target, so mirroring into it would loop. Shortest Path
-- Forever's stand-in (TomTom not installed) would loop too: our waypoint
-- starts a journey of its own, SendaFH steps aside for it, the mirror goes,
-- the journey ends and SendaFH takes it back, every frame (#306).
local function tomtom()
	local T = TomTom
	if T == Nav.tomtomShim then return nil end
	local C = ns.Compat
	if C and C.AddOnPresent and not C.AddOnPresent("TomTom") then return nil end
	if type(T) == "table" and type(T.AddWaypoint) == "function" and type(T.RemoveWaypoint) == "function" then return T end
end

function Nav.UsingTomTomArrow()
	return ns.Get("nav.tomtom") and ns.Get("nav.useTomTomArrow") and tomtom() ~= nil or false
end

-- TomTom's arrow measures nothing to a waypoint on another continent and
-- hides itself there (#1325: Durotar to Loch Modan showed no arrow at all).
-- So it guides only while the player stands on the target's continent;
-- elsewhere SendaFH's own arrow and its route (a zeppelin, a boat) do. An
-- unknown position or target stays TomTom's. Allocation-free (the arrow asks
-- every sample).
function Nav.TomTomArrowGuides()
	if not Nav.UsingTomTomArrow() then return false end
	local T = Nav.travel
	local leg = T and T.Active() and T.CurrentLeg()
	if leg then
		-- Keep the native instructions for boarding, casting and riding.
		return leg.kind == "walk" and tomtomUid ~= nil
	end
	local tc = Nav.GetTargetWorld()
	local C = ns.Compat
	local pc = C and C.GetPlayerWorldPosition and C.GetPlayerWorldPosition()
	return tc == nil or pc == nil or tc == pc
end

local function syncTomTom(target, original)
	local T = tomtom()
	if tomtomUid then
		if T then T:RemoveWaypoint(tomtomUid) end
		tomtomUid = nil
	end
	if not (T and target and ns.Get("nav.tomtom")) or Nav.HandedOff() or ns.ArrowHidden() then return end
	-- A waypoint followed from TomTom's arrow (Nav/Journey.lua) is in TomTom already.
	local J = Nav.journey
	if J and J.IsTomTomTarget(original) then return end
	local map, x, y = Nav.LiveCoords(target)
	if not map then return end
	tomtomUid = T:AddWaypoint(map, x / 100, y / 100, {
		title = target.label,
		from = "SendaFH",
		persistent = false,
		silent = true,
		-- TomTom draws its own pins only where SendaFH's are switched off.
		minimap = not ns.Get("nav.minimapPins"),
		world = not ns.Get("nav.worldPins"),
		crazy = ns.Get("nav.useTomTomArrow") and not target.instruction or false,
		cleardistance = 0,
		arrivaldistance = (target.r or Nav.DEFAULT_RADIUS) + (tonumber(target.area) or 0),
	})
end

local function makePoint(map, x, y)
	if UiMapPoint and UiMapPoint.CreateFromCoordinates then
		return UiMapPoint.CreateFromCoordinates(map, x, y)
	end
	if CreateVector2D then return { uiMapID = map, position = CreateVector2D(x, y) } end
end

local function syncBlizzard(target)
	if not ns.ArrowHidden() and ns.Get("nav.blizzardWaypoint") and target and not Nav.HandedOff() and C_Map and C_Map.SetUserWaypoint then
		local map, x, y = Nav.LiveCoords(target)
		if map and (not C_Map.CanSetUserWaypointOnMap or C_Map.CanSetUserWaypointOnMap(map)) then
			local point = makePoint(map, x / 100, y / 100)
			if point then
				C_Map.SetUserWaypoint(point)
				blizzardSet = true
				if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
					C_SuperTrack.SetSuperTrackedUserWaypoint(true)
				end
				return
			end
		end
	end
	if blizzardSet then
		blizzardSet = false
		if C_Map and C_Map.ClearUserWaypoint then C_Map.ClearUserWaypoint() end
	end
end

local function routePoint(target)
	local T, C = Nav.travel, ns.Compat
	if not target or not (T and T.Active() and C) then return target end
	if (C.IsOnTaxi and C.IsOnTaxi()) or (C.IsInInstance and C.IsInInstance()) then return nil end
	local pc, px, py
	if C.GetPlayerWorldPosition then pc, px, py = C.GetPlayerWorldPosition() end
	if not pc then return nil end
	T.Aim(pc, px, py)
	if not T.Active() then return target end
	local leg = T.CurrentLeg()
	if not leg then return target end
	if leg.kind == "walk" and leg.to.map == target.map then
		local tc, tx, ty = Nav.GetTargetWorld()
		if leg.to.c == tc and leg.to.wx == tx and leg.to.wy == ty then return target end
	end
	if leg.kind == "hearth" or leg.kind == "teleport" then return nil end
	local point = leg.kind == "walk" and leg.to or leg.from
	if not point or point.c ~= pc then return nil end
	if not C.WorldToMap then return nil end
	local map = point.map
	local x, y
	if map then x, y = C.WorldToMap(point.c, point.wx, point.wy, map) end
	if not x or not y then
		map = C.GetPlayerMapPosition and C.GetPlayerMapPosition()
		if map then x, y = C.WorldToMap(point.c, point.wx, point.wy, map) end
	end
	if not x or not y then return nil end
	return { map = map, x = x, y = y, label = leg.label or target.label, instruction = leg.kind ~= "walk" }
end

local previous
local function samePoint(a, b)
	if a == b then return true end
	return a and b and a.map == b.map and a.x == b.x and a.y == b.y
		and a.f == b.f and a.label == b.label and a.r == b.r and a.area == b.area
		and a.instruction == b.instruction
end

function Bridges:Refresh(force)
	local target = Nav.GetTarget()
	local point
	if not Nav.HandedOff() and not ns.ArrowHidden()
		and (ns.Get("nav.tomtom") or ns.Get("nav.blizzardWaypoint")) then
		point = routePoint(target)
	end
	if not force and samePoint(previous, point) then return end
	previous = point
	syncTomTom(point, target)
	syncBlizzard(point)
end

function Bridges:OnTarget()
	self:Refresh(true)
end

-- Only the settings these bridges read trigger a resync, so dragging the
-- arrow or changing its scale never churns TomTom's waypoint list.
local tracked = { tomtom = true, useTomTomArrow = true, worldPins = true, minimapPins = true, blizzardWaypoint = true }
local seen = {}

function Bridges:OnSettings()
	local changed = false
	for key in pairs(tracked) do
		local v = ns.Get("nav." .. key) and true or false
		if seen[key] ~= v then
			seen[key] = v
			changed = true
		end
	end
	if changed then self:OnTarget() end
end

Nav.RegisterModule(Bridges)

ns.On("SENDAFH_HIDDEN", function() Bridges:OnTarget() end)
