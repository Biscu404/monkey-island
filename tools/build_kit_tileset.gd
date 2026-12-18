extends SceneTree
## Builds art/kit/kit_tileset.tres from scripts/kit_data.gd (made by tools/gen_art_kit.py).
##   godot --headless --path . -s res://tools/build_kit_tileset.gd
## Source 0 = terrain.png (terrain set 0, "match corners": ground and water blend by themselves).
## Source 1 = river.png (plain tiles, drawn on a layer above the ground).
## Water tiles use the engine's animated tiles: 4 frames side by side, no shader, no script.

const Kit := preload("res://scripts/kit_data.gd")


func _initialize() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(Kit.TILE, Kit.TILE)
	ts.add_terrain_set()
	ts.set_terrain_set_mode(0, TileSet.TERRAIN_MODE_MATCH_CORNERS)
	for i in Kit.TERRAIN_NAMES.size():
		ts.add_terrain(0)
		ts.set_terrain_name(0, i, Kit.TERRAIN_NAMES[i])
		ts.set_terrain_color(0, i, Kit.TERRAIN_COLORS[i])
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "kit_name")
	ts.set_custom_data_layer_type(0, TYPE_STRING)

	var terrain := TileSetAtlasSource.new()
	terrain.texture = load("res://art/kit/terrain.png")
	terrain.texture_region_size = Vector2i(Kit.TILE, Kit.TILE)
	ts.add_source(terrain, 0)
	for t in Kit.TERRAIN_TILES:
		var c := Vector2i(t[0], t[1])
		terrain.create_tile(c)
		if t[2] > 1:
			terrain.set_tile_animation_columns(c, 0)          # all frames in one row
			terrain.set_tile_animation_frames_count(c, t[2])
			for f in t[2]:
				terrain.set_tile_animation_frame_duration(c, f, 0.3)
		var td := terrain.get_tile_data(c, 0)
		td.terrain_set = 0
		td.terrain = t[7]
		td.set_terrain_peering_bit(TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER, t[3])
		td.set_terrain_peering_bit(TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER, t[4])
		td.set_terrain_peering_bit(TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER, t[5])
		td.set_terrain_peering_bit(TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER, t[6])
		td.probability = t[8]

	var river := TileSetAtlasSource.new()
	river.texture = load("res://art/kit/river.png")
	river.texture_region_size = Vector2i(Kit.TILE, Kit.TILE)
	ts.add_source(river, 1)
	for n in Kit.RIVER_TILES:
		var rc := Vector2i(Kit.RIVER_TILES[n][0], Kit.RIVER_TILES[n][1])
		river.create_tile(rc)
		river.set_tile_animation_columns(rc, 0)
		river.set_tile_animation_frames_count(rc, Kit.FRAMES)
		for f in Kit.FRAMES:
			river.set_tile_animation_frame_duration(rc, f, 0.3)
		river.get_tile_data(rc, 0).set_custom_data("kit_name", n)

	var err := ResourceSaver.save(ts, "res://art/kit/kit_tileset.tres")
	print("kit_tileset.tres saved: ", err, " terrain tiles ", Kit.TERRAIN_TILES.size(), " river tiles ", Kit.RIVER_TILES.size())
	quit(0 if err == OK else 1)
