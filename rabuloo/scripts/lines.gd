class_name Lines
extends RefCounted
## Repliky Sovy v aktuálnom jazyku (texty sú v res://lang/<kód>.gd).


static func text(key: String) -> String:
	return Lang.t(key)
