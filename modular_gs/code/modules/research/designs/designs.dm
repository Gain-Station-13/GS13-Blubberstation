/datum/design/weightanalyzer
	name = "Weight Analyzer"
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = SMALL_MATERIAL_AMOUNT * 5,
		/datum/material/glass = SMALL_MATERIAL_AMOUNT * 0.5
		)
	build_path = /obj/item/portable_weight_scanner
	category = list(
		RND_CATEGORY_TOOLS + RND_SUBCATEGORY_TOOLS_MISC
	)

/datum/design/borg_weight_analyzer
	name = "Borg Weight Analyzer"
	build_type = MECHFAB
	build_path = /obj/item/borg/upgrade/weight_analyzer
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT,
		/datum/material/glass = HALF_SHEET_MATERIAL_AMOUNT
		)
	construction_time = 100
	category = list(
		RND_CATEGORY_MECHFAB_CYBORG_MODULES + RND_SUBCATEGORY_MECHFAB_CYBORG_MODULES_ALL
	)

/datum/design/borg_feeding_tube
	name = "Borg Feeding Tube"
	build_type = MECHFAB
	build_path = /obj/item/borg/upgrade/feeding_tube
	materials = list(
		/datum/material/iron = SHEET_MATERIAL_AMOUNT * 0.4,
		/datum/material/glass = SHEET_MATERIAL_AMOUNT * 0.3
		)
	construction_time = 100
	category = list(
		RND_CATEGORY_MECHFAB_CYBORG_MODULES + RND_SUBCATEGORY_MECHFAB_CYBORG_MODULES_ALL
	)

/datum/design/board/heft_scale
	name = "Machine Design (HEF-T Scale Board)"
	desc = "The circuit board for a HEF-T Scale."
	build_path = /obj/item/circuitboard/machine/heft_scale
	category = list(
		RND_CATEGORY_MACHINE + RND_SUBCATEGORY_MACHINE_SERVICE
	)

/datum/design/board/snow_taxi
	name = /obj/item/circuitboard/computer/snow_taxi::name
	desc = "Used to build the Snow Taxi control console."
	build_path = /obj/item/circuitboard/computer/snow_taxi
	build_type = IMPRINTER
	category = list(
		RND_CATEGORY_COMPUTER + RND_SUBCATEGORY_COMPUTER_ENGINEERING
	)
	departmental_flags = DEPARTMENT_BITFLAG_ENGINEERING

/datum/design/board/inflation_pump
	name = "Compressor Pump Board"
	desc = "Used to build a compressor pump."
	build_path = /obj/item/circuitboard/machine/inflation_pump
	category = list(
		RND_CATEGORY_MACHINE + RND_SUBCATEGORY_MACHINE_ATMOS
	)
	departmental_flags = DEPARTMENT_BITFLAG_SCIENCE | DEPARTMENT_BITFLAG_ENGINEERING
