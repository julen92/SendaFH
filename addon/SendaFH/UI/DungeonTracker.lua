local _, ns = ...
local frame, queued

local function refresh()
	queued = false
	local run = ns.Dungeons and ns.Dungeons.Run
	local model = run and ns.Get("dungeons.tracker") and not ns.Hidden() and run.Model()
	if not model or not (ns.Maps and ns.Maps.CompactFrame) then
		if frame then frame:Hide() end
		return
	end
	if not frame then
		frame = ns.Maps.CompactFrame("SendaFHDungeonTracker", "dungeons.trackerPos", "TOPRIGHT", -220, -290)
		frame:SetWidth(260)
		frame.Title = ns.Widgets.Text(frame, "heading", "text")
		frame.Title:SetPoint("TOPLEFT", 10, -8)
		frame.Title:SetWidth(240)
		frame.Title:SetJustifyH("LEFT")
		frame.Body = ns.Widgets.Text(frame, "small", "text")
		frame.Body:SetPoint("TOPLEFT", frame.Title, "BOTTOMLEFT", 0, -4)
		frame.Body:SetWidth(240)
		frame.Body:SetJustifyH("LEFT")
		frame.Body:SetWordWrap(true)
	end
	local lines = {}
	for _, entry in ipairs(model.loot) do
		local item = entry.itemName or ("#" .. entry.item)
		lines[#lines + 1] = "|cffffcc40" .. ns.L["Loot %s"]:format(item) .. "|r"
	end
	for _, q in ipairs(model.quests) do
		lines[#lines + 1] = q.done and ("|cff80dd80" .. q.title .. " ✓|r") or q.title
		if not q.done then
			for _, o in ipairs(q.objectives) do
				if not o.done then
					local count = o.max and o.max > 0 and ("  %d/%d"):format(o.cur or 0, o.max) or ""
					lines[#lines + 1] = "  " .. o.text .. count
				end
			end
		end
	end
	frame.Title:SetText(model.name)
	frame.Body:SetText(table.concat(lines, "\n"))
	frame:SetHeight(frame.Title:GetStringHeight() + frame.Body:GetStringHeight() + 22)
	frame:Show()
end

local function schedule()
	if queued then return end
	queued = true
	ns.After(.1, refresh)
end
ns.On("DUNGEON_RUN_CHANGED", schedule)
ns.On("SENDAFH_HIDDEN", schedule)
ns.On("SETTING_CHANGED", function(path)
	if path == "" or path == "dungeons" or path == "dungeons.tracker" then schedule() end
end)
