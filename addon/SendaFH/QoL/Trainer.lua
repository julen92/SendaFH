-- Class trainer: learn every spell the trainer offers now, when it opens
-- (qol.trainAll, default off; Shift skips). One purchase at a time: buying
-- brings the list back from the server (TRAINER_UPDATE) with its indexes
-- moved, so it is read again before each purchase, and a spell already bought
-- this visit is never bought again. The next purchase waits until the last
-- one has landed (its service is no longer "available"), whatever else
-- updates the list; one that has not landed after LAND_WAIT seconds was
-- refused, and ends the run. Closing the window counts a purchase still on
-- its way: it was sent while available and affordable, and the list cannot
-- be read once the window is gone. Only "available" services you can afford
-- are bought, and only from a class trainer of your class that
-- Core/ClassTrainers.lua knows (Engine.IsClassTrainer): riding, weapon, pet
-- and profession trainers are left alone. Prints what was learned, and what
-- the rest would cost when the money ran out.
--
-- Client: IsTradeskillTrainer, GetNumTrainerServices, GetTrainerServiceInfo,
-- GetTrainerServiceCost, BuyTrainerService (Forever Blizzard_TrainerUI);
-- TRAINER_SHOW, TRAINER_UPDATE, TRAINER_CLOSED (TrainerDocumentation).

local ADDON, ns = ...
local L = ns.L
local QoL = ns.QoL
local Client = QoL.Client

local format = string.format

local Trainer = {}
QoL.Trainer = Trainer

local LAND_WAIT = 2

local active = false
local opened, auto, visitNpc = false, false, nil
local trainerButton, updateTrainerButton
local bought = {}         -- "name\0rank" of the spells bought this visit
local pending, pendingCost -- the purchase that has not landed yet
local learned, spent = 0, 0
local purchases = 0       -- which purchase a LAND_WAIT timer belongs to

local function keyOf(name, rank) return name and (name .. "\0" .. (rank or "")) end

local function isClassTrainer()
	if not (opened and GetNumTrainerServices and GetTrainerServiceInfo and GetTrainerServiceCost and BuyTrainerService) then return false end
	if IsTradeskillTrainer and IsTradeskillTrainer() then return false end
	if ClassTrainerFrame and ClassTrainerFrame.trainingPoints and ClassTrainerFrame.trainingPoints:IsShown() then return false end
	local E = ns.Engine
	local npc = ns.Compat.GetNpcID("npc")
	return npc == visitNpc and E and E.IsClassTrainer and E.IsClassTrainer(npc)
end

local function cancel()
	active, auto, pending = false, false, nil
	-- Invalidate a refusal timer from this visit before another run can begin.
	purchases = purchases + 1
	if updateTrainerButton then updateTrainerButton() end
end

-- Whether the service `key` is still listed as available.
local function stillAvailable(key)
	for i = 1, GetNumTrainerServices() do
		local name, kind, _, _, rank = GetTrainerServiceInfo(i)
		if kind == "available" and keyOf(name, rank) == key then return true end
	end
	return false
end

-- The first service that can be learned now and that `money` covers:
-- index, key, cost; then how many more could be learned and what they cost.
function Trainer.Next(money)
	local index, key, cost
	local short, shortCost = 0, 0
	for i = 1, GetNumTrainerServices() do
		local name, kind, _, _, rank = GetTrainerServiceInfo(i)
		local k = keyOf(name, rank)
		if kind == "available" and k and not bought[k] then
			local c = GetTrainerServiceCost(i) or 0
			if not index and c <= money then
				index, key, cost = i, k, c
			else
				short, shortCost = short + 1, shortCost + c
			end
		end
	end
	return index, key, cost, short, shortCost
end

local function finish(short, shortCost)
	if not active then return end
	active = false
	auto = false
	if learned > 0 then
		ns.Print(format(learned == 1 and L["Learned %d spell for %s."] or L["Learned %d spells for %s."], learned, QoL.Money(spent)))
	end
	if short and short > 0 then
		ns.Print(format(L["Not enough money for %d more (%s)."], short, QoL.Money(shortCost)))
	end
	if updateTrainerButton then updateTrainerButton() end
