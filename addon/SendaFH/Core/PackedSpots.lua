-- Format 8 numeric spawn areas. Validate without allocating a table per
-- spot; decode only when a consumer asks for goal.spots, retaining identity.
local _, ns = ...
local P = {}
ns.PackedSpots = P
local MAX_BYTES, MAX_SPOTS = 262144, 4096
local function number(s, lo, hi)
	if not s:match("^%-?%d+%.?%d*$") then return nil end
	local n = tonumber(s)
	if not n or n ~= n or n < lo or n > hi then return nil end
	return n
end
local function values(x, y, z, r, tail)
	if not x then return nil end
	x, y, r = number(x, 0, 100), number(y, 0, 100), number(r, 0, 100000)
	if not x or not y or not r then return nil end
	if z ~= "" then z = number(z, -100000, 100000); if not z then return nil end else z = nil end
	local n, alt
	if tail ~= "" then
		local value, rest = tail:match("^,([^,]*)(.*)$")
		if not value or (value == "" and rest == "") then return nil end
		if value ~= "" then n = number(value, 0, 1000000); if not n or n % 1 ~= 0 then return nil end end
		if rest ~= "" then if rest ~= ",1" then return nil end; alt = true end
	end
	return x, y, z, r, n, alt
end
local function fields(rec)
	return values(rec:match("^([^,]*),([^,]*),([^,]*),([^,]*)(.*)$"))
end
function P.Valid(s)
	if type(s) ~= "string" or #s == 0 or #s > MAX_BYTES or s:byte(1) == 59 or s:byte(-1) == 59 or s:find(";;",1,true) then return false end
	local count, pos = 0, 1
	while pos <= #s do
		-- Match in the carrier itself. Copying every entire record here made
		-- validation allocate almost a MiB before any spawn was requested.
		local first, last, x, y, z, r, tail = s:find("^([^,;]*),([^,;]*),([^,;]*),([^,;]*)([^;]*)", pos)
		count = count + 1
		if count > MAX_SPOTS or first ~= pos or not values(x, y, z, r, tail) then return false end
		pos = last + 2 -- the next record, or beyond the final byte
	end
	return count > 0, count
end
function P.ValidLevels(s, count)
	if s == nil then return true end
	if type(s) ~= 'string' or #s == 0 or #s > 32768 or s:sub(-1) == ';' then return false end
	local last, pos = 0, 1
	while pos <= #s do
		local first, finish, index, level = s:find('^(%d+):(%d+)', pos)
		index, level = tonumber(index), tonumber(level)
		if first ~= pos or not index or index <= last or index > count or not level or level < 1 or level > 255 then return false end
		if finish < #s and s:sub(finish+1,finish+1) ~= ';' then return false end
		last, pos = index, finish + 2
	end
	return true
end
function P.Decode(s, levels)
	local valid, count = P.Valid(s)
	if not valid or not P.ValidLevels(levels, count) then return nil end
	local out = {}
	for rec in s:gmatch("[^;]+") do
		local x, y, z, r, n, alt = fields(rec)
		out[#out+1] = {x=x,y=y,z=z,r=r,n=n,alt=alt}
	end
	if levels then for index,level in levels:gmatch('(%d+):(%d+)') do out[tonumber(index)].lvl=tonumber(level) end end
	return out
end
P.Meta = {__index=function(goal,k)
	if k ~= "spots" then return nil end
	local spots = P.Decode(rawget(goal,"spotsPacked"), rawget(goal,"spotLevels"))
	if spots then rawset(goal,"spots",spots) end
	return spots
end}
function P.Attach(steps)
	for _, step in ipairs(steps) do for _, goal in ipairs(step.goals) do
		if rawget(goal,"spotsPacked") ~= nil and getmetatable(goal) == nil then setmetatable(goal,P.Meta) end
	end end
end
