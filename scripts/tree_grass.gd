extends RefCounted
## The grass at the foot of a tree takes the colour of the ground under it. The tree pictures carry it in four
## fixed greens (tools/big_trees.lua): those pixels are lifted into a grey picture of their own, which is drawn
## over the trunk tinted with the ground's colour.

const Trees = preload("res://scripts/tree_art.gd")
const BLADES := ["35532f", "56803a", "6c8c3a", "82a54a"]
const SHADES := [0.9, 0.97, 1.03, 1.09]    # how much darker or lighter than the ground each green is
const TOP := 1.09

static var bare: Texture2D      # the tree atlas without its green grass
static var blades: Texture2D    # only the grass, grey, the same places
static var pixels: Image        # the atlas as made, for reading where a crown's shade falls


static func build() -> void:
	if bare != null:
		return
	var img: Image = Trees.ATLAS.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	pixels = img
	var grey := {}   # pixel as the four bytes read as one number -> how grey
	for i in BLADES.size():
		var c := Color(BLADES[i])
		grey[PackedByteArray([c.r8, c.g8, c.b8, 255]).decode_u32(0)] = roundi(SHADES[i] / TOP * 255.0)
	# the bytes themselves: a call per pixel took seconds at every start
	var data := img.get_data()
	var wide := img.get_width()
	var out := PackedByteArray()
	out.resize(wide * img.get_height() * 2)
	for sizes in Trees.TREES.values():
		for tree in sizes:
			for r: Rect2 in [tree.trunk, tree.stump]:
				for y in range(int(r.position.y), int(r.end.y)):
					for i in range(y * wide + int(r.position.x), y * wide + int(r.end.x)):
						var v: int = grey.get(data.decode_u32(i * 4), 0)
						if v != 0:
							out[i * 2] = v
							out[i * 2 + 1] = 255
							data.encode_u32(i * 4, 0)
	img = Image.create_from_data(wide, img.get_height(), false, Image.FORMAT_RGBA8, data.slice(0, wide * img.get_height() * 4))
	bare = ImageTexture.create_from_image(img)
	blades = ImageTexture.create_from_image(Image.create_from_data(wide, img.get_height(), false, Image.FORMAT_LA8, out))


## The tint for the grey grass on ground of this colour.
static func tint(ground: Color) -> Color:
	return Color(ground.r * TOP, ground.g * TOP, ground.b * TOP)
