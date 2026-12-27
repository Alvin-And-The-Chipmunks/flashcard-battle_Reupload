extends Node
class_name EnhancedFlashcardBattle

# Battle parameters
var boss_hp: float
var player_hp: float
var max_player_hp: float # Store max HP for reference
var num_cards: int
var base_attack: float = 5.0
var multiplier: float
var standard_damage: float
var player_crit_chance: float = 0.02
var player_miss_chance: float = 0.02
var boss_miss_chance: float = 0.15 # Chance for boss to miss when player answers incorrectly
var similarity_threshold: float = 0.7

# New equipment parameters
var player_armor: float = 0.0 # Damage reduction percentage (0.0 to 1.0)
var weapon_multiplier: float = 1.0 # Additional damage multiplier from weapons

# Game state
var cards = []
var wrong_cards = []
var current_turn: int = 0
var game_over: bool = false
var battle_log = []

# Answer checker
var answer_checker = AnswerChecker.new()

# Flashcards storage
var flashcards = {}

# Random number generator
var rng = RandomNumberGenerator.new()

func _init(p_boss_hp: float, p_player_hp: float, p_flashcards: Dictionary,
		  p_base_attack: float = 5.0, p_player_crit_chance: float = 0.02,
		  p_player_miss_chance: float = 0.02, p_boss_miss_chance: float = 0.15,
		  p_similarity_threshold: float = 0.7,
		  p_player_armor: float = 0.0, p_weapon_multiplier: float = 1.0):
	rng.randomize()
	boss_hp = p_boss_hp
	player_hp = p_player_hp
	max_player_hp = p_player_hp
	flashcards = p_flashcards
	num_cards = flashcards.size()
	base_attack = p_base_attack
	player_crit_chance = p_player_crit_chance
	player_miss_chance = p_player_miss_chance
	boss_miss_chance = p_boss_miss_chance
	similarity_threshold = p_similarity_threshold
	
	# Set equipment values with range limits
	player_armor = clamp(p_player_armor, 0.0, 0.8) # Max 80% damage reduction
	weapon_multiplier = max(p_weapon_multiplier, 0.1) # Minimum 0.1x multiplier
	
	# Calculate the multiplier needed
	var max_possible_attempts = num_cards * 1.5 # Worst case: half cards wrong once
	var expected_modifier = (1.0 - player_miss_chance - player_crit_chance) + (player_crit_chance * 2.0)
	multiplier = boss_hp / (base_attack * max_possible_attempts * expected_modifier)
	standard_damage = base_attack * multiplier * weapon_multiplier # Apply weapon multiplier
	
	# Initialize cards
	initialize_cards()
	
	# Add initial log entry
	battle_log.append("Battle started! Boss HP: %d, Player HP: %d" % [boss_hp, player_hp])
	battle_log.append("Player equipment: Weapon (%.1fx damage), Armor (%.0f%% damage reduction)" %
					[weapon_multiplier, player_armor * 100])
	battle_log.append("Standard damage per correct answer: %.1f" % standard_damage)

func initialize_cards():
	cards = []
	for card_id in flashcards.keys():
		cards.append(card_id)
	# Randomize card order
	cards.shuffle()

func get_current_card():
	if cards.size() > 0:
		return {
			"card_id": cards[0],
			"question": flashcards[cards[0]].question,
			"is_review": false
		}
	elif wrong_cards.size() > 0:
		return {
			"card_id": wrong_cards[0],
			"question": flashcards[wrong_cards[0]].question,
			"is_review": true
		}
	else:
		return null

func submit_answer(user_answer: String) -> Dictionary:
	var current_card = get_current_card()
	if current_card == null:
		return {
			"error": "No more cards",
			"game_over": game_over
		}
	
	var card_id = current_card.card_id
	var expected_answer = flashcards[card_id].answer
	var keywords = flashcards[card_id].get("keywords", [])
	
	# Check answer similarity
	var check_result
	if keywords.size() == 0:
		check_result = answer_checker.check_answer(expected_answer, user_answer, similarity_threshold)
	else:
		check_result = answer_checker.validate_with_keywords(expected_answer, user_answer, keywords, similarity_threshold)
	
	var is_correct = check_result.is_correct
	var similarity = check_result.similarity
	
	var result
	if current_card.is_review:
		result = process_answer(card_id, is_correct, true)
	else:
		result = process_answer(card_id, is_correct)
	
	# Add similarity info to result
	result["similarity"] = similarity
	result["expected_answer"] = expected_answer
	if keywords and check_result.has("missing_keywords"):
		result["missing_keywords"] = check_result.missing_keywords
	
	return result

