extends Node
class_name Basic_List_Validator

static func list_is_valid(basic_list : Dictionary):
    var points_total : int = 0
    var units = []

    # Has a general, general is valid Hero
    var general_ok : bool = false
    var general = _get_unit_data_from_name(basic_list["general"])

    if general != null:
        units.append(general)

        if general is Hero_Unit:
            general_ok = true
            points_total += general.points_cost

    # Has no more than the maximum number of secondary Heroes, each Hero is a valid unit
    var heroes_ok : bool = false
    var invalid_hero_found : bool = false
    var heroes = []

    for basic_hero in basic_list["heroes"]:
        var hero = _get_unit_data_from_name(basic_hero)

        if hero != null:
            units.append(hero)

            if hero is Hero_Unit:
                heroes.append(hero)
                points_total += hero.points_cost
            else:
                # Invalid unit found in this array - stop validating
                invalid_hero_found = true
                break
        else:
            invalid_hero_found = true
            break
    
    if !invalid_hero_found && heroes.size() <= Army_List.MAX_HEROES:
        heroes_ok = true

    # All troops are valid, and list has at least the minimum number of infantry
    var troops_ok : bool = false
    var invalid_troop_found : bool = false
    var inf_count : int = 0

    for basic_troop in basic_list["troops"]:
        var troop = _get_unit_data_from_name(basic_troop)

        if troop != null:
            units.append(troop)

            if troop is Troops_Unit:
                points_total += troop.points_cost
            else:
                invalid_troop_found = true
                break
            
            if troop is Infantry_Unit:
                inf_count += 1
        else:
            invalid_troop_found = true
            break
    
    if !invalid_troop_found && inf_count >= Army_List.MIN_INFANTRY:
        troops_ok = true

    # The points total does not exceed the maximum
    var points_ok = points_total <= Army_List.MAX_POINTS

    # FINALLY: Destroy units created during validation, then return result
    _destroy_units(units)
    return general_ok && troops_ok && points_ok:

func _get_unit_data_from_name(unit_name : String):
    match unit_name:
		"warmaster":
			return Warmaster_Unit.new(0, "abc", self.faction, 0, Vector2(0,0), false)
		"wizard":
			return Wizard_Unit.new(0, "abc", self.faction, 0, Vector2(0,0), false)
		"cleric":
			return Cleric_Unit.new(0, "abc", self.faction, 0, Vector2(0,0), false)
		"drummer":
			return Drummer_Unit.new(0, "abc", self.faction, 0, Vector2(0,0), false)
			
		"infantry_level1":
			return Infantry_Level1_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		"infantry_level2":
			return Infantry_Level2_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		"infantry_level3":
			return Infantry_Level3_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		
		"cavalry_level1":
			return Cavalry_Level1_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		"cavalry_level2":
			return Cavalry_Level2_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		"cavalry_level3":
			return Cavalry_Level3_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		
		"archers_level1":
			return Archers_Level1_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		"archers_level2":
			return Archers_Level2_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
		"archers_level3":
			return Archers_Level3_Unit.new(0, "abc", self.faction, 0, Vector2(0,0))
	
	# No match
	return null

func _destroy_units(units : Array):
    for unit in units:
        unit.queue_free()