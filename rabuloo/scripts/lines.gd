class_name Lines
extends RefCounted
## Všetky repliky Sovy. Kľúč = názov nahrávky v res://audio/voice/<kľúč>.mp3.
## tools/generate_voice.py číta tento súbor, takže nové repliky stačí pridať sem.

const TEXT := {
	"welcome": "Ahoj! Ja som Sova. Poď sa so mnou hrať!",
	"choose_game": "Vyber si hru!",
	"choose_level": "Ktorú úroveň si dáme?",
	"locked_level": "Túto hru si môžeš odomknúť s mamkou alebo ockom.",
	"unlocked": "Hurá! Máme nové hry!",
	"try_again": "Skús to ešte raz.",
	"not_this": "Toto nie. Skús iné.",
	"level_done": "Hurá! Zvládli sme to!",
	"praise_1": "Výborne!",
	"praise_2": "Paráda!",
	"praise_3": "Tak je to!",
	"praise_4": "Skvelá práca!",
	"praise_5": "Si šikulka!",
	"match_color": "Daj každú guľôčku do jamky s rovnakou farbou.",
	"match_shape": "Nájdi pre každý tvar jeho domček.",
	"match_colorshape": "Pozor na farbu aj tvar!",
	"match_shadow": "Každý obrázok má svoj tieň. Nájdi ho!",
	"sort_color": "Roztrieď veci podľa farby.",
	"sort_category": "Daj každú vec do košíka, kam patrí.",
	"count": "Koľko ich je? Ťukni na správne číslo.",
	"memory": "Otáčaj kartičky a nájdi dvojice.",
	"size_big": "Ťukni na najväčší.",
	"size_small": "Ťukni na najmenší.",
	"size_order": "Ťukaj od najmenšieho po najväčší.",
	"odd": "Čo sem nepatrí? Ťukni na to.",
	"pattern": "Čo príde ďalej? Vyber správny obrázok.",
	"coloring": "Vyber si farbu a vyfarbi obrázok.",
	"coloring_done": "To je krásny obrázok!",
	"balloons_red": "Praskni všetky červené balóniky!",
	"balloons_blue": "Praskni všetky modré balóniky!",
	"balloons_yellow": "Praskni všetky žlté balóniky!",
	"balloons_green": "Praskni všetky zelené balóniky!",
	"balloons_purple": "Praskni všetky fialové balóniky!",
	"balloons_orange": "Praskni všetky oranžové balóniky!",
	"balloons_pink": "Praskni všetky ružové balóniky!",
	"num_1": "Správne! Jeden!",
	"num_2": "Správne! Dva!",
	"num_3": "Správne! Tri!",
	"num_4": "Správne! Štyri!",
	"num_5": "Správne! Päť!",
	"num_6": "Správne! Šesť!",
	"num_7": "Správne! Sedem!",
	"num_8": "Správne! Osem!",
	"num_9": "Správne! Deväť!",
	"num_10": "Správne! Desať!",
}


static func text(key: String) -> String:
	return TEXT.get(key, "")
