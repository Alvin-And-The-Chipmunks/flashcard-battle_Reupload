extends Node
var load_request = ""

const DB_NAME = "res://GameData.db"
var db: SQLite

func _ready():
	setup_database()
	
func setup_database():
	db = SQLite.new()
	db.path = DB_NAME
	
	var _err = db.open_db()

func set_player_value(key: String, value):
	if !db:
		print("Database not initialized")
		return
	
	var allowed_columns = ["name", "gender", "weapon", "defense", "weaponLvl", "chestplateLvl", "leggingLvl", "level"] # add your actual column names
	
	if key not in allowed_columns:
		print("Invalid column name")
		return ""

	var query = "UPDATE player_data SET (" + key + ")=? WHERE _rowid_=1"
	db.query_with_bindings(query, [value])

func get_player_value(key: String):
	if !db:
		print("Database not initialized")
		return ""
		
	var query = "SELECT " + key + " FROM player_data"
	var _result = db.query(query)
	
	for i in db.query_result:
		return i[key]


func get_flashcards():
	if !db:
		print("Database not initialized")
		return {}
		
	var query = "SELECT * FROM flashcards"
	var _result = db.query(query)
	
	var temp = {}
	var index = 0

	for i in db.query_result:
		temp[index] = {"question": i.question, "answer": i.answer}
		index += 1
	return temp

func get_boss():
	
	if !db:
		print("Database not initialized")
		return {}
		
	var query = "SELECT * FROM bosses ORDER BY RANDOM() LIMIT 1;"
	var _result = db.query(query)

	return db.query_result[0]

func get_weapon(level: int):
	if !db:
		print("Database not initialized")
		return {}
		
	var query = "SELECT * FROM weapons WHERE level = ?"
	var _result = db.query_with_bindings(query, [level])

	return db.query_result[0]

func get_armor(level: int, type: String):
	if !db:
		print("Database not initialized")
		return {}
		
	var query = "SELECT * FROM armor WHERE level = ? AND type = ?"
	var _result = db.query_with_bindings(query, [level, type])
	
	print( db.query_result)
	return db.query_result[0]
