extends Node


func save_game(slot: String, scene_id: String) -> SaveData:
    var save_data: SaveData = SaveData.new(slot, int(Time.get_unix_time_from_system()))

    save_data.scene_id = scene_id
    save_data.checkpoint = PlayerManager.checkpoint

    save_data.save()

    return save_data


func load_game(slot: String) -> SaveData:
    return SaveData.load(slot)
