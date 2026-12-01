-- Adapted from Polestar 0.3.0 QuestRoom (GPL-3.0-only), Forever Hispano.
-- A bounded, scrollable review of the live diary against the selected route.
-- Abandon opens the game's confirmation; unsupported clients stay manual.
local ADDON, ns = ...
local UI, Theme, W = ns.UI, ns.Theme, ns.Widgets
local WIDTH, PAD, HEAD_H, ROW_H = 460, 22, 56, 56
local F
local WHY = {
	missed = "La ruta ya pasó por su entrega. Revísala antes de abandonarla.",
	skipped = "Has omitido su entrega en esta ruta.",
	unplanned = "No tiene una entrega prevista en la ruta seleccionada.",
}

local function build()
	F = CreateFrame("Frame", "SendaFHQuestRoom", ns.UIParent)
	F:SetFrameStrata("DIALOG")
	F:SetToplevel(true)
	F:SetClampedToScreen(true)
	F:EnableMouse(true)
	F:SetMovable(true)
	F:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
	F:Hide()
	Theme.Skin(F, "window")
	local head = CreateFrame("Frame", nil, F)
	head:SetPoint("TOPLEFT", F, "TOPLEFT", 1, -1)
	head:SetPoint("TOPRIGHT", F, "TOPRIGHT", -1, -1)
	head:SetHeight(HEAD_H)
	head:EnableMouse(true)
	head:RegisterForDrag("LeftButton")
	head:SetScript("OnDragStart", function() F:StartMoving() end)
	head:SetScript("OnDragStop", function() F:StopMovingOrSizing() end)
	F.Band = Theme.Band(head, "BACKGROUND", -5)
	F.Band:SetAllPoints(head)
	F.Close = W.IconButton(head, "close", 28, "Cerrar", function() F:Hide() end, 14)
	F.Close:SetPoint("TOPRIGHT", head, "TOPRIGHT", -12, -14)
	F.Title = W.Text(head, "title", "text")
	F.Title:SetPoint("LEFT", head, "LEFT", PAD, 0)
	F.Title:SetPoint("RIGHT", F.Close, "LEFT", -8, 0)
	F.Title:SetJustifyH("LEFT")
	F.Title:SetWordWrap(false)
	F.Title:SetText("Revisar el diario de misiones")
	F.Hint = W.Text(F, "note", "textDim")
	F.Hint:SetPoint("TOPLEFT", F, "TOPLEFT", PAD, -(HEAD_H + 12))
	F.Hint:SetJustifyH("LEFT")
	F.Hint:SetWordWrap(true)
	F.Scroll = W.Scroll(F)
	F.Free = W.Button(F, ns.L["Free mode"], function() if ns.Lookup.OpenJournal(false) then F:Hide() end end)
	F.Free:SetSize(125, 26)
	F.Free:SetPoint("BOTTOMLEFT", F, "BOTTOMLEFT", PAD, 8)
	F.Handins = W.Button(F, ns.L["Ready to turn in"], function() if ns.Lookup.OpenJournal(true) then F:Hide() end end)
	F.Handins:SetSize(125, 26)
	F.Handins:SetPoint("LEFT", F.Free, "RIGHT", 8, 0)
	F.rows = {}
	ns.CloseOnEscape("SendaFHQuestRoom")
	if ns.Gamepad and ns.Gamepad.Register then ns.Gamepad.Register(F, {}) end
end

local function row(i)
	if F.rows[i] then return F.rows[i] end
	local r = CreateFrame("Frame", nil, F.Scroll.Child)
	r:SetHeight(ROW_H)
	r.Abandon = W.Button(r, "Abandonar…", function(self)
		-- A row can become stale after changing routes or receiving log data.
		local found = false
		for _, entry in ipairs(ns.RoutePlan.Unneeded() or {}) do
			if entry.quest == self.psQuest then found = true; break end
		end
		if not found then UI.LayoutQuestRoom(); return end
		if not ns.Compat.AskAbandonQuest(self.psQuest) then
			ns.Print("Abre el diario del juego y revisa la misión para abandonarla manualmente.")
		end
	end, { ghost = true, danger = true, height = 26 })
	r.Abandon:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, 0)
	r.Title = W.Text(r, "label", "text")
	r.Title:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -2)
	r.Title:SetPoint("RIGHT", r.Abandon, "LEFT", -8, 0)
	r.Title:SetJustifyH("LEFT")
	r.Title:SetWordWrap(false)
	r.Why = W.Text(r, "note", "textDim")
	r.Why:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -28)
	r.Why:SetPoint("RIGHT", r, "RIGHT", -12, 0)
	r.Why:SetJustifyH("LEFT")
	r.Why:SetWordWrap(true)
	F.rows[i] = r
	return r
