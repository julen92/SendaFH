-- SendaFH field guides. The original Frost import is compared before localization or editing.
-- Camps and level ranges come from the distributed QuestDB and Codex.
-- Strategy references are credited in SendaFH/THIRD_PARTY.md.
local mage = {
	id = "forever-hispano/mago-escarcha-aoe",
	title = "Mago Escarcha · Leveo en área (AoE)",
	classes = { "MAGE" },
	minLevel = 14,
	maxLevel = 60,
	category = "Class",
	author = "Forever Hispano",
	version = 1,
	names = {
		["npc:157"] = "Goretusk",
		["npc:3425"] = "Savannah Prowler",
		["npc:547"] = "Great Goretusk",
		["npc:3426"] = "Zhevra Charger",
		["npc:1417"] = "Young Wetlands Crocolisk",
		["npc:2351"] = "Gray Bear",
		["npc:1400"] = "Wetlands Crocolisk",
		["npc:2384"] = "Starving Mountain Lion",
		["npc:1018"] = "Highland Razormaw",
		["npc:2385"] = "Feral Mountain Lion",
		["npc:681"] = "Young Stranglethorn Tiger",
		["npc:685"] = "Stranglethorn Raptor",
		["npc:686"] = "Lashtail Raptor",
		["npc:772"] = "Stranglethorn Tigress",
		["npc:687"] = "Jungle Stalker",
		["npc:5429"] = "Fire Roc",
		["npc:7855"] = "Southsea Pirate",
		["npc:6505"] = "Ravasaur",
		["npc:9163"] = "Diemetradon",
		["npc:9164"] = "Elder Diemetradon",
		["npc:11740"] = "Dredge Striker",
		["npc:11741"] = "Dredge Crusher"
	},
	steps = {
		{
			title = "14–17 · Jabalíes de Páramos de Poniente",
			note = "Practica con dos jabalíes. Reúnelos desde el mismo lado del campo y reserva maná para una Nova de Escarcha si entran juntos en cuerpo a cuerpo.",
			goals = {
				{
					t = "level",
					level = 17,
					grind = 157,
					npcName = "Goretusk",
					x = 45.4,
					y = 57,
					map = 1436,
					f = "e",
					spots = { { x = 45.4, y = 57, r = 57 }, { x = 46.3, y = 62.1, r = 34 }, { x = 50.7, y = 59, r = 55 }, { x = 43, y = 63.2, r = 35 } },
					spread = true,
					note = "{npc:157} · nivel 14–15"
				}
			},
			only = { factions = { "Alliance" } }
		},
		{
			title = "14–17 · Felinos de Los Baldíos",
			note = "Empieza con dos felinos a la vista. Deja un camino libre hacia la llanura y comprueba cuánto maná consume Explosión Arcana antes de añadir un tercero.",
			goals = {
				{
					t = "level",
					level = 17,
					grind = 3425,
					npcName = "Savannah Prowler",
					x = 40.8,
					y = 22.2,
					map = 1413,
					f = "e",
					spots = {
						{ x = 40.8, y = 22.2, r = 51 },
						{ x = 40.6, y = 20.7, r = 49 },
						{ x = 41.9, y = 23.4, r = 21 },
						{ x = 40.9, y = 26.7, r = 33 }
					},
					spread = true,
					note = "{npc:3425} · nivel 14–15"
				}
			},
			only = { factions = { "Horde" } }
		},
		{
			title = "17–21 · Grandes dentosangres de Páramos de Poniente",
			note = "Busca dos jabalíes en el mismo campo. Al congelarlos, sepárate en la dirección que ya has despejado. Recupera maná antes de la siguiente ronda.",
			goals = {
				{
					t = "level",
					level = 21,
					grind = 547,
					npcName = "Great Goretusk",
					x = 57.8,
					y = 67.8,
					map = 1436,
					f = "e",
					spots = { { x = 57.8, y = 67.8, r = 29 } },
					spread = true,
					note = "{npc:547} · nivel 16–17"
				}
			},
			only = { factions = { "Alliance" } }
		},
		{
			title = "17–21 · Zhebras de Los Baldíos",
			note = "Trabaja desde el borde de la manada. Junta dos zhebras, congélalas y sal por el terreno despejado. Si quedan muy separadas, remata la más cercana por separado.",
			goals = {
				{
					t = "level",
					level = 21,
					grind = 3426,
					npcName = "Zhevra Charger",
					x = 49.2,
					y = 46.6,
					map = 1413,
					f = "e",
					spots = {
						{ x = 49.2, y = 46.6, r = 38 },
						{ x = 48.4, y = 48.7, r = 16 },
						{ x = 53.7, y = 47.6, r = 38 },
						{ x = 56.2, y = 49.1, r = 23 }
					},
					spread = true,
					note = "{npc:3426} · nivel 17–18"
				}
			},
			only = { factions = { "Horde" } }
		},
		{
			title = "21–24 · Crocoliscos jóvenes de Los Humedales",
			note = "Quédate en la orilla. Atrae a los crocoliscos a tierra firme y coloca Ventisca por delante del grupo cuando se acerque.",
			goals = {
				{
					t = "level",
					level = 24,
					grind = 1417,
					npcName = "Young Wetlands Crocolisk",
					x = 19.4,
					y = 46.6,
					map = 1437,
					f = "e",
					spots = {
						{ x = 19.4, y = 46.6, r = 45 },
						{ x = 15.5, y = 47.1, r = 24 },
						{ x = 18.6, y = 50.5, r = 33 },
						{ x = 14.9, y = 51.9, r = 23 }
					},
					spread = true,
					note = "{npc:1417} · nivel 21–22"
				}
			},
			only = { factions = { "Alliance" } }
		},
		{
			title = "21–24 · Osos de Trabalomas",
			note = "Busca osos al aire libre, cerca de Molino Tarren. Haz una primera ronda con dos. Si ya has aprendido Ventisca, ensaya a colocarla entre el grupo y tu posición.",
			goals = {
				{
					t = "level",
					level = 24,
					grind = 2351,
					npcName = "Gray Bear",
					x = 59,
					y = 32.6,
					map = 1424,
					f = "e",
					spots = {
						{ x = 59, y = 32.6, r = 44 },
						{ x = 61, y = 36.3, r = 48 },
						{ x = 57.2, y = 28.5, r = 20 },
						{ x = 63.7, y = 29.5, r = 27 }
					},
					spread = true,
					note = "{npc:2351} · nivel 21–22"
				}
			},
			only = { factions = { "Horde" } }
		},
		{
			title = "24–27 · Los canales de Los Humedales",
			note = "Reúne los crocoliscos de una sola orilla. Si uno da un rodeo por el agua, termina con el grupo que ya tienes delante.",
			goals = {
				{
					t = "level",
					level = 27,
					grind = 1400,
					npcName = "Wetlands Crocolisk",
					x = 34.1,
					y = 30.3,
					map = 1437,
					f = "e",
					spots = {
						{ x = 34.1, y = 30.3, r = 71 },
						{ x = 36.8, y = 31.6, r = 29 },
						{ x = 34, y = 27.2, r = 30 },
						{ x = 36.5, y = 28.3, r = 29 }
					},
					spread = true,
					note = "{npc:1400} · nivel 23–24"
				}
			},
			only = { factions = { "Alliance" } }
		},
		{
			title = "24–27 · Leones de montaña de Trabalomas",
			note = "Revisa ambos lados de la ladera antes de reunir los leones. Deja que se junten y lanza Ventisca sobre su recorrido.",
			goals = {
				{
					t = "level",
					level = 27,
					grind = 2384,
					npcName = "Starving Mountain Lion",
					x = 52.7,
					y = 36.1,
					map = 1424,
					f = "e",
					spots = {
						{ x = 52.7, y = 36.1, r = 57 },
						{ x = 53.8, y = 39.6, r = 17 },
						{ x = 53.7, y = 31.9, r = 35 },
						{ x = 50, y = 31.3, r = 12 }
					},
					spread = true,
					note = "{npc:2384} · nivel 23–24"
				}
			},
			only = { factions = { "Horde" } }
		},
		{
			title = "27–30 · Raptores del este de Los Humedales",
			note = "Atrae a los raptores hacia la zona ya despejada. Si uno resiste la Nova, gana distancia antes de volver a canalizar.",
			goals = {
				{
					t = "level",
					level = 30,
					grind = 1018,
					npcName = "Highland Razormaw",
					x = 67.3,
					y = 32.2,
					map = 1437,
					f = "e",
					spots = {
						{ x = 67.3, y = 32.2, r = 53 },
						{ x = 69.5, y = 34.3, r = 23 },
						{ x = 65.5, y = 29.7, r = 46 },
						{ x = 70, y = 30.4, r = 54 }
					},
					spread = true,
					note = "{npc:1018} · nivel 27–28"
				}
			},
			only = { factions = { "Alliance" } }
		},
		{
			title = "27–30 · Las laderas del sur de Trabalomas",
			note = "Rodea a los felinos por la parte abierta. Conserva Traslación para salir si se acerca otra patrulla durante la canalización.",
			goals = {
				{
					t = "level",
					level = 30,
					grind = 2385,
					npcName = "Feral Mountain Lion",
					x = 59.2,
					y = 56.9,
					map = 1424,
					f = "e",
					spots = { { x = 59.2, y = 56.9, r = 46 }, { x = 57.2, y = 59.7, r = 18 } },
					spread = true,
					note = "{npc:2385} · nivel 27–28"
				}
			},
			only = { factions = { "Horde" } }
		},
		{
			title = "30–33 · Tigres del norte de Tuercespina",
			note = "Desde el campamento de Nesingwary, busca tigres jóvenes al oeste. Reúnelos en la misma margen del río para que lleguen juntos.",
			goals = {
				{
					t = "level",
					level = 33,
					grind = 681,
					npcName = "Young Stranglethorn Tiger",
					x = 32.7,
					y = 10,
					map = 1434,
					f = "e",
					spots = { { x = 32.7, y = 10, r = 75 }, { x = 33.8, y = 12, r = 52 }, { x = 31, y = 8, r = 31 }, { x = 35.5, y = 12.4, r = 32 } },
					spread = true,
					note = "{npc:681} · nivel 30–31"
				}
			}
		},
		{
			title = "33–36 · Raptores del noroeste de Tuercespina",
			note = "Haz un circuito corto entre los claros. Si hay jugadores haciendo la misión de caza, pasa al siguiente claro para dejarles sus objetivos.",
			goals = {
				{
					t = "level",
					level = 36,
					grind = 685,
					npcName = "Stranglethorn Raptor",
					x = 26.1,
					y = 16.3,
					map = 1434,
					f = "e",
					spots = {
						{ x = 26.1, y = 16.3, r = 35 },
						{ x = 27.2, y = 17.3, r = 32 },
						{ x = 24.2, y = 15.8, r = 35 },
						{ x = 27.6, y = 14.9, r = 28 }
					},
					spread = true,
					note = "{npc:685} · nivel 33–34"
				}
			}
		},
		{
			title = "36–39 · Raptores colazote de Tuercespina",
			note = "Escoge un claro con salida a la espalda. Si los raptores entran en Ventisca por extremos distintos, cambia de posición antes de la segunda descarga.",
			goals = {
				{
					t = "level",
					level = 39,
					grind = 686,
					npcName = "Lashtail Raptor",
					x = 32.5,
					y = 23.9,
					map = 1434,
					f = "e",
					spots = {
						{ x = 32.5, y = 23.9, r = 32 },
						{ x = 33.7, y = 25, r = 28 },
						{ x = 30.6, y = 23.8, r = 43 },
						{ x = 32.2, y = 21.1, r = 24 }
					},
					spread = true,
					note = "{npc:686} · nivel 35–36"
				}
			}
		},
		{
			title = "39–42 · Tigresas del centro de Tuercespina",
			note = "Las panteras comparten esta zona. Comprueba el espacio a tu espalda después de cada ronda y acorta la siguiente si aparece otra bestia.",
			goals = {
				{
					t = "level",
					level = 42,
					grind = 772,
					npcName = "Stranglethorn Tigress",
					x = 36.9,
					y = 35.9,
					map = 1434,
					f = "e",
					spots = {
						{ x = 36.9, y = 35.9, r = 51 },
						{ x = 36.3, y = 34.4, r = 26 },
						{ x = 38.5, y = 36.6, r = 40 },
						{ x = 35.6, y = 37.1, r = 40 }
					},
					spread = true,
					note = "{npc:772} · nivel 37–38"
				}
			}
		},
		{
			title = "42–44 · Acechadores de la selva",
			note = "Busca raptores a ambos lados del claro. Junta primero los más cercanos y lleva su recorrido por el mismo lado de los árboles.",
			goals = {
				{
					t = "level",
					level = 44,
					grind = 687,
					npcName = "Jungle Stalker",
					x = 31.4,
					y = 42.5,
					map = 1434,
					f = "e",
					spots = {
						{ x = 31.4, y = 42.5, r = 67 },
						{ x = 32, y = 41.1, r = 39 },
						{ x = 30.5, y = 44.1, r = 51 },
						{ x = 28.8, y = 44.2, r = 50 }
					},
					spread = true,
					note = "{npc:687} · nivel 40–41"
				}
			}
		},
		{
			title = "44–46 · Aves del desierto de Tanaris",
			note = "Lleva las aves que te siguen a una zona llana. Deja que bajen y se agrupen antes de gastar maná en Ventisca.",
			goals = {
				{
					t = "level",
					level = 46,
					grind = 5429,
					npcName = "Fire Roc",
					x = 43.8,
					y = 40.4,
					map = 1446,
					f = "e",
					spots = {
						{ x = 43.8, y = 40.4, r = 72 },
						{ x = 45.3, y = 38, r = 52 },
						{ x = 48.6, y = 41.9, r = 36 },
						{ x = 48.8, y = 43.7, r = 46 }
					},
					spread = true,
					note = "{npc:5429} · nivel 43–45"
				}
			}
		},
		{
			title = "46–49 · Piratas de la costa de Tanaris",
			note = "Separa a los piratas que te persiguen a pie de quienes disparan desde lejos. Empieza por el exterior del campamento y usa la playa como salida.",
			goals = {
				{
					t = "level",
					level = 49,
					grind = 7855,
					npcName = "Southsea Pirate",
					x = 71.4,
					y = 45.8,
					map = 1446,
					f = "e",
					spots = {
						{ x = 71.4, y = 45.8, r = 40 },
						{ x = 72.3, y = 44.4, r = 39 },
						{ x = 72.1, y = 47.9, r = 44 },
						{ x = 73.6, y = 46.2, r = 51 }
					},
					spread = true,
					note = "{npc:7855} · nivel 44–45"
				}
			}
		},
		{
			title = "49–52 · Ravasaurios del sur de Un’Goro",
			note = "Revisa primero las patrullas de demosaurios. Si ves uno cruzar la zona, deja pasar la patrulla y monta la siguiente ronda en otro claro.",
			goals = {
				{
					t = "level",
					level = 52,
					grind = 6505,
					npcName = "Ravasaur",
					x = 60.4,
					y = 75.3,
					map = 1449,
					f = "e",
					spots = { { x = 60.4, y = 75.3, r = 49 }, { x = 63, y = 76.8, r = 41 }, { x = 62, y = 72.4, r = 25 }, { x = 58, y = 77.9, r = 54 } },
					spread = true,
					note = "{npc:6505} · nivel 48–49"
				}
			}
		},
		{
			title = "52–55 · Diemetradones de Un’Goro",
			note = "Busca dos diemetradones con un camino común hasta ti. Si los árboles cortan la visión, llévalos al claro antes de canalizar.",
			goals = {
				{
					t = "level",
					level = 55,
					grind = 9163,
					npcName = "Diemetradon",
					x = 46.9,
					y = 66.1,
					map = 1449,
					f = "e",
					spots = {
						{ x = 46.9, y = 66.1, r = 24 },
						{ x = 49.2, y = 65.9, r = 24 },
						{ x = 46.8, y = 62.7, r = 30 },
						{ x = 45.5, y = 69.8, r = 47 }
					},
					spread = true,
					note = "{npc:9163} · nivel 51–52"
				}
			}
		},
		{
			title = "55–57 · Diemetradones mayores de Un’Goro",
			note = "Haz un circuito corto por el oeste. Recupera maná entre grupos y vuelve por la parte ya despejada si se cruza un demosaurio.",
			goals = {
				{
					t = "level",
					level = 57,
					grind = 9164,
					npcName = "Elder Diemetradon",
					x = 31.3,
					y = 37.5,
					map = 1449,
					f = "e",
					spots = { { x = 31.3, y = 37.5, r = 52 }, { x = 28.9, y = 44.6, r = 24 }, { x = 32.9, y = 30.1, r = 31 } },
					spread = true,
					note = "{npc:9164} · nivel 53–55"
				}
			}
		},
		{
			title = "57–59 · Gusanos del norte de Silithus",
			note = "Agrupa los gusanos que veas en la superficie. Quédate fuera de las colmenas y conserva una salida si aparece un silítido durante la ronda.",
			goals = {
				{
					t = "level",
					level = 59,
					grind = 11740,
					npcName = "Dredge Striker",
					x = 37.8,
					y = 34.4,
					map = 1451,
					f = "e",
					spots = {
						{ x = 37.8, y = 34.4, r = 53 },
						{ x = 34.3, y = 31.1, r = 36 },
						{ x = 42.3, y = 38.1, r = 31 },
						{ x = 38.4, y = 28.5, r = 21 }
					},
					spread = true,
					note = "{npc:11740} · nivel 55–56"
				}
			}
		},
		{
			title = "59–60 · Último nivel en Silithus",
			note = "Recorre el terreno abierto entre las apariciones de gusanos. Al alcanzar el nivel 60 se completa la guía automáticamente.",
			goals = {
				{
					t = "level",
					level = 60,
					grind = 11741,
					npcName = "Dredge Crusher",
					x = 30,
					y = 44.6,
					map = 1451,
					f = "e",
					spots = {
						{ x = 30, y = 44.6, r = 59 },
						{ x = 33.3, y = 42.9, r = 46 },
						{ x = 28.6, y = 40.6, r = 35 },
						{ x = 35.2, y = 39.1, r = 42 }
					},
					spread = true,
					note = "{npc:11741} · nivel 57–58"
				}
			}
		}
	},
	keywords = { "mago", "escarcha", "AoE", "farmeo", "experiencia", "ventisca" },
	why = "Del 14 al 60, con campamentos propios de cada facción hasta el 30. Antes del 14, sigue tu zona inicial. Desde el 14, practica con dos enemigos cuerpo a cuerpo y Explosión Arcana. Cuando aprendas Ventisca, comprueba su ralentización con tus talentos. Si el grupo llega antes de que termine, corta la canalización y gana distancia. Puedes alternar con las misiones en otra pestaña."
}
local frames = {
	[1436] = { c = 0, left = 3016.667, right = -483.333, top = -9400, bottom = -11733.333 },
	[1413] = { c = 1, left = 2622.917, right = -7510.417, top = 1612.5, bottom = -5143.75 },
	[1437] = { c = 0, left = -389.583, right = -4525, top = -2147.917, bottom = -4904.167 },
	[1424] = { c = 0, left = 1066.667, right = -2133.333, top = 400, bottom = -1733.333 },
	[1434] = { c = 0, left = 2220.833, right = -4160.417, top = -11168.75, bottom = -15422.916 },
	[1446] = { c = 1, left = -218.75, right = -7118.75, top = -5875, bottom = -10475 },
	[1449] = { c = 1, left = 533.333, right = -3166.667, top = -5966.667, bottom = -8433.333 },
	[1451] = { c = 1, left = 2537.5, right = -945.834, top = -5958.334, bottom = -8281.25 }
}
mage.id = SendaFH.Import.FrostLibraryId(mage, frames)
mage.pack = "guides"
mage.folder = "Mage"
mage.version = 2
mage.why = "Elige la guía AoE con /senda leveo para seguir las misiones de tu zona hasta el nivel 22. Recomendamos 3/3 en Ventisca mejorada para grupos grandes. Con Ventisca aprendida, la flecha te llevará al campamento de tu nivel. Si abres esta guía desde el catálogo, puedes practicar desde el 14 con dos enemigos cuerpo a cuerpo y Explosión Arcana. Cuando aprendas Ventisca, la ralentización depende de Ventisca mejorada. Si una Nova falla, interrumpe la canalización y gana distancia. Las dos guías se pueden alternar en pestañas distintas."
mage.steps[17].note = "En la cala de Tanaris, atrae a los piratas que te siguen a pie hacia la playa. Si se suma un tirador, corta su línea de visión tras una choza antes de reunir el grupo."
SendaFH.RegisterGuide(mage)

