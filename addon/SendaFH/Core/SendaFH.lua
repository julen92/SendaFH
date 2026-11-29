-- Modified by Forever Hispano for SendaFH, 2026-10-16. GPL-3.0-only.
-- SendaFH / Forever Hispano, 2026-10-16. GPL-3.0-only.
local _, ns = ...
-- Resolve aliases through the existing dispatcher, preserving arguments and guards.
ns.SendaCommandAliases = {
 ayuda = "help", guias = "guides", ["guías"] = "guides", guia = "guide", ["guía"] = "guide",
 siguiente = "next", anterior = "prev", saltar = "skip", ruta = "path",
 mostrar = "show", ocultar = "hide", estado = "status", buscar = "lookup", raros = "rares", questlog = "diario",
}
ns.RegisterCommand("ajustes", function() ns.Fire("SHOW_OPTIONS") end, "Abrir los ajustes de SendaFH")
ns.RegisterCommand("creditos", function() ns.Fire("SHOW_OPTIONS", "about") end, "Ver autores y licencias")
ns.RegisterCommand("diario", function() ns.Fire("SHOW_QUEST_ROOM") end, "Revisar espacio y misiones fuera de la ruta")
local function skipQuestCommand(rest, skip)
 local id = tonumber(rest)
 if not ns.Engine.SkipQuest(id, skip) then
  ns.Print("Uso: /senda " .. (skip and "omitirmision" or "recuperar") .. " <ID de misión>")
  return
 end
 ns.Print(skip and "Misión omitida. Puedes deshacerlo con /senda recuperar " .. id or "Misión recuperada: " .. id)
end
ns.RegisterCommand("omitirmision", function(rest) skipQuestCommand(rest, true) end, "Omitir una misión y sus dependencias por ID")
ns.RegisterCommand("recuperar", function(rest) skipQuestCommand(rest, false) end, "Deshacer la omisión de una misión por ID")
ns.RegisterCommand("estilo", function()
 ns.Set("ui.scheme", "hispano")
 ns.Set("ui.accent", false)
 ns.Set("ui.bgColor", false)
 ns.Set("ui.matchAccent", false)
 ns.Set("ui.classAccent", false)
 ns.Set("ui.band", false)
 ns.Set("ui.font", "inter")
 ns.Set("ui.matchFont", false)
 ns.Print("Estilo SendaFH aplicado: azul petróleo, cobre y marfil.")
end, "Aplicar el nuevo diseño de SendaFH sin borrar tu progreso")
