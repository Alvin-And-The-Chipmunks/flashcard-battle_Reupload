extends Node

func _ready():
	var new_texture
	match Globals.get_player_value("gender"):
		"Male": new_texture = load("res://Sprites/character1.png")
		"Female": new_texture = load("res://Sprites/character2.png")
	$"Player shadow/Player".texture = new_texture

	var boss = Globals.get_boss()
	var weapon = Globals.get_weapon(Globals.get_player_value("weaponLvl"))
	var defense = Globals.get_armor(Globals.get_player_value("chestplateLvl"), "chest").prot + Globals.get_armor(Globals.get_player_value("leggingLvl"), "legs").prot
	print(defense)
	$"Boss Shadow/Boss Character".texture = load(boss.texture)
	
	var counters = {"correct": 0, "incorrect": 0, "retried": 0, "critical": 0}

	var battle = EnhancedFlashcardBattle.new(
		boss.health, # Boss HP
		Globals.get_player_value("health") as float, # Player HP
		Globals.get_flashcards(), # Flashcard dictionary
		5.0, # Base attack
		0.02, # Player crit chance
		weapon.miss_chance as float, # Player miss chance
		boss.miss_chance, # Boss miss chance (15%)
		0.7, # Similarity threshold
		defense as float, # Player armor (25% damage reduction)
		weapon.atkMult as float # Weapon multiplier (2.1x damage)
	)
	$"Player shadow/Player Health".max_value = 50
	$"Boss Shadow/Boss Health".max_value = boss.health
	
	while not battle.game_over:
		await $nextButton.pressed
		$nextButton.disabled = true
		$nextButton/Label.text = "PLAYING"

		var card = battle.get_current_card()
		$Card.visible = true
		$Card/Question.text = card.question
		
		await $"Card/Submit Button".pressed
		var player_answer = $"Card/Answer Input".text
		$Card.visible = false
		
		var result = battle.submit_answer(player_answer)

		if (result.has("hit_type")):
			if (result.hit_type == "CRITICAL HIT"):
				$AnimationPlayer.play("player_critical")
			elif (result.hit_type == "MISS"):
				$AnimationPlayer.play("player_miss")

		if (result.has("boss_hit_type")):
			if (result.boss_hit_type == "MISS"):
				$AnimationPlayer.play("boss_miss")

		# print(result)
		# if result.correct:
		# 	print("Correct! You dealt " + str(result.damage_dealt) + " damage!")
		# else:
		# 	print("Wrong! The correct answer was: " + result.expected_answer)
		# 	print("Your answer was " + str(result.similarity * 100) + "% similar")
			
		# 	if result.has("missing_keywords"):
		# 		print("Missing keywords: " + str(result.missing_keywords))
				
		# 	print("You took " + str(result.damage_taken) + " damage!")
		
		var status = battle.get_battle_status()

		if (!result.correct):
			counters.incorrect += 1
		else:
			counters.correct += 1

		if (result.has("hit_type")):
			if (result.hit_type == "CRITICAL HIT"):
				counters.critical += 1

		if (result.is_review):
			counters.retried += 1

		$"Boss Shadow/Boss Health".smooth_to(status.boss_hp)
		$"Player shadow/Player Health".smooth_to(status.player_hp)
		
		$Status.text = result.last_log
		$nextButton/Label.text = "NEXT CARD"
		$nextButton.disabled = false
		
	$nextButton/Label.text = "GAME OVER"
	var last_status = battle.get_battle_status()
	print()
	
	if (last_status.player_hp > last_status.boss_hp):
		$"Boss Shadow/Boss Health".smooth_to(1)
		$AnimationPlayer.play("boss_death")
		$Win_Lose/WIN.visible = true

		Globals.set_player_value("level", Globals.get_player_value("level") + 1)
	else:
		$"Player shadow/Player Health".smooth_to(1)
		$AnimationPlayer.play("player_death")
		$Win_Lose/Defeat.visible = true
	
	await get_tree().create_timer(1.0).timeout
	$Win_Lose.visible = true
	$AnimationPlayer.play("animation")

	$"Win_Lose/VBoxContainer/Correct Answers/Correct Answers Value".smooth_to_value(counters.correct)
	$"Win_Lose/VBoxContainer/Incorrect/Incorrect Value".smooth_to_value(counters.incorrect)
	$"Win_Lose/VBoxContainer/RETRIED/retried value".smooth_to_value(counters.retried)
	$"Win_Lose/VBoxContainer/critical/critical value".smooth_to_value(counters.critical)
