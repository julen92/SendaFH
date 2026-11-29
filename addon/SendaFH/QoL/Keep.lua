-- Route item protection, adapted from Polestar 0.3.0 (GPL-3.0-only).
-- Read-only public query for companion addons; never edits their settings.
local _, ns = ...
local QoL = ns.QoL

function QoL.Kept(item)
	if type(item) ~= "number" or item ~= item or item <= 0 or item == math.huge or item % 1 ~= 0 then return nil end
	local E = ns.Engine
	local items = E and E.KeptItems and E.KeptItems()
	return items and items[item] or nil
end

-- Returns protected, step. The caller must query again before a sale:
-- changing guide, skipping a quest or handing it in may change the result.
function ns.IsRouteItemNeeded(item)
	local step = QoL.Kept(item)
	return step ~= nil, step
end

local H = ns.Hooks
if H and H.ItemLines then
	H.ItemLines("route-keep", function(tooltip, _, item)
		local step = QoL.Kept(item)
		if step then H.AddLine(tooltip, "Guárdalo: Senda lo necesita en el paso " .. step .. ".", nil, 1, 0.72, 0.3) end
	end)
end
