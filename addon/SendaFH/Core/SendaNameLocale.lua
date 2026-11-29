-- SendaFH / Forever Hispano. Localize rendered text without changing gameplay data.
local _, ns = ...
if not ns.SendaNames then return end
local aliases, buckets = ns.SendaNames, {}
-- Names replaced inside a longer text, indexed by their first word. A name of
-- one word is replaced inside a sentence only when it names a place
-- (ns.SendaPlaceWords, tools/senda-build-names.js: "Destino: Stormwind."):
-- any other one is as often another thing of the same English name (NPC
-- Morganth is not the quest the alias names, "Gran mago Doane"; a player
-- called like an alias), and the game's own names (SendaFH.Names) already
-- came first. As the whole text it is still replaced (audit 10.3 M1).
-- Each bucket is one flat array, en, es, en, es, ..., longest name first
-- (one table per first word instead of one per alias: M4).
local placeWords = ns.SendaPlaceWords or {}
local multi = {}
for en, es in pairs(aliases) do
 local first = en:match("^([%a%d]+)")
 if first and (first ~= en or placeWords[en]) then
  local list = multi[first]
  if not list then list = {}; multi[first] = list end
  list[#list+1] = en
 end
end
for first, list in pairs(multi) do
 table.sort(list, function(a,b) if #a ~= #b then return #a > #b end return a < b end)
 local flat = {}
 for i = 1, #list do flat[2*i-1], flat[2*i] = list[i], aliases[list[i]] end
 buckets[first] = flat
end
multi = nil
local function plain(text)
 local content = ns.SendaContentText and ns.SendaContentText[text]
 if content then return content end
 local guide = ns.SendaGuideText and ns.SendaGuideText[text]
 if guide then return guide end
 if aliases[text] then return aliases[text] end
 local out, pos, last = {}, 1, 1
 while pos <= #text do
  local a,b = text:find("[%a%d]+",pos)
  if not a then break end
  local list = buckets[text:sub(a,b)]
  local found
  if list then
   for i=1,#list,2 do
    local en = list[i]
    local stop = a + #en
    if text:sub(a,stop-1) == en
     and not text:sub(a-1,a-1):match("[%w_\128-\255]")
     and not text:sub(stop,stop):match("[%w_\128-\255]") then
     out[#out+1] = text:sub(last,a-1)
     out[#out+1] = list[i+1]
     last, pos, found = stop, stop, true
     break
    end
   end
  end
  if not found then pos = b+1 end
 end
 out[#out+1] = text:sub(last)
 return table.concat(out)
end
local cache, size = {}, 0
function ns.SendaTranslateText(text)
 if type(text) ~= "string" or text == "" then return text end
 -- Match whole sentences before splitting WoW escape sequences. Dictionary
 -- generation verifies their payloads; IDs and packed Codex data stay intact.
 local exact = (ns.SendaContentText and ns.SendaContentText[text]) or (ns.SendaGuideText and ns.SendaGuideText[text])
 if exact then return exact end
 if cache[text] then return cache[text] end
 local result
 if not text:find("|",1,true) then result = plain(text)
 else
  -- WoW links, colour escapes, textures and atlas payloads keep their exact bytes.
  local out, pos = {}, 1
  while pos <= #text do
   local p = text:find("|",pos,true)
   if not p then out[#out+1] = plain(text:sub(pos)); break end
   out[#out+1] = plain(text:sub(pos,p-1))
   local code, stop = text:sub(p+1,p+1), p+1
   if code == "c" and text:sub(p+2,p+9):match("^%x%x%x%x%x%x%x%x$") then stop=p+9
   elseif code == "H" or code == "T" or code == "A" then
    local ending = code == "H" and "|h" or (code == "T" and "|t" or "|a")
    local q = text:find(ending,p+2,true)
    if q then
     stop=q+1
     -- A character/guild name is an identity, not a creature or quest
     -- label. Keep its caption as well as its hyperlink payload verbatim.
     local kind = code == "H" and text:sub(p+2,q-1):match("^([^:]+)")
     if kind == "player" or kind == "BNplayer" or kind == "guild" then
      local close = text:find("|h",q+2,true)
      if close then stop=close+1 end
     end
    end
   elseif code == "K" then
    local q=text:find("|k",p+2,true)
    if q then stop=q+1 end
   end
   out[#out+1] = text:sub(p,stop)
   pos = stop+1
  end
  result = table.concat(out)
 end
 if size >= 2048 then cache={}; size=0 end
 cache[text], size = result, size+1
 return result
end

-- Search the name the player sees as well as the source name. Fold accents
-- and case using the existing search service; never change record IDs.
function ns.SendaTextMatches(text, query)
 if type(text) ~= "string" or type(query) ~= "string" then return false end
 local fold=ns.Search and ns.Search.Fold or string.lower
 local needle=fold(query):gsub("^%s+", ""):gsub("%s+$", "")
 if needle == "" then return true end
 if fold(text):find(needle,1,true) then return true end
 return fold(ns.SendaTranslateText(text)):find(needle,1,true) ~= nil
end

function ns.SendaLocalizeFontString(fs)
 local original = fs.SetText
 -- UI choices already localized by their owner can opt out of the creature,
 -- item and spell alias pass (the Blizzard skin is not the Blizzard spell).
 fs.SetText = function(self,text)
  return original(self,self.psLiteralText and text or ns.SendaTranslateText(text))
 end
 if fs.SetFormattedText then
  local formatted = fs.SetFormattedText
  fs.SetFormattedText = function(self,...)
   formatted(self,...)
   if self.psLiteralText then return end
   local text = self:GetText()
   local translated = ns.SendaTranslateText(text)
   if translated ~= text then original(self,translated) end
  end
 end
 return fs
end

local reverse
function ns.SendaEnglishQuery(text)
 if not ns.Search or not ns.Search.Fold then return text end
 if not reverse then
  reverse={}
  for en,es in pairs(aliases) do
   local key=ns.Search.Fold(es)
   if not reverse[key] or #en < #reverse[key] then reverse[key]=en end
  end
  reverse[ns.Search.Fold("lobos")]="wolf"
  reverse[ns.Search.Fold("lobos jóvenes")]="Young Wolf"
 end
 return reverse[ns.Search.Fold(text)] or text
end
