extends Area2D

@onready var manager: EnemyManager = $EnemyManager

func on_hit(other: Node2D) -> void:
	if other.has_node("Damage") and manager.health <= 0:
		var damage: Damage = other.get_node("Damage")
		damage.emit_hit()
	manager.on_hit(other)
