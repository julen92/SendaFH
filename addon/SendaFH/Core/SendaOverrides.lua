-- SendaFH / Forever Hispano. Overrides for community branding and WoW wording.
local _, ns = ...
local locale=GetLocale and GetLocale() or "enUS"
if locale~="esES" and locale~="esMX" then return end
local overrides={
 ["%s left"] = "Quedan %s",
 ["%s: 1 minute left"] = "%s: queda 1 minuto",
 ["%s: %d minutes left"] = "%s: quedan %d minutos",
 ["Timed quest alerts"] = "Avisos de misiones con tiempo",
 ["Warns at five minutes and one minute remaining on a quest timer reported by the game."] = "Avisa cuando quedan cinco minutos y un minuto en las misiones cuyo tiempo comunica el juego.",
 ["Live"] = "Actual",
 ["Train All"] = "Aprender todo",
 ["Train All button"] = "Botón Aprender todo",
 ["Train %d skills for %s"] = "Aprender %d habilidades por %s",
 ["Shows a manual Train All button at your class trainer. Hover to see the total cost; only affordable spells are learned when you click."] = "Muestra Aprender todo en el instructor de tu clase. Pasa el ratón para ver el coste total. Solo aprende los hechizos que puedas pagar al pulsarlo.",
 ["Click to jump to this step"] = "Pulsa para consultar este paso",
 ["+%d more"] = "+%d más",
 ["Only with %s in your quest log"] = "Solo mientras tengas %s en el diario de misiones",
 ["Only before %s is handed in"] = "Solo antes de entregar %s",
 ["Enter"] = "Entra en",
 ["SendaFH"] = "SendaFH",
 ["SendaFH on Discord"] = "Forever Hispano en Discord",
 ["Copy your report with Ctrl+C (Cmd+C on a Mac), switch to Discord and paste it in the SendaFH server. Not in it yet? Get the invite once and open it in your browser."] = "Copia el informe con Ctrl+C (Cmd+C en Mac) y pégalo en el Discord de Forever Hispano. Pulsa Obtener invitación si necesitas el enlace.",
 ["Get the invite"] = "Obtener invitación",
 ["The invite to the SendaFH Discord"] = "Invitación al Discord de Forever Hispano",
 ["Join us on Discord"] = "Discord de Forever Hispano",
 ["Report problems, ask for help and hear about new guides first."] = "Ayuda, fallos y novedades de SendaFH en el Discord de Forever Hispano.",
 ["Report problems, ask for help and hear about new guides first. The invite is selected for you: copy it with Ctrl+C (Cmd+C on a Mac) and open it in your browser."] = "Ayuda, fallos y novedades en el Discord de Forever Hispano. Copia la invitación con Ctrl+C (Cmd+C en Mac) y ábrela en el navegador.",
 ["Discord and its logo are trademarks of Discord Inc.; the logo marks the link to the SendaFH Discord."] = "Discord y su logo pertenecen a Discord Inc. El enlace lleva al Discord de Forever Hispano.",
 ["Inter typeface by The Inter Project Authors, SIL Open Font License 1.1."] = "SendaFH · Forever Hispano. Créditos y licencias en CREDITS.txt y LICENSE. Inter: The Inter Project Authors, SIL Open Font License 1.1.",
 ["XP"] = "XP",
 ["%s XP"] = "%s XP",
 ["NPCs"] = "NPC",
 ["Holy (healer)"] = "Sagrado (healer)",
 ["Restoration (healer)"] = "Restauración (healer)",
 ["Target quest mob"] = "Seleccionar mob de misión",
}
for key,value in pairs(overrides) do ns.L[key]=value end