local paladin = {
	id = "forever/class/paladin/aoe-protection",
	title = "Paladín Protección · Leveo en área (AoE)",
	classes = { "PALADIN" },
	minLevel = 20,
	maxLevel = 60,
	category = "Class",
	author = "Forever Hispano",
	version = 1,
	names = {
		["npc:213"] = "Starving Dire Wolf",
		["npc:1909"] = "Vile Fin Lakestalker",
		["npc:1417"] = "Young Wetlands Crocolisk",
		["npc:2351"] = "Gray Bear",
		["npc:1400"] = "Wetlands Crocolisk",
		["npc:2384"] = "Starving Mountain Lion",
		["npc:1018"] = "Highland Razormaw",
		["npc:2385"] = "Feral Mountain Lion",
		["npc:681"] = "Young Stranglethorn Tiger",
		["npc:685"] = "Stranglethorn Raptor",
		["npc:686"] = "Lashtail Raptor",
		["npc:772"] = "Stranglethorn Tigress",
		["npc:687"] = "Jungle Stalker",
		["npc:5429"] = "Fire Roc",
		["npc:7855"] = "Southsea Pirate",
		["npc:6505"] = "Ravasaur",
		["npc:1791"] = "Slavering Ghoul",
		["npc:1787"] = "Skeletal Executioner",
		["npc:1793"] = "Rotting Ghoul",
		["npc:8598"] = "Frenzied Plaguehound"
	},
	steps = {
		{
			title = "20–22 · Lobos del Bosque del Ocaso",
			note = "Equipa un escudo y comprueba que tienes Consagración en la barra. Junta dos lobos delante de ti y espera a que se acerquen antes de consagrar el suelo.",
			goals = {
				{
					t = "level",
					level = 22,
					grind = 213,
					npcName = "Starving Dire Wolf",
					x = 22.7,
					y = 27.6,
					map = 1431,
					f = "e",
					spots = {
						{ x = 22.7, y = 27.6, r = 31 },
						{ x = 27, y = 26.1, r = 44 },
						{ x = 17.7, y = 23.4, r = 45 },
						{ x = 30.4, y = 27, r = 43 }
					},
					spread = true,
					note = "{npc:213} · nivel 19–20"
				}
			},
			only = { factions = { "Alliance" } }
		},
		{
			title = "20–22 · Orilla del lago en Argénteos",
			note = "Aprende Consagración y equipa un escudo. Atrae dos múrlocs de cuerpo a cuerpo a tierra firme. Deja a los oráculos a distancia fuera del grupo.",
			goals = {
				{
					t = "level",
					level = 22,
					grind = 1909,
					npcName = "Vile Fin Lakestalker",
					x = 65.5,
					y = 42.7,
					map = 1421,
					f = "e",
					spots = { { x = 65.5, y = 42.7, r = 57 }, { x = 66.5, y = 45.8, r = 49 } },
					spread = true,
					note = "{npc:1909} · nivel 18–19"
				}
			},
			only = { factions = { "Horde" } }
		},
		{
			title = "22–24 · Crocoliscos jóvenes de Los Humedales",
			note = "Saca los crocoliscos del agua y plántate con el grupo delante. Mantén a los dos sobre Consagración y guarda maná para curarte al terminar.",
			goals = {
				{
					t = "level",
					level = 24,
					grind = 1417,
					npcName = "Young Wetlands Crocolisk",
					x = 19.4,
					y = 46.6,
					map = 1437,
					f = "e",
					spots = {
						{ x = 19.4, y = 46.6, r = 45 },
						{ x = 15.5, y = 47.1, r = 24 },
						{ x = 18.6, y = 50.5, r = 33 },
						{ x = 14.9, y = 51.9, r = 23 }
					},
					spread = true,
					note = "{npc:1417} · nivel 21–22"
				}
			},
			only = { factions = { "Alliance" } }
		},
		{
			title = "22–24 · Osos de Trabalomas",
			note = "Prueba con dos osos. Activa Aura de reprensión si ya la has aprendido y gira el personaje para seguir bloqueando a ambos.",
			goals = {
				{
					t = "level",
					level = 24,
					grind = 2351,
					npcName = "Gray Bear",
					x = 59,
					y = 32.6,
					map = 1424,
					f = "e",
					spots = {
						{ x = 59, y = 32.6, r = 44 },
						{ x = 61, y = 36.3, r = 48 },
						{ x = 57.2, y = 28.5, r = 20 },
						{ x = 63.7, y = 29.5, r = 27 }
					},
					spread = true,
					note = "{npc:2351} · nivel 21–22"
				}
			},
			only = { factions = { "Horde" } }
		},
		{
			title = "24–27 · Los canales de Los Humedales",
			note = "Trabaja una sola orilla. Si un crocolisco tarda en rodear el canal, espera a que llegue antes de renovar Consagración.",
			goals = {
				{
					t = "level",
					level = 27,
					grind = 1400,
					npcName = "Wetlands Crocolisk",
					x = 34.1,
					y = 30.3,
					map = 1437,
					f = "e",
					spots = {
						{ x = 34.1, y = 30.3, r = 71 },
						{ x = 36.8, y = 31.6, r = 29 },
						{ x = 34, y = 27.2, r = 30 },
						{ x = 36.5, y = 28.3, r = 29 }
					},
					spread = true,
					note = "{npc:1400} · nivel 23–24"
				}
			},
			only = { factions = { "Alliance" } }
		},
		{
			title = "24–27 · Leones de montaña de Trabalomas",
			note = "Recoge los leones desde un mismo lado de la ladera. Si uno queda a tu espalda, retrocede unos pasos hasta que los dos entren en tu arco frontal.",
			goals = {
				{
					t = "level",
					level = 27,
					grind = 2384,
					npcName = "Starving Mountain Lion",
					x = 52.7,
					y = 36.1,
					map = 1424,
					f = "e",
					spots = {
						{ x = 52.7, y = 36.1, r = 57 },
						{ x = 53.8, y = 39.6, r = 17 },
						{ x = 53.7, y = 31.9, r = 35 },
						{ x = 50, y = 31.3, r = 12 }
					},
					spread = true,
					note = "{npc:2384} · nivel 23–24"
				}
			},
			only = { factions = { "Horde" } }
		},
		{
			title = "27–30 · Raptores del este de Los Humedales",
			note = "Reúne los raptores a lo largo del claro. Si los pocos que quedan están a punto de caer, guarda el maná de la siguiente Consagración.",
			goals = {
				{
					t = "level",
					level = 30,
					grind = 1018,
					npcName = "Highland Razormaw",
					x = 67.3,
					y = 32.2,
					map = 1437,
					f = "e",
					spots = {
						{ x = 67.3, y = 32.2, r = 53 },
						{ x = 69.5, y = 34.3, r = 23 },
						{ x = 65.5, y = 29.7, r = 46 },
						{ x = 70, y = 30.4, r = 54 }
					},
					spread = true,
					note = "{npc:1018} · nivel 27–28"
				}
			},
			only = { factions = { "Alliance" } }
		},
		{
			title = "27–30 · Las laderas del sur de Trabalomas",
			note = "Empieza en el borde de la ladera y deja una salida despejada. Si necesitas curarte después de cada pareja, recupera maná antes de atraer otra.",
			goals = {
				{
					t = "level",
					level = 30,
					grind = 2385,
					npcName = "Feral Mountain Lion",
					x = 59.2,
					y = 56.9,
					map = 1424,
					f = "e",
					spots = { { x = 59.2, y = 56.9, r = 46 }, { x = 57.2, y = 59.7, r = 18 } },
					spread = true,
					note = "{npc:2385} · nivel 27–28"
				}
			},
			only = { factions = { "Horde" } }
		},
		{
			title = "30–33 · Tigres del norte de Tuercespina",
			note = "Busca los tigres al oeste de Nesingwary. Trabaja una margen del río cada vez y deja que los tigres terminen de acercarse antes de usar Consagración.",
			goals = {
				{
					t = "level",
					level = 33,
					grind = 681,
					npcName = "Young Stranglethorn Tiger",
					x = 32.7,
					y = 10,
					map = 1434,
					f = "e",
					spots = { { x = 32.7, y = 10, r = 75 }, { x = 33.8, y = 12, r = 52 }, { x = 31, y = 8, r = 31 }, { x = 35.5, y = 12.4, r = 32 } },
					spread = true,
					note = "{npc:681} · nivel 30–31"
				}
			}
		},
		{
			title = "33–36 · Raptores del noroeste de Tuercespina",
			note = "Lleva los raptores al claro que acabas de despejar. Si has aprendido Escudo Sagrado, úsalo cuando el grupo ya esté golpeando tu escudo.",
			goals = {
				{
					t = "level",
					level = 36,
					grind = 685,
					npcName = "Stranglethorn Raptor",
					x = 26.1,
					y = 16.3,
					map = 1434,
					f = "e",
					spots = {
						{ x = 26.1, y = 16.3, r = 35 },
						{ x = 27.2, y = 17.3, r = 32 },
						{ x = 24.2, y = 15.8, r = 35 },
						{ x = 27.6, y = 14.9, r = 28 }
					},
					spread = true,
					note = "{npc:685} · nivel 33–34"
				}
			}
		},
		{
			title = "36–39 · Raptores colazote de Tuercespina",
			note = "Mantén los raptores delante y concentra los ataques de arma en el más herido. Acortar el combate ahorra maná para la próxima ronda.",
			goals = {
				{
					t = "level",
					level = 39,
					grind = 686,
					npcName = "Lashtail Raptor",
					x = 32.5,
					y = 23.9,
					map = 1434,
					f = "e",
					spots = {
						{ x = 32.5, y = 23.9, r = 32 },
						{ x = 33.7, y = 25, r = 28 },
						{ x = 30.6, y = 23.8, r = 43 },
						{ x = 32.2, y = 21.1, r = 24 }
					},
					spread = true,
					note = "{npc:686} · nivel 35–36"
				}
			}
		},
		{
			title = "39–42 · Tigresas del centro de Tuercespina",
			note = "Vigila las panteras ocultas entre las tigresas. Si entra otra por detrás, da unos pasos hacia terreno despejado y vuelve a encarar el grupo.",
			goals = {
				{
					t = "level",
					level = 42,
					grind = 772,
					npcName = "Stranglethorn Tigress",
					x = 36.9,
					y = 35.9,
					map = 1434,
					f = "e",
					spots = {
						{ x = 36.9, y = 35.9, r = 51 },
						{ x = 36.3, y = 34.4, r = 26 },
						{ x = 38.5, y = 36.6, r = 40 },
						{ x = 35.6, y = 37.1, r = 40 }
					},
					spread = true,
					note = "{npc:772} · nivel 37–38"
				}
			}
		},
		{
			title = "42–44 · Acechadores de la selva",
			note = "Trae los acechadores al mismo lado del claro. Cuando se junten, fija la posición y mantén el escudo de cara a todos.",
			goals = {
				{
					t = "level",
					level = 44,
					grind = 687,
					npcName = "Jungle Stalker",
					x = 31.4,
					y = 42.5,
					map = 1434,
					f = "e",
					spots = {
						{ x = 31.4, y = 42.5, r = 67 },
						{ x = 32, y = 41.1, r = 39 },
						{ x = 30.5, y = 44.1, r = 51 },
						{ x = 28.8, y = 44.2, r = 50 }
					},
					spread = true,
					note = "{npc:687} · nivel 40–41"
				}
			}
		},
		{
			title = "44–46 · Aves del desierto de Tanaris",
			note = "Espera a que las aves bajen al suelo. Coloca Consagración donde ya te estén golpeando y evita moverte hasta que termine.",
			goals = {
				{
					t = "level",
					level = 46,
					grind = 5429,
					npcName = "Fire Roc",
					x = 43.8,
					y = 40.4,
					map = 1446,
					f = "e",
					spots = {
						{ x = 43.8, y = 40.4, r = 72 },
						{ x = 45.3, y = 38, r = 52 },
						{ x = 48.6, y = 41.9, r = 36 },
						{ x = 48.8, y = 43.7, r = 46 }
					},
					spread = true,
					note = "{npc:5429} · nivel 43–45"
				}
			}
		},
		{
			title = "46–49 · Piratas de la costa de Tanaris",
			note = "Separa a los piratas que te siguen a pie. Si entra un tirador, usa la esquina de una choza para que se acerque y vuelve a colocar al grupo delante.",
			goals = {
				{
					t = "level",
					level = 49,
					grind = 7855,
					npcName = "Southsea Pirate",
					x = 71.4,
					y = 45.8,
					map = 1446,
					f = "e",
					spots = {
						{ x = 71.4, y = 45.8, r = 40 },
						{ x = 72.3, y = 44.4, r = 39 },
						{ x = 72.1, y = 47.9, r = 44 },
						{ x = 73.6, y = 46.2, r = 51 }
					},
					spread = true,
					note = "{npc:7855} · nivel 44–45"
				}
			}
		},
		{
			title = "49–52 · Ravasaurios del sur de Un’Goro",
			note = "Vigila las patrullas de demosaurios antes de reunir ravasaurios. Conserva espacio para retirarte si cruza uno y recupera maná entre rondas.",
			goals = {
				{
					t = "level",
					level = 52,
					grind = 6505,
					npcName = "Ravasaur",
					x = 60.4,
					y = 75.3,
					map = 1449,
					f = "e",
					spots = { { x = 60.4, y = 75.3, r = 49 }, { x = 63, y = 76.8, r = 41 }, { x = 62, y = 72.4, r = 25 }, { x = 58, y = 77.9, r = 54 } },
					spread = true,
					note = "{npc:6505} · nivel 48–49"
				}
			}
		},
		{
			title = "52–54 · Los necrófagos de la Colina del pesar",
			note = "Empieza por el borde del cementerio. Atrae a los necrófagos hacia la zona despejada y usa Consagración cuando estén a tus pies.",
			goals = {
				{
					t = "level",
					level = 54,
					grind = 1791,
					npcName = "Slavering Ghoul",
					x = 50.2,
					y = 76.6,
					map = 1422,
					f = "e",
					spots = { { x = 50.2, y = 76.6, r = 47 }, { x = 49.6, y = 80.3, r = 51 }, { x = 54.1, y = 80.6, r = 27 } },
					spread = true,
					note = "{npc:1791} · nivel 50–52"
				}
			}
		},
		{
			title = "54–56 · Ejecutores en las ruinas de Andorhal",
			note = "Trabaja desde las afueras con los esqueletos de cuerpo a cuerpo. Comprueba las patrullas antes de cada ronda y evita el centro si hay un élite.",
			goals = {
				{
					t = "level",
					level = 56,
					grind = 1787,
					npcName = "Skeletal Executioner",
					x = 43.9,
					y = 63.9,
					map = 1422,
					f = "e",
					spots = {
						{ x = 43.9, y = 63.9, r = 44 },
						{ x = 40, y = 66.6, r = 31 },
						{ x = 45.4, y = 68.6, r = 57 },
						{ x = 41.9, y = 69.2, r = 41 }
					},
					spread = true,
					note = "{npc:1787} · nivel 53–55"
				}
			}
		},
		{
			title = "56–58 · Necrófagos de las Tierras de la Peste del Oeste",
			note = "Elige un lateral del campo, trae los necrófagos hacia ti y guarda maná para una cura. Rodea a los taumaturgos que se queden lanzando a distancia.",
			goals = {
				{
					t = "level",
					level = 58,
					grind = 1793,
					npcName = "Rotting Ghoul",
					x = 53.1,
					y = 65.1,
					map = 1422,
					f = "e",
					spots = { { x = 53.1, y = 65.1, r = 68 }, { x = 53.8, y = 67.3, r = 50 } },
					spread = true,
					note = "{npc:1793} · nivel 54–55"
				}
			}
		},
		{
			title = "58–60 · Canes de peste en las Tierras de la Peste del Este",
			note = "Sigue la zona abierta y reúne a los canes de dos en dos. Termina cada ronda de frente y revisa las patrullas antes de empezar otra.",
			goals = {
				{
					t = "level",
					level = 60,
					grind = 8598,
					npcName = "Frenzied Plaguehound",
					x = 39.9,
					y = 31.1,
					map = 1423,
					spots = {
						{ x = 39.9, y = 31.1, r = 46 },
						{ x = 43.1, y = 31.2, r = 62 },
						{ x = 44.6, y = 34.4, r = 36 },
						{ x = 45.8, y = 31.5, r = 39 }
					},
					spread = true,
					note = "{npc:8598} · nivel 57–58"
				}
			}
		}
	},
	keywords = { "paladín", "paladin", "protección", "proteccion", "AoE", "área", "escudo", "consagración" },
	why = "Elige la guía AoE con /senda leveo para empezar con misiones. Desde el nivel 20, al aprender Consagración, la flecha te llevará al campamento de tu nivel. Equipa un escudo. Empieza con dos enemigos de cuerpo a cuerpo y mantenlos delante para bloquear. En los tramos finales visitarás los no-muertos de las Tierras de la Peste. Puedes alternar esta guía con las misiones de tu otra pestaña.",
	folder = "Paladin",
	pack = "guides"
}
SendaFH.RegisterGuide(paladin)
