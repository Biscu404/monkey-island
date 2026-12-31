extends RefCounted
## Who made the music, for the Credits page. One entry per artist: a new song goes in its artist's "songs",
## a new artist is a new entry. CC BY asks for the title, the artist, the source, the licence and what was
## changed. Write names with the letters of the pixel font only (it has no accented capitals).

const CC_BY_4 := "https://creativecommons.org/licenses/by/4.0/"
const CC_BY_3 := "https://creativecommons.org/licenses/by/3.0/"
const CC0 := "https://creativecommons.org/publicdomain/zero/1.0/"
const OGA := "https://opengameart.org/content/"

const MUSIC := [
	{"artist": "Kevin MacLeod (incompetech.com)", "licence": "CC BY 4.0", "licence_url": CC_BY_4,
		"songs": ["Savannah (Sketch)", "Rite of Passage", "Night Cave", "Slow Heat", "Allada", "Infados",
			"Exotic Battle", "Dentaneosuchus Hunt", "News of Sorrow",
			"Crowd Hammer", "Myst on the Moor"],
		"sources": ["https://incompetech.com"]},
	{"artist": "Emmntt", "licence": "CC BY 3.0", "licence_url": CC_BY_3,
		"songs": ["I think I'd stay"],
		"sources": [OGA + "i-think-id-stay-jungle-chill"]},
	{"artist": "Komiku (Loyalty Freak Music)", "licence": "CC0", "licence_url": CC0,
		"songs": ["The main reason we are here", "Walk in the forest", "Die in the forest",
			"Play the ukulele for me!", "Duet guitar to chill!", "Frozen Jungle"],
		"sources": ["https://archive.org/details/komiku-a-tale-is-never-forgotten",
			"https://archive.org/details/komiku-animal-summer-music-camp", OGA + "frozen-jungle"]},
	{"artist": "Indieteur", "licence": "CC0", "licence_url": CC0,
		"songs": ["Epic at the Jungle"], "sources": [OGA + "epic-at-the-jungle"]},
	{"artist": "Kistol", "licence": "CC0", "licence_url": CC0,
		"songs": ["Krakatoa"], "sources": [OGA + "krakatoa"]},
	{"artist": "Of Far Different Nature", "licence": "CC0", "licence_url": CC0,
		"songs": ["Tribal"], "sources": [OGA + "tribal"]},
	{"artist": "Tozan", "licence": "CC0", "licence_url": CC0,
		"songs": ["Enchanted Tiki 86"], "sources": [OGA + "enchanted-tiki-86"]},
	{"artist": "Ecrivain", "licence": "CC0", "licence_url": CC0,
		"songs": ["Meadow Thoughts"], "sources": [OGA + "meadow-thoughts"]},
	{"artist": "omfgdude", "licence": "CC0", "licence_url": CC0,
		"songs": ["Jungle Battle Loop"], "sources": [OGA + "jungle-battle-loop"]},
]
