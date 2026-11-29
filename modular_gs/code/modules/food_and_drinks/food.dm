//GS foods, either ported or ours

// /obj/item/food/gbburrito
// 	name = "\improper GATO Gas Giant Burrito"
// 	icon = 'modular_gs/icons/obj/food/food.dmi'
// 	icon_state = "gbburrito"
// 	desc = "More than three pounds of beans, meat, and cheese wrapped in a greasy tortilla. It's piping hot."
// 	trash = null
// 	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/flatulose = 4, /datum/reagent/consumable/sodiumchloride = 0.5)
// 	filling_color = "#74291b"
// 	tastes = list("refried beans","grease" = 1)
// 	foodtype = MEAT

/obj/item/food/burger/greaseburger
	name = "greaseburger"
	desc = "Better hope you've got extra-wide veins."
	icon = 'modular_gs/icons/obj/food/burgerbread.dmi'
	icon_state = "greaseburger"
	food_reagents = list(
		/datum/reagent/consumable/nutriment = 25,
		/datum/reagent/consumable/nutriment/protein = 20,
		/datum/reagent/consumable/nutriment/fat/oil/corn = 5,
		/datum/reagent/consumable/nutriment/fat/oil = 5,
		/datum/reagent/consumable/nutriment/fat = 5,
	)
	w_class = WEIGHT_CLASS_NORMAL
	bite_consumption = 7
	max_volume = 100
	tastes = list("clogged arteries" = 4, "type twenty diabetes" = 10)
	foodtypes = GRAIN | MEAT | DAIRY
	venue_value = FOOD_PRICE_EXOTIC
	crafting_complexity = FOOD_COMPLEXITY_5
	custom_materials = list(/datum/material/meat = MEATSLAB_MATERIAL_AMOUNT * 2)
