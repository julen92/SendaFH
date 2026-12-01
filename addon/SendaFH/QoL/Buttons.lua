-- Action buttons: the quest item button, the Hearthstone button and the
-- target button and the rare button. Each is a named secure button (bindable as
-- `CLICK <name>:LeftButton`); what it does is set through attributes, and
-- every attribute, Show/Hide, scale or position change goes through
-- QoL.Secure, so in combat it waits for PLAYER_REGEN_ENABLED while the button
-- keeps doing what it did. Icon, count, cooldown and range tint are plain
-- textures and update at any time.
--
--   Quest item: a held item that starts an open accept goal; else the active
--     tab's current `use` goal item; else the quest log
--     item of a quest in the current step; else a usable quest item in the
--     bags that one of the step's open quests handed over when taken
--     (SendaFH.QuestDB; none without it), never one left from another quest.
--   Hearthstone: while the current step has an open `hearth` goal.
--   Target: /targetexact for the current step's kill targets and the mobs
--     that drop its collect items: the ones the guide sends you to for that
--     goal (`fromNpcs`), then the item's own droppers (SendaFH.QuestDB when
--     loaded), passing over corpses; every click moves the next name to the
--     front.
--   Rare: /targetexact for the rares in range (SendaFH.Rares.Nearby): the
--     button comes up when the addon spots one and goes when it dies or is
--     out of sight; every click moves the next name to the front.
--   Step key: no button on screen, only a binding: the first open goal it can
--     act on, in guide order (a use goal's item, a hearth goal's Hearthstone,
--     a kill or collect's mobs, an NPC goal's NPC by name), else the quest
--     item. Independent of the buttons' settings.
--   Mark target (off by default): the target button and the step key clear
--     the target first (out of combat) and end their macro with /tm, an icon
--     on a live hostile target (skull unless set) or an NPC (star), or a new
--     one each press (Buttons.MarkLine).
--
-- The buttons hang off one holder: hearth above the item, target and rare
-- below. A left-drag on any of them moves the set (out of combat; with
-- ui.lockHud on, only a Shift-drag); the position is per character, so the
-- Hearthstone button, shown only for hearth goals, appears in its slot of the
-- moved set.

local ADDON, ns = ...
local L = ns.L
local QoL = ns.QoL
local Client = QoL.Client

local type, pairs, ipairs, tostring = type, pairs, ipairs, tostring
local concat, wipe = table.concat, wipe or function(t) for k in pairs(t) do t[k] = nil end return t end

local SIZE = 36
local RANGE_INTERVAL = 0.2
local MAX_NAMES = 5
local MACRO_LIMIT = 255

local Buttons = {}
QoL.Buttons = Buttons

-- The holder's spot (it sits where the quest item button does) and each
-- button's slot above (+) or below (-) it, GAP button units apart.
local DEFAULT_POS = { "CENTER", "CENTER", 260, -140 }
local GAP = 44
local SLOT = { SendaFHHearthButton = 1, SendaFHQuestItemButton = 0, SendaFHTargetButton = -1, SendaFHRareButton = -2 }

local function Theme() return ns.Theme end

local function color(region, name, alpha)
	local T = Theme()
	local r, g, b, a = 1, 1, 1, 1
	if T and T.Color then r, g, b, a = T.Color(name) end
	a = (a or 1) * (alpha or 1)
	if region.SetVertexColor and region:GetObjectType() == "Texture" then
		region:SetVertexColor(r, g, b, a)
	elseif region.SetTextColor then
		region:SetTextColor(r, g, b, a)
	end
end

local function media(name)
	local T = Theme()
	return T and T.Media and T.Media(name) or ("Interface\\AddOns\\" .. ADDON .. "\\Media\\UI\\" .. name)
end

local function font(fs, role)
	local T = Theme()
	if T and T.Font then T.Font(fs, role) end
end

local function paintBorder(b, hover)
	local T = Theme()
	if not (T and T.Border) then return end
	if hover then
		local r, g, bl = T.Accent()
		T.Border(b, r, g, bl, 1)
	else
		local r, g, bl, a = T.Color("border")
		T.Border(b, r, g, bl, (a or 0.08) * 2.5)
	end
end

---------------------------------------------------------------------------
-- Position and scale (secure)
---------------------------------------------------------------------------

local holder, set
local positionTargetRows

local function savedPos()
	local p = QoL.State().buttonPos
	return type(p) == "table" and p or DEFAULT_POS
end

-- Holder position and scale, and the buttons in their slots. The holder takes
-- the button scale too, so the saved offsets and the slot spacing scale with
-- the buttons.
local function place()
	QoL.Secure("place", function()
		local p, s = savedPos(), ns.Get("qol.buttonScale") or 1
		holder:SetScale(s)
		holder:ClearAllPoints()
		holder:SetPoint(p[1], UIParent, p[2], p[3], p[4])
		for i = 1, #set do
			local b = set[i]
			b:SetScale(s)
			b:ClearAllPoints()
			b:SetPoint("CENTER", holder, "CENTER", 0, SLOT[b:GetName()] * GAP)
		end
		if positionTargetRows then positionTargetRows() end
	end)
end

local moving = false
local function stopMoving()
	if not moving then return end
	if QoL.InLockdown() then
		QoL.Secure("stopButtonDrag", stopMoving)
		return
	end
	moving = false
	holder:StopMovingOrSizing()
	local point, _, relPoint, x, y = holder:GetPoint(1)
	if point then QoL.State().buttonPos = { point, relPoint, x, y } end
	if positionTargetRows then QoL.Secure("targetRowPosition", positionTargetRows) end
end
-- Some clients have already locked the protected children when this event fires.
ns.RegisterEvent("PLAYER_REGEN_DISABLED", stopMoving)

-- Mouse clicks and drags. The secure click handler (SecureActionButton_OnClick)
-- acts on the press when the button's useOnKeyDown attribute (nil: the
-- ActionButtonUseKeyDown CVar) says so, else on the release; key bindings
-- (CLICK <name>:LeftButton) go through the same handler. Hovering a button
-- out of combat sets it to false before any press, so a mouse click acts on
-- its release whatever order the client runs OnMouseDown and the down-click
-- in, and a drag can start before anything fired. A drag sets it to true, so
-- the drag's release does nothing either. Leaving puts it back to nil (the
-- CVar again, for key bindings); a drag's end does so a frame later, after
-- the release's click, or back to false while the cursor is still on it.
local function useOnKeyDown(b, v)
	-- Target cards are anonymous. Their frame identity survives label changes and recycling.
	QoL.Secure(b, function() b:SetAttribute("useOnKeyDown", v) end)
end

local function hoverStart(b)
	if not QoL.InLockdown() then useOnKeyDown(b, false) end
end

local function hoverEnd(b)
	if not b.dragging then useOnKeyDown(b, nil) end
end

local function onDragStart(b)
	if QoL.InLockdown() then return end
	b.dragging = true
	useOnKeyDown(b, true)
	-- Locked: still a drag, so its release uses nothing, but the set stays.
	if ns.DragLocked() then return end
	moving = true
	holder:StartMoving()
end

