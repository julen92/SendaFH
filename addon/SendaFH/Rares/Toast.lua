-- The rare alert (SendaFHRareToast): a small card in SendaFH's world, the
-- night band carrying the rare's glyph, name and one line of facts (level and
-- kind, distance, "in sight" or "known spawn 120 yd", zone), then the
-- actions: "Set waypoint" (Nav to the vignette's live position, else where it
-- was seen, else its nearest known spawn) and "Show rare" or
-- "Show treasure" (the Rares section at it: its drop, places and history).
-- Rares also offer a player-clicked exact target and skull action, outside
-- combat, in a separate row. The GUID is checked before marking. It slides in
-- from above, drains a hairline while it waits, holds while the cursor is on
-- it, and closes itself after rares.toastSeconds. Drag to move (saved in
-- rares.toastPoint). One alert at a time: a newer one replaces it.
--
--   Rares.Toast.Show(alert)   alert as Rares.AlertOf builds it
--   Rares.Toast.Hide()
--   Rares.Toast.frame         the frame, once shown

local ADDON, ns = ...
local Rares, Theme, W, Anim = ns.Rares, ns.Theme, ns.Widgets, ns.Anim
local L = ns.L

local floor, max, format, concat = math.floor, math.max, string.format, table.concat

local T = {}
Rares.Toast = T

-- WIDTH at least; wider, up to MAX_W, when a longer name, facts line or
-- pair of buttons needs it (a translation, a long zone name).
local WIDTH, MAX_W, BAND_H, ROW_H = 368, 520, 64, 48
local PAD = 16
local DOT = "  \194\183  "
local DEFAULT = { "TOP", 0, -132 }

local f, current, targetButton
local ACTION_H = 36
local function inCombat() return ns.Compat.InCombat() end
local function canTarget(a)
	return a and a.kind == "rare" and type(a.id) == "number" and type(a.name) == "string"
		and a.name ~= "" and not a.name:find("[%c%[%];|]")
end

-- Resolve the sighting again on the player's click; a nameplate token can
-- already belong to a different spawn, even one with the same NPC id.
local function matches(a, unit)
	local guid = ns.Compat.Readable(UnitGUID(unit))
	if not guid or (a.guid and guid ~= a.guid) then return false end
	local kind, id = Rares.Detect.GuidId(guid)
	if id ~= a.id or (kind ~= "Creature" and kind ~= "Vehicle") then return false end
	local dead, controlled = UnitIsDead(unit), UnitPlayerControlled(unit)
	return not ns.Compat.IsSecret(dead) and not dead and not ns.Compat.IsSecret(controlled) and not controlled
end

local function mayMark()
	return not (IsInRaid and IsInRaid()) or UnitIsGroupLeader("player") or UnitIsGroupAssistant("player")
end

-- Populate only on the hardware click, outside lockdown. The client's /tm
-- performs the protected action. A name search alone must never mark the
-- old target or another creature with the same name.
local function prepareTarget(self, button)
	if inCombat() then return end
	self:SetAttribute("macrotext1", nil)
	self.psClickAlert, self.psMark = nil, false
	local a = current
	if button ~= "LeftButton" or not a or self.psAlert ~= a or not f:IsShown() or ns.Compat.IsDeadOrGhost() then return end
	local unit
	if matches(a, "target") then
		unit = "target"
	elseif type(a.unit) == "string" and (a.unit == "mouseover" or a.unit:match("^nameplate%d+$")) and matches(a, a.unit) then
		unit = a.unit
	end
	local commands = "/stopmacro [combat][@player,dead]\n"
	if unit then
		local condition = "[@" .. unit .. ",exists,nodead]"
		commands = commands .. "/target " .. condition
		if mayMark() then
			commands = commands .. "\n/tm " .. condition .. " !8"
			self.psMark = true
		end
	else
		commands = commands .. "/targetexact " .. a.name
	end
	self.psClickAlert = a
	self:SetAttribute("macrotext1", commands)
end

