-- SendaFH_Nav's handoff to SendaFH: the global SendaFH_NavEngine is the
-- walking router's Path table (Routing/, SendaFH's router, started from
-- Shortest Path Forever v1.16.0 by Cillian Berragan), which SendaFH's Nav
-- keeps as ns.Nav.Path. Its calls are Shortest Path Forever's: Find(map, from,
-- to, callback, opts), FindCost, FindMany, Cancel(job), Busy(), where opts is
-- the waterWalking flag or { waterWalking, profile } (Routing/Path.lua), with
-- points in UnitPosition's frame (x north, y west, z optional) and map the
-- instance map ID (0 Eastern Kingdoms, 1 Kalimdor, 2991 Zephras Isle). The
-- maps are SendaFH's own (`nav pack`, PACK.json: maps format 2, 128 cells a
-- tile, 4.17 yd). The engine reads only SendaFHPathData, our own copy
-- of the maps, never an installed Shortest Path Forever's tables (its engine
-- evicts decoded entries while ours may be searching them). Added here:
--
--   Path.Available(map) -> true when walking routes can be found on that map
--   Path.Sight(map, x1, y1, z1, x2, y2, z2, profile) -> can a player walk
--     straight from one point to the other (Routing/PathGrid.lua; decoded
--     clusters only, nil otherwise): the arrow beside its path (Nav/Follow.lua)
--
-- Memory ceilings (docs/ARCHITECTURE.md, "In-game walking routes").
-- Decoded grids use compact byte strings; this candidate retains Senda's
-- reviewed format-2 terrain, split into continent addons loaded on demand.
-- Cache limits: 8 MB grids, 16 MB active graph, 1 MB graph at rest.
-- Grids expire after 60 idle seconds, scratch buffers after 15 seconds.
-- These are configured limits, not measurements of the live client heap.
local _, ns = ...
local Path = ns.Path

Path.cacheKB = 8 * 1024
Path.graphKB = 16 * 1024
Path.graphRestKB = 1024

function Path.Available(map)
	return map ~= nil and Path.HasData(map)
end

-- A map is used whole or not at all: one whose packed tables do not hold the
-- entries its `counts` promise (a part file missing from the folder, or one
-- that failed to load) is dropped, and so is every map when the client lacks
-- C_EncodingUtil's DecodeBase64 or DecompressString (the engine would raise
-- a Lua error decoding the first cluster). Path.HasData is then false for
-- that map and SendaFH's arrow points straight. A part's bytes are not
-- checked here: the shipped files are pinned by sha256. A map whose parts ship in
-- their own load-on-demand addon (D.part, formats 2 or 5) is checked the same
-- way once that addon loads (Routing/PathGrid.lua EnsurePart).
local enc = C_EncodingUtil
local decodes = type(enc) == "table" and type(enc.DecodeBase64) == "function" and type(enc.DecompressString) == "function"
for map, D in pairs(type(SendaFHPathData) == "table" and SendaFHPathData or {}) do
	local whole = decodes and type(D) == "table"
	if whole and not D.part and type(D.packed) == "table" and type(D.counts) == "table" then
		for field, want in pairs(D.counts) do
			local n = 0
			for _ in pairs(D.packed[field] or {}) do
				n = n + 1
			end
			if n ~= want then
				whole = false
				break
			end
		end
	end
	if not whole then
		SendaFHPathData[map] = nil
	end
end

SendaFH_NavEngine = Path
