local _, ns = ...

-- Reviewed beta.20 route transitions. Only these complete identities may
-- carry an individual mark across the reviewed prerequisite/race changes,
-- relocated hand-ins and native direct exchanges. Each pair is tested
-- against a save written by the published beta.20 engine.
-- Never transfer whole-step skips, condition latches or quest completion.
-- Different items, counts, classes, coordinates or future conditions do not match.
ns.ProgressMigrations = {
	["forever/alliance/30-40/06-badlands"] = {
		{
			["from"] = {
				["faction"] = "Alliance",
				["goalOnly"] = {
					["races"] = { "Dwarf" }
				},
				["goal_object"] = 177786,
				["goal_quest"] = 6161,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_object"] = 177786,
				["goal_quest"] = 6161,
				["goal_t"] = "turnin"
			}
		}
	},
	["forever/alliance/50-60/02-felwood"] = {
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 11554,
				["goal_optional"] = true,
				["goal_quest"] = 8466,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 11554,
				["goal_optional"] = true,
				["goal_quest"] = 8466,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 15395,
				["goal_optional"] = true,
				["goal_quest"] = 8467,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 8467 }
					}
				}
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 15395,
				["goal_optional"] = true,
				["goal_quest"] = 8467,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["item"] = 21377,
						["k"] = "has",
						["n"] = 5
					}
				}
			}
		}
	},
	["forever/alliance/50-60/06-silithus"] = {
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 11556,
				["goal_quest"] = 8469,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 11556,
				["goal_quest"] = 8469,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 11939,
				["goal_quest"] = 1185,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 11939,
				["goal_quest"] = 1185,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 11056,
				["goal_optional"] = true,
				["goal_quest"] = 5505,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 11056,
				["goal_optional"] = true,
				["goal_quest"] = 5505,
				["goal_t"] = "turnin"
			}
		}
	},
	["forever/horde/40-50/01-stranglethorn-vale"] = {
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 1449,
				["goal_quest"] = 349,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 1449,
				["goal_quest"] = 349,
				["goal_t"] = "turnin"
			}
		}
	},
	["forever/horde/40-50/02-feralas"] = {
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 7408,
				["goal_quest"] = 1878,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 7408,
				["goal_quest"] = 1878,
				["goal_t"] = "turnin"
			}
		}
	},
	["forever/horde/50-60/06-silithus"] = {
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_object"] = 142071,
				["goal_quest"] = 2741,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_object"] = 142071,
				["goal_quest"] = 2741,
				["goal_t"] = "turnin"
			}
		}
	},
	["forever/horde/50-60/07-felwood"] = {
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 11939,
				["goal_quest"] = 1185,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 11939,
				["goal_quest"] = 1185,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 11556,
				["goal_quest"] = 8469,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 11556,
				["goal_quest"] = 8469,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 14727,
				["goal_optional"] = true,
				["goal_quest"] = 7836,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 7836, 7824 }
					}
				}
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 14727,
				["goal_quest"] = 7836,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["item"] = 14047,
						["k"] = "has",
						["n"] = 60
					}
				}
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 14726,
				["goal_optional"] = true,
				["goal_quest"] = 7824,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 7836, 7824 }
					}
				}
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 14726,
				["goal_quest"] = 7824,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["item"] = 14047,
						["k"] = "has",
						["n"] = 60
					}
				}
			}
		}
	},
	["forever/alliance/50-60/03-winterspring"] = {
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 11039,
				["goal_quest"] = 5503,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 11039,
				["goal_quest"] = 5503,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 11039,
				["goal_quest"] = 5509,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 11039,
				["goal_quest"] = 5509,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 11039,
				["goal_quest"] = 5510,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 11039,
				["goal_quest"] = 5510,
				["goal_t"] = "turnin"
			}
		}
	},
	["forever/alliance/50-60/04-western-plaguelands"] = {
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 10840,
				["goal_quest"] = 5402,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 10840,
				["goal_quest"] = 5402,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 10840,
				["goal_quest"] = 5403,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 10840,
				["goal_quest"] = 5403,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_object"] = 175926,
				["goal_quest"] = 5058,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_object"] = 175926,
				["goal_quest"] = 5058,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_object"] = 175925,
				["goal_quest"] = 5059,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_object"] = 175925,
				["goal_quest"] = 5059,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_object"] = 175924,
				["goal_quest"] = 5060,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_object"] = 175924,
				["goal_quest"] = 5060,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_item"] = 12738,
				["goal_oi"] = 1,
				["goal_quest"] = 5059,
				["goal_t"] = "collect"
			},
			["to"] = {
				["f"] = "e",
				["faction"] = "Alliance",
				["goal_item"] = 12738,
				["goal_t"] = "collect",
				["map"] = 1422,
				["x"] = 47.7,
				["y"] = 49.9
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_item"] = 12739,
				["goal_oi"] = 1,
				["goal_quest"] = 5060,
				["goal_t"] = "collect"
			},
			["to"] = {
				["f"] = "e",
				["faction"] = "Alliance",
				["goal_item"] = 12739,
				["goal_t"] = "collect",
				["map"] = 1422,
				["x"] = 48.2,
				["y"] = 49.7
			}
		}
	},
	["forever/horde/50-60/01-un-goro-crater"] = {
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 10839,
				["goal_quest"] = 5405,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 10839,
				["goal_quest"] = 5405,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 11039,
				["goal_optional"] = true,
				["goal_quest"] = 5510,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 11039,
				["goal_optional"] = true,
				["goal_quest"] = 5510,
				["goal_t"] = "turnin"
			}
		}
	},
	["forever/horde/50-60/02-felwood"] = {
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 10840,
				["goal_optional"] = true,
				["goal_quest"] = 5402,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 10840,
				["goal_optional"] = true,
				["goal_quest"] = 5402,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 10840,
				["goal_optional"] = true,
				["goal_quest"] = 5403,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 10840,
				["goal_optional"] = true,
				["goal_quest"] = 5403,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 10839,
				["goal_optional"] = true,
				["goal_quest"] = 5407,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 10839,
				["goal_optional"] = true,
				["goal_quest"] = 5407,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 10839,
				["goal_optional"] = true,
				["goal_quest"] = 5408,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 10839,
				["goal_optional"] = true,
				["goal_quest"] = 5408,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_object"] = 175926,
				["goal_quest"] = 5058,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_object"] = 175926,
				["goal_quest"] = 5058,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_object"] = 175925,
				["goal_quest"] = 5059,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_object"] = 175925,
				["goal_quest"] = 5059,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_object"] = 175924,
				["goal_quest"] = 5060,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_object"] = 175924,
				["goal_quest"] = 5060,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_item"] = 12738,
				["goal_oi"] = 1,
				["goal_quest"] = 5059,
				["goal_t"] = "collect"
			},
			["to"] = {
				["f"] = "e",
				["faction"] = "Horde",
				["goal_item"] = 12738,
				["goal_t"] = "collect",
				["map"] = 1422,
				["x"] = 47.7,
				["y"] = 49.9
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_item"] = 12739,
				["goal_oi"] = 1,
				["goal_quest"] = 5060,
				["goal_t"] = "collect"
			},
			["to"] = {
				["f"] = "e",
				["faction"] = "Horde",
				["goal_item"] = 12739,
				["goal_t"] = "collect",
				["map"] = 1422,
				["x"] = 48.1,
				["y"] = 49.7
			}
		}
	},
	["forever/reputation/argent-dawn"] = {
		{
			["from"] = {
				["goal_npc"] = 10840,
				["goal_quest"] = 5401,
				["goal_t"] = "turnin",
				["stepOnly"] = {
					["factions"] = { "Alliance" }
				}
			},
			["to"] = {
				["goal_direct"] = true,
				["goal_npc"] = 10840,
				["goal_quest"] = 5401,
				["goal_t"] = "turnin",
				["stepOnly"] = {
					["factions"] = { "Alliance" }
				}
			}
		},
		{
			["from"] = {
				["goal_npc"] = 10839,
				["goal_quest"] = 5405,
				["goal_t"] = "turnin",
				["stepOnly"] = {
					["factions"] = { "Horde" }
				}
			},
			["to"] = {
				["goal_direct"] = true,
				["goal_npc"] = 10839,
				["goal_quest"] = 5405,
				["goal_t"] = "turnin",
				["stepOnly"] = {
					["factions"] = { "Horde" }
				}
			}
		}
	},
	["forever/alliance/30-40/01-hillsbrad-foothills"] = {
		{
			["from"] = {
				["faction"] = "Alliance",
				["goalOnly"] = {
					["races"] = { "Dwarf", "Gnome", "NightElf", "Skyborne" }
				},
				["goal_npc"] = 2695,
				["goal_quest"] = 637,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 637 }
					}
				}
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 2695,
				["goal_quest"] = 637,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 637 }
					}
				}
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goalOnly"] = {
					["races"] = { "Skyborne" }
				},
				["goal_npc"] = 2784,
				["goal_quest"] = 683,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 683 }
					}
				}
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 2784,
				["goal_quest"] = 683,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 683 }
					}
				}
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_item"] = 279386,
				["goal_optional"] = true,
				["goal_quest"] = 98059,
				["goal_t"] = "use"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_item"] = 279386,
				["goal_optional"] = true,
				["goal_quest"] = 98059,
				["goal_t"] = "use"
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 1244,
				["goal_optional"] = true,
				["goal_quest"] = 98283,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 98283 }
					}
				}
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 1244,
				["goal_quest"] = 98283,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["k"] = "complete",
						["q"] = 98283
					}
				}
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_item"] = 280331,
				["goal_oi"] = 1,
				["goal_optional"] = true,
				["goal_quest"] = 98283,
				["goal_t"] = "collect",
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 98283 }
					}
				}
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_item"] = 280331,
				["goal_oi"] = 1,
				["goal_quest"] = 98283,
				["goal_t"] = "collect",
				["stepWhen"] = {
					{
						["item"] = 280330,
						["k"] = "has",
						["n"] = 1
					}
				}
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_count"] = 10,
				["goal_item"] = 3720,
				["goal_oi"] = 4,
				["goal_optional"] = true,
				["goal_quest"] = 565,
				["goal_t"] = "collect",
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 565 }
					}
				}
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_count"] = 10,
				["goal_item"] = 3720,
				["goal_oi"] = 4,
				["goal_optional"] = true,
				["goal_quest"] = 565,
				["goal_t"] = "collect",
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 565 }
					}
				}
			}
		}
	},
	["forever/horde/02-the-barrens"] = {
		{
			["from"] = {
				["faction"] = "Horde",
				["goalOnly"] = {
					["races"] = { "Tauren" }
				},
				["goal_count"] = 1,
				["goal_item"] = 15885,
				["goal_oi"] = 1,
				["goal_quest"] = 30,
				["goal_t"] = "collect",
				["stepOnly"] = {
					["classes"] = { "DRUID" }
				}
			},
			["to"] = {
				["faction"] = "Horde",
				["goalOnly"] = {
					["races"] = { "Tauren", "Skyborne" }
				},
				["goal_count"] = 1,
				["goal_item"] = 15885,
				["goal_oi"] = 1,
				["goal_quest"] = 30,
				["goal_t"] = "collect",
				["stepOnly"] = {
					["classes"] = { "DRUID" },
					["races"] = { "Tauren", "Skyborne" }
				},
				["stepWhen"] = {
					{
						["k"] = "complete",
						["q"] = 30
					}
				}
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goalOnly"] = {
					["races"] = { "Tauren" }
				},
				["goal_npc"] = 11802,
				["goal_quest"] = 30,
				["goal_t"] = "turnin",
				["stepOnly"] = {
					["classes"] = { "DRUID" }
				}
			},
			["to"] = {
				["faction"] = "Horde",
				["goalOnly"] = {
					["races"] = { "Tauren", "Skyborne" }
				},
				["goal_npc"] = 11802,
				["goal_quest"] = 30,
				["goal_t"] = "turnin",
				["stepOnly"] = {
					["classes"] = { "DRUID" },
					["races"] = { "Tauren", "Skyborne" }
				},
				["stepWhen"] = {
					{
						["k"] = "complete",
						["q"] = 30
					}
				}
			}
		},

		{ ["from"] = {
				["faction"] = "Horde",
				["goalOnly"] = {
					["races"] = { "Tauren" }
				},
				["goal_count"] = 1,
				["goal_item"] = 15885,
				["goal_oi"] = 1,
				["goal_quest"] = 30,
				["goal_t"] = "collect",
				["stepOnly"] = {
					["classes"] = { "DRUID" },
					["races"] = { "Tauren" }
				},
				["stepWhen"] = {
					{
						["k"] = "complete",
						["q"] = 30
					}
				}
			}, ["to"] = {
				["faction"] = "Horde",
				["goalOnly"] = {
					["races"] = { "Tauren", "Skyborne" }
				},
				["goal_count"] = 1,
				["goal_item"] = 15885,
				["goal_oi"] = 1,
				["goal_quest"] = 30,
				["goal_t"] = "collect",
				["stepOnly"] = {
					["classes"] = { "DRUID" },
					["races"] = { "Tauren", "Skyborne" }
				},
				["stepWhen"] = {
					{
						["k"] = "complete",
						["q"] = 30
					}
				}
			} },
		{ ["from"] = {
				["faction"] = "Horde",
				["goalOnly"] = {
					["races"] = { "Tauren" }
				},
				["goal_npc"] = 11802,
				["goal_quest"] = 30,
				["goal_t"] = "turnin",
				["stepOnly"] = {
					["classes"] = { "DRUID" },
					["races"] = { "Tauren" }
				},
				["stepWhen"] = {
					{
						["k"] = "complete",
						["q"] = 30
					}
				}
			}, ["to"] = {
				["faction"] = "Horde",
				["goalOnly"] = {
					["races"] = { "Tauren", "Skyborne" }
				},
				["goal_npc"] = 11802,
				["goal_quest"] = 30,
				["goal_t"] = "turnin",
				["stepOnly"] = {
					["classes"] = { "DRUID" },
					["races"] = { "Tauren", "Skyborne" }
				},
				["stepWhen"] = {
					{
						["k"] = "complete",
						["q"] = 30
					}
				}
			} },
	},
	["forever/horde/03-silverpine-forest"] = {
		{
			["from"] = {
				["f"] = "e",
				["faction"] = "Horde",
				["goal_item"] = 15882,
				["goal_t"] = "collect",
				["map"] = 1421,
				["stepOnly"] = {
					["classes"] = { "DRUID" },
					["races"] = { "Tauren" }
				},
				["x"] = 29.56,
				["y"] = 29.2
			},
			["to"] = {
				["f"] = "e",
				["faction"] = "Horde",
				["goal_item"] = 15882,
				["goal_t"] = "collect",
				["map"] = 1421,
				["stepOnly"] = {
					["classes"] = { "DRUID" },
					["races"] = { "Tauren" }
				},
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 30 }
					}
				},
				["x"] = 29.56,
				["y"] = 29.2
			}
		}
	},
	["forever/alliance/04-redridge-mountains"] = {
		{
			["from"] = {
				["f"] = "e",
				["faction"] = "Alliance",
				["goal_count"] = 1,
				["goal_item"] = 15882,
				["goal_t"] = "collect",
				["map"] = 1436,
				["stepOnly"] = {
					["classes"] = { "DRUID" },
					["races"] = { "NightElf", "Skyborne" }
				},
				["x"] = 17.94,
				["y"] = 33.18
			},
			["to"] = {
				["f"] = "e",
				["faction"] = "Alliance",
				["goal_count"] = 1,
				["goal_item"] = 15882,
				["goal_t"] = "collect",
				["map"] = 1436,
				["stepOnly"] = {
					["classes"] = { "DRUID" },
					["races"] = { "NightElf", "Skyborne" }
				},
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 272 }
					}
				},
				["x"] = 17.94,
				["y"] = 33.18
			}
		}
	},
	["forever/alliance/03-darkshore-return"] = {
		{
			["from"] = {
				["f"] = "e",
				["faction"] = "Alliance",
				["goalOnly"] = {
					["classes"] = { "DRUID" },
					["races"] = { "NightElf", "Skyborne" }
				},
				["goal_count"] = 1,
				["goal_item"] = 15883,
				["goal_t"] = "collect",
				["map"] = 1439,
				["x"] = 48.87,
				["y"] = 11.32
			},
			["to"] = {
				["f"] = "e",
				["faction"] = "Alliance",
				["goal_count"] = 1,
				["goal_item"] = 15883,
				["goal_t"] = "collect",
				["map"] = 1439,
				["stepOnly"] = {
					["classes"] = { "DRUID" },
					["races"] = { "NightElf", "Skyborne" }
				},
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 272 }
					}
				},
				["x"] = 48.87,
				["y"] = 11.32
			}
		}
	},
	["forever/alliance/03-darkshore"] = {
		{
			["from"] = {
				["faction"] = "Alliance",
				["goalOnly"] = {
					["races"] = { "Dwarf", "Gnome", "Human", "Skyborne" }
				},
				["goal_item"] = 12242,
				["goal_oi"] = 1,
				["goal_quest"] = 3524,
				["goal_t"] = "collect"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_item"] = 12242,
				["goal_oi"] = 1,
				["goal_quest"] = 3524,
				["goal_t"] = "collect"
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goalOnly"] = {
					["races"] = { "Dwarf", "Gnome", "Human", "Skyborne" }
				},
				["goal_count"] = 1,
				["goal_item"] = 12289,
				["goal_oi"] = 1,
				["goal_quest"] = 4681,
				["goal_t"] = "collect"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_count"] = 1,
				["goal_item"] = 12289,
				["goal_oi"] = 1,
				["goal_quest"] = 4681,
				["goal_t"] = "collect"
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goalOnly"] = {
					["races"] = { "Dwarf", "Gnome", "Human", "Skyborne" }
				},
				["goal_npc"] = 10219,
				["goal_quest"] = 3524,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 10219,
				["goal_quest"] = 3524,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goalOnly"] = {
					["races"] = { "Dwarf", "Gnome", "Human", "Skyborne" }
				},
				["goal_npc"] = 10219,
				["goal_quest"] = 4681,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 10219,
				["goal_quest"] = 4681,
				["goal_t"] = "turnin"
			}
		}
	},
	["forever/horde/30-40/05-arathi-highlands"] = {
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 2792,
				["goal_quest"] = 702,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["k"] = "group",
						["q"] = 679
					}
				}
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_npc"] = 2792,
				["goal_quest"] = 702,
				["goal_t"] = "turnin"
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 2706,
				["goal_quest"] = 847,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["k"] = "group",
						["q"] = 679
					}
				}
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_npc"] = 2706,
				["goal_quest"] = 847,
				["goal_t"] = "turnin"
			}
		}
	}
}