local function reportTarget(self, button, down)
	if down or button ~= "LeftButton" or inCombat() or ns.Compat.IsDeadOrGhost() then return end
	local a = current
	if not a or a ~= self.psClickAlert then return end
	if not matches(a, "target") then
		f.ActionStatus:SetText(L["Rare not found nearby"])
	elseif GetRaidTargetIndex and ns.Compat.Readable(GetRaidTargetIndex("target")) == 8 then
		f.ActionStatus:SetText(L["Skull marked"])
	elseif not mayMark() then
		f.ActionStatus:SetText(L["Cannot mark in this group"])
	elseif not self.psMark then
		f.ActionStatus:SetText(L["Click again to mark"])
	else
		f.ActionStatus:SetText(L["Target selected"])
	end
end

-- A secure child/anchor would protect the whole moving toast in combat.
-- Keep the action independent, at the same screen coordinates, and let the
-- client's visibility driver hide it during lockdown. The card stays usable.
local function positionTarget()
	if not targetButton or inCombat() or not current or not canTarget(current) or not f:IsShown() then return end
	local scale = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
	targetButton:SetAlpha(f:GetAlpha())
	local x, y = f:GetLeft(), f:GetBottom()
	if not x or not y then return end
	x, y = (x + PAD) * scale, (y + ROW_H + 4) * scale
	if targetButton.psX ~= x or targetButton.psY ~= y then
		targetButton:ClearAllPoints()
		targetButton:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, y)
		targetButton:SetScale(scale)
		targetButton.psX, targetButton.psY = x, y
	end
end

local function syncTarget()
	if inCombat() then
		if f and canTarget(current) then f.ActionStatus:SetText(L["Target after combat"]) end
		return
	end
	local active = f and f:IsShown() and canTarget(current)
	if active and not targetButton then
		targetButton = W.Button(UIParent, L["Target + skull"], nil, { name = "SendaFHRareTarget", template = "SecureActionButtonTemplate", primary = true, width = 240, height = 28, icon = "qol-target" })
		targetButton.Icon:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_8")
		targetButton:SetFrameStrata("HIGH")
		targetButton:RegisterForClicks("LeftButtonUp", "LeftButtonDown")
		targetButton:SetAttribute("useOnKeyDown", false)
		targetButton:SetScript("PreClick", prepareTarget)
		targetButton:SetScript("PostClick", reportTarget)
		f.Target = targetButton
	end
	if not targetButton then return end
	if UnregisterStateDriver then UnregisterStateDriver(targetButton, "visibility") end
	if not active then
		targetButton:Hide()
		targetButton:SetAttribute("type1", nil)
		targetButton:SetAttribute("macrotext1", nil)
		targetButton.psAlert = nil
		return
	end
	targetButton.psAlert = current
	targetButton:SetAttribute("type1", "macro")
	targetButton:SetAttribute("macrotext1", nil)
	targetButton.psClickAlert = nil
	targetButton:SetFrameLevel(f:GetFrameLevel() + 5)
	positionTarget()
	if RegisterStateDriver then RegisterStateDriver(targetButton, "visibility", "[combat][@player,dead] hide; show") end
	targetButton:Show()
	f.ActionStatus:SetText("")
end

local function place()
	local p = Rares.Get("toastPoint")
	if type(p) ~= "table" or type(p[1]) ~= "string" then p = DEFAULT end
	Anim.Anchor(f, p[1], UIParent, p[1], tonumber(p[2]) or 0, tonumber(p[3]) or 0)
end

local function waypoint()
	local a = current
	if not a then return end
	-- A vignette still on the minimap has a fresher place than the alert's.
	local live = a.vignette and Rares.Detect and Rares.Detect.VignetteWhere and Rares.Detect.VignetteWhere(a.vignette)
	local map, x, y, fr = a.map, a.x, a.y, a.f
	if live then map, x, y, fr = live.map, live.x, live.y, nil end
	if not (map and x and y) then return end
	local N = ns.Nav
	if N and N.SetTarget then N.SetTarget(map, x, y, a.name, fr) end
	T.Hide()
end

