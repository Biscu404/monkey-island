extends RefCounted
## Every song, one entry each. Adding a song is its file in art/music/ and an entry here (and its line in
## docs/music-credits.md); music.gd needs no new code. A credits page can list the game's artists from SONGS.
##
##   pool    when it plays: title_day, title_sunset, title_night, day, beach (by day, on the sand only),
##           sunrise, sunset, night, night_rare, work, work_forest, fight, hunt, death, cave
##   gain    dB; only ever turns a loud song down, so that all sound about as loud (about -22 LUFS)
##   weight  optional: how often against the others of its pool (1)

const DIR := "res://art/music/"

const MACLEOD := "Kevin MacLeod (incompetech.com)"
const BY4 := "CC BY 4.0"
const BY4_LINK := "https://creativecommons.org/licenses/by/4.0/"
const CC0 := "CC0"
const KOMIKU := "Komiku / Loyalty Freak Music"
const TALE := "https://archive.org/details/komiku-a-tale-is-never-forgotten"
const CAMP := "https://archive.org/details/komiku-animal-summer-music-camp"
const OGA := "https://opengameart.org/content/"

const SONGS := {
	"title_day_savannah": {"pool": "title_day", "gain": -4.0,
		"title": "Savannah (Sketch)", "artist": MACLEOD, "licence": BY4, "link": BY4_LINK},
	"title_sunset_main_reason": {"pool": "title_sunset", "gain": -2.2,
		"title": "The main reason we are here", "artist": KOMIKU, "licence": CC0, "link": TALE},
	"title_night_rite_of_passage": {"pool": "title_night", "gain": -4.0,
		"title": "Rite of Passage", "artist": MACLEOD, "licence": BY4, "link": BY4_LINK},
	"day_epic_at_the_jungle": {"pool": "day", "gain": -4.0, "weight": 3,
		"title": "Epic at the Jungle", "artist": "Indieteur", "licence": CC0, "link": OGA + "epic-at-the-jungle"},
	"day_frozen_jungle": {"pool": "day", "gain": -4.1,
		"title": "Frozen Jungle", "artist": KOMIKU, "licence": CC0, "link": OGA + "frozen-jungle"},
	"day_i_think_id_stay": {"pool": "day", "gain": -2.3,
		"title": "I think I'd stay", "artist": "Emmntt (emmntt.tilda.ws)", "licence": "CC BY 3.0", "link": OGA + "i-think-id-stay-jungle-chill"},
	"day_night_cave": {"pool": "day", "gain": -0.1,
		"title": "Night Cave", "artist": MACLEOD, "licence": BY4, "link": BY4_LINK},
	"sunset_enchanted_tiki_86": {"pool": "sunset", "gain": -4.0,
		"title": "Enchanted Tiki 86", "artist": "Tozan", "licence": CC0, "link": OGA + "enchanted-tiki-86"},
	"beach_slow_heat": {"pool": "beach", "gain": 0.0,
		"title": "Slow Heat", "artist": MACLEOD, "licence": BY4, "link": BY4_LINK},
	"sunrise_ukulele": {"pool": "sunrise", "gain": -1.6,
		"title": "Play the ukulele for me!", "artist": KOMIKU, "licence": CC0, "link": CAMP},
	"night_walk_in_the_forest": {"pool": "night", "gain": -4.0,
		"title": "Walk in the forest", "artist": KOMIKU, "licence": CC0, "link": TALE},
	"night_duet_guitar": {"pool": "night", "gain": -0.8,
		"title": "Duet guitar to chill!", "artist": KOMIKU, "licence": CC0, "link": CAMP},
	"night_meadow_thoughts": {"pool": "night", "gain": -4.0,
		"title": "Meadow Thoughts", "artist": "Écrivain", "licence": CC0, "link": OGA + "meadow-thoughts"},
	"night_infados": {"pool": "night", "gain": 0.0,
		"title": "Infados", "artist": MACLEOD, "licence": BY4, "link": BY4_LINK},
	"night_crowd_hammer": {"pool": "night", "gain": -4.0,
		"title": "Crowd Hammer", "artist": MACLEOD, "licence": BY4, "link": BY4_LINK},
	"night_tribal": {"pool": "night_rare", "gain": -4.0,
		"title": "Tribal", "artist": "Of Far Different Nature", "licence": CC0, "link": OGA + "tribal"},
	"work_allada": {"pool": "work", "gain": -3.5,
		"title": "Allada", "artist": MACLEOD, "licence": BY4, "link": BY4_LINK},
	"work_forest_krakatoa": {"pool": "work_forest", "gain": -4.1,
		"title": "Krakatoa", "artist": "Kistol", "licence": CC0, "link": OGA + "krakatoa"},
	"fight_dentaneosuchus_hunt": {"pool": "fight", "gain": -4.0,
		"title": "Dentaneosuchus Hunt", "artist": MACLEOD, "licence": BY4, "link": BY4_LINK},
	"hunt_exotic_battle": {"pool": "hunt", "gain": -0.2,
		"title": "Exotic Battle", "artist": MACLEOD, "licence": BY4, "link": BY4_LINK},
	"hunt_jungle_battle_loop": {"pool": "hunt", "gain": -4.0,
		"title": "Jungle Battle Loop", "artist": "omfgdude", "licence": CC0, "link": OGA + "jungle-battle-loop"},
	"death_die_in_the_forest": {"pool": "death", "gain": -3.9,
		"title": "Die in the forest", "artist": KOMIKU, "licence": CC0, "link": TALE},
	"later_news_of_sorrow": {"pool": "cave", "gain": -4.1,
		"title": "News of Sorrow", "artist": MACLEOD, "licence": BY4, "link": BY4_LINK},
	"later_myst_on_the_moor": {"pool": "cave", "gain": -0.8,
		"title": "Myst on the Moor", "artist": MACLEOD, "licence": BY4, "link": BY4_LINK},
}
