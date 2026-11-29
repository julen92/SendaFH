-- Quest item marks and merchant/deletion warnings. Data lives only for this session.
local _, ns = ...
local Q, L = ns.QuestDB, ns.L

local aheadGuide, aheadStep, ahead
local function invalidate()
	ahead = nil
end

local function futureItems()
	local E = ns.Engine
	local guide = E and E.GetGuide()
	local first = guide and E.GetLiveStep()
	if not first then return nil end
	if ahead and aheadGuide == guide and aheadStep == first then return ahead end
	aheadGuide, aheadStep, ahead = guide, first, {}
	local seen = {}
	local char = ns.CharState()
	local skipped = char.skipped and char.skipped[guide.id]
	for i = first, #guide.steps do
		if not (skipped and skipped[i]) and E.Applies(i) then
			for j, goal in ipairs(guide.steps[i].goals) do
				local q = goal.quest
				if q and not seen[q] and not (skipped and skipped[i..":"..j]) and E.Applies(i, j) and not E.IsQuestSkipped(q) then
					seen[q] = true
					local rec = Q.QuestRecord(q)
					local objectives = rec and rec[Q.F.OBJ]
					for k = 1, objectives and #objectives or 0, 3 do
						if objectives[k] == 2 then
							local item = objectives[k+1]
							local list = ahead[item] or {}
							ahead[item] = list
							list[#list+1] = q
						end
					end
				end
			end
		end
	end
	return ahead
end

local function enabled()
	return ns.Get("qol.questItemWarnings") and Q.IsRunning()
end

-- Return the quest title, or the step for supplies explicitly kept by the guide.
function Q.ItemWarning(item)
	if not item or not enabled() then return nil end
	local live = Q.ObjectivesForItem(item)
	for i = 1, live and #live or 0 do
		local objective = live[i]
		if objective.entry then return objective.entry.title or Q.GetQuestTitle(objective.q) or tostring(objective.q) end
	end
	local aheadItems = futureItems()
	local quests = aheadItems and aheadItems[item]
	if quests then
		for _, q in ipairs(quests) do
			if not ns.Compat.IsQuestCompleted(q) and not ns.Compat.IsOnQuest(q) then
				return Q.GetQuestTitle(q) or tostring(q)
			end
		end
	end
	local step = ns.QoL and ns.QoL.Kept and ns.QoL.Kept(item)
	if step then return L["Guide step %d"]:format(step) end
end

for _, event in ipairs({"GUIDE_CHANGED", "STEP_CHANGED", "QUESTDB_STARTED", "QUESTDB_UPDATED", "SETTING_CHANGED"}) do
	ns.On(event, invalidate)
end

local deletes = {DELETE_ITEM=true, DELETE_GOOD_ITEM=true, DELETE_QUEST_ITEM=true, DELETE_GOOD_QUEST_ITEM=true}
local function deleteWarning(which)
	if not deletes[which] or ns.GamepadUI() or not GetCursorInfo then return end
	local kind, id = GetCursorInfo()
	local reason = kind == "item" and Q.ItemWarning(id)
	local box = reason and StaticPopup_FindVisible and StaticPopup_FindVisible(which)
	local label = box and (box.text or box.Text)
	if not label then return end
	local line = L["Needed for %s"]:format(reason)
	local original = label:GetText() or ""
	if original:find(line, 1, true) then return end
	local oldSize, oldText = box:GetHeight(), label:GetStringHeight()
	label:SetText(original .. "\n\n|cffffd100" .. line .. "|r")
	if box.Resize then box:Resize() end
	if box:GetHeight() == oldSize then
		box:SetHeight(oldSize + math.max(0, label:GetStringHeight() - oldText))
	end
end
if hooksecurefunc and StaticPopup_Show then
	hooksecurefunc("StaticPopup_Show", function(which) ns.SafeCall(deleteWarning, which) end)
end

-- Compare the vendor's buyback list, so moving items inside bags or handing in a
-- quest at a merchant never opens a purchase prompt. Match the exact stack again
-- on the player's click: indices may move while the question is on screen.
local dialog = "SENDAFH_QUEST_ITEM_BUYBACK"
local shop, serial, previous, queue, showing, scheduled = false, 0, {}, {}, nil, false
local bagTotals, losses, candidates, occupied, historical, reserved
local function bags()
	local C = ns.QoL and ns.QoL.Client
	if not (C and C.NumBags and C.NumSlots and C.SlotInfo) then return end
	local counts = {}
	for bag = 0, C.NumBags() do
		for slot = 1, C.NumSlots(bag) do
			local info = C.SlotInfo(bag, slot)
			if info and info.itemID then counts[info.itemID] = (counts[info.itemID] or 0) + (info.stackCount or 1) end
		end
	end
	return counts
end

local function readSlot(i)
	local link = GetBuybackItemLink(i)
	local item = type(link) == "string" and tonumber(link:match("item:(%d+)"))
	if not item then return end
	local name, _, price, count = GetBuybackItemInfo(i)
	if type(price) ~= "number" or type(count) ~= "number" or count <= 0 then return end
	return link .. "#" .. price .. "#" .. (count or 1), item, link, price, count or 1, name
end

local function findSale(key, floorCount)
	local index, count = nil, 0
	for i = 1, GetNumBuybackItems() or 0 do
		local k = readSlot(i)
		if k == key then index, count = index or i, count + 1 end
	end
	if count - (reserved[key] or 0) > (floorCount or 0) then return index end
end

local function openNext()
	if not shop or showing or not enabled() or ns.GamepadUI() then return end
	while #queue > 0 do
		local sale = table.remove(queue, 1)
		local reason = Q.ItemWarning(sale.item)
		if reason and findSale(sale.key, sale.floorCount) then
			showing = sale
			local price = GetCoinTextureString and GetCoinTextureString(sale.price) or (sale.price .. "c")
			if StaticPopup_Show(dialog, L["You sold %s, needed for %s. Buy it back for %s?"]:format(sale.link, reason, price), nil, sale) then return end
			showing = nil
		end
	end
end

local function closed()
	showing = nil
	local session = serial
	if shop and C_Timer and C_Timer.After then
		C_Timer.After(0, function() if serial == session then openNext() end end)
	end
end

-- Bag loss and a new buyback row can arrive in either order. A late item link
-- alone cannot establish a sale. Keep the two pieces of evidence per visit.
local function scan(warn)
	local now, unresolved = {}, false
	local n, time = GetNumBuybackItems() or 0, GetTime()
	local totals = (warn or not occupied) and enabled() and not ns.GamepadUI() and bags() or nil
	if totals and bagTotals then
		for id, before in pairs(bagTotals) do
			local diff = before - (totals[id] or 0)
			if diff > 0 then
				local old = losses[id]
				losses[id] = { n = diff + (old and time <= old.untilTime and old.n or 0), untilTime = time + 5 }
			elseif diff < 0 and losses[id] then
				losses[id].n = math.max(0, losses[id].n + diff)
			end
		end
	end
	local rows = {}
	for i = 1, n do
		local key, item, link, price, count, name = readSlot(i)
		if key then
			now[key] = (now[key] or 0) + 1
			rows[#rows+1] = {key=key, item=item, link=link, price=price, count=count, name=name, session=serial}
		else
			unresolved = true
			if not occupied then
				local name, _, paid, quantity = GetBuybackItemInfo(i)
				historical[#historical+1] = {name=name, price=paid, count=quantity}
			end
		end
	end
	for key, count in pairs(previous) do
		local dropped = count - (now[key] or 0)
		if dropped > 0 then
			if unresolved then now[key] = count
			elseif reserved[key] then reserved[key] = math.max(0, reserved[key] - dropped) end
		end
	end
	if warn then
		local added, recovered = {}, {}
		for _, sale in ipairs(rows) do
			local k = sale.key
			local delta = (now[k] or 0) - (previous[k] or 0)
			if (added[k] or 0) < delta then
				added[k] = (added[k] or 0) + 1
				local old, specificity
				for j, slot in ipairs(historical) do
					if (not slot.price or slot.price == sale.price) and (not slot.count or slot.count == sale.count)
						and (not slot.name or not sale.name or slot.name == sale.name) then
						local score = (slot.price and 1 or 0) + (slot.count and 1 or 0) + (slot.name and 1 or 0)
						if not specificity or score > specificity then old, specificity = j, score end
					end
				end
				if old then
					table.remove(historical, old)
					recovered[k] = (recovered[k] or 0) + 1
				elseif Q.ItemWarning(sale.item) then
					sale.floorCount = previous[k] or 0
					sale.untilTime = time + 5
					candidates[#candidates+1] = sale
				end
			end
		end
		local waiting = {}
		for _, sale in ipairs(candidates) do
			sale.floorCount = sale.floorCount + (recovered[sale.key] or 0)
			if time <= sale.untilTime and (now[sale.key] or 0) > sale.floorCount then
				local loss = losses[sale.item]
				local C = ns.QoL and ns.QoL.Client
				local unitPrice = C and C.SellPrice and C.SellPrice(sale.item)
				local matchesPrice = not unitPrice or unitPrice <= 0 or unitPrice * sale.count == sale.price
				if (totals and matchesPrice and loss and time <= loss.untilTime and loss.n >= sale.count)
					or (not totals and #historical == 0 and occupied and occupied > 0 and n > occupied) then
					if loss then loss.n = loss.n - sale.count end
					queue[#queue+1] = sale
				elseif totals then waiting[#waiting+1] = sale end
			end
		end
		candidates = waiting
	end
	previous, occupied, bagTotals = now, n, totals
	if warn then openNext() end
end

local function changed()
	if not shop or scheduled then return end
	local session = serial
	scheduled = true
	local function run()
		if serial ~= session then return end
		scheduled = false
		scan(enabled() and not ns.GamepadUI())
	end
	if C_Timer and C_Timer.After then C_Timer.After(0.2, run) else run() end
end

ns.RegisterEvent("MERCHANT_SHOW", function()
	if not (GetNumBuybackItems and GetBuybackItemLink and GetBuybackItemInfo and StaticPopupDialogs and StaticPopup_Show) then return end
	if shop then return end
	shop, serial = true, serial+1
	bagTotals, losses, candidates, occupied, historical, reserved = nil, {}, {}, nil, {}, {}
	StaticPopupDialogs[dialog] = StaticPopupDialogs[dialog] or {
		text="%s", button1=YES, button2=NO, timeout=0, hideOnEscape=true, preferredIndex=3,
		OnAccept=function(_, sale)
			if not (shop and showing == sale and sale and not sale.accepted and sale.session == serial and Q.ItemWarning(sale.item)) then return end
			sale.accepted = true
			local i = findSale(sale.key, sale.floorCount)
			if not i then ns.Print(L["This stack is no longer available for buyback."])
			elseif GetMoney() < sale.price then ns.Print(L["You do not have enough money to buy this stack back."])
			elseif BuybackItem then
				reserved[sale.key] = (reserved[sale.key] or 0) + 1
				BuybackItem(i)
			end
		end,
		OnHide=closed,
	}
	scan(false)
end)
ns.RegisterEvent("MERCHANT_UPDATE", changed)
ns.RegisterEvent("BAG_UPDATE_DELAYED", changed)
ns.RegisterEvent("GET_ITEM_INFO_RECEIVED", changed)
ns.RegisterEvent("MERCHANT_CLOSED", function()
	shop, serial, scheduled, showing = false, serial+1, false, nil
	previous, queue, candidates, losses, bagTotals = {}, {}, nil, nil, nil
	if StaticPopup_Hide then StaticPopup_Hide(dialog) end
end)

