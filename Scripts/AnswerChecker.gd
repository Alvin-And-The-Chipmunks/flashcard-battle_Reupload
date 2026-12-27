extends Node

class_name AnswerChecker

# Minimum similarity threshold to consider an answer correct
var default_threshold: float = 0.7

# Character substitution cost for Levenshtein distance calculation
var sub_cost: int = 1
# Insertion/deletion cost for Levenshtein distance calculation
var indel_cost: int = 1

# Preprocess text for comparison
func preprocess_text(text: String) -> String:
	var result = text.to_lower()
	result = result.strip_edges()
	# Remove punctuation
	result = result.replace(",", "").replace(".", "").replace("!", "").replace("?", "")
	# Normalize whitespace
	var regex = RegEx.new()
	regex.compile("\\s+")
	result = regex.sub(result, " ", true)
	return result

# Calculate Levenshtein distance between two strings
func levenshtein_distance(s1: String, s2: String) -> int:
	# Create a matrix
	var rows = s1.length() + 1
	var cols = s2.length() + 1
	var d = []
	
	# Initialize matrix
	for i in range(rows):
		var row = []
		for j in range(cols):
			row.append(0)
		d.append(row)
	
	# Populate matrix
	for i in range(rows):
		d[i][0] = i * indel_cost
	
	for j in range(cols):
		d[0][j] = j * indel_cost
		
	for j in range(1, cols):
		for i in range(1, rows):
			if s1[i - 1] == s2[j - 1]:
				d[i][j] = d[i - 1][j - 1] # No operation required
			else:
				d[i][j] = min(
					d[i - 1][j] + indel_cost, # deletion
					d[i][j - 1] + indel_cost, # insertion
					d[i - 1][j - 1] + sub_cost # substitution
				)
	
	return d[rows - 1][cols - 1]

# Calculate similarity between two strings (0.0 to 1.0)
func calculate_similarity(expected: String, actual: String) -> float:
	# Preprocess both strings
	var s1 = preprocess_text(expected)
	var s2 = preprocess_text(actual)
	
	# Handle empty strings
	if s1 == "" and s2 == "":
		return 1.0
	if s1 == "" or s2 == "":
		return 0.0
	
	# Calculate Levenshtein distance
	var distance = levenshtein_distance(s1, s2)
	
	# Calculate similarity score
	var max_length = max(s1.length(), s2.length())
	if max_length == 0:
		return 1.0
	
	var similarity = 1.0 - float(distance) / float(max_length)
	return similarity

# Calculate word-based similarity (accounts for word order changes)
func word_similarity(expected: String, actual: String) -> float:
	# Preprocess both strings
	var s1 = preprocess_text(expected)
	var s2 = preprocess_text(actual)
	
	# Split into words
	var words1 = s1.split(" ", false)
	var words2 = s2.split(" ", false)
	
	if words1.size() == 0 and words2.size() == 0:
		return 1.0
	if words1.size() == 0 or words2.size() == 0:
		return 0.0
	
	# Count matching words
	var matches = 0
	var used = []
	for i in range(words2.size()):
		used.append(false)
	
	for w1 in words1:
		for i in range(words2.size()):
			if not used[i] and words2[i] == w1:
				matches += 1
				used[i] = true
				break
	
	# Calculate word similarity
	var word_sim = 2.0 * float(matches) / float(words1.size() + words2.size())
	return word_sim

# Check if the provided answer is close enough to the expected answer
func check_answer(expected: String, actual: String, threshold: float = -1.0) -> Dictionary:
	if threshold < 0:
		threshold = default_threshold
	
	# Calculate different similarity methods
	var string_similarity = calculate_similarity(expected, actual)
	var word_based_similarity = word_similarity(expected, actual)
	
	# Combine the two metrics (weight string similarity less if the answer is longer)
	# var words = preprocess_text(expected).split(" ", false)
	# var word_count_factor = min(1.0, 3.0 / max(3.0, float(words.size())))
	
	var combined_similarity = word_based_similarity * 0.6 + string_similarity * 0.4
	
	# Special case: exact match
	if preprocess_text(expected) == preprocess_text(actual):
		combined_similarity = 1.0
	
	# Determine if the answer is correct
	var is_correct = combined_similarity >= threshold
	
	return {
		"is_correct": is_correct,
		"similarity": combined_similarity,
		"string_similarity": string_similarity,
		"word_similarity": word_based_similarity,
		"threshold": threshold
	}

# Enhanced flashcard validation: Checks for keywords that must be present
func validate_with_keywords(expected: String, actual: String, required_keywords: Array = [], threshold: float = -1.0) -> Dictionary:
	if threshold < 0:
		threshold = default_threshold
		
	# First check general similarity
	var basic_check = check_answer(expected, actual, threshold)
	
	# If no required keywords, return basic check
	if required_keywords.is_empty():
		return basic_check
		
	# Check for required keywords
	var preprocessed_actual = preprocess_text(actual)
	var missing_keywords = []
	
	for keyword in required_keywords:
		var preprocessed_keyword = preprocess_text(keyword)
		if preprocessed_actual.find(preprocessed_keyword) == -1:
			missing_keywords.append(keyword)
	
	# Determine if correct based on similarity and keywords
	var keywords_present = missing_keywords.empty()
	var is_correct = basic_check.is_correct and keywords_present
	
	var result = basic_check.duplicate()
	result.is_correct = is_correct
	result.missing_keywords = missing_keywords
	result.keywords_checked = required_keywords
	
	return result

# Example usage:
# var checker = AnswerChecker.new()
# 
# Basic similarity check:
# var result = checker.check_answer("Capital of France", "The capital of France is Paris")
# print("Correct: ", result.is_correct, " Similarity: ", result.similarity)
#
# With required keywords:
# var result2 = checker.validate_with_keywords(
#    "Photosynthesis is the process by which plants make food using sunlight",
#    "Plants use sunlight to create energy through photosynthesis",
#    ["photosynthesis", "sunlight", "plants"]
# )
# print("Correct: ", result2.is_correct)
# if not result2.is_correct:
#    print("Missing keywords: ", result2.missing_keywords)
