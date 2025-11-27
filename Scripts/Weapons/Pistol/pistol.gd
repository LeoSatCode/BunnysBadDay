extends Node2D

@onready var sprite = $Sprite2D # Referência ao Sprite2D da arma

func _ready():
	# Define o ponto de origem (offset) do sprite para o centro,
	# isso ajuda com o flip vertical se o sprite não está centralizado.
	#sprite.centered = true # Isso pode ser útil, mas vamos usar offset
	
	# Se a sua arma não está centralizada no Y, e sim no cabo,
	# podemos precisar ajustar o offset para que o flip seja sobre o cabo.
	# Experimente tirar/colocar a linha abaixo se o flip não parecer certo.
	# sprite.offset.y = sprite.texture.get_height() / 2.0 
	pass

# Esta função será chamada pelo player para dizer à arma para "flipar"
func set_weapon_flip(should_flip: bool):
	sprite.flip_v = should_flip
	
	# IMPORTANTE: Se o seu sprite da arma tem patinhas e não é simétrico verticalmente,
	# talvez você precise ajustar a posição Y da arma quando ela flipa.
	# Por exemplo, se a arma é desenhada para a direita, quando flipa, 
	# as patinhas podem precisar descer um pouco para parecerem presas no Pompom.
	# Isso é puramente estético.
	# if should_flip:
	# 	sprite.position.y = -abs(sprite.position.y) # Exemplo: move para cima
	# else:
	# 	sprite.position.y = abs(sprite.position.y)  # Exemplo: move para baixo
