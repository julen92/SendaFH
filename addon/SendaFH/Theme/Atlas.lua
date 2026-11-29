-- Senda · Atlas: a field journal in forest ink and bronze. Drawn with the
-- addon's primitives, with no borrowed client art or additional textures.
local _, ns = ...
local T, P = ns.Theme, ns.Theme.Paint
local A = {}

-- These pieces share the skin kit's lifetime: switching to any other skin
-- hides them through Theme.clearSkin, including transparent guide windows.
local function piece(f, key)
	local d = f.psSkin
	d.kit = d.kit or {}
	local t = d.kit[key]
	if not t then
		t = f:CreateTexture(nil, "BORDER", nil, -5)
		t:SetTexture(T.Media("white"))
		d.kit[key] = t
	end
	t:Show()
	return t
end

local function edge(f)
	local shown, size = T.WindowBorder()
	if shown then
		local r,g,b,a = T.Color("windowBorder")
		T.Border(f,r,g,b,a,nil,size)
	else P.hideBorder(f) end
	return shown
end

function A.window(f)
	if f.psBare then return P.bare(f) end
	P.house.window(f) -- opacity, custom border and shadow settings still apply
	local t = P.fill(f)
	t:SetVertexColor(1,1,1,1)
	local r,g,b = T.Color("bg")
	local rr,gg,bb = T.Color("bgBottom")
	local alpha = f.psBgAlpha or T.GroundAlpha()
	if t.SetGradient and CreateColor then
		t:SetGradient("VERTICAL",CreateColor(rr,gg,bb,alpha),CreateColor(r,g,b,alpha))
	else t:SetVertexColor(r,g,b,alpha) end
	-- Quiet binding at the edge; never crosses a label or the guide's rows.
	local spine = piece(f,"atlasSpine")
	spine:SetPoint("TOPLEFT",f,"TOPLEFT",5,-6)
	spine:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",5,6)
	spine:SetWidth(1)
	local br,bg,bb = T.Color("accent")
	spine:SetVertexColor(br,bg,bb,0.24)
	spine:SetShown(not f.psGuide and edge(f))
	for _, anchor in ipairs({"TOPLEFT","TOPRIGHT","BOTTOMLEFT","BOTTOMRIGHT"}) do
		local corner = piece(f,"atlas"..anchor)
		local left = anchor:find("LEFT") ~= nil
		local top = anchor:find("TOP") ~= nil
		corner:SetSize(4,4)
		corner:SetPoint(anchor,f,anchor,left and 5 or -5,top and -5 or 5)
		corner:SetRotation(math.pi/4)
		corner:SetVertexColor(br,bg,bb,0.5)
		corner:SetShown(not f.psGuide and T.WindowBorder())
	end
end

function A.panel(f)
	if f.psBare then return P.bare(f) end
	P.fill(f):SetVertexColor(T.Color("panel"))
	T.Border(f,T.Color("border"))
end

function A.sidebar(f)
	P.fill(f):SetVertexColor(T.Color("sidebar"))
	local line=piece(f,"atlasSidebar")
	line:SetPoint("TOPRIGHT",f,"TOPRIGHT",0,0)
	line:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",0,0)
	line:SetWidth(1)
	line:SetVertexColor(T.Color("border"))
end

function A.button(f)
	P.fill(f):SetVertexColor(T.Color("control"))
	T.Border(f,T.Color("border"))
	P.hoverWash(f)
end
A.dropdown=A.button
A.tile=A.button

function A.inset(f)
	P.fill(f):SetVertexColor(T.Color("inputBg"))
	P.hideBorder(f)
end

function A.editbox(f)
	P.fill(f):SetVertexColor(T.Color("inputBg"))
	if f.psFocused then
		local r,g,b=T.Accent();T.Border(f,r,g,b,0.8)
	else T.Border(f,T.Color("border")) end
end

T.SKIN_PAINT.atlas=A