local function onDragStop(b)
	stopMoving()
	C_Timer.After(0, function()
		b.dragging = nil
		local over = b:IsMouseOver() and not QoL.InLockdown()
		if over then useOnKeyDown(b, false) else useOnKeyDown(b, nil) end
	end)
end

---------------------------------------------------------------------------
-- The shared look: night panel, hairline (accent on hover), inset icon
---------------------------------------------------------------------------

local function bindingText(b)
	if not GetBindingKey then return nil end
	local key = GetBindingKey("CLICK " .. b:GetName() .. ":LeftButton")
	if not key then return nil end
	if GetBindingText then return GetBindingText(key, true) end
	return key
end

local function refreshHotkey(b)
	local t = bindingText(b)
	b.Hotkey:SetText(t or "")
end

-- The label's anchor pair for each qol.buttonTextSide: label point, button point, x, y.
local LABEL_SIDE = {
	right = { "LEFT", "RIGHT", 8, 0 },
	left = { "RIGHT", "LEFT", -8, 0 },
	above = { "BOTTOM", "TOP", 0, 4 },
	below = { "TOP", "BOTTOM", 0, -4 },
}

-- Above sits over the shown buttons stacked on top of b (the quest item
-- button over the target button, the Hearthstone over that), not in the 8 px
-- gap between them, where it would run into the button above.
local function placeLabel(b)
	local a = LABEL_SIDE[ns.Get("qol.buttonTextSide")] or LABEL_SIDE.right
	-- The rare button sits under the target button, whose name has the space
	-- above: a rare's name goes below instead.
	if a == LABEL_SIDE.above and b:GetName() == "SendaFHRareButton" then a = LABEL_SIDE.below end
	local to = b
	if a == LABEL_SIDE.above and set then
		local slot, moved = SLOT[b:GetName()], true
		while moved do
			moved = false
			for i = 1, #set do
				local o = set[i]
				if SLOT[o:GetName()] == slot + 1 and o:IsShown() then
					to, slot, moved = o, slot + 1, true
					break
				end
			end
		end
	end
	b.Label:ClearAllPoints()
	b.Label:SetPoint(a[1], to, a[2], a[3], a[4])
end

local function newButton(name, onEnter)
	local b = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
	b:SetSize(SIZE, SIZE)
	b:SetFrameStrata("MEDIUM")
	b:RegisterForClicks("AnyUp", "AnyDown")
	b:RegisterForDrag("LeftButton")
	-- A /reload in combat creates the buttons under lockdown.
	QoL.Secure("init:" .. name, function() if not b.itemID and not b.applied then b:Hide() end end)

	local bg = b:CreateTexture(nil, "BACKGROUND")
	bg:SetTexture(media("white"))
	bg:SetAllPoints(b)
	color(bg, "panel")
	b.Bg = bg

	local icon = b:CreateTexture(nil, "ARTWORK")
	icon:SetPoint("TOPLEFT", b, "TOPLEFT", 2, -2)
	icon:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 2)
	icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	b.Icon = icon

	local hl = b:CreateTexture(nil, "HIGHLIGHT")
	hl:SetTexture(media("white"))
	hl:SetAllPoints(icon)
	local T = Theme()
	if T and T.Wash then hl:SetVertexColor(T.Wash("hover")) else hl:SetVertexColor(1, 1, 1, 0.07) end

	local cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
	cd:SetAllPoints(icon)
	b.Cooldown = cd

	local count = b:CreateFontString(nil, "OVERLAY")
	font(count, "number")
	color(count, "text")
	count:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -3, 3)
	b.Count = count

	local hotkey = b:CreateFontString(nil, "OVERLAY")
	font(hotkey, "small")
	color(hotkey, "textDim")
	hotkey:SetPoint("TOPLEFT", b, "TOPLEFT", 3, -3)
	b.Hotkey = hotkey

	local label = b:CreateFontString(nil, "OVERLAY")
	font(label, "small")
	color(label, "textDim")
	b.Label = label
	placeLabel(b)

	paintBorder(b, false)
	local T = Theme()
	if T and T.OnChanged then
		T.OnChanged(function()
			color(bg, "panel")
			color(count, "text")
			color(hotkey, "textDim")
			color(label, b.starterQuest and "accent" or "textDim")
			paintBorder(b, false)
		end)
	end

	b:SetScript("OnEnter", function(self)
		paintBorder(self, true)
		hoverStart(self)
		if GameTooltip and onEnter then
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			onEnter(self, GameTooltip)
			GameTooltip:Show()
		end
	end)
	b:SetScript("OnLeave", function(self)
		paintBorder(self, false)
		hoverEnd(self)
		if GameTooltip and GameTooltip:GetOwner() == self then GameTooltip:Hide() end
	end)
	b:SetScript("OnDragStart", onDragStart)
	b:SetScript("OnDragStop", onDragStop)
	-- A step that ends mid-drag hides the button the drag started on.
	b:SetScript("OnHide", function(self) if self.dragging then onDragStop(self) end end)

	refreshHotkey(b)
	return b
end

---------------------------------------------------------------------------
-- Item buttons (quest item, Hearthstone)
---------------------------------------------------------------------------

local function paintItem(b)
	local id = b.itemID
	if not id then return end
	b.Icon:SetTexture(Client.ItemIcon(id) or media("icon-use"))
	local n = Client.ItemCount(id)
	b.Count:SetText(n > 1 and tostring(n) or "")
	local start, duration = Client.ItemCooldown(id)
	if duration and duration > 0 then b.Cooldown:SetCooldown(start, duration) else b.Cooldown:Clear() end
	-- Quest starters need not have a spell or report IsUsableItem = true.
	b.Icon:SetDesaturated(b.blocked ~= nil or n == 0 or (not b.starterQuest and not Client.ItemUsable(id)))
end

-- Range tint: red out of range, white otherwise. Runs only while shown.
local function rangeUpdate(b, elapsed)
	b.rangeElapsed = (b.rangeElapsed or 0) + elapsed
	if b.rangeElapsed < RANGE_INTERVAL then return end
	b.rangeElapsed = 0
	local id = b.itemID
	if not id then return end
	local inRange
	if not b.starterQuest then inRange = Client.ItemInRange(id) end
	if inRange == false then
		if b.tint ~= "far" then
			b.tint = "far"
			color(b.Icon, "danger")
		end
	elseif b.tint ~= "near" then
		b.tint = "near"
		b.Icon:SetVertexColor(1, 1, 1, 1)
	end
end

local function itemTooltip(b, tip)
	if b.itemID and tip.SetItemByID then tip:SetItemByID(b.itemID) end
	if b.starterQuest then
		tip:AddLine(L["Click to start this quest. Hold Shift to read it before accepting."], 1, 0.8, 0.3, true)
	end
	if b.blocked then
		tip:AddLine(L["Your Hearthstone is bound elsewhere. Travel to the guide's destination another way."], 1, 0.8, 0.3, true)
	end
	tip:AddLine(ns.Get("ui.lockHud") and L["Shift-drag to move."] or L["Drag to move."], 0.6, 0.6, 0.6)
end

