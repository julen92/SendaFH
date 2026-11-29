local _, ns = ...
local Party, L = ns.Party, ns.L
local frame, rows, following, target, elapsed = nil, {}, nil, nil, 0

local function stop()
	if target and ns.Nav and ns.Nav.GetTarget() == target then ns.Nav.ReleaseTarget() end
	following, target = nil, nil
end

local function point(member, clicked)
	local N = ns.Nav
	if not N then return end
	local map, x, y = Party.Position(member.key)
	if not map then
		stop()
		if clicked then ns.Print(L["Your party member's position is unavailable."]) end
		return
	end
	if following == member.key and target and target.map == map
		and math.abs(target.x - x) < 0.20 and math.abs(target.y - y) < 0.20 then return end
	if N.SetTarget(map, x, y, member.name, nil, "party") then
		following, target = member.key, N.GetTarget()
	end
end

local function refresh()
	local list = ns.Get("party.show") and ns.Get("party.panel") and not ns.Hidden() and Party.PanelMembers()
	if not list or #list == 0 then
		stop()
		if frame then frame:Hide() end
		return
	end
	if not frame then
		frame = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
		frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 24, -180)
		frame:SetSize(278, 44)
		frame:SetClampedToScreen(true)
		frame:SetMovable(true)
		frame:EnableMouse(true)
		frame:RegisterForDrag("LeftButton")
		frame:SetScript("OnDragStart", frame.StartMoving)
		frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
		frame:SetBackdrop({ bgFile="Interface\\Buttons\\WHITE8X8" })
		frame:SetBackdropColor(0.05, 0.05, 0.06, 0.9)
		local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		title:SetPoint("TOPLEFT", 9, -8)
		title:SetText(L["Party guide"])
		frame:SetScript("OnUpdate", function(_, dt)
			if not following then return end
			elapsed = elapsed + dt
			if elapsed < 1.5 then return end
			elapsed = 0
			if ns.Nav.GetTarget() ~= target then following, target = nil, nil; return end
			for _, row in ipairs(rows) do
				if row.member and row.member.key == following then return point(row.member) end
			end
			stop()
		end)
	end
	local present
	for i, m in ipairs(list) do
		local b = rows[i]
		if not b then
			b = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
			rows[i] = b
			b:SetSize(260, 25)
			b:SetPoint("TOPLEFT", 9, -25 - (i-1)*27)
			b:SetScript("OnClick", function(self)
				if following == self.member.key and ns.Nav and ns.Nav.GetTarget() == target then stop()
				else point(self.member, true) end
			end)
			b:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:SetText(self.member.key)
				if self.detail then GameTooltip:AddLine(self.detail, 1, 1, 1, true) end
				GameTooltip:AddLine(L["Click to point the arrow at this player. Click again to resume the guide."], 1, 0.8, 0, true)
				GameTooltip:Show()
			end)
			b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		end
		local g = m.guide and ns.Guides and ns.Guides.Get(m.guide)
		local step = g and g.steps and g.steps[m.step]
		local detail = step and step.title or (g and g.title) or m.guide
		b.member, b.detail = m, detail
		b:SetText(m.name .. "  -  " .. (m.step and L["Guide step %d"]:format(m.step) or L["No shared step"]))
		b:Show()
		if following == m.key then present = true end
	end
	for i = #list+1, #rows do rows[i].member = nil; rows[i]:Hide() end
	if following and not present then stop() end
	frame:SetHeight(32 + 27 * #list)
	frame:Show()
end

ns.On("PARTY_PROGRESS", refresh)
ns.On("SENDAFH_HIDDEN", refresh)
ns.On("SETTING_CHANGED", function(path)
	if path == "" or path == "party" or (type(path) == "string" and path:sub(1,6) == "party.") then refresh() end
end)
ns.OnLogin(refresh)
ns.RegisterCommand("grupo", function()
	if ns.Get("party.show") then ns.Set("party.panel", not ns.Get("party.panel"))
	else ns.Set("party.panel", true); ns.Set("party.show", true) end
end, L["Show the party guide panel"])
