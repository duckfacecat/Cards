@tool
extends EditorScript
## ОДНОРАЗОВЫЙ ИНСТРУМЕНТ (v24): создаёт выделенные файлы звуков для
## отдельных действий — копии существующих файлов под новыми именами.
## Запуск: открыть этот скрипт в редакторе Godot (Script Editor),
## затем Файл -> Выполнить (Ctrl+Shift+X). После запуска в консоли
## появится отчёт. Нужно один раз; после этого игра использует
## собственные файлы для продажи, покупки и т.д.
## (AudioManager также делает это автоматически при запуске игры
## в редакторе — этот скрипт запасной.)

func _run() -> void:
	var copies := {
		"res://assets/Sounds/sfx/sell.ogg": "res://assets/Sounds/sfx/click.ogg",
		"res://assets/Sounds/sfx/buy.ogg": "res://assets/Sounds/sfx/win.ogg",
		"res://assets/Sounds/sfx/upgrade.ogg": "res://assets/Sounds/sfx/win.ogg",
		"res://assets/Sounds/sfx/fragment.ogg": "res://assets/Sounds/sfx/hit.ogg",
		"res://assets/Sounds/sfx/dismantle.ogg": "res://assets/Sounds/sfx/death_player.ogg",
		"res://assets/Sounds/sfx/pack_hit.ogg": "res://assets/Sounds/sfx/hit.ogg",
		"res://assets/Sounds/sfx/pack_flip.ogg": "res://assets/Sounds/sfx/flank.ogg",
		"res://assets/Sounds/sfx/pack_reveal.ogg": "res://assets/Sounds/sfx/card_draw.ogg",
		"res://assets/Sounds/sfx/pack_reward.ogg": "res://assets/Sounds/sfx/card_draw.ogg",
		"res://assets/Sounds/sfx/pack_done.ogg": "res://assets/Sounds/sfx/win.ogg",
		"res://assets/Sounds/sfx/assemble.ogg": "res://assets/Sounds/sfx/flank.ogg",
		"res://assets/Sounds/sfx/assemble_done.ogg": "res://assets/Sounds/sfx/win.ogg",
		"res://assets/Sounds/sfx/shard_flip.ogg": "res://assets/Sounds/sfx/card_draw.ogg",
		"res://assets/Sounds/sfx/shard_pick.ogg": "res://assets/Sounds/sfx/card_draw.ogg",
		"res://assets/Sounds/sfx/collect.ogg": "res://assets/Sounds/sfx/click.ogg",
		"res://assets/Sounds/sfx/card_select.ogg": "res://assets/Sounds/sfx/click.ogg",
	}
	var created := 0
	var skipped := 0
	var failed := 0
	for target in copies.keys():
		var source: String = copies[target]
		if FileAccess.file_exists(target):
			skipped += 1
			continue
		if not FileAccess.file_exists(source):
			print("  [ПРОПУЩЕН] нет исходника: ", source)
			failed += 1
			continue
		var dir := DirAccess.open("res://")
		var err := dir.copy(source.replace("res://", ""), target.replace("res://", ""))
		if err == OK:
			print("  [СОЗДАН] ", target, "  <- ", source)
			created += 1
		else:
			print("  [ОШИБКА %d] %s" % [err, target])
			failed += 1
	print("Готово. Создано: %d, уже существовали: %d, ошибок: %d" % [created, skipped, failed])
