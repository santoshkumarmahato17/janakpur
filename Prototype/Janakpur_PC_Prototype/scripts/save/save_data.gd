extends RefCounted
## Schema validation and version checking for Janakpur Open World save files.

const SAVE_VERSION: int = 1

static func validate_save_dict(data: Variant) -> Dictionary:
	if not (data is Dictionary):
		return {"ok": false, "error": "Save root is not a JSON object."}
	var d := data as Dictionary
	if not d.has("version"):
		return {"ok": false, "error": "Missing save version."}
	var ver := int(d["version"])
	if ver != SAVE_VERSION:
		return {"ok": false, "error": "Incompatible save version %d (expected %d)." % [ver, SAVE_VERSION]}

	var required := ["player_pos", "player_yaw", "score", "time_hours", "weather", "missions"]
	for k: String in required:
		if not d.has(k):
			return {"ok": false, "error": "Missing required field: %s" % k}

	var p_pos = d["player_pos"]
	if not (p_pos is Array) or (p_pos as Array).size() != 3:
		return {"ok": false, "error": "Invalid player_pos format."}
	for v in (p_pos as Array):
		if not (v is float or v is int) or is_nan(float(v)) or is_inf(float(v)):
			return {"ok": false, "error": "Invalid numeric coordinate in player_pos."}

	if not (d["missions"] is Dictionary):
		return {"ok": false, "error": "Invalid missions block."}

	return {"ok": true, "error": ""}