local function showRare()
	local a = current
	if not a then return end
	Rares.Show(a.kind, a.id)
	T.Hide()
end

-- "Level 11 Rare  ·  85 yd  ·  Elwynn Forest"
function T.Facts(a)
	local parts = {}
	local lv = Rares.LevelText(a.level, a.levelMax)
	local kind = Rares.KindText(a.kind, a.elite)
	parts[1] = lv and (format(L["Level %s"], lv) .. " " .. kind) or kind
	if a.yards then
		parts[#parts + 1] = Rares.YardsText(a.yards)
	elseif a.inSight then
		parts[#parts + 1] = L["in sight"]
	elseif a.spawnYards then
		-- Not its own position: say the waypoint is a spawn, and how far.
		parts[#parts + 1] = format(L["known spawn %s"], Rares.YardsText(a.spawnYards))
	end
	if a.zone then parts[#parts + 1] = a.zone end
	return concat(parts, DOT)
end

local function build()
	f = CreateFrame("Frame", "SendaFHRareToast", ns.UIParent)
	f:SetSize(WIDTH, BAND_H + ROW_H)
	f:SetFrameStrata("HIGH")
	f:SetClampedToScreen(true)
	f:SetMovable(true)
	f:EnableMouse(true)
	f:RegisterForDrag("LeftButton")
	-- A toast: the game's looks give it the guide window's light frame.
	f.psLight = true
	Theme.Skin(f, "window")

	f.Band = Theme.Band(f, "BACKGROUND", -5)
	f.Band:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
	f.Band:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
	f.Band:SetHeight(BAND_H)
	f.Band:SetTexCoord(Theme.BandCoords(WIDTH - 2, BAND_H))
	f.BandRule = W.Divider(f)
	f.BandRule:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -(BAND_H + 1))
	f.BandRule:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -(BAND_H + 1))

	-- The glyph in a ring, in its kind's colour (Theme "rare", "object").
	f.Ring = W.Tex(f, "ARTWORK", "qol-ring", "rare")
	f.Ring:SetSize(36, 36)
	f.Ring:SetPoint("LEFT", f, "TOPLEFT", PAD, -(BAND_H / 2 + 1))
	f.Glyph = W.Tex(f, "OVERLAY", "qol-target", "rare")
	f.Glyph:SetSize(18, 18)
	f.Glyph:SetPoint("CENTER", f.Ring, "CENTER", 0, 0)

	f.Name = W.Text(f, "title", "text")
	f.Name:SetPoint("BOTTOMLEFT", f.Ring, "RIGHT", 12, 1)
	f.Name:SetPoint("RIGHT", f, "RIGHT", -40, 0)
	f.Facts = W.Text(f, "small", "textDim")
	f.Facts:SetPoint("TOPLEFT", f.Ring, "RIGHT", 12, -3)
	f.Facts:SetPoint("RIGHT", f, "RIGHT", -PAD, 0)
	for _, fs in ipairs({ f.Name, f.Facts }) do
		W.Painter(fs, function(t)
			local r, g, b = Theme.Color("shade")
			t:SetShadowOffset(0, -1)
			t:SetShadowColor(r, g, b, 0.85)
		end)
	end

	f.Close = W.IconButton(f, "close", 22, L["Dismiss"], function() T.Hide() end)
	f.Close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, -8)

	f.Waypoint = W.Button(f, L["Set waypoint"], waypoint, { primary = true, height = 28, icon = "icon-goto" })
	f.Waypoint:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", PAD, 10)
	f.Open = W.Button(f, L["Show rare"], showRare, { height = 28, icon = "search" })
	f.Open:SetPoint("LEFT", f.Waypoint, "RIGHT", 8, 0)
	f.ActionStatus = W.Text(f, "small", "textDim")
	f.ActionStatus:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", PAD + 250, ROW_H + 4)
	f.ActionStatus:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -PAD, ROW_H + 4)
	f.ActionStatus:SetHeight(28)

	f.Timer = W.ProgressLine(f, 2)
	f.Timer:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 1, 1)
	f.Timer:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -1, 1)

	f:SetScript("OnDragStart", function(self) self:StartMoving() end)
	f:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local point, _, _, x, y = self:GetPoint(1)
		if point then ns.Set("rares.toastPoint", { point, floor(x + 0.5), floor(y + 0.5) }) end
		positionTarget()
	end)
	f:SetScript("OnUpdate", function(self, elapsed)
		positionTarget()
		if self:IsMouseOver() or (targetButton and targetButton:IsShown() and targetButton:IsMouseOver()) then return end
		self.psLeft = (self.psLeft or 0) - elapsed
		local total = self.psTotal or 1
		W.SetProgress(self.Timer, max(0, self.psLeft) / total, self:GetWidth() - 2)
		if self.psLeft <= 0 then T.Hide() end
	end)
	f:SetScript("OnHide", function() syncTarget() end)
	f:Hide()
	T.frame = f
