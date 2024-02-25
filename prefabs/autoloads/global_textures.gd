extends Node

const IDLE_TEXTURES = {
	"elves": {
		"warmaster": preload("res://art/comissioned_placeholder/idle_anims/elves/elf_warmaster_idle_anim.png"),
		"wizard": preload("res://art/comissioned_placeholder/idle_anims/elves/elf_wizard_idle_anim.png"),
		"drummer": preload("res://art/comissioned_placeholder/idle_anims/elves/elf_drummer_idle_anim.png"),
		"cleric": preload("res://art/comissioned_placeholder/idle_anims/elves/elf_cleric_idle_anim.png"),
		
		"infantry_level1": preload("res://art/comissioned_placeholder/idle_anims/elves/elf_infantry_level1_idle_anim.png"),
		"infantry_level2": preload("res://art/comissioned_placeholder/idle_anims/elves/elf_infantry_level2_idle_anim.png"),
		"infantry_level3": preload("res://art/comissioned_placeholder/idle_anims/elves/elf_infantry_level3_idle_anim.png"),
		
		"cavalry_level1": preload("res://art/comissioned_placeholder/idle_anims/elves/elf_cavalry_level1_idle_anim.png"),
		"cavalry_level2": preload("res://art/comissioned_placeholder/idle_anims/elves/elf_cavalry_level2_idle_anim.png"),
		"cavalry_level3": preload("res://art/comissioned_placeholder/idle_anims/elves/elf_cavalry_level3_idle_anim.png"),
		
		"archers_level1": preload("res://art/comissioned_placeholder/idle_anims/elves/elf_archer_level1_idle_anim.png"),
		"archers_level2": preload("res://art/comissioned_placeholder/idle_anims/elves/elf_archer_level2_idle_anim.png"),
		"archers_level3": preload("res://art/comissioned_placeholder/idle_anims/elves/elf_archer_level3_idle_anim.png")
	},
	
	"humans": {
		"warmaster": preload("res://art/comissioned_placeholder/idle_anims/humans/human_warmaster_idle.png"),
		"wizard": preload("res://art/comissioned_placeholder/idle_anims/humans/human_wizard_idle.png"),
		"drummer": preload("res://art/comissioned_placeholder/idle_anims/humans/human_drummer_idle.png"),
		"cleric": preload("res://art/comissioned_placeholder/idle_anims/humans/human_cleric_idle.png"),
		
		"infantry_level1": preload("res://art/comissioned_placeholder/idle_anims/humans/human_infantry_level1_idle.png"),
		"infantry_level2": preload("res://art/comissioned_placeholder/idle_anims/humans/human_infantry_level2_idle.png"),
		"infantry_level3": preload("res://art/comissioned_placeholder/idle_anims/humans/human_infantry_level3_idle.png"),
		
		"cavalry_level1": preload("res://art/comissioned_placeholder/idle_anims/humans/human_cavalry_level1_idle.png"),
		"cavalry_level2": preload("res://art/comissioned_placeholder/idle_anims/humans/human_cavalry_level2_idle.png"),
		"cavalry_level3": preload("res://art/comissioned_placeholder/idle_anims/humans/human_cavalry_level3_idle.png"),
		
		"archers_level1": preload("res://art/comissioned_placeholder/idle_anims/humans/human_archers_level1_idle.png"),
		"archers_level2": preload("res://art/comissioned_placeholder/idle_anims/humans/human_archers_level2_idle.png"),
		"archers_level3": preload("res://art/comissioned_placeholder/idle_anims/humans/human_archers_level3_idle.png")
	},
	
	"orcs": {
		"warmaster": preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_warmaster_idle_anim.png"),
		"wizard": preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_wizard_idle_anim.png"),
		"drummer": preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_drummer_idle_anim.png"),
		"cleric": preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_cleric_idle_anim.png"),
		
		"infantry_level1": preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_infantry_level1_idle_anim.png"),
		"infantry_level2": preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_infantry_level2_idle_anim.png"),
		"infantry_level3": preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_infantry_level3_idle_anim.png"),
		
		"cavalry_level1": preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_cavalry_level1_idle_anim.png"),
		"cavalry_level2": preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_cavalry_level2_idle_anim.png"),
		"cavalry_level3": preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_cavalry_level3_idle_anim.png"),
		
		"archers_level1": preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_archer_level1_idle_anim.png"),
		"archers_level2": preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_archer_level2_idle_anim.png"),
		"archers_level3": preload("res://art/comissioned_placeholder/idle_anims/orcs/orc_archer_level3_idle_anim.png")
	},
	
	"undead": {
		"warmaster": preload("res://art/comissioned_placeholder/idle_anims/undead/undead_warmaster_idle_anim.png"),
		"wizard": preload("res://art/comissioned_placeholder/idle_anims/undead/undead_wizard_idle_anim.png"),
		"drummer": preload("res://art/comissioned_placeholder/idle_anims/undead/undead_drummer_idle_anim.png"),
		"cleric": preload("res://art/comissioned_placeholder/idle_anims/undead/undead_cleric_idle_anim.png"),
		
		"infantry_level1": preload("res://art/comissioned_placeholder/idle_anims/undead/undead_infantry_level1_idle_anim.png"),
		"infantry_level2": preload("res://art/comissioned_placeholder/idle_anims/undead/undead_infantry_level2_idle_anim.png"),
		"infantry_level3": preload("res://art/comissioned_placeholder/idle_anims/undead/undead_infantry_level3_idle_anim.png"),
		
		"cavalry_level1": preload("res://art/comissioned_placeholder/idle_anims/undead/undead_cavalry_level1_idle_anim.png"),
		"cavalry_level2": preload("res://art/comissioned_placeholder/idle_anims/undead/undead_cavalry_level2_idle_anim.png"),
		"cavalry_level3": preload("res://art/comissioned_placeholder/idle_anims/undead/undead_cavalry_level3_idle_anim.png"),
		
		"archers_level1": preload("res://art/comissioned_placeholder/idle_anims/undead/undead_archer_level1_idle_anim.png"),
		"archers_level2": preload("res://art/comissioned_placeholder/idle_anims/undead/undead_archer_level2_idle_anim.png"),
		"archers_level3": preload("res://art/comissioned_placeholder/idle_anims/undead/undead_archer_level3_idle_anim.png"),
		
		"zombie": preload("res://art/comissioned_placeholder/idle_anims/undead/undead_zombie_idle_anim.png")
	}
}

