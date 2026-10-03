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


func to_dict() -> Dictionary:
    var dict: Dictionary = {
        "slot": slot,
        "timestamp": timestamp,
        "scene_id": scene_id,
        "upgrades": upgrades.duplicate(),
    }

    if checkpoint:
        dict["checkpoint"] = checkpoint.to_dict()

    return dict


static func from_dict(data: Dictionary) -> SaveData:
    var save_data: SaveData = SaveData.new(
        str(data.get("slot", "")),
        int(data.get("timestamp", 0))
    )

    save_data.scene_id = str(data.get("scene_id", ""))
    save_data.upgrades.assign(data.get("upgrades", []))

    var checkpoint_dict: Variant = data.get("checkpoint")
    if checkpoint_dict is Dictionary:
        save_data.checkpoint = CheckpointData.from_dict(checkpoint_dict)

    return save_data


func save() -> void:
    var file: FileAccess = FileAccess.open("user://save_%s.save" % slot, FileAccess.WRITE)
    if file:
        file.store_var(to_dict())
        file.close()


static func load(_slot: String) -> SaveData:
    var file: FileAccess = FileAccess.open("user://save_%s.save" % _slot, FileAccess.READ)
    if file:
        var data: Variant = file.get_var()
        file.close()
        if data is Dictionary:
            return from_dict(data)
    return null
