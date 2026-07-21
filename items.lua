return {
PlaceObj('ModItemGameRuleDef', {
	SortKey = 5,
	description = T(168618667657, --[[ModItemGameRuleDef Dog_Companion description]] "Spawns a tamed dog companion, with training level seven, at the start of any scenario that is bonded to a random survivor.\nAnimal taming research is unlocked at start, and dogs are already observed."),
	display_name = T(481083699228, --[[ModItemGameRuleDef Dog_Companion display_name]] "Dog Companion"),
	id = "Dog_Companion",
	msg_reactions = {
		PlaceObj('MsgReaction', {
			Event = "GameStarted",
			Handler = function (self)
				if IsGameRuleActive(self.id) then
				
					-- Get a random survivor
					local survivors = GetValidSurvivorsOnMap()
					if #survivors == 0 then return end
					local survivor = table.rand(survivors, InteractionRand(nil, "DogCompanion"))
					local pos = survivor:GetPos() or GameStartPos
					if not pos then return end
					
					-- Find a passable tile near the survivor
					local offset_pos = pos + point(1000, 0, 0)
					pos = terrain.FindPassableTile(offset_pos, const.tfpPassClass | const.tfpCanDestlock, survivor or Human, survivor or Human) or pos
					
					-- Spawn a random dog
					local dog_classes = ClassDescendantsList("DogBase")
					local dog_class = table.rand(dog_classes, InteractionRand(nil, "DogClass"))
					local dog = g_Classes[dog_class]:new()
					if IsValidPos(pos) then 
						dog:SetPosAngle(pos)
					end
					
					-- Initialize the dog properly
					dog:OnSpawned()
					
					-- Tame the dog
					dog:Tame()
					
					-- Mark dogs as researched/observed so training works
					local player = survivor.player or UIPlayer
					if player and player.research_center then
						player.research_center:SetTechResearched("FieldDog")
					end
					
					-- Set combat skill (training level) to 7 using XP system
				    dog.combat_xp = const.SkillExpAtLevel[7] or 7000
				    dog.CombatSkill = 7
					
					-- Bond the dog to the survivor using the proper BondWithAnimal function
					survivor:BondWithAnimal(dog, "dog_companion")
					
					-- Unlock AnimalTaming research
					CompleteResearch("AnimalTaming", player)
					
					-- Spawn food items on the ground, offset from the dog
					local food_pos = pos + point(3000, 0, 0)
					food_pos = terrain.FindPassableTile(food_pos, const.tfpPassClass | const.tfpCanDestlock, survivor, survivor) or food_pos
					PlaceResourcePile(food_pos, "DryMeat", 30 * const.ResourceScale)
					PlaceResourcePile(food_pos, "Slop", 30 * const.ResourceScale)
				end
			end,
			param_bindings = false,
		}),
	},
	save_in = "Mod/YznhbY5",
}),
}
