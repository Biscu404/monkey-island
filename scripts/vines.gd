extends RefCounted
## Vines on the trunks of big and medium trees. Lianas or hanging strands in the Old Forest, ivy elsewhere.
## They are the vine spots that grow at a tree (island_decor.gd, `_materials`), drawn on the bark instead of beside it.
## Each picture in art/vines/ is a strip of FRAMES pictures the size of that tree's `trunk` picture:
## 0 standing; 1-10, 11-20, 21-30 the first, second and last part coming off. 10, 20 and 30 rest.

const Trees := preload("res://scripts/tree_art.gd")
const T := preload("res://scripts/tune.gd")

const PART := 10          # frames each third takes to drop
const LAST := 30          # bare trunk, everything in a heap at the foot
const FPS := 12.0
const U := 2.0            # world units to one art pixel
const REACH_UP := 60.0    # how far up the trunk the mouse still points at the vines

const PICS := {
	"ivy": {"Kapok": preload("res://art/vines/ivy_kapok.png"), "Strangler fig": preload("res://art/vines/ivy_strangler_fig.png"),
		"Great pale tree": preload("res://art/vines/ivy_great_pale_tree.png"), "Great pine": preload("res://art/vines/ivy_great_pine.png"),
		"Sea almond": preload("res://art/vines/ivy_sea_almond.png"), "Island pine": preload("res://art/vines/ivy_island_pine.png"),
		"Pale tree": preload("res://art/vines/ivy_pale_tree.png")},
	"liana": {"Kapok": preload("res://art/vines/liana_kapok.png"), "Strangler fig": preload("res://art/vines/liana_strangler_fig.png"),
		"Great pale tree": preload("res://art/vines/liana_great_pale_tree.png"), "Great pine": preload("res://art/vines/liana_great_pine.png"),
		"Sea almond": preload("res://art/vines/liana_sea_almond.png"), "Island pine": preload("res://art/vines/liana_island_pine.png"),
		"Pale tree": preload("res://art/vines/liana_pale_tree.png")},
	"curtain": {"Kapok": preload("res://art/vines/curtain_kapok.png"), "Strangler fig": preload("res://art/vines/curtain_strangler_fig.png"),
		"Great pale tree": preload("res://art/vines/curtain_great_pale_tree.png"), "Great pine": preload("res://art/vines/curtain_great_pine.png"),
		"Sea almond": preload("res://art/vines/curtain_sea_almond.png"), "Island pine": preload("res://art/vines/curtain_island_pine.png"),
		"Pale tree": preload("res://art/vines/curtain_pale_tree.png")},
}


## Is this material spot a vine on a tree? (The loose ones on the ground carry no tree.)
static func on_tree(spot: Array) -> bool:
	return spot.size() > 3 and spot[1] == "vine"


## The vine spots of the tree whose foot is `key`: one tree can have several.
static func spots(decor, key: Vector2i) -> Array:
	return decor.cell(decor._cell_of(Vector2(key))).mats.filter(func(m): return on_tree(m) and m[3] == key)


static func look(decor, key: Vector2i) -> String:
	if decor.zones != null and decor.zones.area(Vector2(key)) == "Old Forest":
		return "liana" if decor._rand(key.x, key.y, 610) < 0.5 else "curtain"
	return "ivy"


## The strip for a tree of this size and kind.
static func picture(decor, key: Vector2i, size: String, kind: int) -> Texture2D:
	return PICS[look(decor, key)][Trees.TREES[size][kind].name]


## One frame of a strip, over the trunk picture that is drawn at `dst`.
static func draw(ci: CanvasItem, pics: Texture2D, dst: Rect2, frame: int, tint: Color, scale := 1.0) -> void:
	var px := dst.size / (U * scale)
	ci.draw_texture_rect_region(pics, dst, Rect2(Vector2(px.x * frame, 0), px), tint)


## How many thirds of the vines have dropped, with `done` of the `need` cut.
static func parts(done: int, need: int) -> int:
	return clampi(done * 3 / need, 0, 3)


## Is `p` on the lower trunk of the tree at `key`, where its vines are?
static func on_trunk(p: Vector2, key: Vector2i, block: float, scale := 1.0) -> bool:
	return absf(p.x - key.x) <= block + 2.0 and p.y <= key.y + 4.0 and p.y >= key.y - REACH_UP * scale
