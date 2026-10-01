class_name SaveData
extends RefCounted


var slot: String
var timestamp: int
var scene_id: String
var checkpoint: CheckpointData
var upgrades: Array[String]  # Upgrade.name Array


func _init(_slot: String = "", _timestamp: int = 0) -> void:
    slot = _slot
    timestamp = _timestamp
    scene_id = ""
    checkpoint = null
    upgrades = []


func save() -> void:
    var file: FileAccess = FileAccess.open("user://save_%s.save" % slot, FileAccess.WRITE)
    if file:
        file.store_var(self)
        file.close()


static func load(_slot: String) -> SaveData:
    var file: FileAccess = FileAccess.open("user://save_%s.save" % _slot, FileAccess.READ)
    if file:
        var save_data: SaveData = file.get_var()
        file.close()
        return save_data
    return null
