SendaFH 0.7.1-r3 beta
Leveling guides for World of Warcraft: Forever.

Install
1. Copy these folders from the zip into
   World of Warcraft/_forever_/Interface/AddOns/
   (_classic_beta_ instead of _forever_ on the beta client):
     SendaFH
     SendaFH_Guides
     SendaFH_Nav
     SendaFH_Nav_EK
     SendaFH_Nav_Kalimdor
     SendaFH_Guides_Orc
     SendaFH_Guides_Dwarf
     SendaFH_Guides_Gnome
     SendaFH_Guides_Troll
     SendaFH_Guides_Alliance
     SendaFH_Guides_Horde
     SendaFH_Guides_esES
     SendaFH_Guides_esMX
     SendaFH_QuestDB
     SendaFH_ItemDB
     SendaFH_Codex
     SendaFH_Names_esES
     SendaFH_Names_esMX
   They are all part of SendaFH: SendaFH_Codex holds what Lookup,
   Dungeons and Rares show; SendaFH_Nav the arrow's walking routes
   (Shortest Path Forever's pathing, by Cillian Berragan, GPL-3.0 or
   later: see its LICENSE and CREDITS.md); the SendaFH_Names_ folders
   the game's quest, NPC, object and item names in each language (the
   game loads only its own). To update, delete the old SendaFH folders
   there first.
2. Quit the game completely and start it again. A /reload does not
   load new addon folders.

SendaFH_Recorder (a separate zip) is optional: it records your sessions
to improve the routes and stays off until you turn it on.

Source, issues and documentation: https://github.com/julen92/SendaFH
Credits and original project notices: CREDITS.txt, THIRD_PARTY.md and LICENSE.
SendaFH is free software under the GNU General Public License, version 3
only (LICENSE). The data folders carry their own notices (LICENSE-DATA.txt).
Portions Copyright (C) 2026 Cillian Berragan (Shortest Path Forever),
GPL-3.0 or later, adapted with his permission: the route lines, journey
panel, transit times, travel prompts and alerts in SendaFH/ (LICENSE
names the files) and the walking routes in SendaFH_Nav/.