end

function UI.LayoutQuestRoom()
	if not F or not F:IsShown() then return end
	local list = ns.RoutePlan.Unneeded()
	local log, cap = ns.Compat.GetLogQuests(), ns.Compat.GetLogCap()
	local used = log and cap and ("Diario: " .. #log .. "/" .. cap .. ". ") or ""
	if list == nil then
		F.Hint:SetText(used .. "No hay información suficiente para recomendar abandonos. Comprueba la guía seleccionada, su continuación y que estén cargados los datos de misiones y el diario.")
	elseif #list == 0 then
		F.Hint:SetText(used .. "No hay misiones recomendadas para abandonar: pueden tener una entrega pendiente o ser necesarias para otras misiones. Completa y entrega alguna para liberar espacio.")
	else
		F.Hint:SetText(used .. "Estas misiones no tienen una entrega pendiente en la ruta. Revísalas: pueden interesarte aunque no sigan esta guía. Abandonar pide confirmación en el juego.")
	end
	local width = math.min(WIDTH, UIParent:GetWidth() * .90)
	F:SetWidth(width)
	F.Band:SetTexCoord(Theme.BandCoords(width - 2, HEAD_H))
	F.Hint:SetWidth(width - PAD * 2)
	local top = HEAD_H + 12 + F.Hint:GetStringHeight() + 12
	local y = 0
	for i, entry in ipairs(list or {}) do
		local r = row(i)
		r:ClearAllPoints()
		r:SetPoint("TOPLEFT", F.Scroll.Child, "TOPLEFT", 0, -y)
		r:SetWidth(width - PAD * 2)
		r.Title:SetText(entry.title or ("#" .. entry.quest))
		r.Why:SetText(WHY[entry.status])
		r.Abandon.psQuest = entry.quest
		r:SetHeight(math.max(ROW_H, 28 + r.Why:GetStringHeight() + 6))
		r:Show()
		y = y + r:GetHeight() + 8
	end
	for i = #(list or {}) + 1, #F.rows do F.rows[i]:Hide() end
	local footer = 42
	local viewport = math.max(1, math.min(y, UIParent:GetHeight() * .85 - top - footer))
	F.Scroll:ClearAllPoints()
	F.Scroll:SetPoint("TOPLEFT", F, "TOPLEFT", PAD, -top)
	F.Scroll:SetSize(width - PAD * 2, viewport)
	F.Scroll.Child:SetWidth(width - PAD * 2)
	W.SetScrollContent(F.Scroll, y, viewport)
	F:SetHeight(top + viewport + footer)
end

function UI.ShowQuestRoom()
	if not F then build() end
	F:Show()
	UI.LayoutQuestRoom()
end

ns.On("SHOW_QUEST_ROOM", UI.ShowQuestRoom)
for _, event in ipairs({ "GUIDE_CHANGED", "ROUTE_CHOSEN", "GUIDES_REGISTERED", "PACKS_CHANGED", "STEP_CHANGED", "STEP_UPDATED" }) do
	ns.On(event, UI.LayoutQuestRoom)
end
local logLayoutQueued = false
ns.RegisterEvent("QUEST_LOG_UPDATE", function()
	if logLayoutQueued or not F or not F:IsShown() then return end
	logLayoutQueued = true
	C_Timer.After(.1, function()
		logLayoutQueued = false
		UI.LayoutQuestRoom()
	end)
end)
ns.RegisterEvent("DISPLAY_SIZE_CHANGED", UI.LayoutQuestRoom)