end

local function buyNext()
	if not active then return end
	if not isClassTrainer() or QoL.Shift() or (auto and not QoL.On("trainAll")) then cancel(); return end
	if pending then
		if stillAvailable(pending) then return end
		learned, spent = learned + 1, spent + pendingCost
		pending = nil
	end
	local index, key, cost, short, shortCost = Trainer.Next(Client.Money())
	if not index then return finish(short, shortCost) end
	bought[key] = true
	pending, pendingCost = key, cost
	purchases = purchases + 1
	local this = purchases
	BuyTrainerService(index)
	if C_Timer and C_Timer.After then
		C_Timer.After(LAND_WAIT, function()
			if active and pending and purchases == this then
				pending = nil
				finish()
			end
		end)
	end
end

function Trainer.Start(fromAuto)
	if active or QoL.Shift() or not isClassTrainer() then return false end
	if fromAuto and not QoL.On("trainAll") then return false end
	active, auto, learned, spent, pending = true, not not fromAuto, 0, 0, nil
	wipe(bought)
	if updateTrainerButton then updateTrainerButton() end
	buyNext()
	return true
end

updateTrainerButton = function()
	if not trainerButton then return end
	if not QoL.On("trainAllButton") or not isClassTrainer() or (ns.Hidden and ns.Hidden()) then trainerButton:Hide(); return end
	trainerButton:Show()
	local index = Trainer.Next(Client.Money())
	trainerButton:SetEnabled(index ~= nil and not active)
end

local function initTrainerButton()
	-- The controller UI must keep its protected focus chain free of addon buttons.
	if trainerButton or not ClassTrainerFrame or ns.GamepadUI() then return end
	trainerButton = ns.CreateFrameUnder("Button", "SendaFHTrainAllButton", ClassTrainerFrame, "UIPanelButtonTemplate")
	trainerButton:SetSize(110, 22)
	if ClassTrainerTrainButton then trainerButton:SetPoint("RIGHT", ClassTrainerTrainButton, "LEFT", -2, 0)
	else trainerButton:SetPoint("BOTTOMRIGHT", ClassTrainerFrame, "BOTTOMRIGHT", -120, 54) end
	trainerButton:SetText(L["Train All"])
	trainerButton:SetScript("OnClick", function() Trainer.Start(false) end)
	trainerButton:SetScript("OnEnter", function(self)
		if not GameTooltip or not isClassTrainer() then return end
		local count, cost = 0, 0
		for i = 1, GetNumTrainerServices() do
			local _, kind = GetTrainerServiceInfo(i)
			if kind == "available" then count, cost = count + 1, cost + (GetTrainerServiceCost(i) or 0) end
		end
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:ClearLines()
		GameTooltip:AddLine(format(L["Train %d skills for %s"], count, QoL.Money(cost)))
		GameTooltip:Show()
	end)
	trainerButton:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
end

function Trainer.OnShow()
	cancel()
	opened, visitNpc = true, ns.Compat.GetNpcID("npc")
	active, learned, spent, pending, auto = false, 0, 0, nil, false
	wipe(bought)
	initTrainerButton()
	updateTrainerButton()
	if QoL.On("trainAll") then Trainer.Start(true) end
end

function Trainer.OnClosed()
	opened = false
	if active and pending then
		learned, spent = learned + 1, spent + pendingCost
		pending = nil
	end
	finish()
	if trainerButton then trainerButton:Hide() end
end

ns.RegisterEvent("TRAINER_SHOW", Trainer.OnShow)
ns.RegisterEvent("TRAINER_UPDATE", function() buyNext(); updateTrainerButton() end)
ns.RegisterEvent("TRAINER_CLOSED", Trainer.OnClosed)
ns.RegisterEvent("PLAYER_LOGOUT", function() opened = false; cancel() end)
ns.On("SETTING_CHANGED", function(path)
	if auto and not QoL.On("trainAll") then cancel() end
	if path == "qol.trainAllButton" or path == "qol" or path == "" then updateTrainerButton() end
end)
ns.On("SENDAFH_HIDDEN", function() updateTrainerButton() end)
