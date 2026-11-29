-- A SendaFH button on the edge of the minimap (setting maps.minimapButton,
-- off by default): click shows or hides the guide window, right-click opens
-- the settings, drag moves it around the edge. Where it sits is
-- maps.minimapButtonAngle, in degrees (0 = east, counter-clockwise); on a
-- square minimap (GetMinimapShape, set by minimap addons) it rides the
-- square's edge instead of the circle.
--
-- Cost: nothing until the setting is first turned on (no frame exists).

local ADDON, ns = ...
local Maps = ns.Maps
local L = ns.L

local abs, floor, max = math.abs, math.floor, math.max
local cos, sin, atan2, rad, deg = math.cos, math.sin, math.atan2, math.rad, math.deg

local SIZE = 32
local EDGE = 5 -- pixels past the minimap's edge, so the button sits on its border

local button
ns.Minimap = ns.Minimap or {}
local function managed()
	if not button or button:GetParent() ~= Minimap then return true end
	local _, relative = button:GetPoint(1)
	return relative ~= nil and relative ~= Minimap
end

local function angle()
	local a = tonumber(ns.Get("maps.minimapButtonAngle"))
	return a and a % 360 or 225
end

local function place(a)
	if managed() then return end
	local x, y = cos(rad(a)), sin(rad(a))
	if GetMinimapShape and GetMinimapShape() == "SQUARE" then
		local m = max(abs(x), abs(y))
		x, y = x / m, y / m
	end
	button:ClearAllPoints()
	button:SetPoint("CENTER", Minimap, "CENTER", x * (Minimap:GetWidth() / 2 + EDGE), y * (Minimap:GetHeight() / 2 + EDGE))
end

-- The cursor's angle around the minimap's centre, in whole degrees.
local function cursorAngle()
	local mx, my = Minimap:GetCenter()
	local scale = Minimap:GetEffectiveScale()
	local cx, cy = GetCursorPosition()
	return floor(deg(atan2(cy / scale - my, cx / scale - mx)) + 0.5) % 360
end

local function showTip(self)
	ns.Widgets.Tooltip(self, "ANCHOR_LEFT", "SendaFH", {
		ns.Hidden() and L["Click: show SendaFH"] or L["Click: hide SendaFH"],
		L["Right-click: settings"],
		L["Drag: move it around the minimap"],
	})
end

local function build()
	if button then return button end
	local W = ns.Widgets
	if not (W and W.Tex and Minimap) then return nil end
	button = ns.CreateFrameUnder("Button", "SendaFHMinimapButton", Minimap)
	ns.Minimap.button = button
	button:SetSize(SIZE, SIZE)
	button:SetFrameStrata("MEDIUM")
	button:SetFrameLevel((Minimap:GetFrameLevel() or 1) + 8)
	button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	button:RegisterForDrag("LeftButton")
	local back = W.Tex(button, "BACKGROUND", "circle", "panel")
	back:SetAllPoints(button)
	local logo = W.Tex(button, "ARTWORK", "logo")
	logo:SetSize(SIZE - 10, SIZE - 10)
	logo:SetPoint("CENTER", button, "CENTER", 0, 0)
	button.Icon = logo
	button.icon = logo -- EllesmereUI/MBB collectors
	local hover = W.Tex(button, "HIGHLIGHT", "circle", "accent")
	hover:SetAllPoints(button)
	hover:SetAlpha(0.25)
	button:SetScript("OnClick", function(_, which)
		if which == "RightButton" then
			ns.Fire("SHOW_OPTIONS")
		else
			ns.ToggleHidden()
		end
	end)
	button:SetScript("OnEnter", showTip)
	button:SetScript("OnLeave", function(self) W.HideTooltip(self) end)
	button:SetScript("OnDragStart", function(self)
		if managed() then return end
		W.HideTooltip(self)
		self:SetScript("OnUpdate", function() place(cursorAngle()) end)
	end)
	button:SetScript("OnDragStop", function(self)
		self:SetScript("OnUpdate", nil)
		if managed() then return end
		ns.Set("maps.minimapButtonAngle", cursorAngle())
	end)
	-- A resized minimap (Edit Mode, minimap addons) moves its edge.
	Minimap:HookScript("OnSizeChanged", function()
		if button:IsShown() then place(angle()) end
	end)
	button:Hide()
	return button
end

function Maps.RefreshMinimapButton()
	if ns.Get("maps.minimapButton") then
		if not build() then return end
		place(angle())
		button:Show()
	elseif button then
		button:Hide()
	end
end

ns.On("SETTING_CHANGED", function(path)
	if not ns.IsLoggedIn() then return end
	if path == "maps.minimapButton" or path == "maps.minimapButtonAngle" or path == "maps" or path == "" then
		Maps.RefreshMinimapButton()
	end
end)

ns.Minimap.SetShown = function(on) ns.Set("maps.minimapButton", on and true or false) end
ns.OnInit(function()
 local settings = ns.DB().settings
 local old = settings.minimap
 if type(old) ~= "table" then return end
 settings.maps = settings.maps or {}
 if settings.maps.minimapButton == nil and type(old.shown) == "boolean" then settings.maps.minimapButton = old.shown end
 if settings.maps.minimapButtonAngle == nil and type(old.angle) == "number" then settings.maps.minimapButtonAngle = old.angle end
 settings.minimap = nil
end)
ns.OnLogin(Maps.RefreshMinimapButton)
