/obj/item/clothing/suit/taur_blanket
	name = "taur blanket"
	desc = "A taur blanket. Or, if you don't have taur parts, a long skirt."

	greyscale_colors = "#3a3c45"			// normal skirt color

	icon = 'icons/map_icons/clothing/suit/_suit.dmi'
	icon_state = "/obj/item/clothing/suit/taur_blanket"
	worn_icon = 'modular_gs/icons/mob/clothing/suits/taur_blanket_worn_paw.dmi'
	post_init_icon_state = "long_skirt"


	greyscale_config 				= /datum/greyscale_config/taur_blanket
	greyscale_config_worn 			= /datum/greyscale_config/long_skirt/worn
	greyscale_config_worn_taur_paw 	= /datum/greyscale_config/taur_blanket/worn/taur/paw
	greyscale_config_worn_taur_hoof = /datum/greyscale_config/taur_blanket/worn/taur/hoof

	flags_1 = IS_PLAYER_COLORABLE_1

/datum/greyscale_config/taur_blanket
	name = "Taur Blanket"
	icon_file = 'modular_gs/icons/mob/clothing/suits/taur_blanket.dmi'
	json_config = 'modular_gs/code/datums/greyscale/json_configs/taur_blanket.json'

/datum/greyscale_config/taur_blanket/worn/taur/paw
	name = "Taur Blanket (Worn)"
	icon_file = 'modular_gs/icons/mob/clothing/suits/taur_blanket_worn_paw.dmi'

/datum/greyscale_config/taur_blanket/worn/taur/hoof
	name = "Taur Blanket (Worn)"
	icon_file = 'modular_gs/icons/mob/clothing/suits/taur_blanket_worn_hoof.dmi'
