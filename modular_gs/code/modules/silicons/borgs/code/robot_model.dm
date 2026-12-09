/obj/item/robot_model/medical/Initialize(mapload)
	. = ..()
	// MEDICAL
	borg_skins |= list(
		"GATO" = list(
		SKIN_ICON_STATE = CYBORG_ICON_STATE_MED_GATO,
		SKIN_ICON = CYBORG_ICON_ALL_GATO,
		GATOBORG_HAT_OFFSET
		),
	)

/obj/item/robot_model/engineering/Initialize(mapload)
	. = ..()
	// ENGINEERING
	borg_skins |= list(
		"GATO" = list(
		SKIN_ICON_STATE = CYBORG_ICON_STATE_ENG_GATO,
		SKIN_ICON = CYBORG_ICON_ALL_GATO,
		GATOBORG_HAT_OFFSET
		),
	)

/obj/item/robot_model/security/Initialize(mapload)
	. = ..()
	// SECURITY
	borg_skins |= list(
		"GATO" = list(
		SKIN_ICON_STATE = CYBORG_ICON_STATE_SEC_GATO,
		SKIN_ICON = CYBORG_ICON_ALL_GATO,
		GATOBORG_HAT_OFFSET
		),
	)

/obj/item/robot_model/peacekeeper/Initialize(mapload)
	. = ..()
	// PEACEKEEPER
	borg_skins |= list(
		"GATO" = list(
		SKIN_ICON_STATE = CYBORG_ICON_STATE_PK_GATO,
		SKIN_ICON = CYBORG_ICON_ALL_GATO,
		GATOBORG_HAT_OFFSET
		),
	)

/obj/item/robot_model/service/Initialize(mapload)
	. = ..()
	// SERVICE
	borg_skins |= list(
		"GATO" = list(
		SKIN_ICON_STATE = CYBORG_ICON_STATE_SERV_GATO,
		SKIN_ICON = CYBORG_ICON_ALL_GATO,
		GATOBORG_HAT_OFFSET
		),
	)
	borg_skins |= list(
		"GATO Busty" = list(
		SKIN_ICON_STATE = CYBORG_ICON_STATE_BUSSERV_GATO,
		SKIN_ICON = CYBORG_ICON_ALL_GATO,
		GATOBORG_HAT_OFFSET
		),
	)

/obj/item/robot_model/miner/Initialize(mapload)
	. = ..()
	// CARGO MINING
	borg_skins |= list(
		"GATO" = list(
		SKIN_ICON_STATE = CYBORG_ICON_STATE_MINE_GATO,
		SKIN_ICON = CYBORG_ICON_ALL_GATO,
		GATOBORG_HAT_OFFSET
		),
	)
