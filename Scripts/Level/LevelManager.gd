extends Node

# Variável para guardar a contagem total de inimigos
var enemy_count = 0

func _ready():
	# 1. CONTAGEM INICIAL
	# Pega todos os nós que estão no grupo "enemies"
	var enemies = get_tree().get_nodes_in_group("enemies")
	enemy_count = enemies.size()
	
	print("LEVEL MANAGER: Nível iniciado com ", enemy_count, " inimigos.")
	
	# Se não houver inimigos, vence na hora (segurança)
	if enemy_count == 0:
		level_cleared()
	
	# 2. CONECTA AO SINAL
	# Ouve o "telefone" global
	GlobalSignals.enemy_died.connect(_on_enemy_died)

# Esta função é chamada automaticamente pelo sinal "enemy_died"
func _on_enemy_died():
	if enemy_count > 0:
		enemy_count -= 1
		print("LEVEL MANAGER: Inimigo derrotado! Restam: ", enemy_count)
	
	# 3. CHECA A VITÓRIA
	if enemy_count <= 0:
		level_cleared()

# A função de vitória!
func level_cleared():
	print("--- NÍVEL LIMPO! PARABÉNS, POMPOM! ---")
	# No futuro, aqui você vai:
	# $Porta.open()
	# $TimerParaProximoNivel.start()
	
	# Desconecta o sinal para não ser chamado de novo
	GlobalSignals.enemy_died.disconnect(_on_enemy_died)