const STATIC_TEXTURES = {
	"elves": {
		"warmaster": preload("res://art/comissioned_placeholder/no_anims/elves/elf_warmaster_no_anim.png"),
		"wizard": preload("res://art/comissioned_placeholder/no_anims/elves/elf_wizard_no_anim.png"),
		"drummer": preload("res://art/comissioned_placeholder/no_anims/elves/elf_drummer_no_anim.png"),
		"cleric": preload("res://art/comissioned_placeholder/no_anims/elves/elf_cleric_no_anim.png"),
		
		"infantry_level1": preload("res://art/comissioned_placeholder/no_anims/elves/elf_infantry_level1_no_anim.png"),
		"infantry_level2": preload("res://art/comissioned_placeholder/no_anims/elves/elf_infantry_level2_no_anim.png"),
		"infantry_level3": preload("res://art/comissioned_placeholder/no_anims/elves/elf_infantry_level3_no_anim.png"),
		
		"cavalry_level1": preload("res://art/comissioned_placeholder/no_anims/elves/elf_cavalry_level1_no_anim.png"),
		"cavalry_level2": preload("res://art/comissioned_placeholder/no_anims/elves/elf_cavalry_level2_no_anim.png"),
		"cavalry_level3": preload("res://art/comissioned_placeholder/no_anims/elves/elf_cavalry_level3_no_anim.png"),
		
		"archers_level1": preload("res://art/comissioned_placeholder/no_anims/elves/elf_archer_level1_no_anim.png"),
		"archers_level2": preload("res://art/comissioned_placeholder/no_anims/elves/elf_archer_level2_no_anim.png"),
		"archers_level3": preload("res://art/comissioned_placeholder/no_anims/elves/elf_archer_level3_no_anim.png")
	},
	
	"humans": {
		"warmaster": preload("res://art/comissioned_placeholder/no_anims/humans/human_warmaster_no_anim.png"),
		"wizard": preload("res://art/comissioned_placeholder/no_anims/humans/human_wizard_no_anim.png"),
		"drummer": preload("res://art/comissioned_placeholder/no_anims/humans/human_drummer_no_anim.png"),
		"cleric": preload("res://art/comissioned_placeholder/no_anims/humans/human_cleric_no_anim.png"),
		
		"infantry_level1": preload("res://art/comissioned_placeholder/no_anims/humans/human_infantry_level1_no_anim.png"),
		"infantry_level2": preload("res://art/comissioned_placeholder/no_anims/humans/human_infantry_level2_no_anim.png"),
		"infantry_level3": preload("res://art/comissioned_placeholder/no_anims/humans/human_infantry_level3_no_anim.png"),
		
		"cavalry_level1": preload("res://art/comissioned_placeholder/no_anims/humans/human_cavalry_level1_no_anim.png"),
		"cavalry_level2": preload("res://art/comissioned_placeholder/no_anims/humans/human_cavalry_level2_no_anim.png"),
		"cavalry_level3": preload("res://art/comissioned_placeholder/no_anims/humans/human_cavalry_level3_no_anim.png"),
		
		"archers_level1": preload("res://art/comissioned_placeholder/no_anims/humans/human_archer_level1_no_anim.png"),
		"archers_level2": preload("res://art/comissioned_placeholder/no_anims/humans/human_archer_level2_no_anim.png"),
		"archers_level3": preload("res://art/comissioned_placeholder/no_anims/humans/human_archer_level3_no_anim.png")
	},
	
	"orcs": {
		"warmaster": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_warmaster_no_anim.png"),
		"wizard": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_wizard_no_anim.png"),
		"drummer": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_drummer_no_anim.png"),
		"cleric": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_cleric_no_anim.png"),
		
		"infantry_level1": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_infantry_level1_no_anim.png"),
		"infantry_level2": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_infantry_level2_no_anim.png"),
		"infantry_level3": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_infantry_level3_no_anim.png"),
		
		"cavalry_level1": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_cavalry_level1_no_anim.png"),
		"cavalry_level2": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_cavalry_level2_no_anim.png"),
		"cavalry_level3": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_cavalry_level3_no_anim.png"),
		
		"archers_level1": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_archer_level1_no_anim.png"),
		"archers_level2": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_archer_level2_no_anim.png"),
		"archers_level3": preload("res://art/comissioned_placeholder/no_anims/orcs/orc_archer_level3_no_anim.png")
	},
	
	"undead": {
		"warmaster": preload("res://art/comissioned_placeholder/no_anims/undead/undead_warmaster_no_anim.png"),
		"wizard": preload("res://art/comissioned_placeholder/no_anims/undead/undead_wizard_no_anim.png"),
		"drummer": preload("res://art/comissioned_placeholder/no_anims/undead/undead_drummer_no_anim.png"),
		"cleric": preload("res://art/comissioned_placeholder/no_anims/undead/undead_cleric_no_anim.png"),
		
		"infantry_level1": preload("res://art/comissioned_placeholder/no_anims/undead/undead_infantry_level1_no_anim.png"),
		"infantry_level2": preload("res://art/comissioned_placeholder/no_anims/undead/undead_infantry_level2_no_anim.png"),
		"infantry_level3": preload("res://art/comissioned_placeholder/no_anims/undead/undead_infantry_level3_no_anim.png"),
		
		"cavalry_level1": preload("res://art/comissioned_placeholder/no_anims/undead/undead_cavalry_level1_no_anim.png"),
		"cavalry_level2": preload("res://art/comissioned_placeholder/no_anims/undead/undead_cavalry_level2_no_anim.png"),
		"cavalry_level3": preload("res://art/comissioned_placeholder/no_anims/undead/undead_cavalry_level3_no_anim.png"),
		
		"archers_level1": preload("res://art/comissioned_placeholder/no_anims/undead/undead_archer_level1_no_anim.png"),
		"archers_level2": preload("res://art/comissioned_placeholder/no_anims/undead/undead_archer_level2_no_anim.png"),
		"archers_level3": preload("res://art/comissioned_placeholder/no_anims/undead/undead_archer_level3_no_anim.png"),
		
		"zombie": preload("res://art/comissioned_placeholder/no_anims/undead/undead_zombie_no_anim.png")
	}
}
