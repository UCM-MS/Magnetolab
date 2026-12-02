class_name DialogPage
extends Resource
## Jedna strana dialógu: buď obyčajný text, alebo otázka s možnosťami.

## Nahrávky dabingu: audio/voice/<priečinok>/<súbor>__<id strany>.wav
## (takto ich pomenúva tools/dubbing/nahravac_dabingu.html).
const VOICE_PATH_FORMAT: String = "res://audio/voice/%s/%s__%s.wav"

## Nadpis nad textom (napr. „Odhadni“, „Čo si zistil“). Prázdny = bez nadpisu.
@export var title: String = ""
@export_multiline var text: String = ""
## Výraz hovoriacej postavy na portréte.
@export var mood: SpeakerData.Mood = SpeakerData.Mood.NEUTRAL
## Možnosti odpovede. Prázdne = obyčajná strana (pokračuje sa klávesom E / Enter).
@export var options: PackedStringArray = []
## Index správnej možnosti (od 0). Pri obyčajnej strane sa nepoužíva.
@export var correct_option: int = -1


func is_question() -> bool:
	return not options.is_empty()


## Nahrávka dabingu k tejto strane, alebo null, ak ju strana nemá
## (strana poskladaná v kóde, napr. tabuľa výsledkov, alebo replika ešte nenahratá).
func get_voice() -> AudioStream:
	# Strana uložená v .tres má cestu napr. „res://resources/level_a1/dialog_intro.tres::Resource_p0“.
	var parts: PackedStringArray = resource_path.split("::")
	if parts.size() != 2:
		return null
	var folder: String = parts[0].get_base_dir().get_file()
	if folder == "resources":
		folder = "common" # súbory priamo v resources/ (ui_texts.tres)
	var path: String = VOICE_PATH_FORMAT % [folder, parts[0].get_file().get_basename(), parts[1]]
	if not ResourceLoader.exists(path):
		return null
	return load(path)