end

function T.Show(a)
	if type(a) ~= "table" or ns.Compat.IsDeadOrGhost() then return end
	if not f then build() end
	current = a
	local targetable = canTarget(a)
	f:SetHeight(BAND_H + ROW_H + (targetable and ACTION_H or 0))
	f.ActionStatus:SetText("")
	f.ActionStatus:SetShown(targetable and true or false)
	f.Glyph:SetTexture(Theme.Media(a.kind == "treasure" and "icon-treasure" or "qol-target"))
	W.Color(f.Glyph, Rares.ColorName(a.kind))
	W.Color(f.Ring, Rares.ColorName(a.kind))
	f.Name:SetText(a.name or "")
	f.Facts:SetText(T.Facts(a))
	f.Waypoint:SetShown(a.map ~= nil and a.x ~= nil)
	-- The button names what it opens; its width follows the label.
	W.SetButtonText(f.Open, a.kind == "treasure" and L["Show treasure"] or L["Show rare"])
	f.Open:ClearAllPoints()
	if f.Waypoint:IsShown() then
		f.Open:SetPoint("LEFT", f.Waypoint, "RIGHT", 8, 0)
	else
		f.Open:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", PAD, 10)
	end
	f.Open:SetShown(a.id ~= nil)
	-- As wide as the name, the facts and the buttons need; the band keeps
	-- its proportions (cropped, never stretched).
	local textX = PAD + 36 + 12
	local need = max(targetable and 460 or WIDTH,
		textX + math.ceil(W.TextWidth(f.Name)) + 40,
		textX + math.ceil(W.TextWidth(f.Facts)) + PAD,
		PAD + (f.Waypoint:IsShown() and f.Waypoint:GetWidth() + 8 or 0) + (f.Open:IsShown() and f.Open:GetWidth() or 0) + PAD)
	local width = math.min(MAX_W, need)
	f:SetWidth(width)
	f.Band:SetTexCoord(Theme.BandCoords(width - 2, BAND_H))
	local secs = tonumber(Rares.Get("toastSeconds")) or 20
	f.psTotal, f.psLeft = secs, secs
	W.SetProgress(f.Timer, 1, width - 2)
	local wasShown = f:IsShown()
	place()
	f:Show()
	if not wasShown then
		-- One authored moment: it settles in from above while it fades up.
		local p = f.psAnchor
		Anim.To(f, "alpha", 0, 1, Anim.SLOW, "out")
		Anim.To(f, "offset", p[5] + 18, p[5], Anim.SLOW * 1.5, "out")
	end
	syncTarget()
end

function T.Hide()
	current = nil
	if f then f:Hide() end
	syncTarget()
end

function T.Current() return current end

ns.On("RARE_SPOTTED", function(a) T.Show(a) end)
local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("PLAYER_DEAD")
events:RegisterEvent("RAID_TARGET_UPDATE")
events:SetScript("OnEvent", function(_, event)
	if event == "PLAYER_DEAD" then
		T.Hide()
	elseif event == "RAID_TARGET_UPDATE" then
		if targetButton and current and targetButton.psClickAlert == current and targetButton.psMark then
			reportTarget(targetButton, "LeftButton", false)
		end
	else
		syncTarget()
	end
end)
