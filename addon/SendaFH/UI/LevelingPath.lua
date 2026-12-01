-- A per-character choice. The ordinary leveling chapters and both AoE
-- guides retain their own tab, progress, IDs and faction-specific steps.
local _, ns = ...
local L, W, E = ns.L, ns.Widgets, ns.Engine
local paths = {
	MAGE = { level = 22, ranks = { 10, 6141, 8427, 10185, 10186, 10187 },
		guide = "forever/class/mage/aoe-frost", spell = ns.LC("Mage spell", "Blizzard"),
		tip = L["Frost: aim for 3/3 Improved Blizzard before pulling larger groups."] },
	PALADIN = { level = 20, ranks = { 26573, 20116, 20922, 20923, 20924 },
		guide = "forever/class/paladin/aoe-protection", spell = L["Consecration"],
		tip = L["Protection: equip a shield and start with two melee enemies."] },
}

local frame, later, queued, lastNotice, manual
local levelSeen = 0

local function bundled(path)
	local g = ns.Guides.Get(path.guide)
	if (not g or g.pack ~= "guides") and path == paths.MAGE then g = ns.Guides.Get(ns.Guides.frostAoEImportId) end
	return g and g.pack == "guides" and g
end

local function notice(text)
	if lastNotice ~= text then ns.Print(text); lastNotice = text end
end

local function failed(text)
	notice(text)
	if frame and frame:IsShown() then frame.Description:SetText(text) end
end

local function ready(path, level)
	if level < path.level then return false end
	for _, rank in ipairs(path.ranks) do
		if ns.Compat.IsSpellKnown(rank) then return true end
	end
	notice(L["Learn %s to start the AoE camps. Until then, follow your quest guide."]:format(path.spell))
	return false
end

local function leveling(g)
	return g and (g.category == nil or g.category == "Leveling")
end

local function questRoute()
	local tabs, active = E.GetTabs()
	local preferred = ns.CharState().aoeQuestGuide
	local first
	for i, tab in ipairs(tabs) do
		if leveling(tab) and not tab.complete then
			if i == active then return true end
			if tab.guideId == preferred then first = i else first = first or i end
		end
	end
	if first then E.SelectTab(first); return true end
	if E.StartGuide() then return true end
	if not E.StartingGuide() then
		failed(L["No quest guide is available for this character. Check the enabled guide packs."])
		return false
	end
	failed(L["Free a guide tab to open your leveling route."])
	return false
end

local function openCamp(path)
	local g = bundled(path)
	if not g then
		failed(L["Enable the SendaFH guides module to use the AoE camps."])
		return false
	end
	local previous = E.GetGuide()
	if not E.OpenTab(g.id, true) then
		failed(L["Free a guide tab to open your leveling route."])
		return false
	end
	local state = ns.CharState()
	if leveling(previous) then state.aoeQuestGuide = previous.id end
	state.aoePathStarted = true
	lastNotice = nil
	return true
end

local function confirm(mode, path)
	local guide = E.GetGuide()
	local text
	if mode == "normal" then
		text = L["Quest guide active. Continue with %s."]:format(guide.title)
	elseif ns.CharState().aoePathStarted then
		local index = E.GetStepIndex()
		local step = index and E.GetStepView(index)
		if step and step.title and E.GetWaypoint() then
			text = L["AoE camps active. Follow the arrow to %s."]:format(step.title)
		else
			text = L["AoE guide active: %s."]:format(guide.title)
		end
	else
		text = L["AoE selected. Continue with %s. The arrow will switch to a camp at level %d or above once you know %s."]:format(guide.title, path.level, path.spell)
	end
	ns.Print(text)
	ns.Fire("LEVELING_PATH_CONFIRMED", guide.id, text)
end

local function choose(mode)
	if InCombatLockdown and InCombatLockdown() then return end
	local p = ns.Compat.GetPlayerInfo()
	local path = paths[p.class]
	if not path then return end
	local level = math.max(levelSeen, p.level)
	if mode == "aoe" and not bundled(path) then
		failed(L["Enable the SendaFH guides module to use the AoE camps."])
		return
	end
	if mode == "aoe" and ready(path, level) then
		if not openCamp(path) then return end
	else
		if not questRoute() then return end
		ns.CharState().aoePathStarted = nil
	end
	ns.CharState().levelingPath = mode
	manual = nil
	frame:Hide()
	confirm(mode, path)
end

