/obj/vehicle/ridden/wheelchair/mobility_scooter
	name = "mobility scooter"
	desc = "A cart you can use to hold groceries, or ride in."
	icon = 'modular_gs/icons/obj/vehicles.dmi'
	icon_state = "mobility_full"
	overlay_icon = "mobility_nochair"
	var/treat_path = /obj/item/paper/pamphlet/mobility_scooter

/obj/vehicle/ridden/wheelchair/mobility_scooter/Initialize(mapload)
	. = ..()
	create_storage(storage_type = /datum/storage/mobility_scooter)
	if(mapload && treat_path)
		new treat_path(src)

/obj/vehicle/ridden/wheelchair/mobility_scooter/make_ridable()
	AddElement(/datum/element/ridable, /datum/component/riding/vehicle/wheelchair/hand/mobility_scooter)

/obj/vehicle/ridden/wheelchair/mobility_scooter/attach_bomb(obj/item/transfer_valve/bomb)
	return ITEM_INTERACT_FAILURE

/obj/vehicle/ridden/wheelchair/handle_deconstruct(disassembled)
	remove_bell()
	remove_bomb()
	new /obj/item/stack/rods(drop_location(), disassembled ? 10 : 1)
	new /obj/item/stack/sheet/iron(drop_location(), disassembled ? 6 : 1)
	new /obj/item/stock_parts/servo(drop_location(), disassembled? 1 : 0)
	new /obj/item/stock_parts/servo(drop_location(), disassembled? 1 : 0)
	return ..()