func process_answer(card_id: int, correct: bool, is_review: bool = false) -> Dictionary:
	current_turn += 1
	
	var result = {
		"card_id": card_id,
		"turn": current_turn,
		"is_review": is_review,
		"correct": correct,
		"game_over": false
	}
	
	# Remove card from the appropriate deck
	if is_review:
		wrong_cards.erase(card_id)
	else:
		cards.erase(card_id)
	
	if correct:
		# Calculate damage to boss
		var roll = rng.randf()
		var damage = 0.0
		var hit_type = "normal hit"
		
		if roll < player_miss_chance:
			damage = 0
			hit_type = "MISS"
		elif roll < player_miss_chance + player_crit_chance:
			damage = standard_damage * 2.0
			hit_type = "CRITICAL HIT"
		else:
			damage = standard_damage
			hit_type = "normal hit"
			
		boss_hp = max(0, boss_hp - damage)
		
		var log_message = "Turn %d: Card %d %sCORRECT! %s for %.1f damage. Boss HP: %.1f" % [
			current_turn,
			card_id,
			"REVIEW: " if is_review else "",
			hit_type,
			damage,
			boss_hp
		]
		battle_log.append(log_message)
		
		result["damage_dealt"] = damage
		result["hit_type"] = hit_type
		result["boss_hp"] = boss_hp
		result["player_hp"] = player_hp
		result["last_log"] = battle_log[-1]
	else:
		# Check if boss misses
		var boss_roll = rng.randf()
		var boss_hit_type = "hit"
		
		if boss_roll < boss_miss_chance:
			# Boss missed!
			boss_hit_type = "MISS"
			var log_message = "Turn %d: Card %d %sWRONG! But the boss MISSED!" % [
				current_turn,
				card_id,
				"REVIEW: " if is_review else "",
			]
			battle_log.append(log_message)
			
			result["boss_missed"] = true
			result["boss_hit_type"] = boss_hit_type
			result["boss_hp"] = boss_hp
			result["player_hp"] = player_hp
			result["damage_dealt"] = 0
			result["damage_taken"] = 0
			result["last_log"] = battle_log[-1]

			
			# Still add wrong card to review pile if it's the first attempt
			if not is_review:
				wrong_cards.append(card_id)
		else:
			# Boss hits the player
			var damage_factor = 0.75 if is_review else 0.5 # More damage if wrong twice
			var raw_damage = standard_damage * damage_factor
			
			# Apply armor reduction
			var actual_damage = raw_damage * (1.0 - player_armor)
			player_hp = max(0, player_hp - actual_damage)
			
			if not is_review:
				wrong_cards.append(card_id) # Add to wrong cards pile for review
			
			var log_message = "Turn %d: Card %d %sWRONG! Player takes %.1f damage (%.1f blocked by armor)." % [
				current_turn,
				card_id,
				"REVIEW: " if is_review else "",
				actual_damage,
				raw_damage * player_armor,
			]
			battle_log.append(log_message)
			
			result["boss_missed"] = false
			result["boss_hit_type"] = boss_hit_type
			result["damage_taken"] = actual_damage
			result["damage_blocked"] = raw_damage * player_armor
			result["boss_hp"] = boss_hp
			result["player_hp"] = player_hp
			result["last_log"] = battle_log[-1]
	
	check_game_state()
	result["game_over"] = game_over
	
	return result

# New methods for equipment management
func equip_weapon(new_multiplier: float) -> void:
	weapon_multiplier = max(new_multiplier, 0.1) # Ensure minimum 0.1x multiplier
	# Recalculate standard damage
	standard_damage = base_attack * multiplier * weapon_multiplier
	battle_log.append("Equipped new weapon! Damage multiplier: %.1fx" % weapon_multiplier)

func equip_armor(armor_value: float) -> void:
	player_armor = clamp(armor_value, 0.0, 0.8) # Max 80% damage reduction
	battle_log.append("Equipped new armor! Damage reduction: %.0f%%" % (player_armor * 100))

# Method to heal the player (could be used as a reward)
func heal_player(heal_amount: float) -> float:
	var old_hp = player_hp
	player_hp = min(player_hp + heal_amount, max_player_hp)
	var actual_heal = player_hp - old_hp
	battle_log.append("Player healed for %.1f HP! Current HP: %.1f" % [actual_heal, player_hp])
	return actual_heal

func check_game_state() -> void:
	if boss_hp <= 0:
		game_over = true
		battle_log.append("Victory! Boss defeated in %d turns with %.1f HP remaining!" % [current_turn, player_hp])
	elif player_hp <= 0:
		game_over = true
		battle_log.append("Defeat! Player ran out of HP after %d turns. Boss had %.1f HP remaining." % [current_turn, boss_hp])
	elif cards.size() == 0 and wrong_cards.size() == 0:
		game_over = true
		battle_log.append("Draw! Ran out of cards. Boss HP: %.1f, Player HP: %.1f" % [boss_hp, player_hp])

func get_remaining_cards() -> Dictionary:
	return {
		"regular_cards": cards.size(),
		"review_cards": wrong_cards.size()
	}

func get_battle_status() -> Dictionary:
	return {
		"boss_hp": boss_hp,
		"player_hp": player_hp,
		"max_player_hp": max_player_hp,
		"current_turn": current_turn,
		"cards_remaining": get_remaining_cards(),
		"game_over": game_over,
		"standard_damage": standard_damage,
		"current_card": get_current_card(),
		"boss_miss_chance": boss_miss_chance,
		"player_armor": player_armor,
		"weapon_multiplier": weapon_multiplier,
		"last_log": battle_log[-1]
	}

func get_battle_log() -> Array:
	return battle_log