local function newItemButton(name)
	local b = newButton(name, itemTooltip)
	b.Label:SetWordWrap(false)
	b.Label:SetMaxLines(2)
	b.Label:SetShadowColor(0, 0, 0, 1)
	b.Label:SetShadowOffset(1, -1)
	b:SetScript("OnUpdate", rangeUpdate)
	return b
end

-- Apply the wanted item (secure) and repaint.
local function applyItem(b, itemID, starterQuest, starterTitle, blockedText)
	b.wantID = itemID
	b.wantQuest, b.wantTitle = starterQuest, starterTitle
	b.wantBlocked = blockedText
	QoL.Secure("item:" .. b:GetName(), function()
		local id = b.wantID
		b.blocked = id and b.wantBlocked or nil
		b:SetAttribute("type", id and not b.blocked and "item" or nil)
		b:SetAttribute("item", id and not b.blocked and ("item:" .. id) or nil)
		b.itemID = id
		b.starterQuest = id and b.wantQuest or nil
		b.Label:SetText(b.blocked or (b.starterQuest and (L["Click: accept quest"] .. "\n" .. (b.wantTitle or ""))) or "")
		b.Label:SetWidth(240)
		b.Label:SetJustifyH("LEFT")
		color(b.Label, (b.starterQuest or b.blocked) and "accent" or "textDim")
		b.tint = nil
		if id then
			paintItem(b)
			b:Show()
		else
			b:Hide()
		end
	end)
	if b.itemID then paintItem(b) end
end

-- Usable item from a quest's log entry (e.g. a quest's special item).
local function logItem(questID)
	local Q = C_QuestLog
	if not (Q and Q.GetLogIndexForQuestID and GetQuestLogSpecialItemInfo) then return nil end
	local index = Q.GetLogIndexForQuestID(questID)
	if not index then return nil end
	return Client.ItemIDFromLink((GetQuestLogSpecialItemInfo(index)))
end

-- The open quests of the current step (reused).
local openQuests, openCount = {}, 0

-- First usable quest-class item in the bags that one of the step's open
-- quests handed over (Bethor's Potion, Thule Ravenclaw's reward, is none of
-- them); nil without SendaFH.QuestDB, which knows what each quest hands over.
local function bagQuestItem()
	local QDB = ns.QuestDB
	if openCount == 0 or not (QDB and QDB.IsLoaded and QDB.IsLoaded() and QDB.HandsOver) then return nil end
	for bag = 0, Client.NumBags() do
		for slot = 1, Client.NumSlots(bag) do
			local info = Client.SlotInfo(bag, slot)
			local id = info and info.itemID
			if id and Client.ItemClass(id) == Client.CLASS_QUEST and Client.ItemSpell(id) then
				for i = 1, openCount do
					if QDB.HandsOver(openQuests[i], id) then return id end
				end
			end
		end
	end
	return nil
end

-- Item for the quest item button, or nil. view, raw: QoL.CurrentStep()'s,
-- when the caller has them.
local function starterItem(gv, rg)
	if gv.t ~= "accept" or not gv.quest or not QoL.Open(gv) then return nil end
	local C = ns.Compat
	if C.IsOnQuest(gv.quest) or C.IsQuestCompleted(gv.quest) then return nil end
	local QDB = ns.QuestDB
	local rec = QDB and QDB.IsLoaded and QDB.IsLoaded() and QDB.QuestRecord and QDB.QuestRecord(gv.quest)
	local level = tonumber(rg.minLevel) or (rec and rec[QDB.F.MIN])
	if level and UnitLevel and UnitLevel("player") < level then return nil end
	local item = gv.item or rg.item
	if item then return Client.ItemCount(item) > 0 and item or nil end
	-- Older packs may omit the starter item. Use only the database's actual
	-- quest starters, never an arbitrary quest-class item found in the bags.
	local ids = rec and rec[QDB.F.START_ITEM]
	if type(ids) == "number" then return Client.ItemCount(ids) > 0 and ids or nil end
	if type(ids) == "table" then
		for i = 1, #ids do
			if Client.ItemCount(ids[i]) > 0 then return ids[i] end
		end
	end
end

function Buttons.QuestStarter(view, raw)
	if not view then view, raw = QoL.CurrentStep() end
	if not view then return nil end
	for g, gv in ipairs(view.goals or {}) do
		local rg = raw and raw[g] or gv
		local item = starterItem(gv, rg)
		if item then return item, gv.quest, gv.subject or rg.title end
	end
end

function Buttons.ChooseQuestItem(view, raw)
	if not view then view, raw = QoL.CurrentStep() end
	if not view then return nil end
	local starter, quest, title = Buttons.QuestStarter(view, raw)
	if starter then return starter, quest, title end
	local goals = view.goals or {}
	for g = 1, #goals do
		local gv = goals[g]
		if gv.t == "use" and QoL.Open(gv) then
			local item = gv.item or (raw and raw[g] and raw[g].item)
			if item and Client.ItemCount(item) > 0 then return item end
		end
	end
	openCount = 0
	for g = 1, #goals do
		local gv = goals[g]
		if gv.quest and QoL.Open(gv) and gv.t ~= "accept" then
			openCount = openCount + 1
			openQuests[openCount] = gv.quest
			local item = logItem(gv.quest)
			if item and Client.ItemCount(item) > 0 then return item end
		end
	end
	return bagQuestItem()
end

function Buttons.HearthGoal(view, raw)
	if not view then view, raw = QoL.CurrentStep() end
	if not view then return nil end
	local goals = view.goals or {}
	for g = 1, #goals do
		if goals[g].t == "hearth" and QoL.Open(goals[g]) then
			return raw and raw[g] or goals[g], goals[g]
		end
	end
end

function Buttons.WantsHearth(view, raw)
	local goal = Buttons.HearthGoal(view, raw)
	return goal ~= nil and QoL.HearthMatches(goal) and Client.ItemCount(Client.HEARTHSTONE) > 0
end

---------------------------------------------------------------------------
-- Target button
---------------------------------------------------------------------------

local names, nameSeen = {}, {}
-- Each open goal's names, in its own order, and how far each has been taken
-- (reused).
local goalNames, goalPos, goalCount = {}, {}, 0

-- A name the button may put after "/targetexact": a string with no control
-- characters. Names come from guide packs, which anyone can write, and a line
-- break would start a second macro line ("/run ...") that runs on the click.
function Buttons.MacroSafeName(n)
	return type(n) == "string" and n ~= "" and not n:find("%c")
end