-- Reviewed 0.4.0.1 bag gates: exact identities only; retain individual marks, never step skips.
local bagGateTransitions = {
	["forever/alliance/human/01-elwynn-forest"] = {
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_object"] = 562131,
				["goal_optional"] = true,
				["goal_quest"] = 91736,
				["goal_t"] = "turnin",
				["races"] = { "Human" }
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_object"] = 562131,
				["goal_optional"] = true,
				["goal_quest"] = 91736,
				["goal_t"] = "turnin",
				["races"] = { "Human" },
				["stepWhen"] = {
					{
						["item"] = 4536,
						["k"] = "has",
						["n"] = 4
					},
					{
						["k"] = "turnedin",
						["neg"] = true,
						["q"] = 91738
					}
				}
			}
		},
		{
			["from"] = {
				["f"] = "e",
				["faction"] = "Alliance",
				["goal_count"] = 1,
				["goal_item"] = 247824,
				["goal_t"] = "collect",
				["map"] = 1429,
				["races"] = { "Human" },
				["x"] = 24.6,
				["y"] = 58
			},
			["to"] = {
				["f"] = "e",
				["faction"] = "Alliance",
				["goal_count"] = 1,
				["goal_item"] = 247824,
				["goal_t"] = "collect",
				["map"] = 1429,
				["races"] = { "Human" },
				["stepWhen"] = {
					{
						["item"] = 4536,
						["k"] = "has",
						["n"] = 4
					},
					{
						["k"] = "turnedin",
						["neg"] = true,
						["q"] = 91738
					}
				},
				["x"] = 24.6,
				["y"] = 58
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 955,
				["goal_quest"] = 91738,
				["goal_t"] = "turnin",
				["races"] = { "Human" }
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 955,
				["goal_quest"] = 91738,
				["goal_t"] = "turnin",
				["races"] = { "Human" },
				["stepWhen"] = {
					{
						["item"] = 247824,
						["k"] = "has",
						["n"] = 1
					}
				}
			}
		}
	},
	["forever/alliance/06-wetlands"] = {
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_minLevel"] = 25,
				["goal_npc"] = 2097,
				["goal_quest"] = 472,
				["goal_t"] = "accept"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_minLevel"] = 25,
				["goal_npc"] = 2097,
				["goal_quest"] = 472,
				["goal_t"] = "accept",
				["stepWhen"] = {
					{
						["k"] = "turnedin",
						["neg"] = true,
						["q"] = 304
					}
				}
			}
		}
	},
	["forever/alliance/40-50/04-tanaris"] = {
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_npc"] = 7408,
				["goal_quest"] = 1878,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 7408,
				["goal_quest"] = 1878,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["item"] = 8483,
						["k"] = "has",
						["n"] = 5
					}
				}
			}
		}
	},
	["forever/alliance/50-60/04-western-plaguelands"] = {
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 10840,
				["goal_quest"] = 5402,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 10840,
				["goal_quest"] = 5402,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["item"] = 12840,
						["k"] = "has",
						["n"] = 20
					}
				}
			}
		},
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 10840,
				["goal_quest"] = 5403,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 10840,
				["goal_quest"] = 5403,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["item"] = 12841,
						["k"] = "has",
						["n"] = 10
					}
				}
			}
		}
	},
	["forever/alliance/50-60/06-silithus"] = {
		{
			["from"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 11556,
				["goal_quest"] = 8469,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Alliance",
				["goal_direct"] = true,
				["goal_npc"] = 11556,
				["goal_quest"] = 8469,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["item"] = 21383,
						["k"] = "has",
						["n"] = 5
					}
				}
			}
		}
	},
	["forever/horde/50-60/03-winterspring"] = {
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 7775,
				["goal_quest"] = 4041,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 3909 }
					},
					{
						["item"] = 11243,
						["k"] = "has",
						["n"] = 1,
						["neg"] = true
					}
				}
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 7775,
				["goal_quest"] = 4041,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["item"] = 11242,
						["k"] = "has",
						["n"] = 1
					},
					{
						["k"] = "onquest",
						["q"] = { 3909 }
					},
					{
						["item"] = 11243,
						["k"] = "has",
						["n"] = 1,
						["neg"] = true
					}
				}
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_count"] = 1,
				["goal_item"] = 11243,
				["goal_oi"] = 1,
				["goal_quest"] = 3909,
				["goal_t"] = "collect",
				["stepWhen"] = {
					{
						["k"] = "onquest",
						["q"] = { 3909 }
					},
					{
						["item"] = 11243,
						["k"] = "has",
						["n"] = 1,
						["neg"] = true
					}
				}
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_count"] = 1,
				["goal_item"] = 11243,
				["goal_oi"] = 1,
				["goal_quest"] = 3909,
				["goal_t"] = "collect",
				["stepWhen"] = {
					{
						["item"] = 11242,
						["k"] = "has",
						["n"] = 1
					},
					{
						["k"] = "onquest",
						["q"] = { 3909 }
					},
					{
						["item"] = 11243,
						["k"] = "has",
						["n"] = 1,
						["neg"] = true
					}
				}
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_npc"] = 9087,
				["goal_quest"] = 3804,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 9087,
				["goal_quest"] = 3804,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["item"] = 11040,
						["k"] = "has",
						["n"] = 10
					}
				}
			}
		}
	},
	["forever/horde/50-60/06-silithus"] = {
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_object"] = 142071,
				["goal_quest"] = 2741,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_object"] = 142071,
				["goal_quest"] = 2741,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["item"] = 8564,
						["k"] = "has",
						["n"] = 1
					}
				}
			}
		}
	},
	["forever/horde/50-60/07-felwood"] = {
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 9529,
				["goal_optional"] = true,
				["goal_quest"] = 5887,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["k"] = "available",
						["minLevel"] = 48,
						["pre"] = { 4102 },
						["q"] = 5887
					}
				}
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 9529,
				["goal_optional"] = true,
				["goal_quest"] = 5887,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["item"] = 11515,
						["k"] = "has",
						["n"] = 6
					},
					{
						["k"] = "available",
						["minLevel"] = 48,
						["pre"] = { 4102 },
						["q"] = 5887
					}
				}
			}
		},
		{
			["from"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 11556,
				["goal_quest"] = 8469,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["faction"] = "Horde",
				["goal_direct"] = true,
				["goal_npc"] = 11556,
				["goal_quest"] = 8469,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["item"] = 21383,
						["k"] = "has",
						["n"] = 5
					}
				}
			}
		}
	},
	["forever/class/warrior/whirlwind-weapon"] = {
		{
			["from"] = {
				["classes"] = { "WARRIOR" },
				["goal_direct"] = true,
				["goal_object"] = 89931,
				["goal_quest"] = 1714,
				["goal_t"] = "turnin"
			},
			["to"] = {
				["classes"] = { "WARRIOR" },
				["goal_direct"] = true,
				["goal_object"] = 89931,
				["goal_quest"] = 1714,
				["goal_t"] = "turnin",
				["stepWhen"] = {
					{
						["item"] = 4479,
						["k"] = "has",
						["n"] = 8
					},
					{
						["item"] = 4480,
						["k"] = "has",
						["n"] = 8
					},
					{
						["item"] = 4481,
						["k"] = "has",
						["n"] = 8
					}
				}
			}
		},
		{
			["from"] = {
				["classes"] = { "WARRIOR" },
				["goal_item"] = 6851,
				["goal_oi"] = 3,
				["goal_quest"] = 1712,
				["goal_t"] = "collect"
			},
			["to"] = {
				["classes"] = { "WARRIOR" },
				["goal_item"] = 6851,
				["goal_oi"] = 3,
				["goal_quest"] = 1712,
				["goal_t"] = "collect",
				["stepWhen"] = {
					{
						["item"] = 4479,
						["k"] = "has",
						["n"] = 8
					},
					{
						["item"] = 4480,
						["k"] = "has",
						["n"] = 8
					},
					{
						["item"] = 4481,
						["k"] = "has",
						["n"] = 8
					}
				}
			}
		}
	}
}
for id, transitions in pairs(bagGateTransitions) do
	local list = ns.ProgressMigrations[id] or {}
	ns.ProgressMigrations[id] = list
	for _, transition in ipairs(transitions) do list[#list + 1] = transition end
end

-- Reviewed Riverglades entry guards and vendor-coordinate corrections.
-- Complete step rows distinguish the two Stonard visits; individual marks only.
local rivergladesTransitions = { ["forever/alliance/40-50/03-feralas"] = { { ["from"] = { ["f"] = "e", ["faction"] = "Alliance", ["goal_t"] = "goto", ["map"] = 1413, ["x"] = 49.5, ["y"] = 78.4 }, ["to"] = { ["f"] = "e", ["faction"] = "Alliance", ["goal_t"] = "goto", ["map"] = 1413, ["stepWhen"] = { { ["area"] = 16651, ["k"] = "zone", ["name"] = "Shen'dralas", ["neg"] = true }, { ["area"] = 405, ["k"] = "zone", ["name"] = "Desolace", ["neg"] = true }, { ["area"] = 357, ["k"] = "zone", ["name"] = "Feralas", ["neg"] = true } }, ["x"] = 49.5, ["y"] = 78.4 } }, { ["from"] = { ["f"] = "e", ["faction"] = "Alliance", ["goal_t"] = "goto", ["map"] = 1444, ["x"] = 89.5, ["y"] = 45.9 }, ["to"] = { ["f"] = "e", ["faction"] = "Alliance", ["goal_t"] = "goto", ["map"] = 1444, ["stepWhen"] = { { ["area"] = 17, ["k"] = "zone", ["name"] = "The Barrens" } }, ["x"] = 89.5, ["y"] = 45.9 } }, { ["from"] = { ["f"] = "e", ["faction"] = "Alliance", ["goal_node"] = 31, ["goal_npc"] = 4319, ["goal_t"] = "getfp", ["map"] = 1444, ["x"] = 89.5, ["y"] = 45.85, ["z"] = -40.1 }, ["to"] = { ["f"] = "e", ["faction"] = "Alliance", ["goal_node"] = 31, ["goal_npc"] = 4319, ["goal_t"] = "getfp", ["map"] = 1444, ["stepWhen"] = { { ["area"] = 17, ["k"] = "zone", ["name"] = "The Barrens" } }, ["x"] = 89.5, ["y"] = 45.85, ["z"] = -40.1 } } }, ["forever/horde/40-50/02-feralas"] = { { ["from"] = { ["f"] = "e", ["faction"] = "Horde", ["goal_t"] = "goto", ["map"] = 1435, ["x"] = 46.1, ["y"] = 54.7 }, ["to"] = { ["f"] = "e", ["faction"] = "Horde", ["goal_t"] = "goto", ["map"] = 1435, ["stepWhen"] = { { ["area"] = 8, ["k"] = "zone", ["name"] = "Swamp of Sorrows" } }, ["x"] = 46.1, ["y"] = 54.7 }, ["fromStep"] = { "{8:string:f8:string:e14:string:faction12:string:Horde13:string:goal_t11:string:goto10:string:map11:number:14358:string:x11:number:46.18:string:y11:number:54.7}" }, ["toStep"] = { "{8:string:f8:string:e14:string:faction12:string:Horde13:string:goal_t11:string:goto10:string:map11:number:143515:string:stepWhen{8:number:1{11:string:area8:number:88:string:k11:string:zone11:string:name23:string:Swamp of Sorrows}}8:string:x11:number:46.18:string:y11:number:54.7}" } }, { ["from"] = { ["f"] = "e", ["faction"] = "Horde", ["goal_t"] = "goto", ["map"] = 1435, ["x"] = 46.1, ["y"] = 54.7 }, ["to"] = { ["f"] = "e", ["faction"] = "Horde", ["goal_t"] = "goto", ["map"] = 1435, ["stepWhen"] = { { ["area"] = 8, ["k"] = "zone", ["name"] = "Swamp of Sorrows" } }, ["x"] = 46.1, ["y"] = 54.7 }, ["fromStep"] = { "{8:string:f8:string:e14:string:faction12:string:Horde13:string:goal_t11:string:goto10:string:map11:number:14358:string:x11:number:46.18:string:y11:number:54.7}", "{14:string:faction12:string:Horde16:string:goal_node9:number:2013:string:goal_t10:string:fly15:string:location15:string:Grom'gol}" }, ["toStep"] = { "{8:string:f8:string:e14:string:faction12:string:Horde13:string:goal_t11:string:goto10:string:map11:number:143515:string:stepWhen{8:number:1{11:string:area8:number:88:string:k11:string:zone11:string:name23:string:Swamp of Sorrows}}8:string:x11:number:46.18:string:y11:number:54.7}", "{14:string:faction12:string:Horde16:string:goal_node9:number:2013:string:goal_t10:string:fly15:string:location15:string:Grom'gol15:string:stepWhen{8:number:1{11:string:area8:number:88:string:k11:string:zone11:string:name23:string:Swamp of Sorrows}}}" } }, { ["from"] = { ["faction"] = "Horde", ["goal_node"] = 20, ["goal_t"] = "fly", ["location"] = "Grom'gol" }, ["to"] = { ["faction"] = "Horde", ["goal_node"] = 20, ["goal_t"] = "fly", ["location"] = "Grom'gol", ["stepWhen"] = { { ["area"] = 8, ["k"] = "zone", ["name"] = "Swamp of Sorrows" } } } } }, ["forever/reputation/steamwheedle-cartel"] = { { ["from"] = { ["goal_item"] = 276200, ["goal_npc"] = 255897, ["goal_optional"] = true, ["goal_t"] = "buy", ["map"] = 2548, ["x"] = 77.25, ["y"] = 52.99 }, ["to"] = { ["goal_item"] = 276200, ["goal_npc"] = 255897, ["goal_optional"] = true, ["goal_t"] = "buy", ["map"] = 2548, ["x"] = 77.1, ["y"] = 52.9 } }, { ["from"] = { ["goal_item"] = 276201, ["goal_npc"] = 255897, ["goal_optional"] = true, ["goal_t"] = "buy", ["map"] = 2548, ["x"] = 77.23, ["y"] = 52.9 }, ["to"] = { ["goal_item"] = 276201, ["goal_npc"] = 255897, ["goal_optional"] = true, ["goal_t"] = "buy", ["map"] = 2548, ["x"] = 77.1, ["y"] = 52.9 } }, { ["from"] = { ["goal_item"] = 276202, ["goal_npc"] = 255897, ["goal_optional"] = true, ["goal_t"] = "buy", ["map"] = 2548, ["x"] = 77.23, ["y"] = 52.9 }, ["to"] = { ["goal_item"] = 276202, ["goal_npc"] = 255897, ["goal_optional"] = true, ["goal_t"] = "buy", ["map"] = 2548, ["x"] = 77.1, ["y"] = 52.9 } }, { ["from"] = { ["goal_item"] = 276203, ["goal_npc"] = 255897, ["goal_optional"] = true, ["goal_t"] = "buy", ["map"] = 2548, ["x"] = 77.23, ["y"] = 52.9 }, ["to"] = { ["goal_item"] = 276203, ["goal_npc"] = 255897, ["goal_optional"] = true, ["goal_t"] = "buy", ["map"] = 2548, ["x"] = 77.1, ["y"] = 52.9 } }, { ["from"] = { ["goal_item"] = 276204, ["goal_npc"] = 255897, ["goal_optional"] = true, ["goal_t"] = "buy", ["map"] = 2548, ["x"] = 77.23, ["y"] = 52.9 }, ["to"] = { ["goal_item"] = 276204, ["goal_npc"] = 255897, ["goal_optional"] = true, ["goal_t"] = "buy", ["map"] = 2548, ["x"] = 77.1, ["y"] = 52.9 } }, { ["from"] = { ["goal_item"] = 276199, ["goal_npc"] = 255897, ["goal_optional"] = true, ["goal_t"] = "buy", ["map"] = 2548, ["x"] = 77.23, ["y"] = 52.9 }, ["to"] = { ["goal_item"] = 276199, ["goal_npc"] = 255897, ["goal_optional"] = true, ["goal_t"] = "buy", ["map"] = 2548, ["x"] = 77.1, ["y"] = 52.9 } } } }
for id, transitions in pairs(rivergladesTransitions) do
 local list = ns.ProgressMigrations[id] or {}
 ns.ProgressMigrations[id] = list
 for _, transition in ipairs(transitions) do list[#list + 1] = transition end
end

-- The Horn payment is completed directly at the same object. Keep the
-- saved view and hand-in ticks only for these exact old/new step shapes.
ns.ProgressMigrations["forever/class/rogue/the-horn-of-xelthos"] = {{
	from = { classes = { "ROGUE" }, goal_t = "turnin", goal_quest = 78307, goal_object = 410369 },
	to = { classes = { "ROGUE" }, goal_t = "turnin", goal_quest = 78307, goal_object = 410369, goal_direct = true },
	keepStep = true,
	fromStep = {
		"{14:string:classes{8:number:112:string:ROGUE}18:string:goal_object13:number:41036917:string:goal_quest12:number:7826113:string:goal_t13:string:turnin}",
		"{14:string:classes{8:number:112:string:ROGUE}18:string:goal_object13:number:41036917:string:goal_quest12:number:7830713:string:goal_t13:string:accept}",
		"{14:string:classes{8:number:112:string:ROGUE}18:string:goal_object13:number:41036917:string:goal_quest12:number:7830713:string:goal_t13:string:turnin}"
	},
	toStep = {
		"{14:string:classes{8:number:112:string:ROGUE}18:string:goal_object13:number:41036917:string:goal_quest12:number:7826113:string:goal_t13:string:turnin}",
		"{14:string:classes{8:number:112:string:ROGUE}18:string:goal_direct12:boolean:true18:string:goal_object13:number:41036917:string:goal_quest12:number:7830713:string:goal_t13:string:turnin}"
	},
}}

-- The same three actions now wait for the randomly dropped fragment.
-- Match the whole old and new step before moving a pin or an individual mark.
local fragmentBefore = {
	"{14:string:faction15:string:Alliance20:string:goal_minLevel9:number:4515:string:goal_npc11:number:736317:string:goal_quest11:number:350113:string:goal_t13:string:accept}",
	"{14:string:faction15:string:Alliance16:string:goal_item12:number:1059314:string:goal_oi8:number:117:string:goal_quest11:number:350113:string:goal_t14:string:collect}",
	"{14:string:faction15:string:Alliance15:string:goal_npc11:number:736317:string:goal_quest11:number:350113:string:goal_t13:string:turnin}"
}
local fragmentAfter = {
	"{14:string:faction15:string:Alliance20:string:goal_minLevel9:number:4515:string:goal_npc11:number:736317:string:goal_quest11:number:350113:string:goal_t13:string:accept15:string:stepWhen{8:number:1{11:string:item12:number:105938:string:k10:string:has8:string:n8:number:1}}}",
	"{14:string:faction15:string:Alliance16:string:goal_item12:number:1059314:string:goal_oi8:number:117:string:goal_quest11:number:350113:string:goal_t14:string:collect15:string:stepWhen{8:number:1{11:string:item12:number:105938:string:k10:string:has8:string:n8:number:1}}}",
	"{14:string:faction15:string:Alliance15:string:goal_npc11:number:736317:string:goal_quest11:number:350113:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{11:string:item12:number:105938:string:k10:string:has8:string:n8:number:1}}}"
}
local fragmentPairs = {}
for i, before in ipairs({
    { faction = "Alliance", goal_t = "accept", goal_quest = 3501, goal_npc = 7363, goal_minLevel = 45 },
    { faction = "Alliance", goal_t = "collect", goal_quest = 3501, goal_item = 10593, goal_oi = 1 },
    { faction = "Alliance", goal_t = "turnin", goal_quest = 3501, goal_npc = 7363 },
}) do
    local after = { stepWhen = { { k = "has", item = 10593, n = 1 } } }
    for key, value in pairs(before) do after[key] = value end
    fragmentPairs[i] = { from = before, to = after, keepStep = true, fromStep = fragmentBefore, toStep = fragmentAfter }
end
ns.ProgressMigrations["forever/alliance/50-60/01-burning-steppes"] = fragmentPairs

-- The reviewed 0.6.5-r2 → r3 edits. Match full objective identities on every
-- changed row, and compare every unaffected row, before moving user decisions.
-- A fresh arrival or use action starts open. A changed predicate is read live.
local r3Keys = {
	"{14:string:classes{8:number:112:string:DRUID}13:string:goal_t11:string:goto10:string:map11:number:141215:string:stepOnly{15:string:factions{8:number:112:string:Horde}12:string:races{8:number:115:string:Skyborne}}8:string:x11:number:34.38:string:y11:number:25.8}",
	"{14:string:classes{8:number:112:string:DRUID}13:string:goal_t11:string:goto10:string:map11:number:141215:string:stepOnly{15:string:factions{8:number:112:string:Horde}12:string:races{8:number:115:string:Skyborne}}15:string:stepWhen{8:number:1{11:string:area12:number:165938:string:k11:string:zone11:string:name19:string:Zephras Isle10:string:neg12:boolean:true}8:number:2{8:string:k15:string:turnedin10:string:neg12:boolean:true8:string:q12:number:94638}}8:string:x11:number:34.38:string:y11:number:25.8}",
	"{14:string:classes{8:number:112:string:DRUID}13:string:goal_t11:string:goto10:string:map11:number:252115:string:stepOnly{15:string:factions{8:number:112:string:Horde}12:string:races{8:number:115:string:Skyborne}}15:string:stepWhen{8:number:1{11:string:area12:number:165938:string:k11:string:zone11:string:name19:string:Zephras Isle}8:number:2{8:string:k14:string:onquest10:string:neg12:boolean:true8:string:q{8:number:112:number:94911}}8:number:3{8:string:k15:string:turnedin10:string:neg12:boolean:true8:string:q12:number:94911}}8:string:x11:number:57.98:string:y11:number:80.8}",
	"{14:string:faction15:string:Alliance17:string:goal_count8:number:816:string:goal_item13:number:27938514:string:goal_oi8:number:117:string:goal_quest12:number:9807213:string:goal_t14:string:collect}",
	"{14:string:faction15:string:Alliance17:string:goal_count8:number:116:string:goal_item13:number:28033014:string:goal_oi8:number:220:string:goal_optional12:boolean:true17:string:goal_quest12:number:9828313:string:goal_t14:string:collect}",
	"{14:string:faction15:string:Alliance17:string:goal_count9:number:1016:string:goal_item13:number:28010314:string:goal_oi8:number:117:string:goal_quest12:number:9824513:string:goal_t14:string:collect}",
	"{14:string:faction15:string:Alliance17:string:goal_count8:number:116:string:goal_item13:number:28033114:string:goal_oi8:number:117:string:goal_quest12:number:9828313:string:goal_t14:string:collect15:string:stepWhen{8:number:1{11:string:item13:number:2803308:string:k10:string:has8:string:n8:number:1}}}",
	"{14:string:faction15:string:Alliance17:string:goal_count8:number:116:string:goal_item13:number:28033114:string:goal_oi8:number:117:string:goal_quest12:number:9828313:string:goal_t14:string:collect15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:98283}}8:number:2{8:string:k12:string:group8:string:q12:number:98283}}}",
	"{14:string:faction15:string:Alliance16:string:goal_item13:number:28033114:string:goal_oi8:number:217:string:goal_quest12:number:9828313:string:goal_t10:string:use15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:98283}}8:number:2{8:string:k12:string:group8:string:q12:number:98283}8:number:3{11:string:item13:number:2803308:string:k10:string:has8:string:n8:number:110:string:neg12:boolean:true}}}",
	"{14:string:faction15:string:Alliance17:string:goal_count8:number:116:string:goal_item13:number:28033014:string:goal_oi8:number:217:string:goal_quest12:number:9828313:string:goal_t14:string:collect15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:98283}}8:number:2{8:string:k12:string:group8:string:q12:number:98283}8:number:3{11:string:item13:number:2803308:string:k10:string:has8:string:n8:number:110:string:neg12:boolean:true}}}",
	"{14:string:faction15:string:Alliance20:string:goal_minLevel9:number:3615:string:goal_npc13:number:25915817:string:goal_quest12:number:9496113:string:goal_t13:string:accept}",
	"{14:string:faction15:string:Alliance20:string:goal_minLevel9:number:3615:string:goal_npc13:number:25683117:string:goal_quest12:number:9564213:string:goal_t13:string:accept}",
	"{14:string:faction15:string:Alliance20:string:goal_minLevel9:number:3615:string:goal_npc13:number:25683117:string:goal_quest12:number:9564313:string:goal_t13:string:accept}",
	"{14:string:faction15:string:Alliance20:string:goal_minLevel9:number:3615:string:goal_npc13:number:25869717:string:goal_quest12:number:9482913:string:goal_t13:string:accept}",
	"{14:string:faction15:string:Alliance13:string:goal_t11:string:goto10:string:map11:number:25488:string:x9:number:508:string:y9:number:46}",
	"{14:string:faction15:string:Alliance15:string:goal_npc13:number:25683117:string:goal_quest12:number:9564213:string:goal_t13:string:turnin}",
	"{14:string:faction15:string:Alliance15:string:goal_npc13:number:25683117:string:goal_quest12:number:9564313:string:goal_t13:string:turnin}",
	"{14:string:faction12:string:Horde17:string:goal_count8:number:116:string:goal_item11:number:391314:string:goal_oi8:number:117:string:goal_quest10:number:59213:string:goal_t14:string:collect15:string:stepWhen{8:number:1{8:string:k12:string:group8:string:q10:number:591}}}",
	"{14:string:faction12:string:Horde16:string:goal_item11:number:391214:string:goal_oi8:number:117:string:goal_quest10:number:59213:string:goal_t10:string:use15:string:stepWhen{8:number:1{8:string:k12:string:group8:string:q10:number:591}}}",
	"{14:string:faction15:string:Alliance16:string:goal_item13:number:28033014:string:goal_oi8:number:220:string:goal_optional12:boolean:true17:string:goal_quest12:number:9828313:string:goal_t14:string:collect}",
	"{14:string:faction15:string:Alliance16:string:goal_item13:number:28033114:string:goal_oi8:number:117:string:goal_quest12:number:9828313:string:goal_t14:string:collect15:string:stepWhen{8:number:1{11:string:item13:number:2803308:string:k10:string:has8:string:n8:number:1}}}",
}
local r3Transitions = {
	["forever/class/druid/bear-form"] = {
		{ count=22, insert=18, added={3}, changes={
			[14] = { old={1}, new={2}, to={"14:1"}, refreshWhen=true }
		} }
	},
	["forever/alliance/30-40/01-hillsbrad-foothills"] = {
		{ count=72, insert=11, added={9,10}, changes={
			[7] = { old={4,5,6}, new={4,6}, to={"7:1", "11:2", "7:2"} },
			[10] = { old={7}, new={8}, to={"10:1"}, refreshWhen=true }
		} },
		{ count=61, insert=12, added={9,10}, changes={
			[8] = { old={4,20,6}, new={4,6}, to={"8:1", "12:2", "8:2"} },
			[11] = { old={21}, new={8}, to={"11:1"}, refreshWhen=true }
		} }
	},
	["forever/alliance/40-50/01b-riverglades"] = {
		{ count=115, insert=0, added={}, changes={
			[40] = { old={11,12,13,14}, new={11,15,12,13,14}, to={"40:1", "40:3", "40:4", "40:5"} },
			[42] = { old={16,17}, new={15,16,17}, to={"42:2", "42:3"} }
		} },
		{ count=115, insert=0, added={}, changes={
			[41] = { old={11,12,13,14}, new={11,15,12,13,14}, to={"41:1", "41:3", "41:4", "41:5"} },
			[43] = { old={16,17}, new={15,16,17}, to={"43:2", "43:3"} }
		} }
	},
	["forever/horde/40-50/06-azshara"] = {
		{ count=63, insert=0, added={}, changes={
			[16] = { old={18,19}, new={19}, to={"16:1", "16:1"} }
		} },
		{ count=62, insert=0, added={}, changes={
			[20] = { old={18,19}, new={19}, to={"20:1", "20:1"} }
		} }
	},
}
local function sameRow(row, expected, dictionary)
	if not row or #row ~= #expected then return false end
	for i, value in ipairs(expected) do
		if row[i] ~= (dictionary and dictionary[value] or value) then return false end
	end
	return true
end

function ns.Revision3Progress(id, old, new)
	for _, rule in ipairs(r3Transitions[id] or {}) do
		local add = rule.insert
		local ok = #old == rule.count and #new == #old + (add > 0 and 1 or 0)
		if ok and add > 0 then ok = sameRow(new[add], rule.added, r3Keys) end
		local steps, goals, refresh = {}, {}, {}
		if ok then
			for s, row in ipairs(old) do
				local n = (add > 0 and s >= add) and s + 1 or s
				local edit = rule.changes[s]
				if edit then
					ok = sameRow(row, edit.old, r3Keys) and sameRow(new[n], edit.new, r3Keys)
				else
					ok = sameRow(new[n], row)
				end
				if not ok then break end
				steps[s] = n
				if edit and edit.refreshWhen then refresh[s] = true end
				for i in ipairs(row) do
					goals[s .. ":" .. i] = edit and edit.to[i] or n .. ":" .. i
				end
			end
			if ok then return steps, goals, refresh end
		end
	end
end

-- Reviewed 0.6.5-r3 to 0.6.6 transitions. Keys are generated by Engine.progressKeys.
local maintenanceKeys = {
	"{15:string:goal_npc13:number:24836618:string:goal_preAll{8:number:112:number:917708:number:212:number:91923}17:string:goal_quest12:number:9576613:string:goal_t13:string:accept15:string:stepWhen{8:number:1{8:string:k15:string:turnedin8:string:q12:number:91923}}}",
	"{15:string:goal_npc13:number:24836617:string:goal_quest12:number:9048713:string:goal_t13:string:turnin}",
	"{15:string:goal_npc13:number:24836717:string:goal_quest12:number:9175413:string:goal_t13:string:turnin}",
	"{15:string:goal_npc13:number:24836717:string:goal_quest12:number:9175513:string:goal_t13:string:turnin}",
	"{15:string:goal_npc13:number:24836718:string:goal_preAll{8:number:112:number:917548:number:212:number:91755}17:string:goal_quest12:number:9177013:string:goal_t13:string:accept}",
	"{17:string:goal_quest12:number:9177013:string:goal_t15:string:complete}",
	"{15:string:goal_npc13:number:24836617:string:goal_quest12:number:9177013:string:goal_t13:string:turnin}",
	"{15:string:goal_npc13:number:24836615:string:goal_pre{8:number:112:number:91770}17:string:goal_quest12:number:9576613:string:goal_t13:string:accept}",
	"{17:string:goal_count8:number:115:string:goal_npc13:number:25271114:string:goal_oi8:number:217:string:goal_quest12:number:9601813:string:goal_t11:string:kill16:string:stepLabel29:string:western-pylon-repaired15:string:stepWhen{8:number:1{8:string:k11:string:done12:string:label29:string:western-pylon-approach}}}",
	"{16:string:goal_item13:number:27188214:string:goal_oi8:number:217:string:goal_quest12:number:9601813:string:goal_t10:string:use16:string:stepLabel29:string:western-pylon-repaired}",
	"{17:string:goal_count8:number:115:string:goal_npc13:number:25271114:string:goal_oi8:number:317:string:goal_quest12:number:9601813:string:goal_t11:string:kill}",
	"{16:string:goal_item13:number:27188214:string:goal_oi8:number:317:string:goal_quest12:number:9601813:string:goal_t10:string:use}",
	"{17:string:goal_count9:number:4416:string:goal_item11:number:232113:string:goal_t10:string:buy}",
	"{17:string:goal_count9:number:9016:string:goal_item11:number:429113:string:goal_t10:string:buy}",
	"{17:string:goal_count9:number:4416:string:goal_item11:number:626013:string:goal_t10:string:buy}",
	"{17:string:goal_count9:number:8016:string:goal_item11:number:834313:string:goal_t10:string:buy}",
	"{17:string:goal_count10:number:10816:string:goal_item11:number:429113:string:goal_t10:string:buy}",
	"{17:string:goal_count9:number:7416:string:goal_item11:number:834313:string:goal_t10:string:buy}",
	"{17:string:goal_count10:number:90016:string:goal_item11:number:433813:string:goal_t14:string:collect}",
	"{17:string:goal_count10:number:91516:string:goal_item11:number:433813:string:goal_t14:string:collect}",
	"{17:string:goal_count9:number:6016:string:goal_item11:number:433921:string:goal_skillLine10:number:19717:string:goal_spell11:number:386513:string:goal_t12:string:craft}",
	"{16:string:goal_item11:number:999821:string:goal_skillLine10:number:19717:string:goal_spell12:number:1204813:string:goal_t12:string:craft22:string:goal_untilSkill10:number:197}",
	"{17:string:goal_count9:number:7216:string:goal_item11:number:433921:string:goal_skillLine10:number:19717:string:goal_spell11:number:386513:string:goal_t12:string:craft}",
	"{16:string:goal_item11:number:999821:string:goal_skillLine10:number:19717:string:goal_spell12:number:1204813:string:goal_t12:string:craft22:string:goal_untilSkill10:number:200}",
	"{21:string:goal_skillLine10:number:19717:string:goal_spell12:number:1207213:string:goal_t12:string:learn}",
	"{15:string:goalOnly{15:string:factions{8:number:115:string:Alliance}}15:string:goal_npc12:number:1105221:string:goal_skillLine10:number:19717:string:goal_spell12:number:1207213:string:goal_t12:string:learn10:string:map11:number:14458:string:x12:number:66.168:string:y12:number:51.758:string:z11:number:17.3}",
	"{15:string:goalOnly{15:string:factions{8:number:112:string:Horde}}15:string:goal_npc11:number:239921:string:goal_skillLine10:number:19717:string:goal_spell12:number:1207213:string:goal_t12:string:learn10:string:map11:number:14248:string:x12:number:63.598:string:y12:number:20.788:string:z9:number:57}",
	"{20:string:goal_optional12:boolean:true16:string:goal_rank8:number:419:string:goal_rankMax10:number:30021:string:goal_skillLine10:number:19713:string:goal_t12:string:train12:string:skill16:string:Tailoring}",
	"{17:string:goal_count10:number:12016:string:goal_item11:number:433921:string:goal_skillLine10:number:19717:string:goal_spell11:number:386513:string:goal_t12:string:craft}",
	"{16:string:goal_item12:number:1002421:string:goal_skillLine10:number:19717:string:goal_spell12:number:1207213:string:goal_t12:string:craft22:string:goal_untilSkill10:number:225}",
	"{17:string:goal_level10:number:22521:string:goal_skillLine10:number:19713:string:goal_t12:string:skill12:string:skill16:string:Tailoring}",
	"{17:string:goal_count10:number:11116:string:goal_item11:number:433921:string:goal_skillLine10:number:19717:string:goal_spell11:number:386513:string:goal_t12:string:craft}",
	"{14:string:faction15:string:Alliance15:string:goal_npc13:number:25755817:string:goal_quest12:number:9489213:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:94892}}}}",
	"{14:string:faction15:string:Alliance16:string:goal_item13:number:26642820:string:goal_minLevel9:number:3615:string:goal_pre{8:number:112:number:94892}17:string:goal_quest12:number:9489313:string:goal_t13:string:accept15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:94892}}}}",
	"{14:string:faction15:string:Alliance20:string:goal_minLevel9:number:3615:string:goal_npc13:number:25755815:string:goal_pre{8:number:112:number:94892}17:string:goal_quest12:number:9489313:string:goal_t13:string:accept15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:94892}}}}",
	"{17:string:goal_count8:number:115:string:goal_npc13:number:25271114:string:goal_oi8:number:217:string:goal_quest12:number:9601813:string:goal_t11:string:kill}",
	"{16:string:goal_item13:number:27188214:string:goal_oi8:number:217:string:goal_quest12:number:9601813:string:goal_t10:string:use}",
	-- 0.7.0 stored the same whole-quest action on both sides of the cave waypoint.
	"{14:string:classes{8:number:114:string:WARRIOR8:number:212:string:ROGUE8:number:313:string:PRIEST8:number:411:string:MAGE8:number:514:string:WARLOCK}14:string:faction15:string:Alliance17:string:goal_quest10:number:28713:string:goal_t15:string:complete12:string:races{8:number:112:string:Gnome}}",
	"{14:string:classes{8:number:114:string:WARRIOR8:number:212:string:ROGUE8:number:313:string:PRIEST8:number:411:string:MAGE8:number:514:string:WARLOCK}8:string:f8:string:e14:string:faction15:string:Alliance13:string:goal_t11:string:goto10:string:map11:number:142612:string:races{8:number:112:string:Gnome}8:string:x11:number:22.88:string:y11:number:52.1}",
	"{14:string:classes{8:number:114:string:WARRIOR8:number:212:string:ROGUE8:number:313:string:PRIEST8:number:411:string:MAGE8:number:514:string:WARLOCK}14:string:faction15:string:Alliance17:string:goal_count8:number:515:string:goal_npc11:number:112314:string:goal_oi8:number:117:string:goal_quest10:number:28713:string:goal_t11:string:kill12:string:races{8:number:112:string:Gnome}}",
	"{14:string:classes{8:number:114:string:WARRIOR8:number:212:string:ROGUE8:number:313:string:PRIEST8:number:411:string:MAGE8:number:514:string:WARLOCK}14:string:faction15:string:Alliance14:string:goal_oi8:number:217:string:goal_quest10:number:28713:string:goal_t15:string:complete12:string:races{8:number:112:string:Gnome}}",
	"{14:string:classes{8:number:114:string:WARRIOR8:number:214:string:PALADIN8:number:313:string:HUNTER8:number:412:string:ROGUE8:number:513:string:PRIEST8:number:613:string:SHAMAN}14:string:faction15:string:Alliance17:string:goal_quest10:number:28713:string:goal_t15:string:complete12:string:races{8:number:112:string:Dwarf}}",
	"{14:string:classes{8:number:114:string:WARRIOR8:number:214:string:PALADIN8:number:313:string:HUNTER8:number:412:string:ROGUE8:number:513:string:PRIEST8:number:613:string:SHAMAN}8:string:f8:string:e14:string:faction15:string:Alliance13:string:goal_t11:string:goto10:string:map11:number:142612:string:races{8:number:112:string:Dwarf}8:string:x11:number:22.88:string:y11:number:52.1}",
	"{14:string:classes{8:number:114:string:WARRIOR8:number:214:string:PALADIN8:number:313:string:HUNTER8:number:412:string:ROGUE8:number:513:string:PRIEST8:number:613:string:SHAMAN}14:string:faction15:string:Alliance17:string:goal_count8:number:515:string:goal_npc11:number:112314:string:goal_oi8:number:117:string:goal_quest10:number:28713:string:goal_t11:string:kill12:string:races{8:number:112:string:Dwarf}}",
	"{14:string:classes{8:number:114:string:WARRIOR8:number:214:string:PALADIN8:number:313:string:HUNTER8:number:412:string:ROGUE8:number:513:string:PRIEST8:number:613:string:SHAMAN}14:string:faction15:string:Alliance14:string:goal_oi8:number:217:string:goal_quest10:number:28713:string:goal_t15:string:complete12:string:races{8:number:112:string:Dwarf}}",
	-- Legacy farming steps counted with the quest log before the inventory fix.
	"{14:string:faction15:string:Alliance17:string:goal_count9:number:1016:string:goal_item12:number:2040414:string:goal_oi8:number:117:string:goal_quest11:number:831813:string:goal_t14:string:collect}",
	"{14:string:faction15:string:Alliance17:string:goal_count8:number:816:string:goal_item12:number:2037814:string:goal_oi8:number:117:string:goal_quest11:number:828413:string:goal_t14:string:collect}",
	"{14:string:faction15:string:Alliance17:string:goal_count9:number:2016:string:goal_item12:number:2040414:string:goal_oi8:number:120:string:goal_optional12:boolean:true17:string:goal_quest11:number:831813:string:goal_t14:string:collect}",
	"{8:string:f8:string:e14:string:faction15:string:Alliance17:string:goal_count9:number:2016:string:goal_item12:number:2040420:string:goal_optional12:boolean:true13:string:goal_t14:string:collect10:string:map11:number:14518:string:x12:number:28.388:string:y12:number:30.99}",
	"{14:string:faction12:string:Horde17:string:goal_count8:number:516:string:goal_item11:number:848314:string:goal_oi8:number:117:string:goal_quest11:number:170713:string:goal_t14:string:collect}",
	"{14:string:faction12:string:Horde17:string:goal_count9:number:1016:string:goal_item11:number:848314:string:goal_oi8:number:117:string:goal_quest11:number:170713:string:goal_t14:string:collect}",
	"{14:string:faction12:string:Horde15:string:goal_npc11:number:561614:string:goal_oi8:number:217:string:goal_quest11:number:169013:string:goal_t11:string:kill}",
	"{14:string:faction12:string:Horde17:string:goal_count9:number:1015:string:goal_npc11:number:561814:string:goal_oi8:number:117:string:goal_quest11:number:169013:string:goal_t11:string:kill}",
	"{8:string:f8:string:e14:string:faction12:string:Horde17:string:goal_count9:number:1016:string:goal_item11:number:848313:string:goal_t14:string:collect10:string:map11:number:14468:string:x12:number:59.018:string:y12:number:23.42}",
}
local maintenance = {
	["forever/alliance/50-60/06-silithus"] = {
		{ count = 93, insert = 0, added = {}, changed = {
			[23] = { old = { 46, 47, 48 }, new = { 46, 47, 49 } },
		} },
	},
	["forever/horde/40-50/02-feralas"] = {
		{ count = 49, insert = 0, added = {}, changed = {
			[24] = { old = { 50, 51, 52, 53 }, new = { 50, 54, 52, 53 } },
		} },
	},
	["forever/alliance/gnome/01-dun-morogh"] = {
		{ count = 79, insert = 0, added = {}, changed = {
			[39] = { old = { 38, 39, 38 }, new = { 40, 39, 41 } },
		} },
	},
	["forever/alliance/dwarf/01-dun-morogh"] = {
		{ count = 87, insert = 0, added = {}, changed = {
			[40] = { old = { 42, 43, 42 }, new = { 44, 43, 45 } },
		} },
	},
	["forever/40-50/shendralas"] = {
		{ count = 33, insert = 0, added = {  }, changed = {
			[19] = { new = { 10 }, old = { 9 }, refresh = true },
			[21] = { new = { 12 }, old = { 11 } },
		} },
		{ count = 29, insert = 0, added = {  }, changed = {
			[17] = { new = { 37 }, old = { 36 } },
			[18] = { new = { 12 }, old = { 11 } },
		} },
	},
	["forever/50-60/mount-hyjal"] = {
		{ count = 160, insert = 19, added = { 1 }, changed = {
			[17] = { moved = { [7] = "19:1" }, new = { 2, 3, 4, 5, 6, 7 }, old = { 2, 3, 4, 5, 6, 7, 8 } },
		} },
	},
	["forever/alliance/40-50/01b-riverglades"] = {
		{ count = 115, insert = 0, added = {  }, changed = {
			[104] = { new = { 33, 35 }, old = { 33, 34 } },
		} },
	},
	["forever/professions/tailoring"] = {
		{ count = 36, insert = 0, added = {  }, changed = {
			[16] = { new = { 13, 17, 15, 18 }, old = { 13, 14, 15, 16 } },
			[19] = { new = { 20 }, old = { 19 } },
			[23] = { new = { 23, 24 }, old = { 21, 22 } },
			[24] = { factionRecipe = true, new = { 26, 27, 28 }, old = { 25 } },
			[25] = { new = { 32, 30, 31 }, old = { 29, 30, 31 } },
		} },
	},
}

-- Reconstruct the published r3 rows only for a recognized candidate.
-- Every changed row is matched in full. Unchanged rows must still agree with
-- the character's snapshot. The r2 -> r3 bridge handles skipped releases.
function ns.MaintenanceProgress(id, old, new)
    for _, rule in ipairs(maintenance[id] or {}) do
        local insert = rule.insert
        local ok = #new == rule.count + (insert > 0 and 1 or 0)
        if ok and insert > 0 then ok = sameRow(new[insert], rule.added, maintenanceKeys) end
        if ok then
            local prior, steps, goals, refresh = {}, {}, {}, {}
            local direct = #old == rule.count
            for s = 1, rule.count do
                local n = s + (insert > 0 and s >= insert and 1 or 0)
                local edit = rule.changed[s]
                local row = new[n]
                if edit then
                    if not sameRow(row, edit.new, maintenanceKeys) then ok = false; break end
                    row = {}
                    for i, key in ipairs(edit.old) do row[i] = maintenanceKeys[key] end
                    if edit.refresh then refresh[s] = true end
                end
                prior[s], steps[s] = row, n
                if direct and not sameRow(old[s], row) then direct = false end
                for i in ipairs(row) do
                    local slot = n .. ":" .. i
                    if edit and edit.moved and edit.moved[i] then slot = edit.moved[i] end
                    if edit and edit.factionRecipe then
                        slot = n .. (ns.Compat.GetPlayerFaction() == "Horde" and ":2" or ":1")
                    end
                    goals[s .. ":" .. i] = slot
                end
            end
            if ok and direct then return steps, goals, refresh end
            if ok then
                local prevSteps, prevGoals, prevRefresh = ns.Revision3Progress(id, old, prior)
                if prevSteps then
                    local joinedSteps, joinedGoals, joinedRefresh = {}, {}, {}
                    for s, mid in pairs(prevSteps) do
                        joinedSteps[s] = steps[mid]
                        if prevRefresh[s] or refresh[mid] then joinedRefresh[s] = true end
                    end
                    for from, mid in pairs(prevGoals) do joinedGoals[from] = goals[mid] end
                    return joinedSteps, joinedGoals, joinedRefresh
                end
            end
        end
    end
end

do

-- Exact goal identities changed by the 0.4.4 group hand-in changes.
-- Indexed by guide so a similar objective on another route cannot match.
local changes = {
	["forever/50-60/mount-hyjal"] = {
		["{15:string:goal_npc13:number:24451117:string:goal_quest12:number:9244613:string:goal_t13:string:turnin15:string:stepOnly{15:string:factions{8:number:112:string:Horde}}15:string:stepWhen{8:number:1{8:string:k15:string:complete8:string:q12:number:92446}8:number:2{8:string:k14:string:onquest8:string:q{8:number:112:number:92446}}}}"] = { "{15:string:goal_npc13:number:24451117:string:goal_quest12:number:9244613:string:goal_t13:string:turnin15:string:stepOnly{15:string:factions{8:number:112:string:Horde}}15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:92446}}}}" },
		["{15:string:goal_npc13:number:24836617:string:goal_quest12:number:9295913:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k15:string:complete8:string:q12:number:92959}8:number:2{8:string:k14:string:onquest8:string:q{8:number:112:number:92959}}}}"] = { "{15:string:goal_npc13:number:24836617:string:goal_quest12:number:9295913:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:92959}}}}" },
		["{15:string:goal_npc13:number:26558617:string:goal_quest12:number:9192313:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k15:string:complete8:string:q12:number:91923}8:number:2{8:string:k14:string:onquest8:string:q{8:number:112:number:91923}}}}"] = { "{15:string:goal_npc13:number:26558617:string:goal_quest12:number:9192313:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:91923}}}}" },
	},
	["forever/alliance/40-50/01b-riverglades"] = {
		["{14:string:faction15:string:Alliance15:string:goal_npc13:number:25935217:string:goal_quest12:number:9598613:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k15:string:complete8:string:q12:number:95986}8:number:2{8:string:k14:string:onquest8:string:q{8:number:112:number:95986}}}}"] = { "{14:string:faction15:string:Alliance15:string:goal_npc13:number:25935217:string:goal_quest12:number:9598613:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:95986}}}}" },
		["{14:string:faction15:string:Alliance15:string:goal_npc13:number:25935317:string:goal_quest12:number:9467913:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k15:string:complete8:string:q12:number:94679}8:number:2{8:string:k14:string:onquest8:string:q{8:number:112:number:94679}}}}"] = { "{14:string:faction15:string:Alliance15:string:goal_npc13:number:25935317:string:goal_quest12:number:9467913:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:94679}}}}" },
		["{14:string:faction15:string:Alliance15:string:goal_npc13:number:25985917:string:goal_quest12:number:9599113:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k15:string:complete8:string:q12:number:95991}8:number:2{8:string:k14:string:onquest8:string:q{8:number:112:number:95991}}}}"] = { "{14:string:faction15:string:Alliance15:string:goal_npc13:number:25985917:string:goal_quest12:number:9599113:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:95991}}}}" },
		["{14:string:faction15:string:Alliance15:string:goal_npc13:number:26008017:string:goal_quest12:number:9591213:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k15:string:complete8:string:q12:number:95912}8:number:2{8:string:k14:string:onquest8:string:q{8:number:112:number:95912}}}}"] = { "{14:string:faction15:string:Alliance15:string:goal_npc13:number:26008017:string:goal_quest12:number:9591213:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:95912}}}}" },
	},
	["forever/alliance/50-60/01-burning-steppes"] = {
		["{14:string:faction15:string:Alliance15:string:goal_npc11:number:887917:string:goal_quest11:number:370113:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k15:string:complete8:string:q11:number:3701}8:number:2{8:string:k14:string:onquest8:string:q{8:number:111:number:3701}}}}"] = { "{14:string:faction15:string:Alliance15:string:goal_npc11:number:887917:string:goal_quest11:number:370113:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:111:number:3701}}}}" },
	},
	["forever/horde/40-50/01b-riverglades"] = {
		["{14:string:faction12:string:Horde15:string:goal_npc13:number:25803117:string:goal_quest12:number:9453313:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k15:string:complete8:string:q12:number:94533}8:number:2{8:string:k14:string:onquest8:string:q{8:number:112:number:94533}}}}"] = { "{14:string:faction12:string:Horde15:string:goal_npc13:number:25803117:string:goal_quest12:number:9453313:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:94533}}}}" },
		["{14:string:faction12:string:Horde15:string:goal_npc13:number:25803117:string:goal_quest12:number:9588213:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k15:string:complete8:string:q12:number:95882}8:number:2{8:string:k14:string:onquest8:string:q{8:number:112:number:95882}}}}"] = { "{14:string:faction12:string:Horde15:string:goal_npc13:number:25803117:string:goal_quest12:number:9588213:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:95882}}}}" },
		["{14:string:faction12:string:Horde15:string:goal_npc13:number:25803117:string:goal_quest12:number:9610513:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k15:string:complete8:string:q12:number:96105}8:number:2{8:string:k14:string:onquest8:string:q{8:number:112:number:96105}}}}"] = { "{14:string:faction12:string:Horde15:string:goal_npc13:number:25803117:string:goal_quest12:number:9610513:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:96105}}}}" },
		["{14:string:faction12:string:Horde15:string:goal_npc13:number:26319017:string:goal_quest12:number:9599213:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k15:string:complete8:string:q12:number:95992}8:number:2{8:string:k14:string:onquest8:string:q{8:number:112:number:95992}}}}"] = { "{14:string:faction12:string:Horde15:string:goal_npc13:number:26319017:string:goal_quest12:number:9599213:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:112:number:95992}}}}" },
	},
	["forever/horde/40-50/06-azshara"] = {
		["{14:string:faction12:string:Horde15:string:goal_npc11:number:777617:string:goal_quest11:number:306213:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k15:string:complete8:string:q11:number:3062}8:number:2{8:string:k14:string:onquest8:string:q{8:number:111:number:3062}}}}"] = { "{14:string:faction12:string:Horde15:string:goal_npc11:number:777617:string:goal_quest11:number:306213:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:111:number:3062}}}}" },
	},
	["forever/horde/50-60/06-silithus"] = {
		["{14:string:faction12:string:Horde15:string:goal_npc12:number:1518217:string:goal_quest11:number:828313:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k15:string:complete8:string:q11:number:8283}8:number:2{8:string:k14:string:onquest8:string:q{8:number:111:number:8283}}}}"] = { "{14:string:faction12:string:Horde15:string:goal_npc12:number:1518217:string:goal_quest11:number:828313:string:goal_t13:string:turnin15:string:stepWhen{8:number:1{8:string:k14:string:onquest8:string:q{8:number:111:number:8283}}}}" },
	},
}

local previous = ns.MaintenanceProgress
function ns.MaintenanceProgress(id, old, new, fallback)
	local edits = changes[id]
	if not edits then return previous(id, old, new) end
	local prior, updated = {}, {}
	local direct = #old == #new
	for s, row in ipairs(new) do
		local before = row
		for i, key in ipairs(row) do
			local edit = edits[key]
			if edit and not (old[s] and old[s][i] == key) then
				if before == row then before = { unpack(row) } end
				before[i], updated[s] = edit[1], true
			end
		end
		prior[s] = before
		if direct and not sameRow(old[s], before) then direct = false end
	end
	if not next(updated) then return previous(id, old, new) end
	local steps, goals, refresh
	if direct then
		steps, goals, refresh = {}, {}, {}
		for s, row in ipairs(old) do
			steps[s] = s
			for i = 1, #row do
				local slot = s .. ":" .. i
				goals[slot] = slot
			end
		end
	else
		-- The prior representation has no new hand-in signature left to
		-- replace. Older saves can use the normal r2/r3 and route migrations.
		steps, goals, refresh = previous(id, old, prior)
		if not steps and fallback then steps, goals, refresh = fallback(old, prior, id) end
	end
	if steps then
		refresh = refresh or {}
		for s, target in pairs(steps) do
			if updated[target] then refresh[s] = true end
		end
		return steps, goals, refresh
	end
end
end
