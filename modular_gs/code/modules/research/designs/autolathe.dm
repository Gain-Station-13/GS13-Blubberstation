/datum/design/small_cup
	name = "Small Gulp Cup"
	build_type = AUTOLATHE
	materials = list(/datum/material/plastic = SHEET_MATERIAL_AMOUNT * 0.2)
	build_path = /obj/item/reagent_containers/cup/paper_cup/small
	category = list("initial","Dinnerware")

/datum/design/medium_cup
	name = "Medium Gulp Cup"
	build_type = AUTOLATHE
	materials = list(/datum/material/plastic = SHEET_MATERIAL_AMOUNT * 0.4)
	build_path = /obj/item/reagent_containers/cup/paper_cup/medium
	category = list("initial","Dinnerware")

/datum/design/big_cup
	name = "Big Gulp Cup"
	build_type = AUTOLATHE
	materials = list(/datum/material/plastic = SHEET_MATERIAL_AMOUNT * 0.6)
	build_path = /obj/item/reagent_containers/cup/paper_cup/big
	category = list("initial","Dinnerware")

/datum/design/extra_big_cup
	name = "Extra Big Gulp Cup"
	build_type = AUTOLATHE
	materials = list(/datum/material/plastic = SHEET_MATERIAL_AMOUNT * 0.8)
	build_path = /obj/item/reagent_containers/cup/paper_cup/extra_big
	category = list("initial","Dinnerware")

/datum/design/super_extra_big_cup
	name = "Super Extra Big Gulp Cup"
	build_type = AUTOLATHE
	materials = list(/datum/material/plastic = SHEET_MATERIAL_AMOUNT)
	build_path = /obj/item/reagent_containers/cup/paper_cup/super_extra_big
	category = list("initial","Dinnerware")

/datum/design/handpump
	name = /obj/item/handpump::name
	build_type = AUTOLATHE | AWAY_LATHE
	materials = /obj/item/handpump::custom_materials
	build_path = /obj/item/handpump
	category = list(
		RND_CATEGORY_EQUIPMENT + RND_SUBCATEGORY_EQUIPMENT_MISC
	)