local function addName(n, info, id, item, friendly, progress)
	if not Buttons.MacroSafeName(n) then return end
	local list = goalNames[goalCount]
	list[#list + 1] = n
	if info and not info[n] then info[n] = { id = id, item = item, friendly = friendly, progress = progress } end
end

local function checkMap(match, _, map)
	if map == match.map then match.found = true end
end

local function addDroppers(list, sources, rg, info, progress)
	if type(list) ~= "table" then return end
	local db = ns.QuestDB
	local match = { map = rg.map }
	for i = 1, #list do
		local e = list[i]
		local source = type(e) == "table" and e or sources and sources[i]
		local id = source and source.id
		local name = type(e) == "string" and e or source and source.name
		-- Unplaced database entries include internal test creatures. Where the
		-- step gives a map, only offer database spawns on that map.
		if id and db.EachSpawn then
			match.found = false
			local count = db.EachSpawn(id, checkMap, match)
			if count == 0 or (rg.map and not match.found) then name = nil end
		end
		addName(name, info, id, rg.item, false, progress)
	end
end

-- Names for the target button (reused list): one from each open goal in
-- guide order, then the next from each, up to MAX_NAMES, so a goal with many
-- mobs (five creatures drop the Nightsaber Fang) cannot crowd out the goals
-- after it. view, raw: QoL.CurrentStep()'s, when the caller has them.
local npcFallbackVerb = { accept = true, turnin = true, train = true, talk = true }
local fallbackNames = {}

function Buttons.TargetNames(view, raw, info)
	wipe(names)
	wipe(nameSeen)
	wipe(fallbackNames)
	goalCount = 0
	if not view then view, raw = QoL.CurrentStep() end
	if not view then return names end
	local QDB = ns.QuestDB
	local qdb = QDB and QDB.IsLoaded and QDB.IsLoaded()
	local goals = view.goals or {}
	for g = 1, #goals do
		local gv = goals[g]
		local rg = raw and raw[g] or gv
		if QoL.Open(gv) then
			goalCount = goalCount + 1
			goalNames[goalCount] = wipe(goalNames[goalCount] or {})
			goalPos[goalCount] = 1
			local progress = info and ns.UI and ns.UI.GoalProgress and ns.UI.GoalProgress(gv)
			if gv.t == "kill" or (gv.t == "level" and rg.grind) or (gv.t == "talk" and gv.quest) or (gv.t == "use" and (rg.npc or gv.npc)) then
				-- /targetexact needs the name as the client writes it.
				local N = ns.Names
				local id = rg.grind or rg.npc or gv.npc
				addName((id and N and N.Npc(id)) or rg.npcName or gv.npcName or rg.target or gv.subject, info, id, rg.item, gv.t == "talk", progress)
			elseif npcFallbackVerb[gv.t] then
				local id = rg.npc or gv.npc
				local name = (id and ns.Names and ns.Names.Npc(id)) or rg.npcName or gv.npcName
				if Buttons.MacroSafeName(name) then
					fallbackNames[#fallbackNames + 1] = name
					if info and not info[name] then info[name] = { id = id, friendly = true, progress = progress } end
				end
			elseif gv.t == "collect" or gv.t == "use" then
				-- Prefer this goal's farm creatures to world-wide drop tables.
				local N = ns.Names
				local npc = gv.npc or rg.npc
				if npc then addName((N and N.Npc(npc)) or gv.npcName or rg.npcName, info, npc, rg.item, false, progress) end
				local src = rg.fromNpcs or gv.fromNpcs
				for i = 1, src and #src or 0 do
					addName((N and N.Npc(src[i].npc)) or src[i].npcName, info, src[i].npc, rg.item, false, progress)
				end
				if #goalNames[goalCount] == 0 and rg.fromKind == "npc" then
					addName((N and rg.fromId and N.Npc(rg.fromId)) or rg.from, info, rg.fromId, rg.item, false, progress)
					addName((N and rg.fromAlsoId and N.Npc(rg.fromAlsoId)) or rg.fromAlso, info, rg.fromAlsoId, rg.item, false, progress)
				end
				local gather = rg.gather or gv.gather
				if qdb and #goalNames[goalCount] == 0 and not (type(gather) == "table" and gather.skill) and rg.fromKind ~= "object" then
					if gv.quest and rg.oi and QDB.GetObjectiveMobs then
						local mobs, sources = QDB.GetObjectiveMobs(gv.quest, rg.oi)
						addDroppers(mobs, sources, rg, info, progress)
					elseif gv.t == "collect" and (gv.item or rg.item) and QDB.GetItemDroppers then
						addDroppers(QDB.GetItemDroppers(gv.item or rg.item), nil, rg, info, progress)
					end
				end
			end
		end
	end
	local more = true
	while more and #names < MAX_NAMES do
		more = false
		for i = 1, goalCount do
			local list, p = goalNames[i], goalPos[i]
			while list[p] and nameSeen[list[p]] do p = p + 1 end
			if list[p] and #names < MAX_NAMES then
				nameSeen[list[p]] = true
				names[#names + 1] = list[p]
				p = p + 1
				more = true
			end
			goalPos[i] = p
		end
	end
	-- A quest giver shares many hunt steps. Offer the NPC when the step has
	-- no hunt or quest-interaction target, without displacing a nearby mob.
	if #names == 0 then
		for _, name in ipairs(fallbackNames) do
			if not nameSeen[name] then
				names[#names + 1] = name
				nameSeen[name] = true
				if #names == MAX_NAMES then break end
			end
		end
	end
	return names
end

-- NPCs: "exists" out of combat, not "help": a neutral NPC (Booty Bay,
-- Gadgetzan) is no unit you can assist, and /cleartarget then /targetexact
-- have made the target that NPC. In a fight the target is not cleared, so
-- only one you cannot attack is marked, never the mob you are fighting.
local MARK_UNIT = { mob = "[@target,harm,nodead]", npc = "[@target,exists,nodead,nocombat][@target,noharm,nodead]" }
local MARK_KEY = { mob = "qol.markMob", npc = "qol.markNpc" }
local MARK_DEFAULT = { mob = 8, npc = 1 }
local OTHER = { mob = "npc", npc = "mob" }
-- Presses with a cycling mark: one count for both kinds, so when both cycle
-- an NPC's icon is not the next mob's.
local presses = 0

-- A mark setting as an icon 1-8, "cycle", or the kind's default.
local function markSetting(kind)
	local v = ns.Get(MARK_KEY[kind])
	if v == "cycle" then return v end
	v = tonumber(v)
	return v and v >= 1 and v <= 8 and v == math.floor(v) and v or MARK_DEFAULT[kind]
end

-- The /tm line for kind ("mob" or "npc"), nil while marking is off. A fixed
-- icon uses "!", so pressing again never takes it off. "cycle" puts the next
-- icon on at each press, skipping the one the other kind keeps, with "~": a
-- unit that already has an icon keeps it. In combat the macro cannot change,
-- so until the fight ends each press puts on the same icon.
function Buttons.MarkLine(kind)
	if not kind or not QoL.On("markTarget") then return nil end
	local icon = markSetting(kind)
	if icon ~= "cycle" then return "/tm " .. MARK_UNIT[kind] .. " !" .. icon end
	local other, icons = markSetting(OTHER[kind]), {}
	for i = 1, 8 do
		if i ~= other then icons[#icons + 1] = i end
	end
	return "/tm " .. MARK_UNIT[kind] .. " ~" .. icons[presses % #icons + 1]
end

-- After a press with kind's mark: true when the next press puts on a new icon.
local function nextMark(kind)
	if not kind or not QoL.On("markTarget") or markSetting(kind) ~= "cycle" then return false end
	presses = presses + 1
	return true
end

-- The macro for names, tried from names[preferred] on in click order. Out of
-- combat it starts from nothing ("/cleartarget [nocombat]"), so a target that
-- is none of the names -- a mob clicked by hand, the quest giver just turned
-- in to -- cannot stop the chain, and a press that finds no name marks
-- nothing; in a fight the target is left alone, since clearing it would cut
-- melee swings and Auto Shot. A plain /targetexact takes the nearest match,
-- corpse or not, so each line is followed by "/cleartarget [dead]", and every
-- later name is tried only while nothing is targeted ("[noexists]"): the
-- first living match is kept. A name that is not MacroSafeName never becomes
-- a line. mark: a /tm line (Buttons.MarkLine) for the end. Names past
-- MACRO_LIMIT are dropped from the end; the preferred name and the mark stay.
-- If even that single entry is too long in bytes, refuse it entirely.
function Buttons.TargetMacro(list, preferred, mark, allowDead)
	local n = #list
	if n == 0 then return nil end
	local order = {}
	for k = 0, n - 1 do
		local name = list[(preferred - 1 + k) % n + 1]
		if Buttons.MacroSafeName(name) then order[#order + 1] = name end
	end
	local count = #order
	if count == 0 then return nil end
	local tail = mark and ("\n" .. mark) or ""
	local text
	repeat
		local lines = { "/cleartarget [nocombat]" }
		for k = 1, count do
			lines[#lines + 1] = (k == 1 and "/targetexact " or "/targetexact [noexists] ") .. order[k]
			if not allowDead then lines[#lines + 1] = "/cleartarget [dead]" end
		end
		text = concat(lines, "\n") .. tail
		count = count - 1
	until #text <= MACRO_LIMIT or count == 0
	if #text > MACRO_LIMIT then return nil end
	return text
end

local target = { list = {}, sig = nil, cycle = 1 }

-- Some quest tools act on a corpse. A use goal must keep that target;
-- ordinary kill/collect goals still pass over dead creatures.
function Buttons.TargetAllowsDead(view, raw)
	for g, gv in ipairs(view and view.goals or {}) do
		local rg = raw and raw[g] or gv
		if QoL.Open(gv) and gv.t == "use" and (rg.npc or gv.npc) then return true end
	end
	return false
end

local function questMark(kind)
	local mark = Buttons.MarkLine(kind)
	local ping = SLASH_PING1
	if ns.Get("qol.pingTarget") and type(ping) == "string" and ping:match("^/[^%c%s]+$")
		and IsInGroup and IsInGroup() and not (IsInRaid and IsInRaid() and not (UnitIsGroupLeader("player") or UnitIsGroupAssistant("player"))) then
		local line = ping .. " [@target]"
		return mark and (mark .. "\n" .. line) or line
	end
	return mark
end

-- Plain frames in the wizard, secure buttons with the same face on the HUD.
local ROW_WIDTH, ROW_HEIGHT, ROW_GAP = 220, 32, 2
local function targetRow(parent, secure)
	local row = CreateFrame(secure and "Button" or "Frame", nil, parent, secure and "SecureActionButtonTemplate" or nil)
	row:SetSize(ROW_WIDTH, ROW_HEIGHT)
	if secure then row:RegisterForClicks("AnyUp", "AnyDown") end
	row.bg = row:CreateTexture(nil, "BACKGROUND")
	row.bg:SetAllPoints()
	row.bg:SetTexture(media("white"))
	row.selected = row:CreateTexture(nil, "BACKGROUND", nil, 1)
	row.selected:SetTexture(media("white"))
	row.selected:SetAllPoints()
	row.edge = row:CreateTexture(nil, "BORDER")
	row.edge:SetTexture(media("white"))
	row.edge:SetPoint("TOPLEFT")
	row.edge:SetPoint("BOTTOMLEFT")
	row.edge:SetWidth(2)
	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetSize(27, 27)
	row.icon:SetPoint("LEFT", row, "LEFT", 4, 0)
	row.count = row:CreateFontString(nil, "OVERLAY")
	font(row.count, "number")
	row.count:SetPoint("RIGHT", row, "RIGHT", -6, 0)
	row.label = row:CreateFontString(nil, "OVERLAY")
	font(row.label, "label")
	row.label:SetPoint("LEFT", row.icon, "RIGHT", 7, 0)
	row.label:SetJustifyH("LEFT")
	row.label:SetWordWrap(false)
	if secure then
		row:RegisterForDrag("LeftButton")
		row:SetScript("OnDragStart", onDragStart)
		row:SetScript("OnDragStop", onDragStop)
		row:SetScript("OnHide", function(self) if self.dragging then onDragStop(self) end end)
		row:SetScript("OnEnter", function(self)
			hoverStart(self)
			if ns.Widgets and self.name then ns.Widgets.Tooltip(self, "ANCHOR_TOP", self.name, self.progress and {self.progress} or {}) end
		end)
		row:SetScript("OnLeave", function(self)
			hoverEnd(self)
			if GameTooltip then GameTooltip:Hide() end
		end)
	end
	return row
end

-- A nearby unit supplies its actual portrait, including creatures with no
-- cached model yet. Keep it on this row until the objective changes.
local function liveFace(row, unit)
	if not (SetPortraitTexture and UnitExists and UnitExists(unit)) then return end
	if UnitIsPlayer and UnitIsPlayer(unit) then return end
	local id = ns.Compat.GetNpcID and ns.Compat.GetNpcID(unit)
	if row.npc then
		if row.npc ~= id then return end
	else
		local name = UnitName(unit)
		if not name or (issecretvalue and issecretvalue(name)) or name ~= row.name then return end
	end
	SetPortraitTexture(row.icon, unit, true)
	row.icon:SetAlpha(1)
	row.hasFace = true
	if row.model then row.model:Hide() end
end

-- SetCreature can return before Forever has received the creature record.
-- Reading its unit link requests the data. Retry only the current portrait
-- and stop as soon as the model loads or a matching unit supplies its face.
local function requestModel(row, attempt)
	local id = row.npc
	if not id or row.hasFace then return end
	local model = row.model
	if not model then
		model = CreateFrame("PlayerModel", nil, row)
		row.model = model
		model:SetAllPoints(row.icon)
		model:EnableMouse(false)
	end
	if not model.SetCreature then return end
	local get = C_TooltipInfo and C_TooltipInfo.GetHyperlink
	local waiting = false
	if get then
		local ok, data = pcall(get, ("unit:Creature-0-0-0-0-%d-0000000000"):format(id))
		local line = ok and data and data.lines and data.lines[1]
		local label = line and line.leftText
		waiting = ok and (type(label) ~= "string" or (issecretvalue and issecretvalue(label))
			or label == "" or label == UNKNOWNOBJECT or label == RETRIEVING_DATA)
	end
	-- Try immediately too: some clients already have the mesh when the
	-- tooltip does not have the name. Once cached, rebind an empty model.
	if attempt == 0 or not waiting or attempt == 5 then
		model:Show()
		model:SetCreature(id)
		if model.SetPortraitZoom then model:SetPortraitZoom(1) end
	end
	local ticket = row.faceTicket
	ns.After(math.min(2 ^ attempt, 8), function()
		if row.faceTicket ~= ticket or row.hasFace then return end
		if not row:IsVisible() then row.retryOnShow = true; return end
		local file = model.GetModelFileID and model:GetModelFileID()
		if type(file) == "number" and file > 0 then
			row.icon:SetAlpha(0)
		elseif attempt < 5 then
			requestModel(row, attempt + 1)
		end
	end)
end

local function paintFace(row, name, data, scan)
	local id, item = data and data.id, data and data.item
	local friendly = data and data.friendly or false
	if row.name == name and row.npc == id and row.item == item then
		if row.friendly ~= friendly and not row.hasFace then
			row.icon:SetTexture(media(friendly and "icon-talk" or "icon-kill"))
		end
		row.friendly = friendly
		return
	end
	row.friendly = friendly
	row.faceTicket = (row.faceTicket or 0) + 1
	row.retryOnShow = nil
	if not row.faceHook then
		row.faceHook = true
		row:HookScript("OnShow", function(self)
			if self.retryOnShow then
				self.retryOnShow = nil
				requestModel(self, 0)
			end
		end)
	end
	row.name, row.npc, row.item, row.hasFace = name, id, item, nil
	if row.model then
		row.model:Hide()
		row.model:ClearModel()
	end
	row.icon:SetAlpha(1)
	row.icon:SetTexture(media(data and data.friendly and "icon-talk" or "icon-kill"))
	liveFace(row, "target")
	if not row.hasFace then liveFace(row, "mouseover") end
	if not row.hasFace then liveFace(row, "npc") end
	if not row.hasFace and C_NamePlate and C_NamePlate.GetNamePlates then
		local plates = scan and scan.plates
		if not plates then
			local ok, found = pcall(C_NamePlate.GetNamePlates)
			plates = ok and type(found) == "table" and found or {}
			if scan then scan.plates = plates end
		end
		for _, plate in pairs(plates) do
			local unit = plate.namePlateUnitToken or (plate.UnitFrame and plate.UnitFrame.unit)
			if type(unit) == "string" and not (issecretvalue and issecretvalue(unit)) then liveFace(row, unit) end
			if row.hasFace then break end
		end
	end
	if not row.hasFace then requestModel(row, 0) end
end

local function paintRow(row, name, data, selected, scan)
	local progress = data and data.progress
	local friendly = data and data.friendly
	color(row.bg, "panel")
	color(row.selected, "selected")
	row.selected:SetShown(selected == true)
	color(row.edge, friendly and "success" or "warning")
	color(row.label, friendly and "success" or "text")
	color(row.count, "textDim")
	row.count:SetText(progress or "")
	row.label:SetText(name)
	row.label:ClearAllPoints()
	row.label:SetPoint("LEFT", row.icon, "RIGHT", 7, 0)
	if progress then row.label:SetPoint("RIGHT", row.count, "LEFT", -5, 0)
	else row.label:SetPoint("RIGHT", row, "RIGHT", -6, 0) end
	row.progress = progress
	paintFace(row, name, data, scan)
end

function Buttons.PreviewTarget(parent, name, data)
	local row = targetRow(parent, false)
	row.repaint = function() paintRow(row, name, data, data.selected) end
	row.repaint()
	return row
end

local function compactFace(button)
	button.Icon:SetTexCoord(0, 1, 0, 1)
	local portrait = CreateFrame("Frame", nil, button)
	portrait:SetAllPoints(button.Icon)
	portrait:EnableMouse(false)
	portrait.icon = button.Icon
	return portrait
end

function Buttons.PreviewCompactTarget(parent, name, data)
	local b = CreateFrame("Frame", nil, parent)
	b:SetSize(SIZE, SIZE)
	b.Bg = b:CreateTexture(nil, "BACKGROUND")
	b.Bg:SetAllPoints()
	b.Bg:SetTexture(media("white"))
	b.Icon = b:CreateTexture(nil, "ARTWORK")
	b.Icon:SetPoint("TOPLEFT", 2, -2)
	b.Icon:SetPoint("BOTTOMRIGHT", -2, 2)
	b.Label = b:CreateFontString(nil, "OVERLAY")
	font(b.Label, "small")
	b.Label:SetPoint("LEFT", b, "RIGHT", 8, 0)
	b.Label:SetText(name)
	b.portrait = compactFace(b)
	b.repaint = function()
		color(b.Bg, "panel")
		color(b.Label, "textDim")
		paintBorder(b, false)
		paintFace(b.portrait, name, data)
	end
	b.repaint()
	return b
end

local targetRows, details = {}, {}
-- Keep the list inside the screen when the player drags the HUD to an edge.
-- Called only through the secure queue, including changes of UI scale.
positionTargetRows = function()
	local b = Buttons.target
	if not b or not targetRows[1] then return end
	local scale = b:GetEffectiveScale() / UIParent:GetEffectiveScale()
	local right = b:GetRight()
	local leftward = right and (right + ROW_WIDTH + 5) * scale > UIParent:GetWidth()
	local top = b:GetTop()
	local upward = top and top < math.min(#target.list, MAX_NAMES) * (ROW_HEIGHT + ROW_GAP)
	local side, anchor = leftward and "RIGHT" or "LEFT", leftward and "LEFT" or "RIGHT"
	local corner = upward and "BOTTOM" or "TOP"
	for i, row in ipairs(targetRows) do
		row:ClearAllPoints()
		row:SetPoint(corner .. side, b, corner .. anchor, leftward and -5 or 5, (upward and 1 or -1) * (i - 1) * (ROW_HEIGHT + ROW_GAP))
	end
end
ns.RegisterEvent("DISPLAY_SIZE_CHANGED", function() QoL.Secure("targetRowPosition", positionTargetRows) end)
ns.RegisterEvent("UI_SCALE_CHANGED", function() QoL.Secure("targetRowPosition", positionTargetRows) end)

local function nearbyFace(unit)
	local compact = Buttons.target and Buttons.target.portrait
	if compact and compact:IsVisible() and not compact.hasFace then liveFace(compact, unit) end
	for _, row in ipairs(targetRows) do
		if not row.hasFace and row:IsVisible() then liveFace(row, unit) end
	end
end
ns.RegisterEvent("PLAYER_TARGET_CHANGED", function() nearbyFace("target") end)
ns.RegisterEvent("UPDATE_MOUSEOVER_UNIT", function() nearbyFace("mouseover") end)
ns.RegisterEvent("NAME_PLATE_UNIT_ADDED", function(_, unit) nearbyFace(unit) end)
ns.RegisterEvent("GOSSIP_SHOW", function() nearbyFace("npc") end)
ns.RegisterEvent("QUEST_DETAIL", function() nearbyFace("npc") end)

local function applyTarget(b)
	QoL.Secure("target", function()
		local list = target.list
		local selected = list[target.cycle]
		local meta = details[selected]
		local text = Buttons.TargetMacro(list, target.cycle, questMark(meta and meta.friendly and "npc" or "mob"), target.allowDead)
		b:SetAttribute("type", text and "macro" or nil)
		b:SetAttribute("macrotext", text)
		b.applied = list[target.cycle]
		local simple = ns.Get("qol.targetSimple")
		-- Keep the named button available to its key binding. In list mode
		-- only its child rows draw and receive mouse clicks and drags.
		b:EnableMouse(simple == true)
		for _, layer in ipairs({ "BACKGROUND", "BORDER", "ARTWORK", "OVERLAY", "HIGHLIGHT" }) do
			if simple then b:EnableDrawLayer(layer) else b:DisableDrawLayer(layer) end
		end
		b.portrait:SetShown(simple and selected ~= nil)
		if simple and selected then paintFace(b.portrait, selected, meta) end
		b.Label:SetText(simple and ns.Get("qol.targetPlate") and b.applied or "")
		local scan = not simple and #list > 1 and {}
		for i = 1, MAX_NAMES do
			local name = not simple and list[i]
			local row = targetRows[i]
			if name then
				if not row then
					row = targetRow(b, true)
					targetRows[i] = row
				end
				local data = details[name]
				paintRow(row, name, data, name == selected, scan)
				local macro = Buttons.TargetMacro({ name }, 1, questMark(data and data.friendly and "npc" or "mob"), target.allowDead)
				row:SetAttribute("type", macro and "macro" or nil)
				row:SetAttribute("macrotext", macro)
				row:SetShown(macro ~= nil)
			elseif row then row:Hide() end
		end
		if text then b:Show() else b:Hide() end
		if not simple then positionTargetRows() end
	end)
end

local function targetTooltip(b, tip)
	tip:SetText(L["Target"])
	for i = 1, #target.list do tip:AddLine(target.list[i], 1, 1, 1) end
	tip:AddLine(ns.Get("ui.lockHud") and L["Click again for the next name. Shift-drag to move."]
		or L["Click again for the next name. Drag to move."], 0.6, 0.6, 0.6)
end

---------------------------------------------------------------------------
-- Rare button
---------------------------------------------------------------------------

local rare = { list = {}, sig = nil, cycle = 1 }

local function applyRare(b)
	QoL.Secure("rare", function()
		local list = rare.list
		local text = Buttons.TargetMacro(list, rare.cycle)
		b:SetAttribute("type", text and "macro" or nil)
		b:SetAttribute("macrotext", text)
		b.applied = list[rare.cycle]
		b.Label:SetText(b.applied or "")
		if text then b:Show() else b:Hide() end
	end)
end

local function rareTooltip(b, tip)
	tip:SetText(L["Target rare"])
	for i = 1, #rare.list do tip:AddLine(rare.list[i], 1, 1, 1) end
	tip:AddLine(ns.Get("ui.lockHud") and L["Click again for the next name. Shift-drag to move."]
		or L["Click again for the next name. Drag to move."], 0.6, 0.6, 0.6)
end

---------------------------------------------------------------------------
-- Step key
---------------------------------------------------------------------------

-- Goals done with an NPC, whom the step key targets by name.
local NPC_VERBS = { accept = true, turnin = true, talk = true, train = true, vendor = true, buy = true, sethome = true, getfp = true, learn = true }

-- What the step key does now. view, raw: QoL.CurrentStep()'s, when the
-- caller has them. -> "item", itemID | "target", names (reused list) |
-- "npc", name | nil. The route's own goals come first, in guide order, then
-- the optional ones, so an optional accept never takes the key.
local function stepGoal(view, raw, goals, optional)
	for g = 1, #goals do
		local gv = goals[g]
		local rg = raw and raw[g] or gv
		local isOptional = (rg.optional or gv.optional) and true or false
		if isOptional == optional and QoL.Open(gv) then
			local t = gv.t
			local starter = t == "accept" and starterItem(gv, rg)
			if starter then
				return "item", starter
			elseif t == "use" then
				local item = gv.item or rg.item
				if item and Client.ItemCount(item) > 0 then return "item", item end
			elseif t == "hearth" then
				if QoL.HearthMatches(rg) and Client.ItemCount(Client.HEARTHSTONE) > 0 then return "item", Client.HEARTHSTONE end
			elseif t == "kill" or t == "collect" or (t == "level" and rg.grind) then
				-- This goal's own mobs decide; the key then cycles all the step's.
				if #Buttons.TargetNames({ goals = { gv } }, { rg }) > 0 then return "target", Buttons.TargetNames(view, raw) end
			elseif NPC_VERBS[t] then
				-- A name that is not MacroSafeName is passed over, like no name.
				local name = gv.npcName or rg.npcName
				if Buttons.MacroSafeName(name) then return "npc", name end
			end
		end
	end
end

function Buttons.StepAction(view, raw)
	if not view then view, raw = QoL.CurrentStep() end
	if not view then return nil end
	local goals = view.goals or {}
	local kind, value = stepGoal(view, raw, goals, false)
	if not kind then kind, value = stepGoal(view, raw, goals, true) end
	if kind then return kind, value end
	local item = Buttons.ChooseQuestItem(view, raw)
	if item then return "item", item end
	return nil
end

local step = { kind = nil, value = nil, list = {}, sig = nil, cycle = 1 }
-- The mark each kind of step key press puts on.
local STEP_MARK = { target = "mob", npc = "npc" }

local function applyStep(b)
	QoL.Secure("step", function()
		local text, item
		if step.kind == "target" then
			text = Buttons.TargetMacro(step.list, step.cycle, questMark("mob"), target.allowDead)
		elseif step.kind == "npc" then
			text = Buttons.TargetMacro({ step.value }, 1, questMark("npc"))
		elseif step.kind == "item" then
			item = "item:" .. step.value
		end
		b:SetAttribute("type", item and "item" or text and "macro" or nil)
		b:SetAttribute("item", item)
		b:SetAttribute("macrotext", text)
	end)
end

---------------------------------------------------------------------------
-- Wiring
---------------------------------------------------------------------------

local itemButton, hearthButton, targetButton, rareButton, stepButton

local function refresh()
	if not itemButton then return end
	-- One view of the current step for all three buttons.
	local view, raw = QoL.CurrentStep()
	local visible = not ns.Hidden()
	if not visible then view, raw = nil, nil end
	local item, quest, title
	if QoL.On("itemButton") and view then item, quest, title = Buttons.ChooseQuestItem(view, raw) end
	if visible and not item and QoL.On("itemButton") then
		local run = ns.Dungeons and ns.Dungeons.Run
		local model = run and run.Model()
		local use = model and model.use[1]
		if use then item, quest, title = use.item, use.quest, ns.Compat.GetQuestTitle(use.quest) end
	end
	applyItem(itemButton, item, quest, title)
	local hg, hv = Buttons.HearthGoal(view, raw)
	local haveHearth = visible and QoL.On("hearthButton") and hg and Client.ItemCount(Client.HEARTHSTONE) > 0
	local blocked
	if haveHearth and not QoL.HearthMatches(hg) then
		local bind = ns.Compat.GetBindLocation()
		if not bind or bind == "" then bind = L["Unknown"] end
		blocked = L["Home: %s"]:format(bind) .. "\n" .. L["Go to: %s"]:format(hv.subject or hg.location)
	end
	applyItem(hearthButton, haveHearth and Client.HEARTHSTONE or nil, nil, nil, blocked)

	wipe(details)
	local list = QoL.On("targetButton") and view and Buttons.TargetNames(view, raw, details) or {}
	-- The mark settings are part of both signatures, so changing one re-applies.
	local mark = QoL.On("markTarget") and (markSetting("mob") .. " " .. markSetting("npc") .. "\n") or ""
	local allowDead = Buttons.TargetAllowsDead(view, raw)
	local appearance = tostring(ns.Get("qol.targetSimple")) .. tostring(ns.Get("qol.targetPlate"))
	mark = mark .. (questMark("mob") or "")
	local signature = {}
	for i, name in ipairs(list) do
		local data = details[name]
		signature[i] = data and (tostring(data.id) .. ":" .. tostring(data.item) .. ":" .. tostring(data.friendly) .. ":" .. tostring(data.progress)) or ""
	end
	local sig = appearance .. concat(signature, "\n") .. mark .. tostring(allowDead) .. "\n" .. concat(list, "\n")
	if sig ~= target.sig then
		target.sig = sig
		target.allowDead = allowDead
		local previous = target.list[target.cycle]
		local copy, cycle = {}, 1
		for i = 1, #list do
			copy[i] = list[i]
			if list[i] == previous then cycle = i end
		end
		target.list = copy
		target.cycle = cycle
		applyTarget(targetButton)
	end

	-- Not tied to the step: a rare can turn up on any of them.
	local R = ns.Rares
	local rares = visible and QoL.On("rareButton") and R and R.Nearby and R.Nearby() or {}
	local raresSig = concat(rares, "\n")
	if raresSig ~= rare.sig then
		rare.sig = raresSig
		local copy = {}
		for i = 1, #rares do
			if Buttons.MacroSafeName(rares[i]) then copy[#copy + 1] = rares[i] end
		end
		rare.list = copy
		rare.cycle = 1
		applyRare(rareButton)
	end

	local kind, value = nil, nil
	if view then kind, value = Buttons.StepAction(view, raw) end
	local stepSig = mark .. tostring(allowDead) .. "\n" .. (kind == "target" and ("target\n" .. concat(value, "\n")) or (tostring(kind) .. "\n" .. tostring(value)))
	if stepSig ~= step.sig then
		step.sig, step.kind, step.cycle = stepSig, kind, 1
		local copy = {}
		if kind == "target" then
			for i = 1, #value do copy[i] = value[i] end
		else
			step.value = value
		end
		step.list = copy
		applyStep(stepButton)
	end
end
local refreshSoon = QoL.Coalesce(refresh)
ns.On("DUNGEON_RUN_CHANGED", refreshSoon)
-- Secure updates are queued by applyItem/applyTarget until combat ends.
ns.On("SENDAFH_HIDDEN", refreshSoon)
Buttons.Refresh = refresh

local function repaintItems()
	if not itemButton then return end
	if itemButton.itemID then paintItem(itemButton) end
	if hearthButton.itemID then paintItem(hearthButton) end
end

local function create()
	if itemButton then return end
	-- Not named: the client's layout cache would save it as well.
	holder = CreateFrame("Frame", nil, UIParent)
	holder:SetSize(SIZE, SIZE)
	holder:SetMovable(true)
	holder:SetClampedToScreen(true)
	-- The clamp covers the hearth, target and rare slots too.
	holder:SetClampRectInsets(0, 0, GAP, -2 * GAP)
	itemButton = newItemButton("SendaFHQuestItemButton")
	hearthButton = newItemButton("SendaFHHearthButton")
	targetButton = newButton("SendaFHTargetButton", targetTooltip)
	targetButton.portrait = compactFace(targetButton)
	targetButton:HookScript("PostClick", function(self, _, down)
		if down or self.dragging then return end
		local n = #target.list
		if n > 1 then target.cycle = target.cycle % n + 1 end
		local marked = nextMark("mob")
		if n > 1 or marked then applyTarget(targetButton) end
		-- The step key shares the icon cycle.
		if marked then applyStep(stepButton) end
	end)
	rareButton = newButton("SendaFHRareButton", rareTooltip)
	rareButton.Icon:SetTexture(media("qol-target"))
	rareButton.Icon:SetTexCoord(0, 1, 0, 1)
	color(rareButton.Icon, "quest")
	rareButton:HookScript("PostClick", function(self, _, down)
		if down or self.dragging then return end
		local n = #rare.list
		if n > 1 then
			rare.cycle = rare.cycle % n + 1
			applyRare(rareButton)
		end
	end)
	-- The step key: a binding only, never shown.
	stepButton = CreateFrame("Button", "SendaFHStepButton", UIParent, "SecureActionButtonTemplate")
	stepButton:RegisterForClicks("AnyUp", "AnyDown")
	QoL.Secure("init:SendaFHStepButton", function() stepButton:Hide() end)
	stepButton:HookScript("PostClick", function(self, _, down)
		if down then return end
		local n = #step.list
		local names = step.kind == "target" and n > 1
		if names then step.cycle = step.cycle % n + 1 end
		local marked = nextMark(STEP_MARK[step.kind])
		if names or marked then applyStep(self) end
		if marked then applyTarget(targetButton) end
	end)
	Buttons.item, Buttons.hearth, Buttons.target, Buttons.rare, Buttons.step = itemButton, hearthButton, targetButton, rareButton, stepButton
	set = { hearthButton, itemButton, targetButton, rareButton }
	-- An Above name moves when a button over it comes or goes.
	local function placeLabels() for i = 1, #set do placeLabel(set[i]) end end
	for i = 1, #set do
		set[i]:HookScript("OnShow", placeLabels)
		set[i]:HookScript("OnHide", placeLabels)
	end
	placeLabels()
	place()
end

ns.OnLogin(function()
	create()
	refresh()
end)

QoL.OnStep(refreshSoon)
ns.RegisterEvent("BAG_UPDATE_DELAYED", function()
	repaintItems()
	refreshSoon()
end)
ns.RegisterEvent("QUEST_LOG_UPDATE", refreshSoon)
ns.RegisterEvent("GROUP_ROSTER_UPDATE", refreshSoon)
ns.RegisterEvent("QUEST_ACCEPTED", refreshSoon)
ns.RegisterEvent("QUEST_TURNED_IN", refreshSoon)
ns.RegisterEvent("BAG_UPDATE_COOLDOWN", repaintItems)
ns.RegisterEvent("UPDATE_BINDINGS", function()
	if not itemButton then return end
	refreshHotkey(itemButton)
	refreshHotkey(hearthButton)
	refreshHotkey(targetButton)
	refreshHotkey(rareButton)
end)
ns.On("RARE_NEARBY", refreshSoon)
ns.On("QUESTDB_LOADED", refreshSoon)
ns.On("QOL_HEARTH_CHANGED", refreshSoon)
ns.On("SETTING_CHANGED", function(path)
	if not itemButton or type(path) ~= "string" then return end
	if path == "qol.buttonScale" or path == "qol" or path == "" then
		place()
	end
	if path == "qol.buttonTextSide" or path == "qol" or path == "" then
		for i = 1, #set do placeLabel(set[i]) end
	end
	if path == "ui.skin" or path == "ui.scheme" or path == "ui.accent" or path == "ui" or path == "" then target.sig = nil; refreshSoon() end
	if path:sub(1, 4) == "qol." or path == "qol" or path == "" then refreshSoon() end
end)

-- Back to the default spot (options button).
function Buttons.ResetPositions()
	QoL.State().buttonPos = nil
	if itemButton then place() end
end
