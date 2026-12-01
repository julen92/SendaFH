'use strict';
const path = require('node:path');
const { ADDONS } = require('./lua');
const file = (name) => JSON.stringify(path.join(ADDONS, name).split(path.sep).join('/'));

// The reported paladin set, using the shipped rewards and Spanish names.
function pickerSet(locale, height = 700, bottom = false) {
	return {
		files: ['Core/Core.xml', 'Theme/Theme.xml', 'UI/UI.xml'],
		roots: ['SendaFHPicker'],
		before: `GetLocale=function() return "${locale}" end`,
		script: `
			local ns, id = SendaFH, "forever/class/paladin/dungeon-set-2"
			uistub.player.class, uistub.player.level = "PALADIN", 60
			ns.RegisterGuide = function(g)
				if g.id == id then
					ns.GuideTexts.Prepare(g, true)
					g.stepCount = #g.steps
					uistub.guides[id] = g
					table.insert(uistub.order, id)
				end
			end
			assert(loadfile(${file('SendaFH_Names_' + locale + '/Names.lua')}))()
			assert(loadfile(${file('SendaFH_Guides_' + locale + '/Texts.lua')}))()
			assert(loadfile(${file('SendaFH_Guides/Polestar044.lua')}))()
			ns.UI.ShowPicker()
			local P = ns.UI.Picker
			P.SetCategory("Class")
			P.Select(id)
			SendaFHPicker:SetHeight(${height})
			P.Render()
			${bottom ? 'ns.Widgets.ScrollTo(P.details.Scroll, 100000)' : ''}
		`,
	};
}
module.exports = { pickerSet };
