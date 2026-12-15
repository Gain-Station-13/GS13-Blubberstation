/datum/crafting_recipe/mobility_scooter
	name = "Mobility Scooter"
	tool_behaviors = list(TOOL_WRENCH)
	result = /obj/vehicle/ridden/wheelchair/mobility_scooter
	reqs = list(
		/obj/item/stack/sheet/iron = 6,
		/obj/item/stack/rods = 10,
		/obj/item/stock_parts/servo = 2,
	)
	time = 10 SECONDS
	category = CAT_EQUIPMENT