local function build()
	frame = CreateFrame("Frame", "SendaFHLevelingPath", ns.UIParent)
	frame:SetFrameStrata("DIALOG")
	frame:SetToplevel(true)
	frame:SetClampedToScreen(true)
	frame:EnableMouse(true)
	frame:SetSize(430, 250)
	frame:SetPoint("CENTER", UIParent, "CENTER", 0, 35)
	ns.Theme.Skin(frame, "window")
	local title = W.Text(frame, "display", "text")
	title:SetText(L["Choose your leveling guide"])
	title:SetPoint("TOPLEFT", 20, -20)
	frame.Description = W.Text(frame, "body", "text")
	frame.Description:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -12)
	frame.Description:SetWidth(390)
	frame.Description:SetWordWrap(true)
	frame.Description:SetJustifyH("LEFT")
	frame.Normal = W.Button(frame, L["Quest guide"], function() choose("normal") end, { width = 185 })
	frame.Normal:SetPoint("BOTTOMLEFT", 20, 54)
	frame.AoE = W.Button(frame, L["AoE guide"], function() choose("aoe") end, { width = 185 })
	frame.AoE:SetPoint("BOTTOMRIGHT", -20, 54)
	frame.Later = W.Button(frame, L["Decide later"], function()
		later, manual = true, nil
		frame:Hide()
	end, { ghost = true })
	frame.Later:SetPoint("BOTTOM", 0, 12)
end

local function update()
	queued = nil
	if not ns.IsLoggedIn() or (InCombatLockdown and InCombatLockdown()) then return end
	local p, state = ns.Compat.GetPlayerInfo(), ns.CharState()
	local path, level = paths[p.class], math.max(levelSeen, p.level)
	if not path or level >= 60 then
		if frame then frame:Hide() end
		return
	end
	if (InCinematic and InCinematic()) or (IsInCinematicScene and IsInCinematicScene()) then return end
	if ns.UI.Welcome.Busy() or ns.UI.RouteChoice.IsShown() then return end
	if manual or (not state.levelingPath and not later) then
		if not frame then build() end
		local description
		if level < path.level then
			description = L["Quest in your starting zone and follow the normal chapters. With AoE, the arrow switches to a camp for your level once you reach level %d and know %s."]:format(path.level, path.spell)
		else
			description = L["Continue your quest route, or choose AoE to follow the arrow to a camp for your current level once you know %s."]:format(path.spell)
		end
		frame.Description:SetText(description .. "\n\n" .. path.tip)
		frame:Show()
	elseif state.levelingPath == "aoe" and not state.aoePathStarted then
		local active = E.GetGuide()
		-- Let the player read a profession or dungeon guide in peace.
		if active and not leveling(active) and active ~= bundled(path) then return end
		if ready(path, level) and openCamp(path) then confirm("aoe", path) end
	end
end

local function schedule()
	if queued then return end
	queued = true
	ns.After(0, update)
end

ns.OnLogin(schedule)
ns.On("WELCOME_CLOSED", schedule)
ns.On("ROUTE_CHOICE_CLOSED", schedule)
ns.On("TABS_CHANGED", function()
	if ns.CharState().levelingPath == "aoe" and not ns.CharState().aoePathStarted then schedule() end
end)
ns.On("ROUTE_CHOICE", function()
	if frame then frame:Hide() end
	schedule()
end)
ns.On("SHOW_WELCOME", function() if frame then frame:Hide() end end)
ns.RegisterEvent("PLAYER_LEVEL_UP", function(_, level)
	levelSeen = math.max(levelSeen, tonumber(level) or 0)
	schedule()
end)
ns.RegisterEvent("PLAYER_REGEN_DISABLED", function() if frame then frame:Hide() end end)
ns.RegisterEvent("PLAYER_REGEN_ENABLED", schedule)
ns.RegisterEvent("CINEMATIC_START", function() if frame then frame:Hide() end end)
ns.RegisterEvent("CINEMATIC_STOP", schedule)
ns.RegisterEvent("SPELLS_CHANGED", function()
	local s = ns.CharState()
	if s.levelingPath == "aoe" and not s.aoePathStarted then schedule() end
end)
ns.RegisterCommand("leveo", function()
	local p = ns.Compat.GetPlayerInfo()
	if not paths[p.class] or p.level >= 60 then
		ns.Print(L["The AoE leveling choice is available to mages and paladins below level 60."])
		return
	end
	manual = true
	schedule()
end, L["Choose your leveling guide"])
